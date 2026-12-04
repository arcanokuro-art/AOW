"""Genera el modelo original de prueba con Blender 4.3.
Blender usa Z vertical y el personaje mira hacia +Y. glTF lo convierte a Y vertical y -Z.
Ejecutar: blender -b -t 3 -P arte/crear_aventurero.py
"""
import math
import os
from pathlib import Path

import bpy
from mathutils import Vector

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
scene = bpy.context.scene


def material(nombre, color, metal=0.0):
    rgb = bytes.fromhex(color)
    rgb = tuple(v / 255 for v in rgb)
    linear = tuple(v / 12.92 if v < 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in rgb)
    result = bpy.data.materials.new(nombre)
    result.diffuse_color = (*linear, 1)
    result.use_nodes = True
    pbr = result.node_tree.nodes.get("Principled BSDF")
    pbr.inputs["Base Color"].default_value = (*linear, 1)
    pbr.inputs["Roughness"].default_value = 0.83
    pbr.inputs["Metallic"].default_value = metal
    return result


lienzo = material("Gabardina azul petróleo", "263e59")
tela = material("Pliegues azul pizarra", "35536b")
bordes = material("Forro índigo", "182939")
pantalon = material("Pantalón carbón", "303946")
cuero = material("Cuero curtido", "583e36")
cuero_luz = material("Cuero claro", "90634a")
metal = material("Bronce envejecido", "bd9052", 0.23)
bufanda = material("Pañuelo bermellón", "a84d56")
bufanda_sombra = material("Pliegues del pañuelo", "783b50")
piel = material("Piel", "dba185")
piel_sombra = material("Rubor", "bc7c71")
cabello = material("Pelo castaño oscuro", "2b252f")
mecha = material("Luces castañas", "49333b")
ojo = material("Marfil de los ojos", "eee0ce")
iris = material("Iris pardo", "68444a")
linea = material("Pestañas y cejas", "301f2a")
luz = material("Reflejo", "fef8e9")


def ancla(nombre, padre=None, pos=(0, 0, 0)):
    obj = bpy.data.objects.new(nombre, None)
    scene.collection.objects.link(obj)
    obj.parent = padre
    obj.location = pos
    return obj


def malla(nombre, padre, vertices, caras, acabado, suavizar=True):
    data = bpy.data.meshes.new(nombre)
    data.from_pydata(vertices, [], caras)
    data.update()
    obj = bpy.data.objects.new(nombre, data)
    scene.collection.objects.link(obj)
    obj.parent = padre
    obj.data.materials.append(acabado)
    for cara in data.polygons:
        cara.use_smooth = suavizar and len(cara.vertices) == 4
    return obj


def volumen(nombre, padre, secciones, acabado, lados=24, forma=1.0):
    """Secciones: altura, centro X, centro Y, radios X e Y."""
    vertices = []
    for z, x, y, rx, ry in secciones:
        for i in range(lados):
            a = math.tau * i / lados
            c, s = math.cos(a), math.sin(a)
            vertices.append((x + rx * math.copysign(abs(c) ** forma, c),
                             y + ry * math.copysign(abs(s) ** forma, s), z))
    caras = [tuple(range(lados - 1, -1, -1))]
    for k in range(len(secciones) - 1):
        for i in range(lados):
            j = (i + 1) % lados
            a, b = k * lados + i, k * lados + j
            caras.append((a, b, b + lados, a + lados))
    caras.append(tuple(range(len(vertices) - lados, len(vertices))))
    return malla(nombre, padre, vertices, caras, acabado)


def bulbo(nombre, padre, pos, escala, acabado):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12)
    obj = bpy.context.object
    obj.name = nombre
    obj.parent = padre
    obj.location = pos
    obj.scale = escala
    obj.data.materials.append(acabado)
    for cara in obj.data.polygons:
        cara.use_smooth = True
    return obj


def placa(nombre, padre, pos, tamano, acabado, bisel=0.004):
    bpy.ops.mesh.primitive_cube_add(size=1)
    obj = bpy.context.object
    obj.name = nombre
    obj.scale = tamano
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.parent = padre
    obj.location = pos
    mod = obj.modifiers.new("Aristas redondeadas", "BEVEL")
    mod.width = bisel
    mod.segments = 2
    mod = obj.modifiers.new("Normales de superficie", "WEIGHTED_NORMAL")
    mod.keep_sharp = True
    obj.data.materials.append(acabado)
    return obj


def trazo(nombre, padre, puntos, grosor, acabado):
    curva = bpy.data.curves.new(nombre, "CURVE")
    curva.dimensions = "3D"
    curva.bevel_depth = grosor
    curva.bevel_resolution = 2
    spline = curva.splines.new("BEZIER")
    spline.bezier_points.add(len(puntos) - 1)
    for vertice, punto in zip(spline.bezier_points, puntos):
        vertice.co = punto
        vertice.handle_left_type = "AUTO"
        vertice.handle_right_type = "AUTO"
    obj = bpy.data.objects.new(nombre, curva)
    scene.collection.objects.link(obj)
    obj.parent = padre
    curva.materials.append(acabado)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    return obj


def mechon(nombre, padre, puntos, acabado):
    """Mechón con sección ovalada que sigue la dirección del peinado."""
    vertices, caras = [], []
    for i, (x, y, z, ancho, fondo) in enumerate(puntos):
        previo = Vector(puntos[max(0, i - 1)][:3])
        proximo = Vector(puntos[min(len(puntos) - 1, i + 1)][:3])
        eje = (proximo - previo).normalized()
        lateral = eje.cross(Vector((0, 1, 0))).normalized()
        profundo = eje.cross(lateral).normalized()
        for j in range(8):
            a = math.tau * j / 8
            vertices.append(Vector((x, y, z)) + lateral * (math.cos(a) * ancho)
                            + profundo * (math.sin(a) * fondo))
    for i in range(len(puntos) - 1):
        for j in range(8):
            a, b = i * 8 + j, i * 8 + (j + 1) % 8
            caras.append((a, b, b + 8, a + 8))
    caras.append(tuple(range(7, -1, -1)))
    caras.append(tuple(range(len(vertices) - 8, len(vertices))))
    return malla(nombre, padre, vertices, caras, acabado)


torso = ancla("Torso")
volumen("Gabardina entallada", torso, [
    (.79, 0, -.01, .174, .114), (.855, 0, -.008, .161, .102),
    (1.014, 0, 0, .147, .093), (1.16, 0, .003, .181, .109),
    (1.242, 0, .004, .197, .097), (1.278, 0, -.012, .152, .078),
    (1.319, 0, -.006, .068, .064),
], lienzo, forma=.79)
volumen("Cinto", torso, [(1.009, 0, 0, .151, .101), (1.056, 0, 0, .151, .103)], cuero, forma=.74)
placa("Hebilla", torso, (-.013, .109, 1.032), (.070, .025, .052), metal, .007)
placa("Centro de la hebilla", torso, (-.013, .123, 1.032), (.043, .006, .028), cuero)
for lado in [-1, 1]:
    trazo("Costura de faldón", torso, [(lado*.095,.085,.818),(lado*.107,.083,.924),(lado*.12,.071,1.001)], .005, tela)
    placa("Bolsa de cuero", torso, (lado*.13,-.06,.974), (.085,.098,.125), cuero, .014)
    placa("Cierre de bolsa", torso, (lado*.13,-.113,.99), (.087,.03,.035), cuero_luz)
trazo("Solapa", torso, [(-.060,.089,1.273),(-.032,.115,1.19),(.019,.116,1.153),(.035,.104,1.064)], .013, tela)
for z in [1.083, 1.126, 1.172]:
    bulbo("Broche", torso, (.037,.119,z), (.007,.003,.007), metal)
volumen("Pañuelo de cuello", torso, [
    (1.267,0,.009,.085,.073),(1.299,0,.01,.09,.079),(1.335,0,.009,.073,.064),(1.374,0,.006,.056,.058)
], bufanda, forma=.83)
mechon("Caída del pañuelo", torso, [
    (-.05,.098,1.314,.039,.015),(-.06,.115,1.252,.033,.013),(-.085,.109,1.197,.029,.008),
    (-.083,.111,1.168,.003,.004)
], bufanda_sombra)
bulbo("Morral", torso, (.009,-.126,1.126), (.104,.077,.15), cuero)
placa("Tapa de morral", torso, (.009,-.186,1.2), (.188,.042,.108), cuero_luz, .021)
trazo("Correa diagonal", torso, [(.128,.074,1.253),(.073,.116,1.178),(-.012,.118,1.097),(-.091,.098,1.03)], .015, cuero_luz)

volumen("Cuello", torso, [(1.332,0,0,.045,.043),(1.428,0,.008,.045,.038)], piel)
volumen("Rostro masculino", torso, [
    (1.368,0,.030,.028,.032),(1.387,0,.025,.052,.042),(1.416,0,.011,.078,.066),
    (1.462,0,.006,.093,.077),(1.508,0,.004,.099,.080),(1.553,0,-.003,.095,.080),
    (1.599,0,-.006,.081,.068),(1.620,0,-.010,.051,.049)
], piel, lados=32)
mechon("Perfil nasal", torso, [(0,.078,1.514,.010,.009),(0,.09,1.477,.014,.012),(0,.085,1.47,.011,.009)], piel)
trazo("Boca", torso, [(-.027,.060,1.441),(-.009,.069,1.443),(.013,.069,1.443),(.027,.060,1.445)], .0026, piel_sombra)
for lado in [-1, 1]:
    bulbo("Oreja", torso, (lado*.092, .003, 1.479), (.016,.021,.032), piel)
    bulbo("Interior de oreja", torso, (lado*.102,.012,1.48), (.008,.011,.018), piel_sombra)
    blanco = bulbo("Ojo", torso, (lado*.040,.077,1.505), (.027,.011,.015), ojo)
    blanco.rotation_euler.z = -lado*.27
    bulbo("Iris", torso, (lado*.036,.087,1.504), (.010,.005,.013), iris)
    bulbo("Pupila", torso, (lado*.036,.091,1.504), (.005,.003,.009), linea)
    bulbo("Brillo del ojo", torso, (lado*.034,.094,1.510), (.003,.0016,.004), luz)
    trazo("Párpado superior", torso, [(lado*.015,.086,1.507),(lado*.039,.089,1.520),(lado*.067,.069,1.512)], .0034, linea)
    trazo("Ceja", torso, [(lado*.018,.083,1.535),(lado*.043,.082,1.543),(lado*.069,.065,1.544)], .004, cabello)
volumen("Masa del cabello", torso, [
    (1.478,0,-.042,.096,.052),(1.551,0,-.028,.108,.076),(1.609,-.006,-.012,.105,.088),
    (1.657,-.012,-.006,.080,.068),(1.69,-.019,-.019,.042,.032),(1.70,-.021,-.020,.012,.013)
], cabello, lados=28)
for lado in [-1, 1]:
    mechon("Patilla", torso, [
        (lado*.091,.009,1.605,.025,.029),(lado*.102,.026,1.562,.021,.025),
        (lado*.099,.019,1.511,.015,.013),(lado*.092,.028,1.472,.001,.003)
    ], cabello)
for i, puntos in enumerate([
    [(.04,.015,1.675,.029,.026),(.017,.064,1.655,.037,.025),(-.029,.092,1.599,.026,.020),(-.067,.071,1.538,.001,.002)],
    [(.031,.026,1.678,.019,.017),(.051,.073,1.631,.032,.026),(.078,.071,1.596,.026,.018),(.086,.051,1.55,.001,.002)],
    [(.014,.023,1.687,.027,.021),(-.021,.046,1.653,.033,.021),(-.067,.071,1.618,.026,.016),(-.098,.038,1.553,.001,.001)],
    [(-.020,-.014,1.688,.022,.016),(-.051,.015,1.670,.026,.019),(-.088,.045,1.618,.026,.014),(-.105,.024,1.575,.001,.001)],
    [(-.012,-.040,1.675,.020,.014),(.023,-.060,1.655,.035,.019),(.060,-.079,1.609,.025,.015),(.084,-.070,1.549,.002,.002)]
]):
    mechon("Mechón peinado", torso, puntos, mecha if i in [1, 2] else cabello)

for lado, inicial in [(-1, "I"), (1, "D")]:
    brazo = ancla("Brazo_" + inicial, torso, (lado*.166,0,1.251))
    volumen("Manga superior", brazo, [(-.278,0,0,.048,.046),(-.174,0,0,.058,.054),
            (-.060,lado*.008,0,.071,.065),(.026,0,-.01,.064,.056)], tela, forma=.83)
    codo = ancla("Codo_" + inicial, brazo, (0,0,-.257))
    volumen("Manga inferior", codo, [(-.205,0,0,.037,.040),(-.135,0,0,.045,.042),
            (-.053,0,0,.050,.049),(.031,0,0,.047,.046)], tela)
    volumen("Brazal", codo, [(-.229,0,0,.042,.044),(-.181,0,0,.042,.045),(-.16,0,0,.047,.046)], cuero)
    bulbo("Mano", codo, (0,.006,-.266), (.030,.026,.052), piel)
    bulbo("Pulgar", codo, (-lado*.023,.022,-.245), (.014,.017,.033), piel)

    pierna = ancla("Pierna_" + inicial, None, (lado*.090,0,.858))
    volumen("Muslo", pierna, [(-.429,0,0,.049,.048),(-.328,0,0,.060,.065),
            (-.146,0,0,.074,.080),(.028,0,0,.078,.087)], pantalon, forma=.83)
    rodilla = ancla("Rodilla_" + inicial, pierna, (0,0,-.398))
    volumen("Pantorrilla", rodilla, [(-.330,0,0,.046,.047),(-.221,0,-.008,.051,.055),
            (-.101,0,0,.059,.066),(.031,0,0,.05,.05)], pantalon)
    bota = ancla("Bota_" + inicial, rodilla, (0,0,-.460))
    volumen("Piel de bota", bota, [(0,0,.046,.061,.118),(.020,0,.048,.066,.123),
            (.060,0,.052,.064,.114),(.100,0,.029,.055,.083),
            (.135,0,-.001,.049,.055),(.234,0,0,.057,.059)], cuero, forma=.76)
    volumen("Suela", bota, [(0,0,.046,.062,.118),(.025,0,.048,.068,.126)], bordes, forma=.77)
    volumen("Doblez de bota", bota, [(.205,0,0,.060,.058),(.229,0,0,.062,.060),(.242,0,0,.058,.057)], cuero_luz)
    for z in [.103,.127,.149]:
        trazo("Cordón", bota, [(-.023,.052,z),(.007,.057,z+.010),(.023,.049,z+.014)], .0034, cuero_luz)

salida = Path(__file__).with_name("aventurero.glb")
bpy.ops.export_scene.gltf(filepath=str(salida), export_format="GLB", export_animations=False)

if os.getenv("AOW_VISTA_PREVIA"):
    def orientar(obj, destino):
        obj.rotation_euler = (Vector(destino) - obj.location).to_track_quat("-Z", "Y").to_euler()

    bpy.ops.object.camera_add(location=(2.18, 4.25, 1.87))
    camara = bpy.context.object
    orientar(camara, (0,0,.88))
    camara.data.type = "ORTHO"
    camara.data.ortho_scale = 2.04
    scene.camera = camara
    for posicion, energia, tamano in [((2,4,4),480,4),((-3,2,3),290,3),((1,-3,3),390,3)]:
        bpy.ops.object.light_add(type="AREA", location=posicion)
        lampara = bpy.context.object
        lampara.data.energy = energia
        lampara.data.shape = "DISK"
        lampara.data.size = tamano
        orientar(lampara, (0,0,.9))
    scene.world.color = (.16,.20,.24)
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 24
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 576
    scene.render.resolution_y = 640
    scene.render.resolution_percentage = 100
    scene.render.filepath = os.getenv("AOW_VISTA_PREVIA")
    bpy.ops.render.render(write_still=True)
