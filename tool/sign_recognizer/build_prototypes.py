#!/usr/bin/env python3
"""Build heuristic nearest-neighbour prototypes from paired videos and keypoints."""

import argparse
import json
from pathlib import Path

import cv2
import numpy as np
import onnxruntime as ort

KEYPOINT_FRAMES = 64
VIDEO_FRAMES = 16
VIDEO_HEIGHT = 160
VIDEO_WIDTH = 200
EMBEDDING_SIZE = 128
FEATURE_VERSION = "heuristic-v1"
FACE_INDICES = [1, 33, 263, 61, 291, 13]


def _dataset_root(repo_root: Path, supplied: Path | None) -> Path:
    if supplied is not None:
        return supplied
    candidates = list(repo_root.glob("Npz , Video annote et scripts*"))
    if len(candidates) != 1:
        raise FileNotFoundError(
            "Pass --dataset-root; expected one 'Npz , Video annote et scripts*' folder."
        )
    return candidates[0]


def _interpolate_missing(points: np.ndarray) -> np.ndarray:
    result = points.astype(np.float32, copy=True)
    positions = np.arange(result.shape[0])
    for landmark in range(result.shape[1]):
        for coordinate in range(3):
            series = result[:, landmark, coordinate]
            valid = np.isfinite(series)
            if valid.any():
                series[~valid] = np.interp(positions[~valid], positions[valid], series[valid])
            else:
                series[:] = 0
    return result


def _keypoint_tensor(path: Path) -> np.ndarray:
    with np.load(path, allow_pickle=False) as data:
        required = ("pose", "face", "left_hand", "right_hand")
        missing = [key for key in required if key not in data.files]
        if missing:
            raise ValueError(f"{path}: missing arrays: {', '.join(missing)}")
        pose = data["pose"].astype(np.float32)
        face = data["face"].astype(np.float32)
        left = data["left_hand"].astype(np.float32)
        right = data["right_hand"].astype(np.float32)

    frame_count = pose.shape[0]
    if (
        pose.shape != (frame_count, 33, 3)
        or face.shape != (frame_count, 478, 3)
        or left.shape != (frame_count, 21, 3)
        or right.shape != (frame_count, 21, 3)
    ):
        raise ValueError(f"{path}: unexpected MediaPipe landmark shapes")

    selected = np.concatenate((pose, left, right, face[:, FACE_INDICES]), axis=1)
    selected = _interpolate_missing(selected)
    source_positions = np.linspace(0, frame_count - 1, KEYPOINT_FRAMES)
    lower = source_positions.astype(np.int64)
    upper = np.minimum(lower + 1, frame_count - 1)
    weights = (source_positions - lower)[:, None, None]
    sampled = selected[lower] * (1 - weights) + selected[upper] * weights
    return sampled.reshape(1, KEYPOINT_FRAMES, 243).astype(np.float32)


def _video_tensor(path: Path) -> np.ndarray:
    capture = cv2.VideoCapture(str(path))
    if not capture.isOpened():
        raise ValueError(f"{path}: could not open video")
    frame_count = int(capture.get(cv2.CAP_PROP_FRAME_COUNT))
    if frame_count < 1:
        capture.release()
        raise ValueError(f"{path}: video contains no frames")

    indices = np.linspace(0, frame_count - 1, VIDEO_FRAMES).round().astype(int)
    frames = []
    for index in indices:
        capture.set(cv2.CAP_PROP_POS_FRAMES, int(index))
        ok, frame = capture.read()
        if not ok:
            capture.release()
            raise ValueError(f"{path}: failed to read frame {index}")
        frame = cv2.resize(
            frame,
            (VIDEO_WIDTH, VIDEO_HEIGHT),
            interpolation=cv2.INTER_LINEAR,
        )
        frame = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        frames.append(frame)
    capture.release()

    # The ONNX graph applies its own ImageNet mean and standard deviation.
    frames = np.asarray(frames, dtype=np.float32) / 255.0
    return np.transpose(frames, (0, 3, 1, 2))[None, ...]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dataset-root", type=Path)
    parser.add_argument(
        "--model",
        type=Path,
        default=Path("model(video+sign(.npz) sortie texte)/signe_fusion.onnx"),
    )
    parser.add_argument("--output", type=Path, default=Path("assets/models"))
    parser.add_argument("--limit", type=int)
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parents[2]
    dataset_root = _dataset_root(repo_root, args.dataset_root)
    model_path = args.model if args.model.is_absolute() else repo_root / args.model
    output_dir = args.output if args.output.is_absolute() else repo_root / args.output
    video_dir = dataset_root / "videos_annotees"
    keypoint_dir = dataset_root / "keypoints"
    if not model_path.is_file():
        raise FileNotFoundError(f"ONNX model not found: {model_path}")
    if not video_dir.is_dir() or not keypoint_dir.is_dir():
        raise FileNotFoundError(f"Expected videos_annotees and keypoints under {dataset_root}")

    session = ort.InferenceSession(
        str(model_path),
        providers=["CPUExecutionProvider"],
    )
    if set(session.get_inputs()[i].name for i in range(len(session.get_inputs()))) != {
        "video",
        "keypoints",
    }:
        raise ValueError("ONNX inputs do not match the expected video/keypoints interface.")
    if session.get_outputs()[0].name != "emb":
        raise ValueError("ONNX output is not the expected `emb` embedding.")

    videos = {path.stem: path for path in video_dir.glob("*.mp4")}
    keypoints = {path.stem: path for path in keypoint_dir.glob("*.npz")}
    if videos.keys() != keypoints.keys():
        raise ValueError(
            f"Video/keypoint pairs differ: {len(videos)} videos, "
            f"{len(keypoints)} keypoint files."
        )

    labels = []
    vectors = []
    labels_to_process = sorted(videos)
    if args.limit is not None:
        if args.limit < 1:
            raise ValueError("--limit must be positive.")
        labels_to_process = labels_to_process[: args.limit]

    for index, label in enumerate(labels_to_process, start=1):
        output = session.run(
            ["emb"],
            {
                "video": _video_tensor(videos[label]),
                "keypoints": _keypoint_tensor(keypoints[label]),
            },
        )[0].reshape(-1)
        if output.size != EMBEDDING_SIZE or not np.isfinite(output).all():
            raise ValueError(f"{label}: model returned an invalid embedding.")
        norm = np.linalg.norm(output)
        if not np.isfinite(norm) or norm == 0:
            raise ValueError(f"{label}: model returned a zero embedding.")
        labels.append(label.replace("_", " "))
        vectors.append(output / norm)
        if index % 50 == 0 or index == len(labels_to_process):
            print(f"{index}/{len(labels_to_process)} prototypes processed")

    output_dir.mkdir(parents=True, exist_ok=True)
    np.asarray(vectors, dtype="<f4").tofile(output_dir / "sign_prototypes.bin")
    (output_dir / "sign_labels.json").write_text(
        json.dumps(
            {
                "featureVersion": FEATURE_VERSION,
                "embeddingSize": EMBEDDING_SIZE,
                "labels": labels,
            },
            ensure_ascii=False,
            separators=(",", ":"),
        ),
        encoding="utf-8",
    )
    print(f"Wrote {len(labels)} labeled prototypes to {output_dir}")


if __name__ == "__main__":
    main()
