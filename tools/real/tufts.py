"""Capim, mato e arbustos fotografados com luz calculada (Cycles): python tufts.py pasta_saida [amostras] [so=0,3,...]
Cada tufo sai duas vezes: so' com a luz do ceu e so' com o sol do jogo (atras, a esquerda). O jogo mistura as duas ao vivo,
entao sombra de nuvem e contraluz sao de verdade e o celular le duas texturas.
VERDE=1 no ambiente: o mesmo atlas em verde de verao (mata e cerejeiras), com metade do tamanho; 16-19 viram samambaia e 20-23 folha larga.
MATO=1: capim comprido em canteiros cheios, espigas, samambaia, folha larga e bambu-anao (mata e chuva; substitui VERDE).
MILHO=1: milharal: 0-7 pes de milho (1 x 2 m), 8-11 toco de colheita, 12-15 folha caida e capim seco, 16-23 capim curto seco e mato de roca.
PLUMA=1: susuki de plumas brancas e cheias (campo). FLOR=1: canteiros floridos (cerejeiras). Tipos de ZOOM cabem em meio metro e saem com o dobro do detalhe.
Atlas 4096x2048: em cima 8 susuki de 512x1024 (1 x 2 m); embaixo 16 plantas baixas de 512x512 (1 x 1 m)."""
import bpy, sys, os, math, glob, numpy as np
from mathutils import Vector
D = os.environ["REAL"]; OUT = sys.argv[1]; SPP = int(sys.argv[2]) if len(sys.argv) > 2 else 48
ONLY = [int(x) for x in sys.argv[3].split("=")[1].split(",")] if len(sys.argv) > 3 else range(24)
os.makedirs(OUT, exist_ok=True)
AZ, EL = math.radians(-30), math.radians(19)
to = Vector((math.sin(AZ) * math.cos(EL), math.cos(AZ) * math.cos(EL), math.sin(EL)))
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
sun = bpy.data.objects.new("sol", bpy.data.lights.new("sol", "SUN")); sun.data.energy = math.pi; sun.data.angle = .03; sun.rotation_euler = to.to_track_quat("Z", "Y").to_euler(); sc.collection.objects.link(sun)
wd = bpy.data.worlds.new("w"); sc.world = wd; bg = wd.node_tree.nodes["Background"]; bg.inputs[0].default_value = (1, 1, 1, 1)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = "ORTHO"


def leafmat(name, ramp, trans=.45, rough=.7):
    """cor por folha (atributo de vertice) e luz que atravessa"""
    m = bpy.data.materials.new(name); n = m.node_tree; L = n.links; o = [x for x in n.nodes if x.type == "OUTPUT_MATERIAL"][0]; b = [x for x in n.nodes if x.type == "BSDF_PRINCIPLED"][0]
    a = n.nodes.new("ShaderNodeVertexColor"); a.layer_name = "cor"; b.inputs["Roughness"].default_value = rough; b.inputs["Specular IOR Level"].default_value = .25
    L.new(a.outputs[0], b.inputs["Base Color"]); t = n.nodes.new("ShaderNodeBsdfTranslucent"); L.new(a.outputs[0], t.inputs[0]); x = n.nodes.new("ShaderNodeMixShader"); x.inputs[0].default_value = trans
    L.new(b.outputs[0], x.inputs[1]); L.new(t.outputs[0], x.inputs[2]); L.new(x.outputs[0], o.inputs[0]); return m


FOLHA, PLUMA = leafmat("folha", 0), leafmat("pluma", 0, .55, .9)
FOLHA_ = PLUMA_ = None


class Mesh:
    def __init__(s): s.P, s.Q, s.C, s.M = [], [], [], []
    def ribbon(s, C, w, side, col, mat=0, fold=.25):
        """fita dobrada na nervura: C pontos, w meia largura, side vetor lateral"""
        C = np.asarray(C); n = len(C); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); S_ = side - T * (T @ side)[:, None]; S_ /= np.maximum(np.linalg.norm(S_, axis=1, keepdims=True), 1e-6); N = np.cross(T, S_)
        k = len(s.P); w = np.asarray(w)[:, None]
        for i in range(n): s.P += [C[i] - S_[i] * w[i] + N[i] * w[i] * fold, C[i], C[i] + S_[i] * w[i] + N[i] * w[i] * fold]
        for i in range(n - 1):
            for j in (0, 1): a = k + i * 3 + j; s.Q.append((a, a + 1, a + 4, a + 3)); s.C += [col[i], col[i], col[i + 1], col[i + 1]]; s.M.append(mat)
    def make(s, name):
        me = bpy.data.meshes.new(name); me.from_pydata([tuple(p) for p in s.P], [], s.Q); me.materials.append(FOLHA); me.materials.append(PLUMA); me.polygons.foreach_set("material_index", s.M); me.polygons.foreach_set("use_smooth", [True] * len(s.Q))
        c = me.color_attributes.new("cor", "FLOAT_COLOR", "CORNER"); c.data.foreach_set("color", np.hstack([np.array(s.C), np.ones((len(s.C), 1))]).astype(np.float32).ravel()); o = bpy.data.objects.new(name, me); sc.collection.objects.link(o); return o


def blade(m, g, L, r0, lean, bend, w, tint, mat=0, seg=11):
    """folha que nasce em pe', arqueia e as vezes dobra na ponta"""
    a = g.uniform(0, 2 * math.pi); d = np.array([math.cos(a), math.sin(a), 0]); p0 = d * r0 * g.random() ** .5 + np.array([g.normal(0, .012), g.normal(0, .012), -.02]); s = np.linspace(0, 1, seg); th = lean * g.uniform(.4, 1.2) + bend * s ** 1.8
    if g.random() < .22: th = th + (s > g.uniform(.45, .8)) * g.uniform(.4, 1.1)
    tw = g.normal(0, .5); d2 = np.array([math.cos(a + tw), math.sin(a + tw), 0]); D_ = np.outer(1 - s, d) + np.outer(s, d2)
    C = p0 + np.cumsum(np.sin(th)[:, None] * D_ + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / seg; side = np.cross(d, [0, 0, 1.]); side = side * math.cos(tw) + d * math.sin(tw)
    dry = np.clip(s * g.uniform(.4, 1.5) + g.uniform(-.3, .4), 0, 1)[:, None]; col = (np.array(tint[0]) * (1 - dry) + np.array(tint[1]) * dry) * g.uniform(.7, 1.25)
    m.ribbon(C, w * np.minimum(1, .45 + s * 3) * (1 - s ** 2.5) + .0004, side, col, mat)


MT = bool(os.environ.get("MATO")); VD = bool(os.environ.get("VERDE")) or MT; PX = int(os.environ.get("PX", 512))
VERDE, PALHA, OURO, OLIVA = (.105, .135, .040), (.36, .275, .145), (.45, .36, .20), (.16, .155, .062)
if VD or os.environ.get("FLOR"): VERDE, PALHA, OURO, OLIVA = (.052, .098, .024), (.135, .185, .060), (.27, .255, .115), (.085, .125, .036)


PLUMA_, FLOR = bool(os.environ.get("PLUMA")), bool(os.environ.get("FLOR")); ZOOM = {}
if FLOR: ZOOM = {i: .5 for i in range(24)}
elif PLUMA_: ZOOM = {22: .5, 23: .5}
elif MT: ZOOM = {**{i: .6 for i in range(8)}, **{i: .5 for i in range(8, 16)}}
elif VD: ZOOM = {4: .5, 5: .5, 6: .5}


def leaf(m, g, a, d, L, w, col, droop=.5, side=None):
    """folha larga: nasce em a, sai no rumo d e cai na ponta"""
    t = np.linspace(0, 1, 6)[:, None]; C = a + d * L * t + np.array([0, 0, -1.]) * L * droop * t ** 2; sd = np.cross(d, [0, 0, 1.]) if side is None else side; sd = sd / max(np.linalg.norm(sd), 1e-5)
    m.ribbon(C, w * np.array([.25, .8, 1, .85, .5, .04]), sd, np.tile(np.array(col), (6, 1)) * np.linspace(.8, 1.15, 6)[:, None], 0, .3)


def bloom(m, g, c, n, R, col, k=5, shape=(.30, .80, 1., .55), cup=.25, eye=(.55, .42, .10), width=.42):
    """flor aberta: k petalas em volta de n, mais escuras no miolo"""
    n = n / np.linalg.norm(n); u = np.cross(n, [.3, .9, .2]); u /= np.linalg.norm(u); v = np.cross(n, u); a0 = g.uniform(0, 6.28); t = np.linspace(.08, 1, len(shape)); col = np.array(col)
    for i in range(k):
        a = a0 + i * 6.2832 / k + g.normal(0, .07); d = u * math.cos(a) + v * math.sin(a); q = R * g.uniform(.88, 1.08); C = c + d * q * t[:, None] + n * q * (cup * t ** 1.6 - .22 * t ** 4)[:, None]
        m.ribbon(C, q * width * np.array(shape) * (5 / k) ** .8, np.cross(n, d), col * np.linspace(.62, 1.08, len(shape))[:, None] * g.uniform(.86, 1.12), 1, .12)
    m.ribbon([c - u * R * .13 + n * R * .10, c + n * R * .16, c + u * R * .13 + n * R * .10], [R * .10, R * .14, R * .10], v, np.tile(eye, (3, 1)), 1, 0)


def stem(m, g, L, r0, lean, col, w=.0016, curve=.3, seg=10):
    a = g.uniform(0, 6.28); d = np.array([math.cos(a), math.sin(a), 0]); s = np.linspace(0, 1, seg); th = lean * g.uniform(.2, 1.) + curve * g.uniform(-.3, 1.) * s; b = r0 * g.random() ** .5; an = g.uniform(0, 6.28)
    C = np.array([math.cos(an) * b, math.sin(an) * b, -.01]) + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / seg; m.ribbon(C, np.full(seg, w), np.cross(d, [0, 0, 1.]), np.tile(col, (seg, 1))); T = C[-1] - C[-2]; return C, T / np.linalg.norm(T), d


ROSA, PALIDA, FORTE, BRANCA, LILAS, OURO_ = (.66, .27, .36), (.80, .52, .57), (.46, .080, .13), (.80, .76, .72), (.42, .27, .55), (.72, .52, .13); HASTE_ = (.075, .115, .035)
FACE = np.array([0, -.55, .80])  # flor procura a luz e um pouco a camera


def cosmos(v):
    """0-2 cosmos altos, 3-4 margaridas miudas entre capim, 5-7 espigas lilases. Cela de 0,5 x 1 m"""
    g = np.random.default_rng(700 + v); m = Mesh()
    if v < 5:
        for i in range([40, 34, 46, 75, 85][v]): blade(m, g, g.uniform(.25, .62), .12, .25, g.uniform(.3, 1.5), g.uniform(.0014, .0028), (VERDE, PALHA), seg=9)
        for i in range([24, 19, 27, 44, 50][v]):
            L = g.uniform(.55, .90) if v < 3 else g.uniform(.38, .72); C, T, d = stem(m, g, L, .09, .28, HASTE_, .0013)
            for j in range(5 if v < 3 else 2):  # folhinhas finas, repartidas
                q = C[g.integers(2, 8)]
                for h in range(4): e = g.normal(0, 1, 3); e[2] = abs(e[2]) * .8; e /= np.linalg.norm(e); leaf(m, g, q, e, g.uniform(.03, .07), .0011, VERDE, .3)
            n = T * .4 + FACE * .7 + g.normal(0, .35, 3)
            if v < 3: bloom(m, g, C[-1], n, g.uniform(.026, .040), [ROSA, PALIDA, FORTE][(v + (g.random() < .3)) % 3], 8, (.35, .8, 1., .8), .18)
            else: bloom(m, g, C[-1], n, g.uniform(.011, .017), [BRANCA, PALIDA][int(g.random() < .35)], 9, (.6, 1., .8), .1)
    else:
        for i in range(55): blade(m, g, g.uniform(.2, .5), .13, .25, g.uniform(.3, 1.5), g.uniform(.0014, .0028), (VERDE, PALHA), seg=9)
        for i in range([20, 15, 24][v - 5]):
            C, T, d = stem(m, g, g.uniform(.55, .88), .10, .20, HASTE_, .0015, .2, 16); c0 = np.array(LILAS) * g.uniform(.75, 1.15)
            for k in range(150):
                u = g.random(); q = C[8] * (1 - u) + C[15] * u if g.random() < .5 else C[int(8 + u * 7)]; a = g.uniform(0, 6.28); e = np.array([math.cos(a), math.sin(a), g.uniform(-.1, .6)]); r = .017 * (1.12 - u * .85); p = q + e * r * .7; f = c0 * g.uniform(.7, 1.3) * (1 - .25 * u)
                m.ribbon([p, p + e * r * .45, p + e * r * .8], [r * .22, r * .36, r * .12], np.cross(e, g.normal(size=3)), np.tile(f, (3, 1)), 1, .2)
    return [m.make("c%d" % v)]


def bed(v):
    """tapete de flores: 0-3 rosa, 4-5 claro, 6 amarelo, 7 forte, 12-15 mais folha que flor. Cela de 0,5 x 0,5 m"""
    g = np.random.default_rng(800 + v); m = Mesh(); few = v > 11; H_ = g.uniform(.24, .36); mix = {0: (ROSA, PALIDA), 1: (PALIDA, ROSA), 2: (PALIDA, BRANCA), 3: (ROSA, LILAS), 4: (BRANCA, PALIDA), 5: (BRANCA, BRANCA), 6: (OURO_, BRANCA), 7: (FORTE, ROSA), 12: (PALIDA, ROSA), 13: (BRANCA, PALIDA), 14: (ROSA, FORTE), 15: (OURO_, PALIDA)}[v]
    top = lambda x, y: H_ * (1 - .50 * (abs(x) / .25) ** 2.6) * (1 + .05 * math.sin(x * 23 + v * 2.1) + .07 * math.sin(x * 71 + y * 40 + v * 2) + .05 * math.sin(x * 131 - y * 60 + v)) * (.88 + .12 * math.cos(y * 9))
    for i in range(210 if not few else 260):
        x, y = g.uniform(-.225, .225), g.uniform(-.16, .16); h = top(x, y); b = np.array([x * .92, y, -.01]); L = h * g.uniform(.55, 1.02 if not few else 1.35); a = g.uniform(0, 6.28); d = np.array([math.cos(a), math.sin(a), 0]) * g.uniform(.05, .5); d[2] = 1; d /= np.linalg.norm(d); t = np.linspace(0, 1, 7)[:, None]
        old = g.random() < .25; m.ribbon(b + d * L * t + np.array([d[0], d[1], -.5]) * L * .35 * t ** 2.4, np.array([.6, .9, 1, .9, .7, .4, .05]) * g.uniform(.0016, .0036), np.cross(d, [d[1], -d[0], .2]), np.tile(np.array(PALHA if old else VERDE) * g.uniform(.7, 1.25), (7, 1)) * np.linspace(.6, 1.2, 7)[:, None])
    for i in range(520 if not few else 130):
        x, y = g.uniform(-.235, .235), g.uniform(-.17, .17); u = g.random() ** .45; c = np.array([x, y, top(x, y) * (.50 + .52 * u) + .004]); two = g.random(); col = np.array(mix[int(two < .28)]) * g.uniform(.80, 1.12) * (.62 + .38 * u)
        n = FACE + np.array([x * 1.6, 0, 0]) + g.normal(0, .38, 3); R = g.uniform(.0095, .0150) * (1.15 if v in (6, 7) else 1); m.ribbon([c - [0, 0, .05], c], [.0007, .0007], np.array([1., 0, 0]), np.tile(HASTE_, (2, 1))); bloom(m, g, c, n, R, col, 5, (.35, .95, 1., .5), .15, np.array(col) * (.45, .30, .4) if g.random() < .6 else (.6, .48, .16), .46)
    return [m.make("l%d" % v)]


def iris(v):
    """folhas de espada e flores roxas que pendem. Cela de 0,5 x 1 m"""
    g = np.random.default_rng(900 + v); m = Mesh()
    for i in range(46): blade(m, g, g.uniform(.40, .74), .09, .20, g.uniform(.05, .9), g.uniform(.0050, .0095), (VERDE, np.array(PALHA) * .8), seg=10)
    for i in range([7, 9, 6][v]):
        C, T, d = stem(m, g, g.uniform(.56, .86), .08, .22, HASTE_, .0026, .12); c = C[-1]; q = np.array([(.24, .075, .235), (.17, .085, .27), (.28, .115, .24)][g.integers(3)]) * g.uniform(.85, 1.15); a0 = g.uniform(0, 6.28); R = g.uniform(.046, .060); leaf(m, g, C[-3], np.array([d[0] * .4, d[1] * .4, 1.]), .09, .006, VERDE, .2)
        for j in range(6):
            a = a0 + j * 1.0472 + g.normal(0, .1); e = np.array([math.cos(a), math.sin(a), 0]); sd = np.cross(e, [0, 0, 1.]); t = np.linspace(0, 1, 7)
            if j % 2: P_ = c + e * R * (.45 * np.sin(t * 2.2))[:, None] + np.array([0, 0, 1.]) * R * (.95 * t)[:, None]; w = R * np.array([.08, .22, .32, .36, .32, .2, .03]); k = np.linspace(.8, 1.15, 7)
            else: P_ = c + e * R * (1.05 * np.sin(t * 1.9))[:, None] + np.array([0, 0, 1.]) * R * (.42 * np.sin(t * 2.6) - 1.0 * t ** 2.2)[:, None]; w = R * np.array([.10, .20, .34, .50, .54, .40, .06]); k = np.array([1.7, 1.5, 1., .95, .95, 1., 1.1])
            cc = np.tile(q, (7, 1)) * k[:, None]
            if j % 2 == 0: cc[1] = (.60, .45, .12)
            m.ribbon(P_, w, sd, cc, 1, .25)
    return [m.make("i%d" % v)]


def ajisai(v):
    """hortensia: folha larga serrada e cachos azulados"""
    g = np.random.default_rng(950 + v); m = Mesh(); H_ = .62
    for i in range(620):
        a = g.uniform(0, 6.28); u = g.random() ** .6; f = g.uniform(.0, 1.62); r = np.array([math.cos(a) * math.sin(f) * .38, math.sin(a) * math.sin(f) * .30, .10 + math.cos(f) * (H_ - .14)]) * (.25 + .75 * u); d = np.array([math.cos(a), math.sin(a), .35 + .4 * g.random()]); d /= np.linalg.norm(d); leaf(m, g, r, d, g.uniform(.09, .15), g.uniform(.024, .038), np.array(VERDE) * g.uniform(.55, 1.2) * (.5 + .5 * u), .55)
    for i in range([17, 22][v]):
        a = g.uniform(0, 6.28); f = g.uniform(.05, 1.35); o = np.array([math.cos(a) * math.sin(f) * .40, math.sin(a) * math.sin(f) * .32 - .03, .12 + math.cos(f) * (H_ - .08)]); R = g.uniform(.052, .078); q = np.array([(.26, .30, .56), (.34, .30, .56), (.46, .40, .58), (.42, .30, .48)][g.integers(4)]) * g.uniform(.85, 1.1)
        for k in range(72):
            z_ = 1 - 1.55 * (k + .5) / 72; b = k * 2.39996; s_ = math.sqrt(max(0, 1 - z_ * z_)); n = np.array([math.cos(b) * s_, math.sin(b) * s_, z_]); bloom(m, g, o + n * R * (1, 1, .78), n + g.normal(0, .15, 3), R * .27, q * g.uniform(.82, 1.15) * (.7 + .3 * z_), 4, (.5, 1., .8), .1, q * 1.2, .55)
    return [m.make("h%d" % v)]


def higan(v):
    """lirio-aranha vermelho: haste nua, petalas finas viradas para tras e estames compridos. Cela de 0,5 x 0,5 m"""
    g = np.random.default_rng(970 + v); m = Mesh()
    for i in range(70): blade(m, g, g.uniform(.10, .30), .13, .3, g.uniform(.4, 1.8), g.uniform(.0014, .0028), (OLIVA, PALHA), seg=8)
    for i in range([9, 13][v]):
        C, T, d = stem(m, g, g.uniform(.27, .42), .15, .16, HASTE_, .0021, .1); q = np.array((.34, .024, .020)) * g.uniform(.75, 1.15); a0 = g.uniform(0, 6.28)
        for f in range(6):
            a = a0 + f * 1.0472; e = np.array([math.cos(a), math.sin(a), 0]); o = C[-1] + e * .010 + [0, 0, .006]
            for j in range(6):
                b = a + g.uniform(-1., 1.); h = np.array([math.cos(b), math.sin(b), 0]); t = np.linspace(0, 1, 8); th = g.uniform(.1, .9) + 2.5 * t ** 1.2; P_ = o + np.cumsum(np.sin(th)[:, None] * h + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * .044 / 8; m.ribbon(P_, .0030 * np.array([.5, .9, 1, 1, .9, .8, .6, .1]), np.cross(h, [0, 0, 1.]), np.tile(q * g.uniform(.8, 1.2), (8, 1)), 1, .1)
            for j in range(5):
                b = a + g.uniform(-.6, .6); h = np.array([math.cos(b), math.sin(b), 0]); t = np.linspace(0, 1, 7); th = 1.35 - 1.1 * t; P_ = o + np.cumsum(np.sin(th)[:, None] * h + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * .070 / 7; m.ribbon(P_, np.full(7, .0007), np.cross(h, [0, 0, 1.]), np.tile(q * 1.1, (7, 1)), 1, 0)
    return [m.make("r%d" % v)]


def plumas(v):
    """susuki florido: moita verde embaixo e plumas brancas, pesadas, que pendem todas para o lado do vento"""
    g = np.random.default_rng(100 + v); m = Mesh(); n = [190, 170, 200, 160, 180, 210, 165, 150][v]
    for i in range(n): blade(m, g, g.uniform(.45, 1.25) * (.85 + .3 * g.random()), .17, .22, g.uniform(.4, 2.0), g.uniform(.0030, .0066), ((.105, .150, .042) if g.random() < .6 else OLIVA, (.27, .27, .11) if g.random() < .7 else PALHA), seg=13)
    for i in range([13, 10, 16, 8, 12, 17, 9, 6][v]):
        L = g.uniform(.95, 1.62); a = g.normal(.0, .9) + (g.random() < .35) * math.pi; d = np.array([math.cos(a), math.sin(a), 0]); s = np.linspace(0, 1, 22); th = g.uniform(-.14, .12) + g.uniform(.08, .34) * s ** 2; an = g.uniform(0, 6.28); C = np.array([math.cos(an), math.sin(an), 0]) * .13 * g.random() + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / 22
        m.ribbon(C, np.full(22, .0021), np.cross(d, [0, 0, 1.]), np.tile(np.array(PALHA) * .85, (22, 1))); cc = np.array((.80, .755, .67)) * g.uniform(.86, 1.10); big = g.uniform(.8, 1.2)
        for j in range(17):
            u = j / 16; b0 = C[int(14 + 7 * u)]; aa = a + g.normal(0, .55); e = np.array([math.cos(aa), math.sin(aa), 0]); l = big * g.uniform(.17, .27) * (1.2 - .45 * u); t = np.linspace(0, 1, 10); ph = th[-1] * .6 + g.uniform(-.25, .35) + (1.15 + .75 * g.random()) * t ** 1.25
            R = b0 + np.cumsum(np.sin(ph)[:, None] * e + np.cos(ph)[:, None] * np.array([0, 0, 1.]), 0) * l / 10; m.ribbon(R, np.full(10, .0008), np.cross(e, [0, 0, 1.]), np.tile(cc * .7, (10, 1)), 1)
            for k in range(150):
                f = g.random() * 8.9; q = R[int(f)] * (1 - f % 1) + R[int(f) + 1] * (f % 1); h = R[min(9, int(f) + 1)] - R[int(f)]; h = h / np.linalg.norm(h) + g.normal(0, .42, 3); h /= np.linalg.norm(h); hl = g.uniform(.013, .032)
                m.ribbon([q, q + h * hl * .5, q + h * hl + [0, 0, -hl * .2]], [.0007, .0014, .0003], np.cross(h, g.normal(size=3)), np.tile(cc * g.uniform(.85, 1.15), (3, 1)), 1, 0)
    return [m.make("p%d" % v)]


def prado(v):
    """capim comprido, em canteiro e nao em moita: topo cheio e desigual, todo penteado para o lado do vento. 5-7 com espigas"""
    g = np.random.default_rng(1200 + v); m = Mesh(); ear = v > 4; HB = .86 if v < 5 else .74
    for i in range([330, 300, 350, 310, 280, 270, 250, 290][v]):
        x, y = np.clip(g.normal(-.01, .115), -.225, .225), g.uniform(-.13, .13); L = HB * (.52 + .48 * g.random() ** .7) * (1 + .07 * math.sin(x * 19 + v * 2)) * (1 - .42 * (abs(x) / .235) ** 2.4); a = g.normal(.15, .75) + (g.random() < .30) * math.pi; d = np.array([math.cos(a), math.sin(a), 0]); s = np.linspace(0, 1, 13)
        th = g.normal(.0, .07) + g.uniform(.15, 1.15) * s ** 2.1 * (1.0 if math.cos(a) > 0 else .6)
        if g.random() < .14: th = th + (s > g.uniform(.5, .85)) * g.uniform(.5, 1.2)
        C = np.array([x, y, -.02]) + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / 13; C[:, 0] = x + (C[:, 0] - x) * min(1, (.27 - abs(x)) / max(1e-3, np.abs(C[:, 0] - x).max()) * g.uniform(.75, 1.)); old = g.random() < .10
        dry = np.clip(s ** 2 * g.uniform(.2, 1.1) + g.uniform(-.25, .15), 0, 1)[:, None]; col = (np.array(PALHA if old else VERDE) * (1 - dry) + np.array(OURO if old else PALHA) * dry) * g.uniform(.62, 1.30); tw = g.normal(0, .8); side = np.array([math.cos(tw), math.sin(tw), 0])
        m.ribbon(C, g.uniform(.0017, .0040) * np.minimum(1, .5 + s * 3) * (1 - s ** 2.6) + .0003, side, col, 0)
    for i in range([0, 0, 0, 5, 0, 16, 11, 20][v]):
        x, y = g.uniform(-.21, .17), g.uniform(-.12, .12); L = g.uniform(.80, 1.02); s = np.linspace(0, 1, 20); a = g.normal(.1, .6); d = np.array([math.cos(a), math.sin(a), 0]); th = g.normal(0, .05) + g.uniform(.25, .60) * s ** 2 + g.uniform(.5, 1.3) * np.maximum(0, s - .82) * 4; C = np.array([x, y, 0]) + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / 20; C[:, 0] = x + (C[:, 0] - x) * min(1, (.28 - abs(x)) / max(1e-3, np.abs(C[:, 0] - x).max()))
        m.ribbon(C, np.full(20, .0011), np.cross(d, [0, 1., 0]) if abs(d[1]) < .9 else np.array([1., 0, 0]), np.tile(np.array(PALHA) * .9, (20, 1))); cc = np.array(OURO) * g.uniform(.85, 1.25); f0, f1 = 15.4, 18.95
        for k in range(230):  # espiga: graos miudos com cerdas
            u = g.random(); f = f0 + (f1 - f0) * u; q = C[int(f)] * (1 - f % 1) + C[int(f) + 1] * (f % 1); T = C[int(f) + 1] - C[int(f)]; T /= np.linalg.norm(T); e = np.cross(T, g.normal(size=3)); e /= np.linalg.norm(e); r = .0068 * math.sin(math.pi * min(.97, .12 + u * .85)) ** .6; h = e * .8 + T * .7; hl = g.uniform(.006, .014)
            m.ribbon([q + e * r * .3, q + e * r + h * .002, q + e * r + h * hl], [.0012, .0010, .0002], np.cross(h, g.normal(size=3)), np.tile(cc * g.uniform(.65, 1.25), (3, 1)), 1, .1)
    return [m.make("g%d" % v)]


def chao(v):
    """capim curto em canteiro (0-4), com trevo e flor miuda (5-7). Cela de 0,5 x 0,5 m"""
    g = np.random.default_rng(1300 + v); m = Mesh(); H_ = [.30, .38, .24, .42, .34, .26, .30, .22][v]
    for i in range([300, 280, 320, 260, 290, 200, 220, 210][v]):
        x, y = np.clip(g.normal(0, .105), -.2, .2), g.uniform(-.15, .15); L = H_ * (.45 + .6 * g.random()) * (1 - .45 * (abs(x) / .205) ** 2.2); a = g.uniform(0, 6.28); d = np.array([math.cos(a), math.sin(a), 0]); s = np.linspace(0, 1, 9); th = g.normal(0, .12) + g.uniform(.2, 1.5) * s ** 1.8; C = np.array([x, y, -.015]) + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / 9; C[:, 0] = x + (C[:, 0] - x) * min(1, (.235 - abs(x)) / max(1e-3, np.abs(C[:, 0] - x).max()) * g.uniform(.75, 1.))
        old = g.random() < .16; dry = np.clip(s ** 2 * g.uniform(.1, 1.) + g.uniform(-.25, .2), 0, 1)[:, None]; tw = g.normal(0, .8); m.ribbon(C, g.uniform(.0013, .0030) * np.minimum(1, .5 + s * 3) * (1 - s ** 2.6) + .0003, np.array([math.cos(tw), math.sin(tw), 0]), (np.array(PALHA if old else VERDE) * (1 - dry) + np.array(OURO if old else PALHA) * dry) * g.uniform(.62, 1.3))
    if v > 4:
        for i in range(150):  # folhinhas redondas em tres
            c = np.array([g.uniform(-.21, .21), g.uniform(-.15, .15), g.uniform(.03, H_ * .62)]); a0 = g.uniform(0, 6.28); q = np.array(VERDE) * g.uniform(.7, 1.5)
            for j in range(3): a = a0 + j * 2.094; e = np.array([math.cos(a), math.sin(a), g.uniform(-.1, .35)]); m.ribbon([c, c + e * .006, c + e * .013, c + e * .017], [.001, .0052, .0062, .002], np.cross(e, [0, 0, 1.]), np.tile(q, (4, 1)) * np.array([.7, 1, 1.15, 1.2])[:, None], 0, .2)
        for i in range([16, 12, 0][v - 5]): C, T, d = stem(m, g, H_ * g.uniform(.8, 1.2), .17, .3, HASTE_, .0009); bloom(m, g, C[-1], T * .5 + FACE * .6 + g.normal(0, .3, 3), g.uniform(.0065, .0095), (.62, .60, .54) if g.random() < .7 else (.56, .46, .22), 7, (.6, 1., .8), .15)
    return [m.make("k%d" % v)]


def feto(v):
    """samambaia de verdade: muitas varas finas, foliolos dentados que afinam na ponta, varas velhas no pe'"""
    g = np.random.default_rng(1400 + v); m = Mesh()
    for i in range([15, 12, 18, 13][v]):
        L = [.66, .78, .56, .70][v] * g.uniform(.55, 1.1); a = 2.4 * i + g.uniform(-.4, .4); d = np.array([math.cos(a), math.sin(a), 0]); s = np.linspace(0, 1, 46); th = g.uniform(.08, .55) + g.uniform(.8, 1.7) * s ** 1.5; wob = g.normal(0, .25); d2 = np.array([math.cos(a + wob), math.sin(a + wob), 0]); D_ = np.outer(1 - s, d) + np.outer(s, d2); C = d * .03 + np.cumsum(np.sin(th)[:, None] * D_ + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / 46
        side = np.cross(d, [0, 0, 1.]); old = g.random() < .14; base = np.array((.105, .082, .036) if old else VERDE) * g.uniform(.55, 1.35); m.ribbon(C, np.linspace(.0024, .0006, 46), side, np.tile(np.array((.10, .085, .035)), (46, 1)))
        for j in range(6, 45):
            u = (j - 6) / 39; ll = L * .20 * math.sin(math.pi * min(1, .10 + .90 * u) ** .75) ** 1.0 * (1 - .25 * u) + .004; T_ = C[j] - C[j - 1]; T_ /= np.linalg.norm(T_); N_ = np.cross(side, T_); N_ *= np.sign(N_[2]) or 1
            for q in (-1, 1):
                if g.random() < .04: continue
                dr = side * q * .94 + T_ * g.uniform(.15, .50) - N_ * g.uniform(-.05, .25); dr /= np.linalg.norm(dr); sag = g.uniform(.1, .5); tone = base * g.uniform(.7, 1.3) * (.8 + .5 * u); n = max(3, int(ll / .0075))
                for k in range(n):  # dentes: cada foliolo e' feito de lobulos
                    t = (k + .5) / n; p = C[j] + dr * ll * t - np.array([0, 0, 1.]) * ll * sag * t * t; w = .0068 * (L / .7) * (1 - t) ** .6 + .0012
                    for e in (-1, 1): h = T_ * e * .8 + dr * .55; m.ribbon([p, p + h * w * .6, p + h * w * 1.25], [w * .40, w * .46, w * .08], dr, np.tile(tone * g.uniform(.85, 1.15), (3, 1)), 0, .1)
    return [m.make("f%d" % v)]


def sasa(v):
    """bambu-anao: hastes finas e folhas compridas em leque, borda clara"""
    g = np.random.default_rng(1500 + v); m = Mesh()
    for i in range(26):
        C, T, d = stem(m, g, g.uniform(.25, .66), .26, .35, (.10, .10, .035), .0017, .35, 9)
        for j in range(g.integers(6, 10)):
            o = C[g.integers(4, 9)] if j > 4 else C[-1]; a = g.uniform(0, 6.28); e = np.array([math.cos(a), math.sin(a), g.uniform(-.1, .55)]); e /= np.linalg.norm(e); leaf(m, g, o, e, g.uniform(.11, .20), g.uniform(.0095, .0165), np.array(VERDE) * g.uniform(.6, 1.5) if g.random() < .88 else np.array(PALHA) * .9, g.uniform(.3, .8))
    return [m.make("s%d" % v)]


def fuki(v):
    """folhas largas de beira d'agua, em pires, com nervura e borda ondulada"""
    g = np.random.default_rng(1600 + v); m = Mesh()
    for i in range(17):
        C, T, d = stem(m, g, g.uniform(.16, .52), .26, .5, (.11, .13, .045), .0034, .3, 8); R = g.uniform(.060, .115); n = np.array([d[0] * .5, d[1] * .5 - .25, 1.]) + g.normal(0, .18, 3); n /= np.linalg.norm(n); u = np.cross(n, [.3, .9, .2]); u /= np.linalg.norm(u); w = np.cross(n, u); q = np.array(VERDE) * g.uniform(.65, 1.4); p1, p2 = g.uniform(0, 6.28, 2)
        for j in range(20):
            a = .25 + j * (6.283 - .5) / 20; e = u * math.cos(a) + w * math.sin(a); r = R * (1 + .07 * math.sin(a * 5 + p1) + .05 * math.sin(a * 9 + p2)); t = np.linspace(0, 1, 5)[:, None]; m.ribbon(C[-1] + e * r * t + n * r * (.22 * t - .34 * t * t + .05 * math.sin(a * 7 + p2) * t), r * .175 * np.array([.05, .4, .75, .95, .9]), np.cross(n, e), np.tile(q, (5, 1)) * np.array([1.5, .95, .85, 1., 1.15])[:, None] * g.uniform(.88, 1.1), 0, .16)
    return [m.make("u%d" % v)]


MILHO = bool(os.environ.get("MILHO")); C_MI = [(.135, .165, .046), (.235, .200, .075), (.34, .255, .115), (.40, .31, .15)]  # verde, maduro, palha, palha clara


def milho(v):
    """dois ou tres pes de milho: colmo com nos, folhas alternadas que arqueiam e dobram, espiga na palha e pendao"""
    g = np.random.default_rng(1700 + v); m = Mesh(); np_ = [3, 2, 3, 2, 3, 3, 2, 2][v]; seco = [.35, .15, .55, .8, .3, .6, .2, .95][v]
    for p in range(np_):
        x0 = (p - (np_ - 1) / 2) * .20 + g.normal(0, .03); y0 = g.uniform(-.12, .12); H = g.uniform(1.52, 1.80) * (1 if p != 1 else 1.04); ln = g.normal(0, .035, 2); eixo = lambda z: np.array([x0 + ln[0] * z ** 1.4, y0 + ln[1] * z ** 1.4, z - .02]); S_ = np.linspace(0, H * .88, 30); C = np.array([eixo(z) for z in S_]); no = 1 + .22 * np.exp(-((S_ * 5.2) % 1 - .5) ** 2 / .006); w = (.0150 - .0085 * S_ / H) * no; cc = np.array(C_MI[1]) * (1 - seco) + np.array(C_MI[2]) * seco
        for sd in ((1, 0, 0), (0, 1, 0), (.7, .7, 0), (.7, -.7, 0)): m.ribbon(C, w, np.array(sd, float), np.tile(cc * g.uniform(.8, 1.05), (30, 1)) * (1 - .25 * (no - 1) / .22)[:, None], 0, .5)
        a0 = g.normal(0, .45)
        for i in range(13):
            z = H * (.07 + .78 * i / 12); a = a0 + (i % 2) * math.pi + g.normal(0, .38); d = np.array([math.cos(a), math.sin(a), 0]); L = H * .40 * math.sin(math.pi * (.24 + .62 * i / 12)) * g.uniform(.85, 1.12); n_ = 26; t = np.linspace(0, 1, n_); velha = i < 4 or g.random() < seco * .6; th = .34 + g.uniform(1.2, 2.2) * t ** 1.7 * (1.35 if velha else 1)
            if g.random() < .38 or velha: th = th + np.clip((t - g.uniform(.35, .7)) * 7, 0, 1) * g.uniform(.5, 1.3)
            C = eixo(z) + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / n_; C[:, 2] += .008 * np.sin(t * 24 + i) * t; C[:, 0] = np.clip(C[:, 0], -.49, .49); C[:, 2] = np.maximum(C[:, 2], .01); tw = g.normal(0, .35); side = np.cross(d, [0, 0, 1.]) * math.cos(tw) + d * math.sin(tw) + np.array([0, 0, .1])
            b = np.array(C_MI[2 if velha else (1 if g.random() < seco else 0)]) * g.uniform(.75, 1.25); e = np.array(C_MI[3]) * g.uniform(.7, 1.1); dry = np.clip(t ** 1.6 * g.uniform(.3, 1.3) + g.uniform(-.25, .15), 0, 1)[:, None]; W_ = .047 * np.minimum(1, .42 + t * 4.5) * (1 - t ** 2.3) + .0008
            m.ribbon(C, W_ * (.62 if velha else 1.), side, b * (1 - dry) + e * dry, 0, .34); m.ribbon(C + np.array([0, -.0015, .001]), W_ * .07 + .0004, side, np.tile(np.array(C_MI[3]) * .9, (n_, 1)), 0, 0)  # nervura clara
        for i in range(g.integers(1, 3)):  # espiga na palha, com a barba seca
            z = H * g.uniform(.38, .54); a = a0 + i * math.pi + g.normal(0, .5); d = np.array([math.cos(a) * .42, math.sin(a) * .42, 1.]); d /= np.linalg.norm(d); b0 = eixo(z) + np.array([math.cos(a), math.sin(a), 0]) * .016; t = np.linspace(0, 1, 9); R = .030 * np.array([.45, .8, .98, 1., .97, .88, .70, .45, .12]); cc = np.array(C_MI[2]) * g.uniform(.85, 1.15)
            for k in range(7): q = k * 6.283 / 7; u = np.cross(d, [.2, .9, .1]); u /= np.linalg.norm(u); w_ = np.cross(d, u); e = u * math.cos(q) + w_ * math.sin(q); m.ribbon(b0 + d * .225 * t[:, None] + e * (R * .85)[:, None], R * .52, np.cross(d, e), np.tile(cc * g.uniform(.8, 1.15), (9, 1)) * np.linspace(.85, 1.15, 9)[:, None], 0, .25)
            for k in range(26): e = g.normal(0, 1, 3) * .6 + d; e /= np.linalg.norm(e); q = np.linspace(0, 1, 4)[:, None]; m.ribbon(b0 + d * .215 + e * .05 * q - np.array([0, 0, .03]) * q ** 2, [.0007] * 4, np.cross(e, [1, 0, 0]), np.tile((.10, .048, .022), (4, 1)), 1, 0)
        for i in range(11):  # pendao
            a = g.uniform(0, 6.28); d = np.array([math.cos(a), math.sin(a), 0]); t = np.linspace(0, 1, 9); th = (0 if i == 0 else g.uniform(.12, .55)) + .5 * t ** 2; C = eixo(H * .87 + .05 * (i == 0)) + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * g.uniform(.17, .24) / 9; m.ribbon(C, np.full(9, .0011), np.cross(d, [0, 0, 1.]), np.tile(C_MI[2], (9, 1)), 1, 0)
            for k in range(34): f = g.integers(2, 9); q = C[f] + (C[f] - C[f - 1]) * g.random(); e = np.array([g.normal(0, .5), g.normal(0, .5), -.6]); e /= np.linalg.norm(e); m.ribbon([q, q + e * .006, q + e * .012], [.0006, .0018, .0005], np.cross(e, g.normal(size=3)), np.tile(np.array((.33, .235, .095)) * g.uniform(.7, 1.2), (3, 1)), 1, 0)
    return [m.make("m%d" % v)]


def roca(v):
    """0-3 tocos da colheita, 4-7 folhas e palha caidas. Cela de 1 x 1 m"""
    g = np.random.default_rng(1800 + v); m = Mesh()
    if v < 4:
        for i in range([3, 4, 2, 3][v]):
            x0, y0 = g.uniform(-.28, .28), g.uniform(-.15, .15); H = g.uniform(.10, .30); t = np.linspace(0, 1, 6)[:, None]; ln = np.array([g.normal(0, .22), g.normal(0, .15), 1.]); C = np.array([x0, y0, -.02]) + ln * H * t
            for sd in ((1, 0, 0), (0, 1, 0), (.7, .7, 0)): m.ribbon(C, [.014, .013, .0125, .012, .0118, .0115], np.array(sd, float), np.tile(np.array(C_MI[2]) * g.uniform(.7, 1.), (6, 1)), 0, .5)
            for k in range(3): a = g.uniform(0, 6.28); d = np.array([math.cos(a), math.sin(a), 0]); q = np.linspace(0, 1, 9); th = g.uniform(.3, .8) + 2.3 * q; P_ = C[g.integers(1, 5)] + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * g.uniform(.15, .34) / 9; P_[:, 2] = np.maximum(P_[:, 2], .008); m.ribbon(P_, .014 * (1 - q ** 2) + .001, np.cross(d, [0, 0, 1.]), np.tile(np.array(C_MI[2]) * g.uniform(.6, 1.1), (9, 1)), 0, .3)
    for i in range(10 if v < 4 else [26, 20, 30, 16][v - 4]):  # palha deitada que ondula
        a = g.uniform(0, 6.28); d = np.array([math.cos(a), math.sin(a) * .7, 0]); L = g.uniform(.18, .46); t = np.linspace(0, 1, 11); c0 = np.array([g.uniform(-.28, .28), g.uniform(-.2, .2), 0]); C = c0 + np.outer((t - .5) * L, d); C[:, 2] = .012 + g.uniform(.01, .085) * np.abs(np.sin(t * g.uniform(3, 7) + g.uniform(0, 3))); m.ribbon(C, g.uniform(.008, .020) * np.sin(np.pi * np.clip(t * .9 + .08, 0, 1)) ** .6, np.cross(d, [0, 0, 1.]) + np.array([0, 0, g.normal(0, .7)]), np.tile(np.array(C_MI[g.integers(1, 4)]) * g.uniform(.55, 1.15), (11, 1)), 0, .3)
    return [m.make("r%d" % v)]


def susuki(v):
    if MILHO: return milho(v)
    if MT: return prado(v)
    if PLUMA_: return plumas(v)
    if FLOR: return cosmos(v)
    if v in ZOOM: return iris(v - 4)
    g = np.random.default_rng(100 + v); m = Mesh(); n = [150, 120, 170, 105, 140, 165, 110, 130][v]
    for i in range(n): blade(m, g, g.uniform(.45, 1.35) * (.85 + .3 * g.random()), .15, .20, g.uniform(.3, 1.9), g.uniform(.0028, .0062), (OLIVA if g.random() < .55 else VERDE, PALHA if g.random() < (.92 if VD else .7) else OURO), seg=13)
    for i in range(0 if VD else [9, 5, 12, 3, 7, 10, 4, 0][v]):
        L = g.uniform(1.15, 1.72); a = g.uniform(0, 6.28); d = np.array([math.cos(a), math.sin(a), 0]); s = np.linspace(0, 1, 22); th = g.uniform(.0, .16) + g.uniform(.10, .45) * s ** 2; C = d * .08 * g.random() + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / 22
        m.ribbon(C, np.full(22, .0021), np.cross(d, [0, 0, 1.]), np.tile(np.array(PALHA) * .8, (22, 1))); cc = np.array((.62, .54, .43)) * g.uniform(.75, 1.15)
        for j in range(15):  # espiguetas: fio curvo com pelos
            u = j / 14; b0 = C[int(15 + 6 * u)]; aa = g.uniform(0, 6.28); e = np.array([math.cos(aa), math.sin(aa), 0]) * .55 + d * .9; l = g.uniform(.15, .25) * (1.15 - .4 * u); t = np.linspace(0, 1, 9); ph = th[-1] + .06 + (.35 + .75 * (1 - u) * .5) * t ** 1.5
            R = b0 + np.cumsum(np.sin(ph)[:, None] * e + np.cos(ph)[:, None] * np.array([0, 0, 1.]), 0) * l / 9; m.ribbon(R, np.full(9, .0007), np.cross(e, [0, 0, 1.]), np.tile(cc * .7, (9, 1)), 1)
            for k in range(120):
                f = g.random() * 7.9; q = R[int(f)] * (1 - f % 1) + R[int(f) + 1] * (f % 1); h = (R[min(8, int(f) + 1)] - R[int(f)]); h = h / np.linalg.norm(h) + g.normal(0, .30, 3); h /= np.linalg.norm(h); hl = g.uniform(.012, .028)
                m.ribbon([q, q + h * hl * .5, q + h * hl + [0, 0, -hl * .15]], [.0006, .0010, .0003], np.cross(h, g.normal(size=3)), np.tile(cc * g.uniform(.85, 1.2), (3, 1)), 1, 0)
    return [m.make("s%d" % v)]


def low(v):
    """0-7 capins baixos (do verde ao seco), 8-11 capim escaneado em touceira, 12-15 arbustos escaneados"""
    if MILHO and v < 8: return roca(v)
    if FLOR: return bed(v)
    if MT: return chao(v) if v < 8 else feto(v - 8) if v < 12 else [ajisai, fuki, fuki, sasa][v - 12](v - 12 if v == 12 else v)
    if PLUMA_ and v > 13: return higan(v - 14)
    if VD and v in (12, 14): return ajisai((v - 12) // 2)
    g = np.random.default_rng(300 + v); extra = []
    if v < 8:
        m = Mesh(); h = [.34, .52, .70, .42, .60, .30, .78, .48][v]; n = [150, 170, 150, 120, 190, 130, 130, 90][v]; mix = [.75, .45, .30, .15, .55, .35, .15, .05][v]
        for i in range(n): blade(m, g, h * g.uniform(.45, 1.15), .17, .38, g.uniform(.2, 1.7), g.uniform(.0018, .0042), ((VERDE, PALHA) if g.random() < mix else (PALHA, OURO)), seg=9)
        for i in range([0, 6, 9, 0, 4, 0, 14, 7][v]):  # sementes finas
            L = h * g.uniform(1., 1.35); a = g.uniform(0, 6.28); d = np.array([math.cos(a), math.sin(a), 0]); s = np.linspace(0, 1, 14); th = .1 + g.uniform(.1, .6) * s ** 2; C = d * .08 * g.random() + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / 14; m.ribbon(C, np.full(14, .0011), np.cross(d, [0, 0, 1.]), np.tile(PALHA, (14, 1)))
            for k in range(26):
                f = 8 + g.random() * 5; q = C[int(f)]; hh = np.array([g.normal(0, .5), g.normal(0, .5), 1.]); hh /= np.linalg.norm(hh); m.ribbon([q, q + hh * .009, q + hh * .018], [.0008, .0016, .0003], np.cross(hh, g.normal(size=3)), np.tile(np.array(OURO) * g.uniform(.7, 1.2), (3, 1)), 1, 0)
        return [m.make("b%d" % v)]
    if VD and v < 12:  # samambaia: varas em arco com foliolos dos dois lados
        m = Mesh()
        for i in range([9, 12, 7, 10][v - 8]):
            L = [.78, .62, .95, .70][v - 8] * g.uniform(.6, 1.1); a = 2.4 * i + g.uniform(-.3, .3); d = np.array([math.cos(a), math.sin(a), 0]); s = np.linspace(0, 1, 40); th = g.uniform(.12, .45) + g.uniform(.7, 1.25) * s ** 1.4; C = d * .02 + np.cumsum(np.sin(th)[:, None] * d + np.cos(th)[:, None] * np.array([0, 0, 1.]), 0) * L / 40
            side = np.cross(d, [0, 0, 1.]); tone = g.uniform(.75, 1.25); old = g.random() < .18; base = np.array(PALHA if old else VERDE) * tone; m.ribbon(C, np.linspace(.0030, .0008, 40), side, np.tile(np.array(OLIVA) * .8, (40, 1)))
            for j in range(5, 39):
                u = (j - 5) / 34; ll = L * .21 * math.sin(math.pi * min(1, .16 + .84 * u) ** .8) ** .9 * (1 - .15 * u) + .006; T_ = C[j] - C[j - 1]; T_ /= np.linalg.norm(T_); N_ = np.cross(side, T_)
                for q in (-1, 1):
                    dr = side * q * .93 + T_ * .36 - N_ * .10 * np.sign(N_[2]); dr = dr / np.linalg.norm(dr); t = np.linspace(0, 1, 5)[:, None]; P_ = C[j] + dr * ll * t + np.array([0, 0, -1.]) * ll * .22 * t ** 2 * g.uniform(.4, 1.6); m.ribbon(P_, np.array([.0045, .0072, .0062, .0040, .0005]) * (L / .8), T_, np.tile(base * g.uniform(.85, 1.15) * (1 + .35 * u), (5, 1)), 0, .12)
        return [m.make("f%d" % v)]
    name, num, rad, size, ramp, high = {8: ("grass_medium_02", 34, .24, 1.1, .5, 0), 9: ("grass_medium_02", 46, .28, 1.45, .8, 0), 10: ("grass_medium_02", 24, .18, 1.7, .65, 0), 11: ("grass_medium_02", 60, .36, .9, .3, 0), 12: ("shrub_04", 16, .16, 1.15, .35, .20), 13: ("shrub_04", 22, .20, 1.0, .75, .28), 14: ("shrub_04", 12, .12, 1.35, .5, .16), 15: ("shrub_04", 26, .24, .9, .15, .24)}[v]
    if VD: name, num, rad, size, ramp, high = {12: ("fern_02", 10, .10, .55, .0, .14), 13: ("shrub_03", 20, .20, 1.35, .05, .10), 14: ("fern_02", 14, .15, .45, .10, .22), 15: ("shrub_03", 28, .24, 1.10, .15, .18)}[v]
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=glob.glob(D + "/mod/%s/*.gltf" % name)[0]); new = [o for o in bpy.data.objects if o not in old and o.type == "MESH"]; new.sort(key=lambda o: o.name); from mathutils import Matrix, Euler
    bpy.context.view_layer.update(); base = []
    for o in new: M = o.matrix_world.copy(); bb = np.array([M @ Vector(c) for c in o.bound_box]); base.append(Matrix.Translation((-bb.mean(0)[0], -bb.mean(0)[1], -bb[:, 2].min() - .01)) @ M); o.hide_render = True; o.parent = None
    for i in range(num):  # touceira: muitas copias giradas, mais deitadas na borda
        j = g.integers(len(new)); q = new[j].copy(); sc.collection.objects.link(q); q.hide_render = False; a = g.uniform(0, 6.28); d = rad * g.random() ** .6; k = size * g.uniform(.65, 1.2) * (1.15 - .4 * d / rad); up = high * g.random() * (1 - d / rad * .7)
        q.matrix_world = Matrix.Translation((math.cos(a) * d, math.sin(a) * d, up)) @ Euler((0, .85 * d / rad * g.uniform(.4, 1.2), a), "ZYX").to_matrix().to_4x4() @ Matrix.Rotation(g.uniform(0, 6.28), 4, "Z") @ Matrix.Scale(k, 4) @ base[j]; new.append(q) if False else extra.append(q)
    keep = new[0]
    for m in {s.material for s in keep.material_slots}:  # fim de outono: puxa o verde para palha, sem perder a foto
        n = m.node_tree; b = [x for x in n.nodes if x.type == "BSDF_PRINCIPLED"][0]; src = b.inputs["Base Color"].links[0].from_socket; hs = n.nodes.new("ShaderNodeHueSaturation"); hs.inputs["Hue"].default_value = .5 - .065 * ramp; hs.inputs["Saturation"].default_value = 1 - .45 * ramp; hs.inputs["Value"].default_value = (.95 if VD else 1.1) + .5 * ramp; n.links.new(src, hs.inputs["Color"]); n.links.new(hs.outputs[0], b.inputs["Base Color"])
        t = n.nodes.new("ShaderNodeBsdfTranslucent"); n.links.new(hs.outputs[0], t.inputs[0]); x = n.nodes.new("ShaderNodeMixShader"); x.inputs[0].default_value = .4; o_ = [y for y in n.nodes if y.type == "OUTPUT_MATERIAL"][0]; al = list(b.inputs["Alpha"].links); L = n.links; L.new(b.outputs[0], x.inputs[1]); L.new(t.outputs[0], x.inputs[2]); last = x.outputs[0]
        if al: s_ = al[0].from_socket; L.remove(al[0]); b.inputs["Alpha"].default_value = 1; tp = n.nodes.new("ShaderNodeBsdfTransparent"); y = n.nodes.new("ShaderNodeMixShader"); L.new(s_, y.inputs[0]); L.new(tp.outputs[0], y.inputs[1]); L.new(last, y.inputs[2]); last = y.outputs[0]
        L.new(last, o_.inputs[0])
    return new + extra


r = sc.render; r.engine = "CYCLES"; r.film_transparent = True; sc.cycles.samples = SPP; sc.cycles.use_denoising = False; sc.cycles.max_bounces = 6; sc.cycles.transparent_max_bounces = 16; r.image_settings.file_format = "OPEN_EXR"; r.image_settings.color_mode = "RGBA"; r.image_settings.color_depth = "16"; sc.view_settings.view_transform = "Raw"; sc.cycles.pixel_filter_type = "BLACKMAN_HARRIS"; sc.cycles.filter_width = 1.2
# vizinhos: um chao escuro tapa a luz que viria de baixo
gr = bpy.data.meshes.new("chao"); gr.from_pydata([(-4, -4, -.03), (4, -4, -.03), (4, 4, -.03), (-4, 4, -.03)], [], [(0, 1, 2, 3)]); go = bpy.data.objects.new("chao", gr); sc.collection.objects.link(go); gm = bpy.data.materials.new("chao"); [x for x in gm.node_tree.nodes if x.type == "BSDF_PRINCIPLED"][0].inputs["Base Color"].default_value = (.10, .08, .05, 1); gr.materials.append(gm); go.visible_camera = False
for i in ONLY:
    objs = susuki(i) if i < 8 else low(i - 8); H = (2. if i < 8 else 1.) * ZOOM.get(i, 1.); r.resolution_x, r.resolution_y = PX, PX * 2 if i < 8 else PX; cam.data.ortho_scale = H; cam.location = (0, -8, H / 2 - .02 * H); cam.rotation_euler = (math.radians(90), 0, 0)
    for p in ("ceu", "sol"):
        sun.hide_render = p == "ceu"; bg.inputs[1].default_value = 1. if p == "ceu" else 0.; r.filepath = OUT + "/%02d_%s.exr" % (i, p); bpy.ops.render.render(write_still=True)
    for o in objs: bpy.data.objects.remove(o)
    print("tufo", i, flush=True)
