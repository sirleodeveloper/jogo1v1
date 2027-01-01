"""Lamina presa no corpo: python tools/real/sons_lamina.py
rasgo_* = pano que se parte fio a fio; osso_* = o fio morde e para; puxa_* = a carne segura a lamina; arranca_* = ela sai de uma vez.
Tudo sintetizado aqui, com o baque grave das gravacoes que o jogo ja' tem (ver sons_corte.py)."""
import numpy as np
src = open("tools/real/sons_corte.py").read().split("\nfor i in range(4):")[0]
exec(src)
def creak(y, t, d, a, f0, f1):  # aco raspando no osso: estalos curtos que aceleram
    q = t
    while q < t + d:
        k = (q - t) / d; n = T(U(.006, .012)); f = (f0 + (f1 - f0) * k) * U(.9, 1.12)
        add(y, (np.sin(2 * np.pi * f * n) + .5 * nz(len(n))) * np.exp(-n / .0026), q, a * U(.4, 1)); q += U(.010, .026) * (1.25 - .7 * k)
for i in range(4):
    y = np.zeros(int(.50 * SR)); d = U(.20, .30); rip(y, 0, d, .30); grains(y, 190, 0, d, 900, 5200, .001, .004, .55, 1.1); rip(y, d * .55, .10, .22); save("rasgo_%d" % i, y, .8)
for i in range(3):
    y = np.zeros(int(.60 * SR)); thump(y, U(64, 80), .05, .9); body(y, "hit_%d" % i, .6, hi=U(260, 330)); plate(y, .002, .50, U(150, 190)); plate(y, .013, .34, U(230, 300)); grains(y, 46, 0, .09, 500, 2600, .002, .006, .7); wet(y, .04, .22, .24); save("osso_%d" % i, y, .9)
    y = np.zeros(int(.70 * SR)); wet(y, 0, .46, .34); creak(y, .03, .40, .26, 210, 330); hiss(y, .05, .36, 300, 1500, .14, .16); save("puxa_%d" % i, y, .75)
    y = np.zeros(int(.90 * SR)); creak(y, 0, .16, .30, 260, 420); rip(y, .12, .20, .20); wet(y, .10, .30, .46); thump(y, U(70, 90), .04, .45); wet(y, .36, .36, .16); save("arranca_%d" % i, y, .9)
