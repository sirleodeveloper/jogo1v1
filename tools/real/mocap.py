"""Tira de uma captura real (CMU Mocap, trilha 02 swordplay) so' o que e' vivo na guarda: balanco do quadril, torcao do peito, cabeca e maos.
python mocap.py pasta_cmu saida.json"""
import sys, json, glob, os, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bvh import load
from scipy.spatial.transform import Rotation as R
from scipy.ndimage import gaussian_filter1d as g1
U = .0564; best = None
for f in sorted(glob.glob(sys.argv[1] + "/02_0*.bvh")):
    J, P, G, dt, n = load(f); st = max(1, round(1 / 30 / dt)); s = slice(1, None, st); P = {k: v[s] * U for k, v in P.items()}; G = {k: v[s] for k, v in G.items()}
    N = {k.lower(): k for k in P}; pick = lambda *c: next(N[x] for x in c if x in N)
    lf, rf, hp, ch, hd, rh = pick("leftfoot"), pick("rightfoot"), pick("hips"), pick("spine1", "spine", "chest"), pick("head"), pick("righthand")
    mid = (P[lf] + P[rf]) / 2; v = P[pick("rightupleg")] - P[pick("leftupleg")]; yaw = np.unwrap(np.arctan2(v[:, 2], v[:, 0])); H = R.from_euler("y", g1(yaw, 45)[:, None] + np.pi)
    # frente do corpo sem o giro lento
    rel = lambda a: H.apply(a)
    hip = rel(P[hp] - mid); hr = (H * G[hp]).as_rotvec(); cr = (H * G[ch]).as_rotvec(); hdv = (H * G[hd]).as_rotvec(); hand = rel(P[rh] - P[ch])
    X = np.hstack([hip, hr, cr, hdv, hand]); X = g1(X, 1.2, axis=0); Y = X - g1(X, 40, axis=0); sp = np.linalg.norm(np.gradient(P[rh], axis=0), axis=1) * 30; ft = np.linalg.norm(np.gradient(mid, axis=0), axis=1) * 30
    L = 300
    for i in range(0, len(Y) - L - 30, 15):
        q = np.percentile(sp[i:i + L + 30], 92) + 2 * ft[i:i + L + 30].mean()  # trecho calmo: guarda, nao golpe
        if best is None or q < best[0]: best = (q, f, i, Y[i:i + L + 30].copy())
q, f, i, Y = best; L = 300; w = np.linspace(0, 1, 30)[:, None]; A = Y[:L].copy(); A[:30] = Y[:30] * w + Y[L:L + 30] * (1 - w)
for k, lim in ((slice(0, 3), .020), (slice(3, 6), .06), (slice(6, 9), .07), (slice(9, 12), .10), (slice(12, 15), .022)):
    A[:, k] -= A[:, k].mean(0); m = np.percentile(np.abs(A[:, k]), 98); A[:, k] = np.clip(A[:, k] * min(1.6, lim / max(m, 1e-4)), -lim * 1.4, lim * 1.4)
print(os.path.basename(f), "quadro", i, "movimento", round(q, 3), "amplitudes", np.abs(A).max(0).round(3)); json.dump({"fps": 30, "fonte": "CMU Graphics Lab Motion Capture Database, " + os.path.basename(f), "q": np.round(A, 4).tolist()}, open(sys.argv[2], "w"))
