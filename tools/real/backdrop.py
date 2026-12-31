"""Fundos fotorrealistas: python backdrop.py camada saida.webp [escala] [amostras]
campo: mata, perto | cerejeiras: sakura_longe, sakura_perto | neve: neve_longe, neve_perto | mata alta: verde_longe, verde_perto | agua: montanha | ponte: ponte_longe, ponte_perto | chuva: chuva_longe, chuva_perto
Mesma camera e mesmo sol do jogo. RGB gravado como sRGB(linear / 4)."""
import bpy, sys, math, os, glob, numpy as np
from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import obj, smooth
from PIL import Image
from scipy.ndimage import gaussian_filter as gf
D = os.environ["REAL"]; layer, OUT = sys.argv[1:3]; K = float(sys.argv[3]) if len(sys.argv) > 3 else 1.; SPP = int(sys.argv[4]) if len(sys.argv) > 4 else 48
CAM = (0, 1.60, 8.6); TX, TY0, TY1 = 1.12, -.38, .32; W = int(2560 * K); H = int(W * (TY1 - TY0) / (2 * TX)); AZ, EL, SU = math.radians(-30), math.radians(9.5), .6064
g = np.random.default_rng(5); bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
to = Vector((math.sin(AZ) * math.cos(EL), math.cos(AZ) * math.cos(EL), math.sin(EL)))
l = bpy.data.objects.new("sol", bpy.data.lights.new("sol", "SUN")); l.data.energy = 9.; l.data.color = (1, .73, .49); l.data.angle = .02; l.rotation_euler = to.to_track_quat("Z", "Y").to_euler(); sc.collection.objects.link(l)
wd = bpy.data.worlds.new("w"); sc.world = wd; wd.use_nodes = True; nt = wd.node_tree; e = nt.nodes.new("ShaderNodeTexEnvironment"); e.image = bpy.data.images.load(D + "/hdr/k4.hdr"); m = nt.nodes.new("ShaderNodeMapping"); c = nt.nodes.new("ShaderNodeTexCoord")
m.inputs["Rotation"].default_value[2] = (math.pi - 2 * math.pi * (SU - .5)) - math.atan2(to.y, to.x); nt.links.new(c.outputs["Generated"], m.inputs["Vector"]); nt.links.new(m.outputs[0], e.inputs[0]); nt.links.new(e.outputs[0], nt.nodes["Background"].inputs[0])
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam; cam.location = (CAM[0], -CAM[2], CAM[1]); cam.rotation_euler = (math.pi / 2, 0, 0); cam.data.sensor_width = 2 * TX; cam.data.lens = 1.; cam.data.shift_y = (TY1 + TY0) / 2 / (2 * TX); cam.data.clip_end = 4000

LOW = None  # (altura em que a nevoa fecha, altura em que some, quanto mais grossa)
def haze(mat, k, far=(.76, .67, .58), away=(.50, .56, .64)):
    """ar entre a camera e o objeto; mais dourado para o lado do sol"""
    n = mat.node_tree; o = [x for x in n.nodes if x.type == "OUTPUT_MATERIAL"][0]; s = o.inputs[0].links[0].from_socket
    cd = n.nodes.new("ShaderNodeCameraData"); f = n.nodes.new("ShaderNodeMath"); f.operation = "MULTIPLY"; f.inputs[1].default_value = -k; n.links.new(cd.outputs["View Distance"], f.inputs[0]); ex = n.nodes.new("ShaderNodeMath"); ex.operation = "EXPONENT"; n.links.new(f.outputs[0], ex.inputs[0])
    if LOW:
        gp = n.nodes.new("ShaderNodeNewGeometry"); sx = n.nodes.new("ShaderNodeSeparateXYZ"); n.links.new(gp.outputs["Position"], sx.inputs[0]); lr = n.nodes.new("ShaderNodeMapRange"); lr.interpolation_type = "SMOOTHSTEP"; lr.inputs[1].default_value = LOW[0]; lr.inputs[2].default_value = LOW[1]; lr.inputs[3].default_value = LOW[2]; lr.inputs[4].default_value = 1; n.links.new(sx.outputs[2], lr.inputs[0])
        ml = n.nodes.new("ShaderNodeMath"); ml.operation = "MULTIPLY"; n.links.new(f.outputs[0], ml.inputs[0]); n.links.new(lr.outputs[0], ml.inputs[1]); n.links.new(ml.outputs[0], ex.inputs[0])
    iv = n.nodes.new("ShaderNodeMath"); iv.operation = "SUBTRACT"; iv.inputs[0].default_value = 1; n.links.new(ex.outputs[0], iv.inputs[1]); lp = n.nodes.new("ShaderNodeLightPath"); mu = n.nodes.new("ShaderNodeMath"); mu.operation = "MULTIPLY"; n.links.new(iv.outputs[0], mu.inputs[0]); n.links.new(lp.outputs["Is Camera Ray"], mu.inputs[1])
    ge = n.nodes.new("ShaderNodeNewGeometry"); dt = n.nodes.new("ShaderNodeVectorMath"); dt.operation = "DOT_PRODUCT"; dt.inputs[1].default_value = tuple(-to); n.links.new(ge.outputs["Incoming"], dt.inputs[0]); mr = n.nodes.new("ShaderNodeMapRange"); mr.inputs[1].default_value = .55; mr.inputs[2].default_value = 1.; n.links.new(dt.outputs["Value"], mr.inputs[0])
    cm = n.nodes.new("ShaderNodeMix"); cm.data_type = "RGBA"; cm.inputs[6].default_value = (*away, 1); cm.inputs[7].default_value = (*far, 1); n.links.new(mr.outputs[0], cm.inputs[0]); em = n.nodes.new("ShaderNodeEmission"); n.links.new(cm.outputs[2], em.inputs[0]); mx = n.nodes.new("ShaderNodeMixShader"); n.links.new(mu.outputs[0], mx.inputs[0]); n.links.new(s, mx.inputs[1]); n.links.new(em.outputs[0], mx.inputs[2]); n.links.new(mx.outputs[0], o.inputs[0])


def plain(name, col, rough=.95, var=.35, sc_=3., k=.004):
    m = bpy.data.materials.new(name); m.use_nodes = True; n = m.node_tree; b = n.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = rough; no = n.nodes.new("ShaderNodeTexNoise"); no.inputs["Scale"].default_value = sc_; no.inputs["Detail"].default_value = 8; r = n.nodes.new("ShaderNodeMapRange"); r.inputs[3].default_value = 1 - var; r.inputs[4].default_value = 1 + var
    tc = n.nodes.new("ShaderNodeTexCoord"); n.links.new(tc.outputs["Object"], no.inputs["Vector"]); n.links.new(no.outputs[0], r.inputs[0]); r.inputs[1].default_value = .3; r.inputs[2].default_value = .7; mm = n.nodes.new("ShaderNodeVectorMath"); mm.operation = "SCALE"; mm.inputs[0].default_value = col; n.links.new(r.outputs[0], mm.inputs["Scale"]); n.links.new(mm.outputs[0], b.inputs["Base Color"]); haze(m, k); return m


def scan(name, tex, m, k, lying=False):
    """madeira escaneada, projetada em caixa, com relevo"""
    a = plain(name, (.5, .5, .5), .9, .3, 1.5, k); n = a.node_tree; b = [x for x in n.nodes if x.type == "BSDF_PRINCIPLED"][0]; tc = n.nodes.new("ShaderNodeTexCoord"); mp = n.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (1 / m,) * 3; mp.inputs["Rotation"].default_value = (0, math.pi / 2 if lying else 0, 0); n.links.new(tc.outputs["Object"], mp.inputs[0]); o = []
    for f in ("Diffuse", "nor_gl"):
        t = n.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(D + "/tx2/%s_%s.jpg" % (tex, f)); t.projection = "BOX"; t.projection_blend = .2; n.links.new(mp.outputs[0], t.inputs[0]); o.append(t)
    hs = n.nodes.new("ShaderNodeHueSaturation"); hs.inputs["Saturation"].default_value = 1.15; hs.inputs["Value"].default_value = .55; n.links.new(o[0].outputs[0], hs.inputs["Color"]); n.links.new(hs.outputs[0], b.inputs["Base Color"])
    bw = n.nodes.new("ShaderNodeRGBToBW"); bp = n.nodes.new("ShaderNodeBump"); bp.inputs["Distance"].default_value = .03; n.links.new(o[0].outputs[0], bw.inputs[0]); n.links.new(bw.outputs[0], bp.inputs["Height"]); n.links.new(bp.outputs[0], b.inputs["Normal"]); return a


def skin(name, tex, m, k, moss=(.045, .065, .022), up=(.35, .75), wide=1., low=None, val=1.):
    """pedra ou casca escaneada com relevo; musgo no que olha para cima (up) ou perto do chao (low = altura)"""
    a = plain(name, (.5, .5, .5), .9, .3, 1.5, k); n = a.node_tree; L = n.links; b = [x for x in n.nodes if x.type == "BSDF_PRINCIPLED"][0]; ge = n.nodes.new("ShaderNodeNewGeometry"); mp = n.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (1 / m, 1 / m, 1 / m / wide); L.new(ge.outputs["Position"], mp.inputs[0]); o = []
    for f in ("Diffuse", "Displacement"):
        t = n.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(D + "/tx2/%s_%s.jpg" % (tex, f)); t.projection = "BOX"; t.projection_blend = .3; L.new(mp.outputs[0], t.inputs[0]); o.append(t)
        if f != "Diffuse": t.image.colorspace_settings.name = "Non-Color"
    hs = n.nodes.new("ShaderNodeHueSaturation"); hs.inputs["Saturation"].default_value = .8; hs.inputs["Value"].default_value = val; L.new(o[0].outputs[0], hs.inputs["Color"]); bp = n.nodes.new("ShaderNodeBump"); bp.inputs["Distance"].default_value = .05 * m; L.new(o[1].outputs[0], bp.inputs["Height"]); L.new(bp.outputs[0], b.inputs["Normal"])
    sp = n.nodes.new("ShaderNodeSeparateXYZ"); L.new(bp.outputs[0] if low is None else ge.outputs["Position"], sp.inputs[0]); no = n.nodes.new("ShaderNodeTexNoise"); no.inputs["Scale"].default_value = 1.6 / m; no.inputs["Detail"].default_value = 6; L.new(ge.outputs["Position"], no.inputs["Vector"]); ad = n.nodes.new("ShaderNodeMath"); ad.operation = "MULTIPLY_ADD"; L.new(no.outputs[0], ad.inputs[0]); ad.inputs[1].default_value = .9 if low is None else -2.2 * low; ad.inputs[2].default_value = -.45 if low is None else 1.1 * low; sm = n.nodes.new("ShaderNodeMath"); L.new(sp.outputs[2], sm.inputs[0]); L.new(ad.outputs[0], sm.inputs[1])
    q = n.nodes.new("ShaderNodeMapRange"); q.inputs[1].default_value, q.inputs[2].default_value = up if low is None else (low, 0); q.inputs[4].default_value = .92; L.new(sm.outputs[0], q.inputs[0]); mx = n.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.inputs[7].default_value = (*moss, 1); L.new(q.outputs[0], mx.inputs[0]); L.new(hs.outputs[0], mx.inputs[6]); L.new(mx.outputs[2], b.inputs["Base Color"]); return a


def pillar(name, x, z, R, top, bot, seed, mat, nt=260, ny=260, flat=1., cap_=.035):
    """torre de pedra: sulcos em pe', degraus deitados, topo arredondado. Devolve pontos onde cabe uma arvore"""
    q = np.random.default_rng(seed); th = np.linspace(0, 2 * np.pi, nt, endpoint=False); v = np.linspace(0, 1, ny); wr = lambda sy, sx, sd: (lambda a: a / a.std())(gf(np.random.default_rng(sd).normal(size=(ny, nt)), (sy, sx), mode=("nearest", "wrap")))
    r = 1 + .20 * wr(46, 16, seed) - .16 * np.abs(wr(40, 5, seed + 1)) + .055 * wr(5, 10, seed + 2) + .05 * wr(4, 3, seed + 3) + .010 * wr(1, 1, seed + 4); st = np.interp(v, np.linspace(0, 1, 12), q.uniform(-.07, .07, 12)); r += st[:, None]; r *= (1.30 - .42 * v)[:, None] * np.where(v > 1 - cap_, np.sqrt(np.maximum(1 - ((v - 1 + cap_) / cap_) ** 2, 0)), 1)[:, None]; yn = wr(9, 9, seed + 5); fl = np.clip((v - 1 + cap_ * 1.6) / cap_, 0, 1)[:, None]; yn = yn * (1 - fl) + yn[-1].mean() * fl  # no topo o relevo se junta num ponto so: sem isto nasce um espinho
    lean = np.cumsum(gf(q.normal(0, .05, ny), 12)) * R; X = x + r * R * np.cos(th) + lean[:, None]; Z = z + r * R * flat * np.sin(th); Y = np.repeat((bot + (top - bot) * v)[:, None], nt, 1) + .10 * R * yn; P = np.stack([X, Y, Z], -1).reshape(-1, 3); i = np.arange((ny - 1) * nt).reshape(ny - 1, nt); j = np.roll(i, -1, 1); Q = np.stack([i, i + nt, j + nt, j], -1).reshape(-1, 4)
    o = obj(name, P, Q.tolist()); o.data.polygons.foreach_set("use_smooth", [True] * len(Q)); o.data.materials.append(mat); W_ = P.reshape(ny, nt, 3); out = []
    cap = [W_[q.integers(int(ny * .968), ny - 1), q.integers(nt)] for _ in range(26)]
    for k_ in range(400):  # degraus: onde a pedra recua para cima
        a, b = q.integers(int(ny * .35), ny - 4), q.integers(nt); f = np.sin(th[b])
        if f > -.35 and r[a, b] - r[min(ny - 1, a + 5), b] > .035 * (1 if a < ny * .88 else .2): out.append((W_[a, b], a / ny))
    return [(c, 1.) for c in cap], out


def model(name, leaf=None, k=.006):
    """traz um modelo do Poly Haven; leaf = (matiz, saturacao, valor) das folhas"""
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=glob.glob(D + "/mod/%s/*.gltf" % name)[0]); new = [o for o in bpy.data.objects if o not in old and o.type == "MESH"]
    for im in bpy.data.images:  # de longe 1024 pontos sobram; em tamanho cheio as arvores nao cabem na memoria
        if im.size[0] > 1024 and im.name not in ("k4.hdr",): im.scale(1024, 1024)
    for m in {s.material for o in new for s in o.material_slots}:
        b = [x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED"][0]
        if leaf and any(t in m.name for t in ("leaves", "twig")):
            s = b.inputs["Base Color"].links[0].from_socket; r = m.node_tree.nodes.new("ShaderNodeValToRGB") if len(leaf) == 2 else None
            bw = m.node_tree.nodes.new("ShaderNodeRGBToBW"); m.node_tree.links.new(s, bw.inputs[0]); a, c_ = leaf; r.color_ramp.elements[0].color = (*a, 1); r.color_ramp.elements[1].color = (*c_, 1); r.color_ramp.elements[0].position = .03; r.color_ramp.elements[1].position = .42; m.node_tree.links.new(bw.outputs[0], r.inputs[0]); m.node_tree.links.new(r.outputs[0], b.inputs["Base Color"])
            try: b.inputs["Transmission Weight"].default_value = 0
            except KeyError: pass
            tr = m.node_tree.nodes.new("ShaderNodeBsdfTranslucent"); m.node_tree.links.new(r.outputs[0], tr.inputs[0]); ad = m.node_tree.nodes.new("ShaderNodeMixShader"); ad.inputs[0].default_value = .5; al = b.inputs["Alpha"].links; o_ = [x for x in m.node_tree.nodes if x.type == "OUTPUT_MATERIAL"][0]
            m.node_tree.links.new(b.outputs[0], ad.inputs[1]); last = ad.outputs[0]; m.node_tree.links.new(tr.outputs[0], ad.inputs[2])
            if al:
                src = al[0].from_socket; tp = m.node_tree.nodes.new("ShaderNodeBsdfTransparent"); mx = m.node_tree.nodes.new("ShaderNodeMixShader"); m.node_tree.links.new(src, mx.inputs[0]); m.node_tree.links.new(tp.outputs[0], mx.inputs[1]); m.node_tree.links.new(last, mx.inputs[2]); last = mx.outputs[0]; b.inputs["Alpha"].default_value = 1; m.node_tree.links.remove(al[0])
            m.node_tree.links.new(last, o_.inputs[0])
        haze(m, k)
    return new


def snow(new, k=.9):
    """neve pousada no que olha para cima"""
    for m in {s.material for o in new for s in o.material_slots}:
        n = m.node_tree; L = n.links; b = [x for x in n.nodes if x.type == "BSDF_PRINCIPLED"][0]; src = b.inputs["Base Color"].links[0].from_socket
        ge = n.nodes.new("ShaderNodeNewGeometry"); sp = n.nodes.new("ShaderNodeSeparateXYZ"); L.new(ge.outputs["Normal"], sp.inputs[0]); ab = n.nodes.new("ShaderNodeMath"); ab.operation = "ABSOLUTE"; L.new(sp.outputs[2], ab.inputs[0])
        no = n.nodes.new("ShaderNodeTexNoise"); no.inputs["Scale"].default_value = 2.2; L.new(ge.outputs["Position"], no.inputs["Vector"]); ad = n.nodes.new("ShaderNodeMath"); ad.operation = "MULTIPLY_ADD"; L.new(no.outputs[0], ad.inputs[0]); ad.inputs[1].default_value = 1.1; ad.inputs[2].default_value = -.55; sm = n.nodes.new("ShaderNodeMath"); L.new(ab.outputs[0], sm.inputs[0]); L.new(ad.outputs[0], sm.inputs[1])
        r = n.nodes.new("ShaderNodeMapRange"); r.inputs[1].default_value = .10; r.inputs[2].default_value = .48; r.inputs[4].default_value = k; L.new(sm.outputs[0], r.inputs[0]); mx = n.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.inputs[7].default_value = (.80, .82, .86, 1); L.new(r.outputs[0], mx.inputs[0]); L.new(src, mx.inputs[6]); L.new(mx.outputs[2], b.inputs["Base Color"])
        for t in n.nodes:
            if t.type == "BSDF_TRANSLUCENT": L.new(mx.outputs[2], t.inputs[0])


def spruce(v, H=9., k=.0058):
    """abeto carregado de neve: varas caidas em andares, raminhos verdes por baixo e neve pousada por cima"""
    r = np.random.default_rng(40 + v); P, Q, M = [], [], []
    def strip(a, b, w, up, m, sag=0.):
        d = b - a; s_ = np.cross(d, up); s_ /= max(np.linalg.norm(s_), 1e-6); c = (a + b) / 2 + np.array([0, sag, 0]); k_ = len(P)
        for p_, q in ((a, .55), (c, 1.), (b, .12)): P.extend([p_ - s_ * w * q, p_ + up * w * .35, p_ + s_ * w * q])
        for i in (0, 1):
            for j in (0, 1): Q.append((k_ + i * 3 + j, k_ + i * 3 + j + 1, k_ + i * 3 + j + 4, k_ + i * 3 + j + 3)); M.append(m)
    n = 230; Y = np.array([0, 1., 0])
    for i in range(12):
        a = np.array([0, H * i / 12, 0]); t = .13 * (1 - i / 12) + .01
        for q in range(6): an = q * math.pi / 3; e = np.array([math.cos(an), 0, math.sin(an)]); strip(a + e * t * .5, a + e * t * .5 + Y * H / 12, t * .7, e, 2)
    for i in range(n):
        u = (i / n) ** .85; y = H * (.04 + .95 * u); L = (H * .24 * (1 - u) ** .85 + .12) * r.uniform(.72, 1.12); a = i * 2.39996 + r.uniform(-.3, .3); d = np.array([math.cos(a), 0, math.sin(a)]); side = np.cross(d, Y); dr = r.uniform(.25, .50) + .25 * (1 - u)
        c = lambda t: np.array([0, y, 0]) + d * L * t + Y * L * (.16 * t - dr * t * t); load = r.random() < .88; N_ = max(4, int(9 * (1 - u) + 4))
        strip(c(.05), c(1.), .05 + .03 * L, Y, 0)
        for j in range(N_):
            t = (j + .6) / N_; o = c(t); ll = L * (.42 * (1 - t) + .13) * r.uniform(.7, 1.2)
            for q in (-1, 1):
                e = o + (side * q * .80 + d * .55) * ll - Y * ll * r.uniform(.25, .55); strip(o, e, .055 + .04 * ll, Y, 0, .02)
                if load and r.random() < .92: up = Y * (.035 + .03 * r.random()); strip(o + up, o + (e - o) * r.uniform(.72, .96) + up, (.060 + .055 * ll) * r.uniform(.7, 1.15), Y, 1, .03)
        if load: strip(c(.10) + Y * .05, c(.93) + Y * .05, .07 + .05 * L, Y, 1, .03)
    o = obj("abeto%d" % v, np.array(P), Q)
    for nm, col in (("agulha", (.028, .045, .030)), ("neve", (.82, .84, .88)), ("casca", (.07, .052, .040))): o.data.materials.append(bpy.data.materials.get(nm) or plain(nm, col, var=.08 if nm == "neve" else .4, sc_=1., k=k))
    o.data.polygons.foreach_set("material_index", M); return o


def turf(cols, hill, n=26000, size=.5, z0=28, h=(.35, .95), k=.0034, zspan=88):
    """capinzal de tufos soltos, de cores diferentes"""
    for v in range(len(cols)):
        P, Q = [], []
        for i in range(70):
            a = g.uniform(0, 6.28); r0 = g.uniform(0, .55); hh = g.uniform(*h); w = .035; d = np.array([math.cos(a), 0, math.sin(a)]); t = np.array([-d[2], 0, d[0]]); b = d * r0; k_ = len(P); lean = g.uniform(.1, .5)
            P += [b - t * w, b + t * w, b + d * lean * .35 + [0, hh * .6, 0] + t * w * .7, b + d * lean * .35 + [0, hh * .6, 0] - t * w * .7, b + d * lean + [0, hh, 0]]; Q += [(k_, k_ + 1, k_ + 2, k_ + 3), (k_ + 3, k_ + 2, k_ + 4)]
        o = obj("tufo%d" % v, np.array(P), Q); o.data.materials.append(plain("palha%d" % v, cols[v], var=.4, sc_=.25, k=k))
        X = g.uniform(-1.3, 1.3, n); Zf = -(z0 + zspan * g.random(n) ** 1.5); X = X * (8.6 - Zf); cl = np.sin(X * .21 + v) * np.sin(Zf * .17 + 2 * v) + .5 * np.sin(X * .6) * np.sin(Zf * .7); on = cl > g.uniform(-1.4, .4, len(X)); X, Zf = X[on], Zf[on]
        an = g.uniform(0, 6.28, len(X)); sz = g.uniform(.55, 1.25, len(X)) * size; Yf = hill(X, Zf); c, s_ = np.cos(an) * sz, np.sin(an) * sz
        F = np.stack([np.stack([X + a * c - b * s_, Yf, Zf - (a * s_ + b * c)], -1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], 1).reshape(-1, 3); e_ = obj("planta%d" % v, F, np.arange(len(F)).reshape(-1, 4).tolist()); o.parent = e_; e_.instance_type = "FACES"; e_.use_instance_faces_scale = True; e_.show_instancer_for_render = False


def stand(o, s_, x, z, y, a):
    """planta um modelo pelo meio dele, e nao pela origem do arquivo"""
    c0 = np.array(o.bound_box).mean(0); put([o], x - s_ * (c0[0] * math.cos(a) - c0[1] * math.sin(a)), z + s_ * (c0[0] * math.sin(a) + c0[1] * math.cos(a)), s_, a, y)


def put(src, x, z, s=1., yaw=0., y=0., tilt=0., sq=1.):
    for o in src:
        n = bpy.data.objects.new(o.name + "i", o.data); sc.collection.objects.link(n); n.rotation_mode = "XYZ"; n.location = (x, -z, y); n.scale = (s, s, s * sq); n.rotation_euler = (tilt, 0, yaw)


def hide(src):
    for o in src: o.hide_render = True


def noise(n, scales, seed):
    r = np.random.default_rng(seed); o = np.zeros(n)
    for s, a in scales:
        q = gf(r.normal(size=n), s, mode="wrap"); o += a * q / q.std()
    return o


def terrain(name, x0, x1, z0, z1, fn, nx, nz, mat):
    X, Zz = np.meshgrid(np.linspace(x0, x1, nx), np.linspace(z0, z1, nz)); Yy = fn(X, Zz, (nz, nx)); P = np.stack([X, Yy, Zz], -1).reshape(-1, 3); i = np.arange((nz - 1) * nx).reshape(nz - 1, nx)[:, :-1].ravel(); Q = np.stack([i, i + 1, i + nx + 1, i + nx], 1); o = obj(name, P, Q.tolist()); o.data.polygons.foreach_set("use_smooth", [True] * len(Q)); o.data.materials.append(mat); return P.reshape(nz, nx, 3)


if layer == "fundo":
    for i, (z, h, k, col, sd) in enumerate(((-2600, 420, .00042, (.05, .055, .05), 2), (-1500, 170, .00062, (.045, .05, .035), 9), (-800, 48, .0010, (.05, .045, .025), 4))):
        def fn(X, Z, n, z=z, h=h, sd=sd):
            r = 1 - np.abs(noise(n, ((26, 1.), (11, .42), (5, .2)), sd)) * .75; r += .5 * noise(n, ((60, 1.),), sd + 1); t = np.clip((z * .72 - Z) / (-z * .30), 0, 1); return np.maximum(0, h * (.45 + .30 * r) * np.sin(np.clip(t, 0, 1) * np.pi / 2) + 2.5 * noise(n, ((1.2, 1.),), sd + 2) * (h / 150)) - 20
        terrain("m%d" % i, z * 1.6, -z * 1.6, z * .72, z * 1.10, fn, 560, 260, plain("m%d" % i, col, var=.45, sc_=40. / -z, k=k))
    sc.render.film_transparent = False
elif layer == "mata":
    fir = model("fir_tree_01", ((.012, .016, .008), (.10, .115, .045)), .0034); mp = model("tree_small_02", ((.05, .010, .004), (.70, .27, .085)), .0034); mq = model("island_tree_02", ((.045, .024, .008), (.42, .29, .09)), .0034)
    hill = lambda X, Z, n=None: np.maximum(0, (-Z - 34) * .10) * (1 + .5 * np.sin(X * .035 + 1) + .3 * np.sin(X * .11)) - .25
    terrain("morro", -140, 140, -30, -120, lambda X, Z, n: hill(X, Z) + .12 * noise(n, ((1.5, 1.),), 3), 420, 160, plain("morro", (.16, .125, .065), var=.4, sc_=.6, k=.0034))
    tuft = []; WHITE = ((.30, .225, .115), (.16, .19, .07), (.20, .185, .085), (.66, .62, .53), (.74, .70, .61), (.60, .55, .45))
    for v in range(6):
        P, Q = [], []
        for i in range(70):
            a = g.uniform(0, 6.28); r0 = g.uniform(0, .55); h = g.uniform(.35, .95); w = .035; d = np.array([math.cos(a), 0, math.sin(a)]); t = np.array([-d[2], 0, d[0]]); b = d * r0; k_ = len(P); lean = g.uniform(.1, .5)
            P += [b - t * w, b + t * w, b + d * lean * .35 + [0, h * .6, 0] + t * w * .7, b + d * lean * .35 + [0, h * .6, 0] - t * w * .7, b + d * lean + [0, h, 0]]; Q += [(k_, k_ + 1, k_ + 2, k_ + 3), (k_ + 3, k_ + 2, k_ + 4)]
        o = obj("tufo%d" % v, np.array(P), Q); o.data.materials.append(plain("palha%d" % v, WHITE[v], var=.4, sc_=.25, k=.0034)); tuft.append(o)
        X = g.uniform(-1.3, 1.3, 26000); Zf = -(28 + 88 * g.random(26000) ** 1.5); X = X * (8.6 - Zf); cl = np.sin(X * .21 + v) * np.sin(Zf * .17 + 2 * v) + .5 * np.sin(X * .6) * np.sin(Zf * .7); on = cl > g.uniform(-1.4, .4, len(X)); X, Zf = X[on], Zf[on]
        an = g.uniform(0, 6.28, len(X)); sz = g.uniform(.55, 1.25, len(X)) * .5; Yf = hill(X, Zf); c, s_ = np.cos(an) * sz, np.sin(an) * sz
        # Y para cima: cada quadradinho planta um tufo
        F = np.stack([np.stack([X + a * c - b * s_, Yf, Zf - (a * s_ + b * c)], -1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], 1).reshape(-1, 3); e_ = obj("planta%d" % v, F, np.arange(len(F)).reshape(-1, 4).tolist()); o.parent = e_; e_.instance_type = "FACES"; e_.use_instance_faces_scale = True; e_.show_instancer_for_render = False
    firs = [[o] for o in fir]
    for i in range(210):
        z = -g.uniform(46, 112); x = g.uniform(-1.25, 1.25) * (8.6 - z); gap = abs(x / (8.6 - z) + .12)
        if gap < .16 and z > -80: continue
        y = float(hill(np.array(x), np.array(z))); q = g.random()
        if q < .50: s = firs[g.integers(len(firs))]; c0 = np.array(s[0].bound_box).mean(0); s_ = g.uniform(.45, .85); a = g.uniform(0, 6.28); put(s, x - s_ * (c0[0] * math.cos(a) - c0[1] * math.sin(a)), z + s_ * (c0[0] * math.sin(a) + c0[1] * math.cos(a)), s_, a, y - .2)
        elif q < .85: put(mp, x, z, g.uniform(1.3, 2.3), g.uniform(0, 6.28), y - .1)
        else: put(mq, x, z, g.uniform(.7, 1.2), g.uniform(0, 6.28), y - .1)
    for s in (fir, mp, mq): hide(s)
    sc.render.film_transparent = True
elif layer == "sakura_longe":
    A, B = (.055, .100, .034), (.075, .120, .042); PINK = ((.52, .27, .29), (.95, .71, .72)); PALE = ((.60, .39, .39), (.97, .82, .81)); fz = dict(k=.0062)
    t1 = model("tree_small_02", PINK, .0062); t2 = model("tree_small_02", PALE, .0062); t3 = model("island_tree_02", ((.018, .030, .012), (.13, .17, .06)), .0062)
    hill = lambda X, Z, n=None: np.maximum(0, (-Z - 40) * .055) * (1 + .4 * np.sin(X * .03 + 2) + .25 * np.sin(X * .09)) - .22
    terrain("morro", -150, 150, -28, -125, lambda X, Z, n: hill(X, Z) + .08 * noise(n, ((1.5, 1.),), 3), 420, 160, plain("morro", (.065, .095, .034), var=.35, sc_=.5, k=.0062))
    turf((A, B, (.66, .36, .42), (.76, .55, .58), (.70, .66, .62), (.52, .17, .23), (.68, .42, .48)), hill, 24000, .46, 26, (.14, .42), .0062)
    for i in range(150):
        z = -(30 + 80 * g.random() ** 1.25); x = g.uniform(-1.25, 1.25) * (8.6 - z); y = float(hill(np.array(x), np.array(z)))
        if abs(x / (8.6 - z) + .16) < .15 and z > -84: continue
        q = g.random(); s_ = g.uniform(1.5, 2.3); a = g.uniform(0, 6.28); src = t1 if q < .5 else (t2 if q < .88 else t3)
        put(src, x, z, s_, a, y - .1)
        if q < .88: put(src, x, z, s_ * .94, a + 2.2, y - .1)  # copa cheia: a mesma arvore, girada
    for s in (t1, t2, t3): hide(s)
    sc.render.film_transparent = True
elif layer == "sakura_perto":
    t1 = model("tree_small_02", ((.50, .25, .27), (.95, .70, .71)), .009); t2 = model("tree_small_02", ((.60, .38, .385), (.97, .81, .80)), .009)
    for x, z, s_, a, t in ((-9.2, -10.2, 2.05, .4, t1), (-16.5, -14.5, 2.3, 2.0, t2), (6.6, -10.4, 1.95, 3.9, t2), (13.6, -12.6, 2.2, 5.2, t1)):
        for j in range(3): put(t, x, z, s_ * (1 - .05 * j), a + 2.1 * j, -.12)
    hide(t1); hide(t2); sc.render.film_transparent = True
elif layer in ("neve_longe", "neve_perto"):
    far = layer == "neve_longe"; kh = .0058 if far else .010; cold = dict(far=(.74, .74, .76), away=(.58, .64, .72)); haze.__defaults__ = (cold["far"], cold["away"])
    fir = model("fir_tree_01", ((.010, .016, .011), (.060, .080, .048)), kh); snow(fir, .93)
    if far:
        hill = lambda X, Z, n=None: np.maximum(0, (-Z - 36) * .085) * (1 + .5 * np.sin(X * .03 + 1.6) + .3 * np.sin(X * .10)) - .15
        terrain("morro", -150, 150, -28, -125, lambda X, Z, n: hill(X, Z) + .16 * noise(n, ((5., 1.), (1.6, .25)), 3), 420, 160, plain("morro", (.80, .82, .86), var=.05, sc_=.4, k=kh))
        for i in range(300):
            z = -(38 + 78 * g.random()); x = g.uniform(-1.25, 1.25) * (8.6 - z); y = float(hill(np.array(x), np.array(z)))
            if abs(x / (8.6 - z) + .14) < .17 and z > -88: continue
            s_ = g.uniform(.55, 1.25); stand(fir[g.integers(len(fir))], s_ * .95, x, z, y - .25, g.uniform(0, 6.28))
    else:
        for x, z, s_, a in ((-9.9, -10.5, .60, .4), (-12.6, -12.5, .85, 3.1), (-16.4, -13., .95, 2.), (9.0, -11., .42, 4.), (10.6, -12.2, .66, 5.), (13.8, -12.5, .92, 1.)): stand(fir[int(a * 2) % len(fir)], s_, x, z, -.30, a)
    hide(fir); sc.render.film_transparent = True
elif layer in ("verde_longe", "verde_perto"):
    # campina alta e aberta ate' um bambuzal e pinheiros: neblina baixa e dourada no pe' das arvores, morros atras
    far = layer == "verde_longe"; kh = .0052 if far else .008; haze.__defaults__ = ((.88, .76, .54), (.50, .59, .58)); LOW = (0., 8., 2.5) if far else None
    def bamboo(v, H):
        """touceira: colmos com nos, que arqueiam na ponta, e ramos de folha miuda em andares"""
        r = np.random.default_rng(80 + v); P, Q, M = [], [], []; up = np.array([0, 1., 0])
        for c_ in range(9 if far else 7):
            a = r.uniform(0, 6.28); q0 = np.array([math.cos(a), 0, math.sin(a)]) * (1.9 if far else 1.3) * r.random() ** .5; h = H * r.uniform(.72, 1.08); n = 26; s_ = np.linspace(0, 1, n); an = r.uniform(0, 6.28); d = np.array([math.cos(an), 0, math.sin(an)]); bend = r.uniform(.10, .30)
            C = q0 + up * (h * (s_ - .22 * bend * s_ ** 4))[:, None] + d * (h * bend * s_ ** 3.2)[:, None]; R = .055 * (1 - s_ ** 1.6 * .85); k = len(P); m_ = 7
            for i in range(n):
                for j in range(m_): t = 6.2832 * j / m_; P.append(C[i] + np.array([math.cos(t), 0, math.sin(t)]) * R[i] * (1.18 if i % 2 else 1))
            for i in range(n - 1):
                for j in range(m_): Q.append((k + i * m_ + j, k + (i + 1) * m_ + j, k + (i + 1) * m_ + (j + 1) % m_, k + i * m_ + (j + 1) % m_)); M.append(1)
            for b_ in range(58 if far else 80):
                f = .30 + .70 * r.random() ** .75; i = min(n - 1, int(f * (n - 1))); aa = r.uniform(0, 6.28); e = np.array([math.cos(aa), r.uniform(-.05, .55), math.sin(aa)]); L = r.uniform(.5, 1.5) * (1.25 - .75 * f)
                for w_ in range(30 if far else 60):
                    t = r.random() ** .7; p = C[i] + e * L * t - up * .55 * L * t * t + r.normal(0, .10, 3); g_ = r.normal(0, 1, 3); g_[1] = -abs(g_[1]) * .8 - .25; g_ /= np.linalg.norm(g_); sd = np.cross(g_, r.normal(0, 1, 3)); sd /= np.linalg.norm(sd); l_ = r.uniform(.14, .27) * (1.35 if far else 1.); w2 = l_ * .115; k = len(P); P += [p, p + g_ * l_ * .4 + sd * w2, p + g_ * l_, p + g_ * l_ * .4 - sd * w2]; Q.append((k, k + 1, k + 2, k + 3)); M.append(0)
        o = obj("bambu%d" % v, np.array(P), Q); o.data.materials.append(bl_); o.data.materials.append(cu_); o.data.polygons.foreach_set("material_index", M); return o
    bl_ = plain("folha_bambu", (.085, .135, .034), var=.55, sc_=.5, k=kh); n_ = bl_.node_tree; b_ = [x for x in n_.nodes if x.type == "BSDF_PRINCIPLED"][0]; tr = n_.nodes.new("ShaderNodeBsdfTranslucent"); n_.links.new(b_.inputs["Base Color"].links[0].from_socket, tr.inputs[0]); mx = n_.nodes.new("ShaderNodeMixShader"); mx.inputs[0].default_value = .5; to_ = [l_ for l_ in n_.links if l_.from_node == b_][0].to_socket; n_.links.new(b_.outputs[0], mx.inputs[1]); n_.links.new(tr.outputs[0], mx.inputs[2]); n_.links.new(mx.outputs[0], to_)
    cu_ = plain("colmo", (.105, .125, .045), rough=.5, var=.35, sc_=.8, k=kh)
    if far:
        fir = model("fir_tree_01", ((.010, .018, .009), (.070, .105, .040)), kh); t1 = model("tree_small_02", ((.012, .022, .008), (.115, .165, .048)), kh); bm = [bamboo(i, h) for i, h in enumerate((13., 15., 11.5))]
        hill = lambda X, Z, n=None: np.maximum(0, (-Z - 44) * .060) * (1 + .5 * np.sin(X * .028 + 2.2) + .3 * np.sin(X * .085)) - .2
        terrain("morro", -150, 150, -28, -125, lambda X, Z, n: hill(X, Z) + .06 * noise(n, ((1.5, 1.),), 3), 420, 160, plain("morro", (.070, .098, .030), var=.35, sc_=.35, k=kh))
        turf(((.085, .125, .036), (.115, .150, .046), (.066, .100, .030), (.26, .235, .105)), hill, 26000, .62, 25, (.6, 1.25), kh)
        for i in range(300):  # bambuzal a' direita e ao fundo da esquerda; o meio abre para o sol
            z = -(40 + 66 * g.random()); u = g.uniform(-1.25, 1.25); x = u * (8.6 - z); y = float(hill(np.array(x), np.array(z)))
            if u < .10 and not (u < -.62 or z < -84): continue
            if z > -52 and g.random() < .45: continue
            put([bm[g.integers(3)]], x, z, g.uniform(.70, 1.10), g.uniform(0, 6.28), y - .1)
        for i in range(95):
            z = -(52 + 60 * g.random()); u = g.uniform(-1.25, .30); x = u * (8.6 - z); y = float(hill(np.array(x), np.array(z)))
            if abs(u + .14) < .13 and z > -90: continue
            if g.random() < .6: stand(fir[g.integers(len(fir))], g.uniform(.50, 1.0), x, z, y - .2, g.uniform(0, 6.28))
            else: put(t1, x, z, g.uniform(1.3, 2.2), g.uniform(0, 6.28), y - .1)
        hide(fir); hide(t1); hide(bm)
    else:
        bm = [bamboo(i, h) for i, h in enumerate((9.5, 11.))]
        for x, z, s_ in ((-10.2, -10.5, .95), (-12.6, -12.4, 1.1), (-15.2, -11.2, 1.05), (-18., -13., 1.1), (9.6, -11.8, .85), (12.0, -10.8, 1.05), (14.4, -12.6, 1.15), (17.2, -11.4, 1.0), (19.4, -13., 1.1)):
            put([bm[int(abs(x) * 3) % 2]], x, z, s_, x * 1.7, -.15)
        hide(bm)
    sc.render.film_transparent = True
elif layer == "montanha":
    # um pico so', alto, com neve no topo, e contrafortes que somem na nevoa da agua. Escala real: 9 km de distancia
    haze.__defaults__ = ((.70, .69, .68), (.52, .59, .67)); D0 = 9000.
    def rid(n, sd, o=7):
        r = np.random.default_rng(sd); t = np.zeros(n); w = 1.; amp = 1.
        for i in range(o):
            q = gf(r.normal(size=n), 60. / 2 ** i, mode="wrap"); q = 1 - np.abs(q / q.std()) * .8; t += amp * q * w; w = np.clip(q * .9 + .1, 0, 1); amp *= .5
        return t
    def fn(X, Z, n):
        r = rid(n, 21); r2 = rid(n, 5); cx = np.hypot((X - 1500) / 1.18, Z + D0); cone = 2150 * np.exp(-cx / 1750); a = np.arctan2(Z + D0, X - 1500); ribs = 1 + .16 * np.sin(a * 9 + r * 1.2 + cx * .0012) * np.clip(cx / 900, 0, 1)
        low = 330 * np.exp(-((X + 5200) / 2600) ** 2) + 260 * np.exp(-((X - 6800) / 1900) ** 2) + 120
        return np.maximum(0, cone * ribs * (.86 + .10 * r * np.clip(cx / 700, .25, 1)) + low * (.35 + .42 * r2) * np.clip((-Z - D0 + 3800) / 3000, 0, 1)) - 30
    P = terrain("pico", -13000, 13000, -D0 + 3600, -D0 - 3000, fn, 1500, 520, plain("rocha", (.088, .092, .094), var=.45, sc_=.004, k=.000085))
    mt = bpy.data.materials["rocha"]; n = mt.node_tree; L = n.links; b = n.nodes["Principled BSDF"]; src = b.inputs["Base Color"].links[0].from_socket; ge = n.nodes.new("ShaderNodeNewGeometry"); sp = n.nodes.new("ShaderNodeSeparateXYZ"); L.new(ge.outputs["Position"], sp.inputs[0]); sn = n.nodes.new("ShaderNodeSeparateXYZ"); L.new(ge.outputs["Normal"], sn.inputs[0])
    h1 = n.nodes.new("ShaderNodeMapRange"); h1.inputs[1].default_value = 620; h1.inputs[2].default_value = 1250; L.new(sp.outputs[2], h1.inputs[0]); s1 = n.nodes.new("ShaderNodeMapRange"); s1.inputs[1].default_value = .62; s1.inputs[2].default_value = .86; L.new(sn.outputs[2], s1.inputs[0]); mu = n.nodes.new("ShaderNodeMath"); mu.operation = "MULTIPLY"; L.new(h1.outputs[0], mu.inputs[0]); L.new(s1.outputs[0], mu.inputs[1])
    mx = n.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.inputs[7].default_value = (.82, .84, .88, 1); L.new(mu.outputs[0], mx.inputs[0]); L.new(src, mx.inputs[6]); L.new(mx.outputs[2], b.inputs["Base Color"]); cam.data.clip_end = 40000
    # mata fechada no pe' e nas encostas mansas, rala para cima
    gn_ = n.nodes.new("ShaderNodeTexNoise"); gn_.inputs["Scale"].default_value = .0022; gn_.inputs["Detail"].default_value = 12; gn_.inputs["Roughness"].default_value = .72; L.new(ge.outputs["Position"], gn_.inputs["Vector"]); hh_ = n.nodes.new("ShaderNodeMath"); hh_.operation = "MULTIPLY_ADD"; L.new(gn_.outputs[0], hh_.inputs[0]); hh_.inputs[1].default_value = -1500; L.new(sp.outputs[2], hh_.inputs[2]); g1 = n.nodes.new("ShaderNodeMapRange"); g1.inputs[1].default_value = 120; g1.inputs[2].default_value = -260; L.new(hh_.outputs[0], g1.inputs[0])
    fx = n.nodes.new("ShaderNodeTexNoise"); fx.inputs["Scale"].default_value = .022; fx.inputs["Detail"].default_value = 5; L.new(ge.outputs["Position"], fx.inputs["Vector"]); cr = n.nodes.new("ShaderNodeValToRGB"); cr.color_ramp.elements[0].color = (.012, .020, .012, 1); cr.color_ramp.elements[1].color = (.060, .082, .034, 1); cr.color_ramp.elements[0].position = .35; cr.color_ramp.elements[1].position = .68; L.new(fx.outputs[0], cr.inputs[0]); m2 = n.nodes.new("ShaderNodeMix"); m2.data_type = "RGBA"; L.new(g1.outputs[0], m2.inputs[0]); L.new(mx.outputs[2], m2.inputs[6]); L.new(cr.outputs[0], m2.inputs[7]); L.new(m2.outputs[2], b.inputs["Base Color"]); sc.render.film_transparent = True
elif layer in ("ponte_longe", "ponte_perto"):
    # garganta de torres de pedra que somem na nevoa; pinheiros nos degraus
    far = layer == "ponte_longe"; haze.__defaults__ = ((.80, .74, .66), (.54, .60, .66)); LOW = (-46., 6., 6.) if far else (-9., 1., 5.); kh = .0046 if far else .012; rock = skin("pedra", "rock_face_03", 11. if far else 5., kh, up=(.30, .62), val=.80)
    fir = model("fir_tree_01", ((.010, .018, .010), (.070, .098, .042)), kh); t2 = [] if far else model("island_tree_02", ((.014, .024, .010), (.12, .145, .05)), kh)  # as duas juntas com tantas torres estouram a memoria
    if far: fir.sort(key=lambda o: len(o.data.vertices)); [bpy.data.meshes.remove(o.data) for o in fir[2:]]; fir = fir[:2]
    if far:
        L_ = [(-37, -66, 6.2, 21), (33, -64, 7.4, 19), (-20, -84, 5.0, 8), (52, -84, 8, 33), (-66, -88, 9, 34)]  # as de perto deixam o meio aberto
        for z, n_, r0, t0, t1 in ((-118, 8, .046, .03, .25), (-180, 10, .040, .07, .28), (-275, 12, .038, .10, .28), (-420, 14, .040, .10, .27), (-640, 15, .044, .09, .24)):
            for i in range(n_): t = -1.2 + 2.4 * (i + g.uniform(.15, .85)) / n_; q = z * g.uniform(.90, 1.12); d_ = 8.6 - q; L_.append((t * d_, q, d_ * r0 * g.uniform(.55, 1.35), 1.6 + d_ * g.uniform(t0, t1) * (.55 + .45 * min(1, abs(t + .05) / .5))))
        for i, (x, z, R, top) in enumerate(L_):
            tr, pts = pillar("torre%d" % i, x, z, R, top, -45 + z * .32, 60 + i * 11, rock, *((240, 360) if z > -150 else (130, 190)))
            for (p, u) in (tr + pts[:40] if z > -150 else tr[:16] + pts[:10]):
                s_ = g.uniform(.20, .46) * (1. if u > .9 else .72) * (.8 + R * .02)
                if far or g.random() < .62: stand(fir[g.integers(len(fir))], s_, p[0], p[2], p[1] - .3, g.uniform(0, 6.28))
                else: put(t2, p[0], p[2], s_ * 1.25, g.uniform(0, 6.28), p[1] - .2)
    else:
        for i, (x, z, R, top) in enumerate(((-13.6, -11.5, 3.4, 1.9), (-17.4, -13., 4.2, 5.2), (14.8, -12., 3.6, .4), (18.4, -13.5, 4.4, 3.8))):
            _, pts = pillar("penha%d" % i, x, z, R, top, -14, 300 + i * 11, rock, 420, 420, cap_=.07)
            for a, r_ in zip(g.uniform(0, 6.28, 6), g.uniform(.1, .9, 6)): stand(fir[g.integers(len(fir))], g.uniform(.22, .46), x + R * .6 * math.cos(a) * r_, z + R * .6 * math.sin(a) * r_, top - .5, g.uniform(0, 6.28))
            for (p, u) in pts[:16]: put(t2, p[0], p[2], g.uniform(.22, .42), g.uniform(0, 6.28), p[1] - .1)
    hide(fir); hide(t2); sc.render.film_transparent = True
elif layer in ("chuva_longe", "chuva_perto"):
    # cedros altos na chuva: so' luz do ceu, tronco escuro molhado, musgo, samambaia e ar branco entre eles
    far = layer == "chuva_longe"; l.data.energy = 8.5; l.data.color = (.88, .97, 1.); l.data.angle = .5; l.rotation_euler = Vector((-.95, .05, .60)).to_track_quat("Z", "Y").to_euler(); nt.links.remove(nt.nodes["Background"].inputs[0].links[0]); nt.nodes["Background"].inputs[0].default_value = (.80, .92, 1., 1); nt.nodes["Background"].inputs[1].default_value = .62; haze.__defaults__ = ((.60, .72, .70), (.50, .62, .61)); kh = .0070 if far else .004; LOW = (.0, 5., 2.2) if far else None
    bark = skin("casca", "japanese_cedar_bark", 1.6 if not far else 2.4, kh, (.040, .066, .018), low=2.6 if far else 2.0, val=.85)
    def trunk(i, x, z, R, H=26., seg=60, ny=130):
        q = np.random.default_rng(500 + i); y = np.linspace(-.4, H, ny); th = np.linspace(0, 6.2832, seg, endpoint=False); fl = 1 + .50 * np.exp(-np.maximum(y, 0) / (R * .9)); rt = 1 + .42 * np.exp(-np.maximum(y, 0) / (R * .9))[:, None] * np.cos(th * q.integers(4, 7) + q.uniform(0, 6))[None]; ru = (lambda a: a / a.std())(gf(q.normal(size=(ny, seg)), (9 if far else 26, 1.1 if far else 1.5), mode=("nearest", "wrap")))
        r = R * (1 - .62 * np.maximum(y, 0) / H)[:, None] * fl[:, None] * rt * (1 + (.034 if far else .040) * ru); bx = np.interp(y, np.linspace(0, H, 6), np.cumsum(q.normal(0, .10, 6))); P = np.stack([x + bx[:, None] + r * np.cos(th), np.repeat(y[:, None], seg, 1), z + r * np.sin(th)], -1).reshape(-1, 3); a = np.arange((ny - 1) * seg).reshape(ny - 1, seg); b_ = np.roll(a, -1, 1); o = obj("cedro%d" % i, P, np.stack([a, a + seg, b_ + seg, b_], -1).reshape(-1, 4).tolist()); o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons)); o.data.materials.append(bark)
    hill = lambda X, Z, n=None: np.maximum(0, (-Z - 24) * .085) * (1 + .5 * np.sin(X * .045 + 1.) + .3 * np.sin(X * .13)) - .2
    fern = model("fern_02", None, kh); sh = model("shrub_03", None, kh)
    if far:
        fir = model("fir_tree_01", ((.008, .015, .009), (.050, .085, .038)), kh); terrain("morro", -150, 150, -26, -125, lambda X, Z, n: hill(X, Z) + .16 * noise(n, ((1.5, 1.),), 3), 420, 160, plain("morro", (.030, .042, .016), var=.5, sc_=.6, k=kh)); turf(((.045, .085, .026), (.065, .110, .034), (.035, .062, .020)), hill, 24000, .55, 24, (.3, .9), kh)
        for i in range(170):  # poucos perto, nitidos; os de tras viram silhueta no branco
            z = -(26 + 92 * g.random() ** .80); x = g.uniform(-1.25, 1.25) * (8.6 - z)
            if abs(x / (8.6 - z) + .06) < .15 and z > -64: continue
            near_ = z > -48; trunk(i, x, z, g.uniform(.30, .95), 32., 44 if near_ else 26, 300 if near_ else 70)
        # portal velho no fim da trilha
        vm = plain("portal", (.105, .034, .022), var=.5, sc_=1.2, k=kh); st_ = plain("base", (.05, .055, .042), k=kh); gx, gz = -4.2, -54.
        def bar(a, b, r, mat, n=12):
            a, b = np.array(a, float), np.array(b, float); T = (b - a) / np.linalg.norm(b - a); u = np.cross(T, [0, 0, 1.]); u /= np.linalg.norm(u); v = np.cross(T, u); P = [e + (u * math.cos(t) + v * math.sin(t)) * r for e in (a, b) for t in np.linspace(0, 6.2832, n, endpoint=False)]; o = obj("bar", np.array(P), [(j, (j + 1) % n, n + (j + 1) % n, n + j) for j in range(n)] + [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]); o.data.materials.append(mat)
        y0 = float(hill(np.array(gx), np.array(gz)))
        for q in (-1, 1): bar((gx + q * 2.35, y0 - .4, gz), (gx + q * 2.12, y0 + 5.4, gz), .24, vm); bar((gx + q * 2.37, y0 - .5, gz), (gx + q * 2.34, y0 + .5, gz), .34, st_)
        bar((gx - 2.9, y0 + 4.25, gz), (gx + 2.9, y0 + 4.25, gz), .19, vm); bar((gx, y0 + 4.3, gz), (gx, y0 + 5.3, gz), .17, vm)
        for q in (-1, 1): bar((gx, y0 + 5.42, gz), (gx + q * 3.5, y0 + 5.68, gz), .24, vm); bar((gx, y0 + 5.72, gz), (gx + q * 3.7, y0 + 6.02, gz), .20, st_)
        for i in range(420):
            z = -(24.5 + 40 * g.random() ** 1.3); x = g.uniform(-1.25, 1.25) * (8.6 - z); o_ = fern if g.random() < .8 else sh; stand(o_[g.integers(len(o_))], g.uniform(1.6, 3.4), x, z, float(hill(np.array(x), np.array(z))) - .1, g.uniform(0, 6.28))
        for i in range(120):
            z = -(44 + 72 * g.random()); x = g.uniform(-1.25, 1.25) * (8.6 - z)
            if abs(x / (8.6 - z) + .06) < .12: continue
            stand(fir[g.integers(len(fir))], g.uniform(.35, 1.5), x, z, float(hill(np.array(x), np.array(z))) - .2, g.uniform(0, 6.28))
        hide(fir)
    else:
        for i, (x, z, R) in enumerate(((-8.8, -10.2, .60), (-12.6, -12.6, .42), (-14.8, -11.6, .85), (8.6, -11.6, .40), (11.2, -10.4, .74), (17.0, -13., .60))): trunk(200 + i, x, z, R, 30., 160, 520)
        for x0, x1 in ((-20, -7.2), (7.6, 20)):
            for i in range(230):
                x = g.uniform(x0, x1); z = g.uniform(-12.5, -9.6); q_ = fern if g.random() < .85 else sh; o = q_[g.integers(len(q_))]; stand(o, g.uniform(1.3, 2.9), x, z, -.18, g.uniform(0, 6.28))
    hide(fern); hide(sh); sc.render.film_transparent = True
else:
    mp = model("tree_small_02", ((.045, .007, .004), (.72, .19, .06)), .006); rk = model("rock_moss_set_01", None, .006); bl = model("namaqualand_boulder_02", None, .006); ln = model("wooden_lantern_01", None, .006)
    put(mp, 6.6, -9.0, 1.45, .6); put(mp, 9.4, -11.5, 1.25, 2.4); put(mp, -11.5, -13.5, 1.35, 4.0)
    put(bl, -5.4, -8.2, 1.15, .5, -.12); put(bl, -7.4, -9.4, 1.8, 2.3, -.25); put(bl, 4.6, -8.0, .8, 3.9, -.10); put(bl, 8.0, -9.6, 1.5, 1.2, -.2)
    # portal de madeira velha, sem telhado
    wood = scan("madeira", "rough_wood", .8, .006); wood_h = scan("viga", "rough_wood", .8, .006, True)
    def beam(a, b, r0, r1, sq=False):
        a, b = np.array(a, float), np.array(b, float); T = (b - a) / np.linalg.norm(b - a); u = np.cross(T, [0, 0, 1.] if abs(T[2]) < .9 else [1., 0, 0]); u /= np.linalg.norm(u); v = np.cross(T, u); n = 4 if sq else 18; L = 14; P = []
        for i in range(L):
            t = i / (L - 1); r = r0 + (r1 - r0) * t
            for j in range(n): q = 2 * math.pi * (j + .5 * sq) / n; P.append(a + (b - a) * t + (u * math.cos(q) + v * math.sin(q)) * r * (1 + g.normal(0, .02)))
        Q = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(L - 1) for j in range(n)] + [tuple(range(n)), tuple((L - 1) * n + j for j in range(n))]; o = obj("viga", np.array(P), Q); o.data.materials.append(wood_h if sq and abs(T[0]) > .5 else wood)
        if not sq: o.data.polygons.foreach_set("use_smooth", [True] * len(Q))
    gx, gz = -2.9, -10.5
    for s in (-1, 1): beam((gx + s * 1.75, -.2, gz), (gx + s * 1.62, 3.9, gz), .17, .145)
    beam((gx - 2.35, 3.25, gz), (gx + 2.35, 3.25, gz), .15, .15, True); beam((gx - 2.75, 3.98, gz), (gx, 3.88, gz), .19, .17, True); beam((gx, 3.88, gz), (gx + 2.75, 3.98, gz), .17, .19, True); beam((gx, 3.25, gz), (gx, 3.95, gz), .11, .11, True)
    for s in (-1, 1): put(ln, gx + s * 1.2, gz + .05, 1.15, .3 * s, 2.52)
    for s in (mp, rk, bl, ln): hide(s)
    sc.render.film_transparent = True
r = sc.render; r.engine = "CYCLES"; r.resolution_x, r.resolution_y = W, H; r.use_border = layer != "fundo"; r.border_min_x, r.border_max_x, r.border_min_y, r.border_max_y = 0, 1, 0 if layer.startswith("ponte") else .36, 1; sc.cycles.samples = SPP; sc.cycles.use_denoising = True; sc.cycles.denoiser = "OPENIMAGEDENOISE"; sc.cycles.max_bounces = 5; sc.cycles.transparent_max_bounces = 24; sc.cycles.sample_clamp_indirect = 4; r.threads_mode = "AUTO"
r.image_settings.file_format = "OPEN_EXR"; r.image_settings.color_mode = "RGBA"; r.image_settings.color_depth = "16"; sc.view_settings.view_transform = "Raw"; r.filepath = OUT + ".exr"; bpy.ops.render.render(write_still=True)
im = bpy.data.images.load(OUT + ".exr"); a = np.zeros(W * H * 4, np.float32); im.pixels.foreach_get(a); a = a.reshape(H, W, 4)[::-1]; al = np.clip(a[..., 3], 0, 1); c = a[..., :3] / np.maximum(al, 1e-3)[..., None] if layer != "fundo" else a[..., :3]
c = np.clip(c / 4, 0, 1); s = np.where(c <= .0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - .055) * 255
if layer == "fundo": Image.fromarray((s + g.random(s.shape)).clip(0, 255).astype(np.uint8)).save(OUT, quality=93)
else:
    f = s.copy(); on = (al > .02).astype(float)
    for q in (2, 6, 18): w_ = gf(on, q); fb = np.stack([gf(s[..., i] * on, q) for i in range(3)], -1) / np.maximum(w_, 1e-4)[..., None]; f = np.where((on < .5)[..., None] & (w_ > .003)[..., None], fb, f); s = f; on = np.maximum(on, (w_ > .003))
    Image.fromarray(np.dstack([f, al * 255]).clip(0, 255).astype(np.uint8), "RGBA").save(OUT, quality=92, exact=True)
os.remove(OUT + ".exr"); print("ok", layer, W, H)
