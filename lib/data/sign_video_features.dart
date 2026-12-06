import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:mediapipe_vision/mediapipe_vision.dart';

class SignVideoFeatures {
  static const keypointFrameCount = 64;
  static const keypointValueCount = 243;
  static const videoFrameCount = 16;
  static const videoWidth = 200;
  static const videoHeight = 160;
  static const embeddingSize = 128;
  static const featureVersion = 'heuristic-v1';

  static const _faceLandmarkIndices = [1, 33, 263, 61, 291, 13];

  static const _poseConnections = [
    (11, 12),
    (11, 13),
    (13, 15),
    (12, 14),
    (14, 16),
    (11, 23),
    (12, 24),
    (23, 24),
  ];

  static const _handConnections = [
    (0, 1),
    (1, 2),
    (2, 3),
    (3, 4),
    (0, 5),
    (5, 6),
    (6, 7),
    (7, 8),
    (5, 9),
    (9, 10),
    (10, 11),
    (11, 12),
    (9, 13),
    (13, 14),
    (14, 15),
    (15, 16),
    (13, 17),
    (17, 18),
    (18, 19),
    (19, 20),
    (0, 17),
  ];

  static Float32List keypointsFromResult(HolisticLandmarkerResult result) {
    final values = Float32List(keypointValueCount);
    var offset = 0;

    void append(List<NormalizedLandmark> landmarks, int count) {
      for (var index = 0; index < count; index++) {
        final landmark = index < landmarks.length ? landmarks[index] : null;
        for (final value in [
          landmark?.x ?? 0,
          landmark?.y ?? 0,
          landmark?.z ?? 0,
        ]) {
          values[offset++] = value.isFinite ? value : 0;
        }
      }
    }

    append(result.poseLandmarks, 33);
    append(result.leftHandLandmarks, 21);
    append(result.rightHandLandmarks, 21);
    for (final index in _faceLandmarkIndices) {
      final landmark = index < result.faceLandmarks.length
          ? result.faceLandmarks[index]
          : null;
      for (final value in [
        landmark?.x ?? 0,
        landmark?.y ?? 0,
        landmark?.z ?? 0,
      ]) {
        values[offset++] = value.isFinite ? value : 0;
      }
    }

    return values;
  }

  static Float32List resampleKeypoints(List<Float32List> frames) {
    if (frames.isEmpty) {
      throw ArgumentError.value(frames, 'frames', 'Must not be empty.');
    }
    if (frames.any((frame) => frame.length != keypointValueCount)) {
      throw ArgumentError.value(
        frames,
        'frames',
        'Every frame must contain $keypointValueCount values.',
      );
    }

    final output = Float32List(keypointFrameCount * keypointValueCount);
    for (var frameIndex = 0; frameIndex < keypointFrameCount; frameIndex++) {
      final sourcePosition = frames.length == 1
          ? 0.0
          : frameIndex * (frames.length - 1) / (keypointFrameCount - 1);
      final lower = sourcePosition.floor();
      final upper = math.min(lower + 1, frames.length - 1);
      final weight = sourcePosition - lower;
      final outputStart = frameIndex * keypointValueCount;

      for (var valueIndex = 0; valueIndex < keypointValueCount; valueIndex++) {
        final start = frames[lower][valueIndex];
        final end = frames[upper][valueIndex];
        output[outputStart + valueIndex] = start + (end - start) * weight;
      }
    }
    return output;
  }

  static Float32List videoTensor(List<img.Image> frames) {
    if (frames.length != videoFrameCount) {
      throw ArgumentError.value(
        frames.length,
        'frames.length',
        'Expected $videoFrameCount video frames.',
      );
    }

    final output = Float32List(
      videoFrameCount * 3 * videoHeight * videoWidth,
    );
    for (var frameIndex = 0; frameIndex < videoFrameCount; frameIndex++) {
      final frame = frames[frameIndex].width == videoWidth &&
              frames[frameIndex].height == videoHeight
          ? frames[frameIndex]
          : img.copyResize(
              frames[frameIndex],
              width: videoWidth,
              height: videoHeight,
              interpolation: img.Interpolation.linear,
            );
      final frameOffset = frameIndex * 3 * videoHeight * videoWidth;
      for (var y = 0; y < videoHeight; y++) {
        for (var x = 0; x < videoWidth; x++) {
          final pixel = frame.getPixel(x, y);
          final pixelOffset = y * videoWidth + x;
          output[frameOffset + pixelOffset] = pixel.r / 255;
          output[frameOffset + videoHeight * videoWidth + pixelOffset] =
              pixel.g / 255;
          output[frameOffset + 2 * videoHeight * videoWidth + pixelOffset] =
              pixel.b / 255;
        }
      }
    }
    return output;
  }

  static img.Image annotateFrame(
    img.Image frame,
    HolisticLandmarkerResult result,
  ) {
    for (final landmark in result.faceLandmarks) {
      img.fillCircle(
        frame,
        x: (landmark.x * frame.width).round(),
        y: (landmark.y * frame.height).round(),
        radius: 1,
        color: img.ColorRgb8(0, 200, 255),
      );
    }

    _drawConnections(
      frame,
      result.poseLandmarks,
      _poseConnections,
      img.ColorRgb8(255, 0, 255),
      2,
    );
    _drawConnections(
      frame,
      result.leftHandLandmarks,
      _handConnections,
      img.ColorRgb8(0, 255, 0),
      2,
    );
    _drawConnections(
      frame,
      result.rightHandLandmarks,
      _handConnections,
      img.ColorRgb8(0, 255, 0),
      2,
    );

    for (final index in [0, 11, 12, 13, 14, 15, 16]) {
      if (index >= result.poseLandmarks.length) continue;
      final landmark = result.poseLandmarks[index];
      img.fillCircle(
        frame,
        x: (landmark.x * frame.width).round(),
        y: (landmark.y * frame.height).round(),
        radius: 4,
        color: img.ColorRgb8(255, 0, 255),
      );
    }
    for (final hand in [
      result.leftHandLandmarks,
      result.rightHandLandmarks,
    ]) {
      for (final landmark in hand) {
        img.fillCircle(
          frame,
          x: (landmark.x * frame.width).round(),
          y: (landmark.y * frame.height).round(),
          radius: 3,
          color: img.ColorRgb8(255, 0, 0),
        );
      }
    }
    return frame;
  }

  static void _drawConnections(
    img.Image frame,
    List<NormalizedLandmark> landmarks,
    List<(int, int)> connections,
    img.Color color,
    int thickness,
  ) {
    for (final (start, end) in connections) {
      if (start >= landmarks.length || end >= landmarks.length) continue;
      final a = landmarks[start];
      final b = landmarks[end];
      img.drawLine(
        frame,
        x1: (a.x * frame.width).round(),
        y1: (a.y * frame.height).round(),
        x2: (b.x * frame.width).round(),
        y2: (b.y * frame.height).round(),
        color: color,
        thickness: thickness,
      );
    }
  }
}
