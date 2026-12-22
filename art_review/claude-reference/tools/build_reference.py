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
card('ref_far_wood',range(34,130,2),48,-29,-1.5,.006,(7015,2260),color='#777582')

# Foreground trees have rooted pivots. Each is an independently editable object.
for name,ids,depth,x,z,scale,origin,amp in [
    ('ref_cypress_right',[320,322],-1,4.4,-1.5,.0028,(13300,0),.009),
    ('ref_cypress_outer',[312,314],2,7,-1.5,.0028,(14100,0),.007),
    ('ref_tree_left',range(450,472,2),4,-5.9,-1.5,.0026,(7900,0),.012),
]:
    root = pivot(name+'_root',(x,depth,z))
    card(name,ids,0,0,0,scale,origin,parent=root)
    sway(root,amp*3.1,(x+6)*.075)

# Keep the root planted. Flower clusters inherit the branch's motion.
S=.00265
OX, OY = 7085, 5000
TX,TZ,DEPTH=-6.6,10.3,-3
branch=pivot('ref_branch_root',(-6.55,DEPTH,-1.5))
card('ref_sakura_trunk',[472],0,TX+6.55,TZ+1.5,S,(OX,OY),parent=branch)
sway(branch,.016)
blossoms = list(range(474,566,2)) + list(range(628,728,2))
def cluster(n):
    xs=[p[0] for loop in SHAPES['path'+str(n)]['loops'] for p in loop]
    return math.floor((sum(xs)/len(xs)-7000)/635)

for k in sorted(set(map(cluster, blossoms))):
    ids = [n for n in blossoms if cluster(n)==k]
    if not ids:
        continue
    points=[p for n in ids for loop in SHAPES['path'+str(n)]['loops'] for p in loop]
    cx=sum(p[0] for p in points)/len(points)
    cy=sum(p[1] for p in points)/len(points)-65
    root=pivot('ref_blossom_joint_'+str(k+2),((cx-OX)*S+TX+6.55,-.10,(cy-OY)*S+TZ+1.5))
    root.parent=branch
    card('ref_sakura_flowers_'+str(k),ids,0,0,0,S,(cx,cy),parent=root,color=['#E5BDC9','#EDCAD4','#F3D7DD'][k%3])
    sway(root,.061,.18+.08*k,2+k%3)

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

# Receding ridges use the same projected horizon. The game advances their
# parent transforms more slowly than the foreground as the player climbs.
def cutout(name, depth, outline, inks):
    shapes = []
    for line, color, offset in zip(outline, inks, range(len(inks))):
        points = [Vector((x, depth-offset*.05, z)) for x,z in line]
        for tri in tessellate_polygon([points]):
            shapes.append((color, [tuple(points[i] if isinstance(i,int) else i) for i in tri]))
    meadow(name, shapes, None)

for k,depth in enumerate([138,106,82]):
    line = []
    for j in range(321):
        x = j-160
        z = -7 - 5*k + 4*math.sin(x*.17+k*2) + 1.6*math.cos(.41*x-k)
        z += 1.2*math.cos(.73*x+k)+rng.uniform(-.45,.45)
        line.append((x,z))
    line.extend([(160,-115),(-160,-115)])
    cutout('ridge_'+str(k),depth,[line],['#858795'])

# A fluted summit with light and shadow cut into its snow line.
profile = [(-97,-55),(-59,-39),(-37,-28),(-20,-16),(-11,-7),(-5,0),
           (5,.3),(12,-7),(19,-14),(37,-27),(57,-38),(97,-54),(97,-125),(-97,-125)]
snow = [(-22,-17),(-11,-7),(-5,0),(5,.3),(12,-7),(19,-14),(24,-18),
        (11,-11),(15,-17),(6,-10),(4,-12),(2,-6),(-2,-11),(-3,-8),(-12,-19),(-9,-12)]
outlines = [profile]
inks = ['#657ABC']
for i in [-5,-3,-1,1,3,5]:
    outlines.append([(i,-1),(i*7-4,-35),(i*6,-34),(i*2,-9)])
    inks.append('#8196C2' if i>0 else '#495B91')
outlines.extend([snow,[(-22,-17),(-11,-7),(-5,0),(0,0),(-12,-19),(-9,-12)]])
inks.extend(['#FFEACC','#C0C9ED'])
cutout('summit',206,outlines,inks)

scene=bpy.context.scene
scene.frame_start=1
scene.frame_end=721
scene.render.fps=60
scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'zen_reference.blend'))
bpy.ops.export_scene.gltf(filepath=str(ROOT.parents[1]/'assets/skins/zen/reference/zen_scene.glb'),export_format='GLB',export_animations=True,export_frame_range=True,export_force_sampling=True,export_frame_step=3)
print('SCENE_SAVED',len(bpy.data.objects),'objects',len(materials),'colors')
