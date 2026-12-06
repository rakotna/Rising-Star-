#!/usr/bin/env python3
"""SignMada : convertit des .npz MediaPipe Holistic en fichiers .sgn compacts.

Usage :
    python compress_npz.py DOSSIER_NPZ -o sortie/
    python compress_npz.py manao.npz fototra.npz -o sortie/

Chaque <mot>.npz donne <mot>.sgn, plus index.json et report.csv dans le dossier de sortie.
Un .sgn = gzip( [taille en-tête uint32][en-tête JSON][données int16 codées en différences] ).
Seules les données utiles à l'avatar sont gardées (19 points du corps, 129 du visage, 2 mains),
déjà recentrées et mises à l'échelle (épaules = 0,40 m) : l'avatar n'a plus rien à régler.
"""
import argparse, csv, gzip, json, struct, sys
from pathlib import Path
import numpy as np

Q = 8192  # précision : 1/8192 m
PI = list(range(17)) + [23, 24]  # nez, visage, bras, hanches
G = {
    "lipsO": [61, 146, 91, 181, 84, 17, 314, 405, 321, 375, 291, 409, 270, 269, 267, 0, 37, 39, 40, 185],
    "lipsI": [78, 95, 88, 178, 87, 14, 317, 402, 318, 324, 308, 415, 310, 311, 312, 13, 82, 81, 80, 191],
    "eyeR": [33, 246, 161, 160, 159, 158, 157, 173, 133, 155, 154, 153, 145, 144, 163, 7],
    "eyeL": [362, 398, 384, 385, 386, 387, 388, 466, 263, 249, 390, 373, 374, 380, 381, 382],
    "browR": [70, 63, 105, 66, 107], "browL": [336, 296, 334, 293, 300],
    "oval": [10, 338, 297, 332, 284, 251, 389, 356, 454, 323, 361, 288, 397, 365, 379, 378, 400, 377, 152, 148,
             176, 149, 150, 136, 172, 58, 132, 93, 234, 127, 162, 21, 54, 103, 67, 109],
}
FI = sorted(set(sum(G.values(), [])) | {1})  # même liste dans avatar.html


def ffill(a):
    """Remplace les images entièrement NaN par l'image valide la plus proche."""
    bad = np.isnan(a).reshape(len(a), -1).any(1)
    if bad.all():
        raise ValueError("aucune image valide")
    ok = np.where(~bad)[0]
    for f in np.where(bad)[0]:
        a[f] = a[ok[np.abs(ok - f).argmin()]]
    return a


def fill_hand(rel, valid, max_gap):
    """Comble les images sans main : interpolation si le trou est court, sinon on garde la dernière forme."""
    n = len(rel)
    ok = np.where(valid)[0]
    out, flag = rel.copy(), np.zeros(n, np.uint8)  # flag : 0 réel, 1 interpolé, 2 figé
    for f in np.where(~valid)[0]:
        p, q = ok[ok < f], ok[ok > f]
        if len(p) and len(q) and q[0] - p[-1] <= max_gap:
            u = (f - p[-1]) / (q[0] - p[-1])
            out[f] = rel[p[-1]] * (1 - u) + rel[q[0]] * u
            flag[f] = 1
        else:
            out[f] = rel[p[-1]] if len(p) else rel[q[0]]
            flag[f] = 2
    return out, flag


def delta(x):
    q = np.clip(np.round(x * Q), -32768, 32767).astype("<i2").reshape(len(x), -1)
    d = q.copy()
    d[1:] = q[1:] - q[:-1]  # différences entre images (compresse beaucoup mieux)
    return d.astype("<i2").tobytes()


def convert(path, a, name=None):
    d = np.load(path)
    for k in ("pose", "face", "left_hand", "right_hand"):
        if k not in d.files:
            raise ValueError(f"clé manquante : {k}")
    pose = ffill(d["pose"].astype(np.float32))
    face = ffill(d["face"].astype(np.float32))
    if pose.shape[1:] != (33, 3) or face.shape[1:] != (478, 3):
        raise ValueError("formes inattendues (attendu : 33 points pose, 478 points visage)")
    n = len(pose)
    mid = pose[:, [11, 12], :2].mean((0, 1))
    sw = np.abs(pose[:, 11, 0] - pose[:, 12, 0]).mean()
    if sw < 1e-3:
        raise ValueError("épaules non détectées")
    k = a.shoulder / sw

    def xy(p):
        return (p[..., 0] - mid[0]) * k, -(p[..., 1] - mid[1]) * k * a.aspect

    P = np.stack([*xy(pose[:, PI]), -pose[:, PI, 2] * k * 0.5], -1)
    fx, fy = xy(face[:, FI])
    fz = -pose[:, 0:1, 2] * k * 0.5 - (face[:, FI, 2] - face[:, 1:2, 2]) * k
    F = np.stack([fx, fy, fz], -1)

    hands, masks, q = {}, {}, {}
    for side, key, wi in (("L", "left_hand", 15), ("R", "right_hand", 16)):
        h = d[key].astype(np.float32)
        valid = ~np.isnan(h).reshape(n, -1).any(1)
        raised = pose[:, wi, 1] < a.raised
        q[side] = [int(raised.sum()), int((raised & valid).sum())]
        if not valid.any():
            hands[side], masks[side] = None, [0] * n
            continue
        rel = np.stack([(h[..., 0] - h[:, :1, 0]) * k,
                        -(h[..., 1] - h[:, :1, 1]) * k * a.aspect,
                        -(h[..., 2] - h[:, :1, 2]) * k], -1)
        rel, flag = fill_hand(rel, valid, a.max_gap)
        hands[side] = rel + P[:, PI.index(wi)][:, None, :]
        # 0 caché, 1 détectée, 2 interpolée, 3 figée
        m = np.where(valid, 1, np.where(raised, np.where(flag == 1, 2, 3), 0))
        masks[side] = m.astype(int).tolist()

    word = (name or Path(path).stem).replace("_", " ")
    head = {"v": 1, "word": word, "n": n, "Q": Q, "lh": hands["L"] is not None, "rh": hands["R"] is not None,
            "mL": masks["L"], "mR": masks["R"], "q": q}
    hb = json.dumps(head, ensure_ascii=False, separators=(",", ":")).encode()
    hb += b" " * (len(hb) % 2)  # alignement pair
    body = delta(P) + delta(F)
    for s in ("L", "R"):
        if hands[s] is not None:
            body += delta(hands[s])
    return word, n, gzip.compress(struct.pack("<I", len(hb)) + hb + body, 9), q


def pct(r):
    return None if r[0] == 0 else round(100 * r[1] / r[0])


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("inputs", nargs="+", help="dossier(s) ou fichier(s) .npz")
    ap.add_argument("-o", "--out", default="sgn_out")
    ap.add_argument("--aspect", type=float, default=0.75, help="hauteur/largeur de la vidéo (4:3 = 0.75, 16:9 = 0.5625)")
    ap.add_argument("--shoulder", type=float, default=0.40, help="largeur d'épaules de l'avatar en mètres")
    ap.add_argument("--raised", type=float, default=0.80, help="poignet au-dessus de cette hauteur (0 haut, 1 bas) = main levée")
    ap.add_argument("--max-gap", type=int, default=10, help="trou maximal (images) comblé par interpolation")
    a = ap.parse_args()

    files = []
    for i in a.inputs:
        p = Path(i)
        if not p.exists():
            sys.exit(f"Chemin introuvable : {p}\nDossier courant : {Path.cwd()}\n"
                     "Vérifiez avec 'ls' et donnez le bon chemin (ex. ../keypoints ou /chemin/complet).")
        files += sorted(p.rglob("*.npz")) if p.is_dir() else [p]  # sous-dossiers inclus
    if not files:
        sys.exit("Aucun fichier .npz trouvé dans : " + ", ".join(a.inputs))
    print(f"{len(files)} fichier(s) .npz trouvé(s)")
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)

    index, tot_in, tot_out = [], 0, 0
    print(f"{'mot':20s} {'img':>4s} {'avant':>9s} {'après':>9s}  main G (réel/levée)  main D (réel/levée)")
    seen = set()
    for f in files:
        name = f.stem if f.stem not in seen else f"{f.parent.name}_{f.stem}"  # évite les doublons
        seen.add(f.stem)
        try:
            word, n, blob, q = convert(f, a, name)
        except Exception as e:  # un fichier cassé n'arrête pas le reste
            print(f"{f.stem:20s} IGNORÉ : {e}", file=sys.stderr)
            continue
        (out / f"{name}.sgn").write_bytes(blob)
        b_in, b_out = f.stat().st_size, len(blob)
        tot_in, tot_out = tot_in + b_in, tot_out + b_out
        index.append({"word": word, "file": f"{name}.sgn", "frames": n, "bytes_npz": b_in, "bytes_sgn": b_out,
                      "left": {"raised": q["L"][0], "detected": q["L"][1], "real_pct": pct(q["L"])},
                      "right": {"raised": q["R"][0], "detected": q["R"][1], "real_pct": pct(q["R"])}})
        fmt = lambda r: "repos" if r[0] == 0 else f"{r[1]}/{r[0]} ({pct(r)}%)"
        print(f"{word:20s} {n:4d} {b_in/1024:7.1f}Ko {b_out/1024:7.1f}Ko  {fmt(q['L']):>19s}  {fmt(q['R']):>19s}")

    if not index:
        sys.exit("Aucun signe converti : voir les messages IGNORÉ ci-dessus.")
    (out / "index.json").write_text(json.dumps(index, ensure_ascii=False, indent=1), encoding="utf-8")
    with open(out / "report.csv", "w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh)
        w.writerow(["mot", "images", "ko_npz", "ko_sgn", "G_levee", "G_detectee", "G_pct", "D_levee", "D_detectee", "D_pct"])
        for e in index:
            w.writerow([e["word"], e["frames"], e["bytes_npz"] // 1024, e["bytes_sgn"] // 1024,
                        e["left"]["raised"], e["left"]["detected"], e["left"]["real_pct"],
                        e["right"]["raised"], e["right"]["detected"], e["right"]["real_pct"]])
    if tot_out:
        print(f"\n{len(index)} signe(s) : {tot_in/1e6:.2f} Mo -> {tot_out/1e6:.2f} Mo (x{tot_in/tot_out:.1f} plus léger)")
        print(f"Sortie : {out.resolve()}  (index.json, report.csv)")


if __name__ == "__main__":
    main()
