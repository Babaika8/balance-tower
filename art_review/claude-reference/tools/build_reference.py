"""Author an editable layered Blender scene from the supplied SVG shapes."""
import bpy
import json
import math
import random
from pathlib import Path
from mathutils import Vector
from mathutils.geometry import tessellate_polygon

ROOT = Path(__file__).resolve().parents[1]
SHAPES = json.loads((ROOT / 'tools/reference_shapes.json').read_text())
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(ROOT / 'web/assets/zen_base.glb'))
materials = {}


def material(color):
    if color in materials:
        return materials[color]
    rgb = [int(color[i:i+2], 16) / 255 for i in (1, 3, 5)]
    linear = [c / 12.92 if c <= .04045 else ((c + .055) / 1.055)**2.4 for c in rgb]
    mat = bpy.data.materials.new('ink_' + color[1:])
    mat.diffuse_color = (*linear, 1)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    nodes.clear()
    out = nodes.new('ShaderNodeOutputMaterial')
    emission = nodes.new('ShaderNodeEmission')
    emission.inputs['Color'].default_value = (*linear, 1)
    mat.node_tree.links.new(emission.outputs[0], out.inputs['Surface'])
    materials[color] = mat
    return mat


def geometry(name, paths, transform, parent=None, override=None):
    vertices, faces, colors = [], [], []
    palette = []
    for order, ident in enumerate(paths):
        item = SHAPES['path' + str(ident)]
        color = override or item['color']
        if color not in palette:
            palette.append(color)
        for loop in item['loops']:
            points = [Vector(transform(x, y, order)) for x, y in loop]
            for triangle in tessellate_polygon([points]):
                start = len(vertices)
                vertices.extend(tuple(points[v] if isinstance(v, int) else v) for v in triangle)
                faces.append((start, start+1, start+2))
                colors.append(palette.index(color))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    for color in palette:
        mesh.materials.append(material(color))
    for polygon, color in zip(mesh.polygons, colors):
        polygon.material_index = color
    if parent:
        obj.parent = parent
    return obj


def card(name, ids, depth, x, z, scale, origin, parent=None, color=None):
    return geometry(name, ids, lambda a,b,i: ((a-origin[0])*scale+x, depth-i*.003, (b-origin[1])*scale+z), parent, color)


def pivot(name, location):
    obj = bpy.data.objects.new(name, None)
    obj.location = location
    bpy.context.collection.objects.link(obj)
    return obj


def sway(obj, amplitude, delay=0, response=1):
    # A gust crosses the clearing; flexible tips follow the main branches.
    for frame in range(1, 722, 6):
        t = ((frame-1)/60 - delay) * math.tau/12
        wind = .62*math.sin(2*t) + .28*math.sin(3*t-.6) + .14*math.sin(7*t+1)
        obj.rotation_euler.y = amplitude * (wind + .15*math.sin((8+response)*t))
        obj.keyframe_insert(data_path='rotation_euler', frame=frame)


# Same transforms and depths as Claude's scene. Only the mountain contours change.
for name, ident in [('mtn_far',26), ('mtn_near',28)]:
    old = bpy.data.objects.get(name)
    if old:
        coords = [v.co for v in old.data.vertices]
        lo = [min(v[i] for v in coords) for i in range(3)]
        hi = [max(v[i] for v in coords) for i in range(3)]
        points = [p for loop in SHAPES['path'+str(ident)]['loops'] for p in loop]
        sx0, sx1 = min(p[0] for p in points), max(p[0] for p in points)
        sy0, sy1 = min(p[1] for p in points), max(p[1] for p in points)
        vertical = 1 if hi[1]-lo[1] > hi[2]-lo[2] else 2
        def remap(x,y,i):
            point = [(lo[j]+hi[j])/2 for j in range(3)]
            point[0] = lo[0]+(x-sx0)/(sx1-sx0)*(hi[0]-lo[0])
            if x-sx0 < 1:
                point[0] -= 180
            if sx1-x < 1:
                point[0] += 180
            point[vertical] = lo[vertical]+(y-sy0)/(sy1-sy0)*(hi[vertical]-lo[vertical])
            return point
        replacement = geometry('temporary', [ident], remap)
        old.data = replacement.data
        bpy.data.objects.remove(replacement, do_unlink=True)

# Architecture occupies a side bank, not the central stone lane.
card('ref_pagoda',range(170,312,2),32,-3.9,-1.48,.0027,(9450,1703))
card('ref_shoji_lower',[258,260,262,264],31.74,-3.9,-1.48,.0027,(9450,1703),color='#81534C')
card('ref_shoji_upper',[208,210,212],31.74,-3.9,-1.48,.0027,(9450,1703),color='#A66850')
forest_ink = '#777582'
card('ref_far_wood',range(34,130,2),48,-29,-1.5,.006,(7015,2260),color=forest_ink)

# Foreground trees have rooted pivots. Each is an independently editable object.
for name,ids,depth,x,z,scale,origin,amp in [
    ('ref_cypress_right',[320,322],-1,4.4,-1.5,.0028,(13300,0),.009),
    ('ref_cypress_outer',[312,314],2,7,-1.5,.0028,(14100,0),.007),
    ('ref_tree_left',range(450,472,2),4,-5.9,-1.5,.0026,(7900,0),.012),
]:
    root = pivot(name+'_root',(x,depth,z))
    card(name,ids,0,0,0,scale,origin,parent=root)
    sway(root,amp*3.1,(x+6)*.075)

# Rounded study 3, in the 390 x 844 portrait composition at three stones.
# Place the drawing on the existing foreground plane, not on the screen.
branch = pivot('ref_branch_root', (-6.55, -3, -1.5))
sway(branch, .013)


def on_branch(x, y, depth=0):
    return ((x-195)*.0185+6.55, depth, (422-y)*.01855+5.15)


# Tapered forks; continue down to the planted trunk on wide displays.
forks = [
    [(-156, 700, 55), (-119, 388, 46), (-99, 164, 32), (-93, 42, 16)],
    [(-102, 205, 24), (-174, 116, 15), (-242, 123, 10), (-330, 69, 3)],
    [(-180, 118, 8), (-198, 59, 5), (-163, 28, 2)],
    [(-100, 147, 6), (-141, 65, 3), (-122, 38, 1)],
    [(-247, 118, 5), (-264, 158, 3), (-307, 158, 1)],
    [(-113, 281, 33), (-26, 218, 25), (53, 173, 17), (133, 173, 12),
     (184, 126, 8), (239, 123, 5), (290, 82, 1)],
    [(48, 174, 11), (55, 123, 9), (100, 91, 2)],
    [(-10, 210, 14), (44, 238, 9), (109, 225, 4), (129, 204, 2)],
    [(138, 168, 7), (174, 181, 4), (199, 177, 1)],
    [(-102, 198, 12), (-49, 141, 9), (20, 131, 6), (49, 101, 2)],
    [(62, 174, 2), (60, 152, 2), (84, 138, 2), (81, 114, 1)],
    [(185, 128, 3), (207, 142, 2), (231, 122, 1)],
]
trunk = []
for fork in forks:
    left, right = [], []
    for i, (x, y, width) in enumerate(fork):
        a, b = fork[max(i-1, 0)], fork[min(i+1, len(fork)-1)]
        dx, dy = b[0]-a[0], b[1]-a[1]
        radius = width / (2*math.hypot(dx, dy))
        left.append((x-dy*radius, y+dx*radius))
        right.append((x+dy*radius, y-dx*radius))
    trunk.append(left + right[::-1])
SHAPES['path_sakura'] = {'loops': trunk, 'color': SHAPES['path472']['color']}
geometry('ref_sakura_trunk', ['_sakura'], lambda x,y,i: on_branch(x, y), branch)

# Reuse intact circular sprays from the supplied vector, each on one wind joint.
# Center, width, original SVG paths. Local SVG coordinates point upwards.
sprays = [
    (-85, 49, 66, [558, 560, 562, 564]),
    (-41, 136, 60, [478, 494, 514]),
    (26, 115, 98, [526, 528, 530, 532, 534, 536, 538, 540]),
    (95, 98, 65, [474, 486, 502, 520]),
    (165, 121, 76, [542, 544, 546, 548, 550, 552, 554, 556]),
    (242, 87, 94, [674, 676, 678, 680, 682, 684]),
    (307, 90, 67, [482, 488, 496, 498, 508, 510]),
    (198, 172, 49, [628, 630, 632]),
    (124, 208, 68, [634, 636, 638, 640, 642, 644, 646, 648]),
    (8, 226, 82, [650, 652, 654, 656, 658, 660]),
    (-155, 44, 111, [674, 676, 678, 680, 682, 684]),
    (-223, 112, 93, [526, 528, 530, 532, 534, 536, 538, 540]),
    (-319, 65, 113, [650, 652, 654, 656, 658, 660]),
    (-296, 158, 58, [474, 486, 502, 520]),
]
for k, (x, y, width, ids) in enumerate(sprays):
    xs, ys = zip(*(p for n in ids for loop in SHAPES['path'+str(n)]['loops'] for p in loop))
    center = ((min(xs)+max(xs))/2, (min(ys)+max(ys))/2)
    root = pivot('ref_blossom_joint_'+str(k+2), on_branch(x, y, -.08-k*.005))
    root.parent = branch
    card('ref_sakura_flowers_'+str(k), ids, 0, 0, 0, .0185*width/(max(xs)-min(xs)), center, parent=root)
    sway(root, .061, .18+.08*k, 2+k%3)

# Small groups of tapered blades share a pivot at soil height, never the sky.
rng=random.Random(174)
def meadow(name, polygons, parent):
    vertices, faces, palette, indices=[],[],[],[]
    for color,points in polygons:
        if color not in palette:
            palette.append(color)
        indices.append(palette.index(color))
        faces.append(tuple(range(len(vertices),len(vertices)+len(points))))
        vertices.extend(points)
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent=parent
    for color in palette:
        mesh.materials.append(material(color))
    for poly,index in zip(mesh.polygons,indices):
        poly.material_index=index

# Bridge the right saddle in world space, just above the meadow. Both
# ends overlap the silhouettes so the camera cannot see under the firs.
meadow('ref_wood_floor', [(forest_ink, [
    (2, 48, -1.42), (12, 48, -1.42), (12, 40.3, -1.42), (2, 40.3, -1.42)
])], None)

for k in range(6):
    blades,spots=[],[]
    center=(k-2.5)*2.1
    root=pivot('ref_meadow_root_'+str(k),(center,0,-1.49))
    for _ in range(32):
        x,y=rng.uniform(-1.04,1.04),rng.uniform(-22,8)
        if abs(x+center)<1.9 and y>-6:
            continue
        h=rng.uniform(.09,.26)
        for i in range(-2,3):
            tip=h*rng.uniform(.6,1.3)*(1-.16*abs(i))
            u=x+i*h*.15
            c=rng.choice(['#739987','#699381','#A8C393','#BDD09C'])
            blades.append((c,[(u-h*.11,y,0),(u+h*.11,y,0),(u+i*.24*h+.045,y,tip)]))
        if rng.random()<.42:
            u=x+.04
            blades.append(('#FFE6BE',[(u-.035,y-.02,h),(u,y-.02,h+.052),(u+.035,y-.02,h),(u,y-.02,h-.052)]))
        r=h*rng.uniform(.8,2.4)
        spots.append((rng.choice(['#82A594','#9EBBA4']),[(x+center+math.cos(a)*r,y+math.sin(a)*r*.58,-1.488) for a in [i*math.tau/9 for i in range(9)]]))
    meadow('ref_grass_'+str(k),blades,root)
    meadow('ref_lawn_'+str(k),spots,None)
    sway(root,.235,k*.16,3)

scene=bpy.context.scene
scene.frame_start=1
scene.frame_end=721
scene.render.fps=60
scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'zen_reference.blend'))
bpy.ops.export_scene.gltf(filepath=str(ROOT.parents[1]/'assets/skins/zen/reference/zen_scene.glb'),export_format='GLB',export_animations=True,export_frame_range=True,export_force_sampling=True,export_frame_step=3)
print('SCENE_SAVED',len(bpy.data.objects),'objects',len(materials),'colors')
