"""Capim, mato e arbustos fotografados com luz calculada (Cycles): python tufts.py pasta_saida [amostras] [so=0,3,...]
Cada tufo sai duas vezes: so' com a luz do ceu e so' com o sol do jogo (atras, a esquerda). O jogo mistura as duas ao vivo,
entao sombra de nuvem e contraluz sao de verdade e o celular le duas texturas.
VERDE=1 no ambiente: o mesmo atlas em verde de verao (mata e cerejeiras), com metade do tamanho; 16-19 viram samambaia e 20-23 folha larga.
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


VD = bool(os.environ.get("VERDE")); PX = 256 if VD else 512
VERDE, PALHA, OURO, OLIVA = (.105, .135, .040), (.36, .275, .145), (.45, .36, .20), (.16, .155, .062)
if VD: VERDE, PALHA, OURO, OLIVA = (.052, .098, .024), (.135, .185, .060), (.27, .255, .115), (.085, .125, .036)


def susuki(v):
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
    objs = susuki(i) if i < 8 else low(i - 8); H = 2. if i < 8 else 1.; r.resolution_x, r.resolution_y = PX, PX * 2 if i < 8 else PX; cam.data.ortho_scale = H; cam.location = (0, -8, H / 2 - .02); cam.rotation_euler = (math.radians(90), 0, 0)
    for p in ("ceu", "sol"):
        sun.hide_render = p == "ceu"; bg.inputs[1].default_value = 1. if p == "ceu" else 0.; r.filepath = OUT + "/%02d_%s.exr" % (i, p); bpy.ops.render.render(write_still=True)
    for o in objs: bpy.data.objects.remove(o)
    print("tufo", i, flush=True)
