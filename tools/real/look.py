"""olhar rapido no Blender: python look.py saida.png peca.pkl:cor ... [-- corpo.pkl]"""
import sys, os, pickle, math
import numpy as np, bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cloth import *


def shot(path, parts, views=((25, 1.0, 2.9),), w=560, h=900, spp=24, lens=50, aim=.92):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"; sc.cycles.samples = spp; sc.cycles.use_denoising = False; sc.render.resolution_x = w; sc.render.resolution_y = h; sc.view_settings.view_transform = "AgX"
    for n, P, F, col, ro in parts:
        o = obj(n, P, F)
        for p in o.data.polygons: p.use_smooth = True
        m = bpy.data.materials.new(n); m.use_nodes = True; bs = m.node_tree.nodes["Principled BSDF"]; bs.inputs["Base Color"].default_value = (*col, 1); bs.inputs["Roughness"].default_value = ro; o.data.materials.append(m)
    wd = bpy.data.worlds.new("w"); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes["Background"].inputs[0].default_value = (.5, .55, .62, 1); wd.node_tree.nodes["Background"].inputs[1].default_value = .5
    l = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN")); l.data.energy = 3.2; l.data.angle = .05; l.rotation_euler = (math.radians(50), 0, math.radians(-55)); sc.collection.objects.link(l)
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = lens; ims = []
    from mathutils import Vector
    from PIL import Image
    for i, (yaw, hh, d) in enumerate(views):
        a = math.radians(yaw); p = Vector((math.sin(a) * d, -math.cos(a) * d, hh)); cam.location = p
        cam.rotation_euler = (Vector((0, 0, aim)) - p).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = path + "_%d.png" % i; bpy.ops.render.render(write_still=True); ims.append(Image.open(sc.render.filepath).convert("RGB"))
    s = Image.new("RGB", (w * len(ims), h))
    for i, m in enumerate(ims): s.paste(m, (w * i, 0))
    s.save(path)


if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True); parts = []
    b = pickle.load(open(sys.argv[2], "rb")); BQ = [tuple(v for v, _ in q) for q in b["quads"]["body"]]; parts.append(("corpo", b["V"], BQ, (.55, .36, .26), .5))
    pal = [(.05, .07, .11), (.13, .11, .09), (.4, .36, .3), (.3, .05, .04)]
    for i, a in enumerate(sys.argv[3:]):
        P, F = pickle.load(open(a, "rb")); parts.append((a, P, F, pal[i % 4], .8))
    shot(sys.argv[1], parts, ((20, 1.0, 3.0), (110, 1.0, 3.0), (200, 1.0, 3.0)))
