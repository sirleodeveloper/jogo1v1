"""Fundo fotorrealista do campo: python backdrop.py camada saida.webp [escala] [amostras]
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

HAZE = {}
def haze(mat, k, far=(.76, .67, .58), away=(.50, .56, .64)):
    """ar entre a camera e o objeto; mais dourado para o lado do sol"""
    n = mat.node_tree; o = [x for x in n.nodes if x.type == "OUTPUT_MATERIAL"][0]; s = o.inputs[0].links[0].from_socket
    cd = n.nodes.new("ShaderNodeCameraData"); f = n.nodes.new("ShaderNodeMath"); f.operation = "MULTIPLY"; f.inputs[1].default_value = -k; n.links.new(cd.outputs["View Distance"], f.inputs[0]); ex = n.nodes.new("ShaderNodeMath"); ex.operation = "EXPONENT"; n.links.new(f.outputs[0], ex.inputs[0])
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


def model(name, leaf=None, k=.006):
    """traz um modelo do Poly Haven; leaf = (matiz, saturacao, valor) das folhas"""
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=glob.glob(D + "/mod/%s/*.gltf" % name)[0]); new = [o for o in bpy.data.objects if o not in old and o.type == "MESH"]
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
    tuft = []
    for v in range(3):
        P, Q = [], []
        for i in range(70):
            a = g.uniform(0, 6.28); r0 = g.uniform(0, .55); h = g.uniform(.35, .95); w = .035; d = np.array([math.cos(a), 0, math.sin(a)]); t = np.array([-d[2], 0, d[0]]); b = d * r0; k_ = len(P); lean = g.uniform(.1, .5)
            P += [b - t * w, b + t * w, b + d * lean * .35 + [0, h * .6, 0] + t * w * .7, b + d * lean * .35 + [0, h * .6, 0] - t * w * .7, b + d * lean + [0, h, 0]]; Q += [(k_, k_ + 1, k_ + 2, k_ + 3), (k_ + 3, k_ + 2, k_ + 4)]
        o = obj("tufo%d" % v, np.array(P), Q); o.data.materials.append(plain("palha%d" % v, ((.30, .225, .115), (.25, .20, .095), (.20, .185, .085))[v], var=.4, sc_=.25, k=.0034)); tuft.append(o)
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
r = sc.render; r.engine = "CYCLES"; r.resolution_x, r.resolution_y = W, H; r.use_border = layer != "fundo"; r.border_min_x, r.border_max_x, r.border_min_y, r.border_max_y = 0, 1, .36, 1; sc.cycles.samples = SPP; sc.cycles.use_denoising = True; sc.cycles.denoiser = "OPENIMAGEDENOISE"; sc.cycles.max_bounces = 5; sc.cycles.transparent_max_bounces = 24; sc.cycles.sample_clamp_indirect = 4; r.threads_mode = "AUTO"
r.image_settings.file_format = "OPEN_EXR"; r.image_settings.color_mode = "RGBA"; r.image_settings.color_depth = "16"; sc.view_settings.view_transform = "Raw"; r.filepath = OUT + ".exr"; bpy.ops.render.render(write_still=True)
im = bpy.data.images.load(OUT + ".exr"); a = np.zeros(W * H * 4, np.float32); im.pixels.foreach_get(a); a = a.reshape(H, W, 4)[::-1]; al = np.clip(a[..., 3], 0, 1); c = a[..., :3] / np.maximum(al, 1e-3)[..., None] if layer != "fundo" else a[..., :3]
c = np.clip(c / 4, 0, 1); s = np.where(c <= .0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - .055) * 255
if layer == "fundo": Image.fromarray((s + g.random(s.shape)).clip(0, 255).astype(np.uint8)).save(OUT, quality=93)
else:
    f = s.copy(); on = (al > .02).astype(float)
    for q in (2, 6, 18): w_ = gf(on, q); fb = np.stack([gf(s[..., i] * on, q) for i in range(3)], -1) / np.maximum(w_, 1e-4)[..., None]; f = np.where((on < .5)[..., None] & (w_ > .003)[..., None], fb, f); s = f; on = np.maximum(on, (w_ > .003))
    Image.fromarray(np.dstack([f, al * 255]).clip(0, 255).astype(np.uint8), "RGBA").save(OUT, quality=92, exact=True)
os.remove(OUT + ".exr"); print("ok", layer, W, H)
