"""Genera el aventurero anime de AOW con Blender 4.3.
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


lienzo = material("Gabardina azul petróleo", "305d88")
tela = material("Pliegues azul pizarra", "4b7ba2")
bordes = material("Forro índigo", "1b2b49")
pantalon = material("Pantalón carbón", "354461")
cuero = material("Cuero curtido", "583e36")
cuero_luz = material("Cuero claro", "90634a")
metal = material("Bronce envejecido", "bd9052", 0.23)
bufanda = material("Pañuelo bermellón", "ae354b")
bufanda_sombra = material("Pliegues del pañuelo", "7d3042")
piel = material("Piel", "eab699")
piel_sombra = material("Rubor", "cb8278")
cabello = material("Pelo negro azulado", "1b2438")
mecha = material("Lustre azul del cabello", "273950")
ojo = material("Marfil de los ojos", "eee0ce")
iris = material("Iris pardo", "365960")
linea = material("Pestañas y cejas", "222130")
luz = material("Reflejo", "fff7e7")
iris_luz = material("Reflejo turquesa del iris", "659c92")
linea_boca = material("Línea cálida de la boca", "9b5257")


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


def bulbo(nombre, padre, pos, escala, acabado, segmentos=20, anillos=12):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segmentos, ring_count=anillos)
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
    curva.bevel_resolution = 1
    curva.resolution_u = 6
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
    """Sección ovalada y transición curva desde la raíz hasta la punta."""
    claves = puntos
    puntos = []
    for i, (b, c) in enumerate(zip(claves, claves[1:])):
        a, d = claves[max(0, i-1)], claves[min(len(claves)-1, i+2)]
        for paso in range(4):
            t = paso / 4
            q = tuple(.5*(2*vb + (-va+vc)*t + (2*va-5*vb+4*vc-vd)*t*t
                       + (-va+3*vb-3*vc+vd)*t*t*t) for va,vb,vc,vd in zip(a,b,c,d))
            puntos.append((*q[:3],max(.0006,q[3]),max(.0006,q[4])))
    puntos.append(claves[-1])
    n = 12
    vertices, caras = [], []
    for i, (x, y, z, ancho, fondo) in enumerate(puntos):
        previo = Vector(puntos[max(0, i - 1)][:3])
        proximo = Vector(puntos[min(len(puntos) - 1, i + 1)][:3])
        eje = (proximo - previo).normalized()
        ref = Vector((0, 1, 0)) if abs(eje.y) < .96 else Vector((1, 0, 0))
        lateral = eje.cross(ref).normalized()
        profundo = eje.cross(lateral).normalized()
        for j in range(n):
            a = math.tau * j / n
            vertices.append(Vector((x, y, z)) + lateral * (math.cos(a) * ancho)
                            + profundo * (math.sin(a) * fondo))
    for i in range(len(puntos) - 1):
        for j in range(n):
            a, b = i * n + j, i * n + (j + 1) % n
            caras.append((a, b, b + n, a + n))
    caras.append(tuple(range(n-1, -1, -1)))
    caras.append(tuple(range(len(vertices)-n, len(vertices))))
    return malla(nombre, padre, vertices, caras, acabado)


# Silueta de explorador: chaqueta corta, faldones partidos y capas ligeras.
torso = ancla("Torso")
volumen("Chaqueta", torso, [
    (.927,0,-.004,.145,.095),(.990,0,0,.141,.094),
    (1.059,0,0,.139,.095),(1.125,0,.001,.160,.108),
    (1.184,0,.001,.177,.106),(1.222,0,-.004,.177,.092),
    (1.254,0,-.006,.144,.079),(1.275,0,-.008,.095,.063),
    (1.303,0,-.007,.060,.050),
],lienzo,lados=36,forma=1.0)

def faldon(lado):
    vertices=[]
    n=17
    filas = [(.780,.166,.106,.25),(.816,.163,.111,.19),(.877,.156,.113,.142),
             (.940,.149,.106,.109),(.997,.144,.099,.094),(1.020,.142,.095,.088)]
    for j,(z,rx,ry,abertura) in enumerate(filas):
        for i in range(n):
            t = i/(n-1)
            a = abertura + t*(math.pi-2*abertura)
            corte = .035*(abs(2*t-1)**2)*(1-j/(len(filas)-1))**2
            vertices.append((lado*math.sin(a)*rx,math.cos(a)*ry-.002,z+corte))
    caras = []
    for j in range(len(filas)-1):
        for i in range(n-1):
            a = j*n+i
            f = (a,a+1,a+n+1,a+n)
            caras.append(f if lado == -1 else tuple(reversed(f)))
    obj = malla("Faldón abierto",torso,vertices,caras,lienzo)
    obj.data.materials.append(bordes)
    solid = obj.modifiers.new("Forro de la chaqueta","SOLIDIFY")
    solid.thickness = .007
    solid.material_offset = 1
    solid.material_offset_rim = 1
    trazo("Vivo del borde",torso,[(x*1.009,y*1.014,z+.006) for x,y,z in vertices[:n:2]],
          .0036,tela)
    trazo("Terminación del faldón",torso,[(x*1.016,y*1.018,z) for x,y,z in vertices[::n]],
          .0031,tela)
faldon(-1)
faldon(1)

volumen("Cinto arqueado", torso, [(1.014,0,0,.144,.102),(1.024,0,0,.148,.104),
          (1.061,0,0,.147,.104),(1.067,0,0,.143,.101)], cuero, forma=.98)
placa("Hebilla", torso, (.026,.110,1.042), (.057,.016,.039), metal, .008)
placa("Centro de la hebilla", torso, (.026,.120,1.042), (.034,.006,.019), cuero,.005)
for lado in [-1, 1]:
    trazo("Costura de talle",torso,[(lado*.128,.064,1.064),(lado*.116,.077,1.098),
                                   (lado*.125,.080,1.155)],.0027,tela)
    bulbo("Bolsa de viaje",torso,(lado*.108,-.094,.987),(.047,.037,.069),cuero)
    placa("Tapa del bolsillo",torso,(lado*.112,-.123,1.009),(.077,.020,.043),cuero_luz,.010)

trazo("Borde de solapa",torso,[(-.095,.059,1.245),(-.076,.092,1.214),
            (-.040,.109,1.181),(-.019,.105,1.145),(-.014,.097,1.080)],.0076,tela)
trazo("Remate de solapa",torso,[(.043,.084,1.243),(.048,.100,1.196),(.021,.108,1.164)],.0046,bordes)
for z in [1.114,1.155,1.196]:
    bulbo("Broche de latón",torso,(-.011,.112,z),(.006,.004,.006),metal)

volumen("Bufanda enrollada",torso, [
    (1.267,0,-.003,.059,.058),(1.279,0,.001,.072,.069),(1.301,0,.000,.073,.070),
    (1.316,0,.000,.068,.066),(1.328,0,.001,.062,.060),(1.337,0,.001,.053,.054)
],bufanda,lados=32,forma=1.0)
trazo("Pliegue de bufanda",torso,[(-.061,.025,1.298),(-.040,.063,1.303),
       (0,.071,1.315),(.036,.054,1.325)],.0056,bufanda_sombra)
bulbo("Nudo lateral",torso,(.051,.043,1.290),(.031,.033,.025),bufanda)
mechon("Pañuelo frontal",torso,[
    (.044,.056,1.295,.026,.010),(.053,.082,1.261,.026,.010),
    (.046,.101,1.213,.022,.008),(.030,.104,1.184,.004,.002)
],bufanda_sombra)
mechon("Cola diagonal de la bufanda",torso,[
    (.047,-.023,1.308,.022,.007),(.064,-.082,1.280,.032,.007),
    (.094,-.132,1.218,.035,.008),(.128,-.160,1.147,.034,.008),
    (.169,-.177,1.087,.025,.006),(.195,-.190,1.065,.001,.001)
],bufanda)
mechon("Doble cola de tela",torso,[
    (.031,-.025,1.304,.019,.006),(.017,-.079,1.263,.026,.007),
    (-.004,-.132,1.210,.024,.006),(-.034,-.169,1.154,.019,.005),
    (-.059,-.183,1.135,.001,.001)
],bufanda_sombra)

volumen("Mochila de viaje",torso,[
    (.972,-.014,-.120,.055,.039),(1.013,-.009,-.137,.079,.050),
    (1.096,-.007,-.135,.086,.062),(1.158,-.004,-.115,.074,.049),
    (1.191,0,-.110,.054,.038)
],cuero,lados=28,forma=.75)
placa("Solapa de la mochila",torso,(-.008,-.173,1.129),(.155,.036,.093),cuero_luz,.016)
for x in [-.048,.034]:
    trazo("Cincho de mochila",torso,[(x,-.170,1.160),(x,-.197,1.128),(x,-.191,1.072)],.008,cuero)
    bulbo("Remache de mochila",torso,(x,-.201,1.103),(.006,.004,.006),metal)
for lado in [-1, 1]:
    trazo("Tirante",torso,[(lado*.085,-.091,1.170),(lado*.086,-.054,1.251),
          (lado*.081,.017,1.264),(lado*.095,.081,1.219),(lado*.105,.089,1.149)],
          .010,cuero)

# Cara original del juego: mentón definido, frente amplia y ojos dibujados
# sobre la curvatura real de la cara, no esferas salientes.
perfil = [
    (1.347,0,.023,.014,.024),(1.363,0,.026,.034,.038),
    (1.385,0,.022,.059,.051),(1.412,0,.014,.081,.065),
    (1.449,0,.009,.102,.074),(1.484,0,.005,.109,.082),
    (1.520,0,.000,.112,.087),(1.555,0,-.004,.108,.088),
    (1.590,0,-.008,.098,.083),(1.619,0,-.012,.081,.068),
    (1.642,0,-.014,.047,.042),(1.650,0,-.015,.013,.020)
]
volumen("Cuello", torso, [(1.310,0,0,.047,.042),(1.365,0,.008,.046,.043),
                        (1.409,0,.008,.046,.041)], piel)
volumen("Rostro estilizado", torso, perfil, piel, lados=48, forma=.88)

def frente(x, z):
    for a, b in zip(perfil, perfil[1:]):
        if a[0] <= z <= b[0]:
            t = (z - a[0]) / (b[0] - a[0])
            _, _, y, rx, ry = [v + (w - v) * t for v, w in zip(a, b)]
            seno = max(.0, 1 - min(.999, abs(x) / rx) ** (2 / .88)) ** .5
            return y + ry * seno ** .88
    raise ValueError(z)

def parche(nombre, contorno, centro, acabado, relieve):
    n = len(contorno)
    tra = [centro] + [(centro[0]+(x-centro[0])*k/4, centro[1]+(z-centro[1])*k/4)
                       for k in range(1,5) for x,z in contorno]
    vertices = [(x, frente(x,z)+relieve, z) for x,z in tra]
    caras = [(0,i+1,(i+1)%n+1) for i in range(n)]
    for k in range(3):
        for i in range(n):
            j=(i+1)%n
            a,b = 1+k*n+i,1+k*n+j
            caras.extend([(a,a+n,b+n),(a,b+n,b)])
    # El frente está en +Y, así que se comprueba la orientación en XZ.
    area = sum(x1*z2-x2*z1 for (x1,z1),(x2,z2) in zip(contorno,contorno[1:]+contorno[:1]))
    if area > 0:
        caras = [tuple(reversed(c)) for c in caras]
    return malla(nombre,torso,vertices,caras,acabado)

def disco(nombre, x, z, rx, rz, acabado, relieve):
    contorno = [(x+rx*math.cos(i*math.tau/28),z+rz*math.sin(i*math.tau/28)) for i in range(28)]
    return parche(nombre,contorno,(x,z),acabado,relieve)

def linea_cara(nombre, puntos, grosor, acabado, relieve=.0025):
    return trazo(nombre,torso,[(x,frente(x,z)+relieve,z) for x,z in puntos],grosor,acabado)

for lado in [-1, 1]:
    def espejo(puntos):
        return [(lado*x,z) for x,z in puntos]
    bulbo("Oreja",torso,(lado*.105,.004,1.456),(.017,.022,.032),piel)
    bulbo("Pliegue de oreja",torso,(lado*.113,.023,1.457),(.009,.0035,.016),piel_sombra)
    contorno = espejo([(.015,1.480),(.025,1.492),(.044,1.498),(.062,1.503),
                       (.076,1.503),(.087,1.501),(.080,1.484),(.066,1.476),
                       (.046,1.472),(.028,1.474)])
    parche("Blanco almendrado",contorno,(lado*.047,1.487),ojo,.0024)
    disco("Iris exterior",lado*.048,1.487,.0132,.0141,iris,.0039)
    disco("Color del iris",lado*.048,1.483,.0108,.0105,iris_luz,.0048)
    disco("Pupila",lado*.047,1.489,.0055,.0094,linea,.0063)
    disco("Reflejo principal",lado*.044,1.493,.0036,.0038,luz,.008)
    disco("Reflejo secundario",lado*.054,1.480,.0017,.0018,luz,.008)
    linea_cara("Pestaña superior",espejo([(.015,1.480),(.025,1.492),(.044,1.498),
               (.062,1.503),(.078,1.503),(.089,1.501)]),.0033,linea,.005)
    linea_cara("Pestaña exterior",espejo([(.086,1.501),(.091,1.504)]),.0029,linea,.004)
    linea_cara("Párpado inferior",espejo([(.033,1.473),(.052,1.472),(.070,1.479)]),.0015,piel_sombra)
    frente_ceja = espejo([(.017,1.518),(.033,1.524),(.056,1.531),(.078,1.528),
                          (.074,1.523),(.052,1.522),(.026,1.514)])
    parche("Ceja afilada",frente_ceja,(lado*.044,1.522),cabello,.0035)

mechon("Nariz",torso,[(0,.083,1.481,.006,.0035),(0,.088,1.449,.010,.007),
       (0,.083,1.442,.008,.0045)],piel)
linea_cara("Sombra de nariz",[(.002,1.440),(.010,1.442)],.0019,piel_sombra,.006)
linea_cara("Boca", [(-.022,1.410),(-.008,1.409),(.010,1.409),(.024,1.414)],.0018,linea_boca)
linea_cara("Labio inferior",[(-.014,1.401),(0,1.399),(.012,1.402)],.0015,piel_sombra)

# Gorro de pelo con nacimiento alto al frente y nuca baja, sin atravesar la cara.
def casco_cabello():
    vertices = []
    n = 44
    for k in range(10):
        t = k / 10
        for j in range(n):
            a = j * math.tau / n
            c,s = math.cos(a),math.sin(a)
            z_borde = 1.477 + .120 * max(0,s) ** .73 + .011 * c * max(0,s)
            arco = math.pi * t / 2
            vertices.append((.123*c*math.cos(arco) - .009*t,
                             -.010 + .104*s*math.cos(arco), z_borde+(1.704-z_borde)*math.sin(arco)))
    vertices.append((-.010,-.010,1.704))
    caras = [(j+k*n,(j+1)%n+k*n,(j+1)%n+(k+1)*n,j+(k+1)*n)
             for k in range(9) for j in range(n)]
    caras += [(9*n+j,9*n+(j+1)%n,10*n) for j in range(n)]
    obj=malla("Base curva del cabello",torso,vertices,caras,cabello)
    for cara in obj.data.polygons:
        cara.use_smooth=True
casco_cabello()

for puntos, acabado in [
    ([(.044,.022,1.683,.027,.015),(.018,.069,1.674,.045,.018),(-.025,.098,1.622,.040,.016),(-.052,.097,1.575,.027,.014),(-.068,.071,1.511,.001,.001)],cabello),
    ([(.047,.008,1.692,.026,.016),(.020,.056,1.686,.030,.016),(-.032,.095,1.654,.038,.015),(-.078,.088,1.611,.029,.016),(-.108,.053,1.548,.001,.001)],cabello),
    ([(.018,-.012,1.692,.026,.016),(-.027,.024,1.687,.035,.016),(-.081,.063,1.650,.027,.018),(-.112,.048,1.604,.019,.010),(-.128,.019,1.539,.001,.001)],cabello),
    ([(.047,.014,1.685,.022,.016),(.068,.055,1.663,.031,.016),(.088,.080,1.615,.026,.014),(.095,.068,1.568,.016,.010),(.081,.062,1.517,.001,.001)],cabello),
    ([(.071,-.030,1.668,.024,.021),(.101,.025,1.629,.028,.020),(.118,.027,1.566,.021,.017),(.116,.022,1.510,.014,.012),(.101,.037,1.463,.001,.002)],cabello),
    ([(-.070,-.032,1.666,.029,.018),(-.114,.005,1.614,.022,.016),(-.121,.021,1.551,.020,.014),(-.116,.027,1.498,.013,.012),(-.105,.038,1.461,.001,.002)],cabello),
    ([(-.040,-.050,1.683,.026,.018),(-.069,-.083,1.653,.040,.020),(-.091,-.101,1.601,.032,.016),(-.119,-.072,1.529,.001,.002)],cabello),
    ([(.044,-.050,1.674,.036,.018),(.076,-.097,1.625,.039,.018),(.085,-.103,1.563,.025,.015),(.109,-.086,1.502,.001,.002)],cabello),
    ([(.009,-.049,1.686,.036,.017),(-.007,-.097,1.641,.047,.019),(.004,-.117,1.572,.039,.017),(.034,-.087,1.496,.001,.002)],cabello),
    ([(-.032,-.035,1.673,.021,.015),(-.053,-.045,1.688,.018,.012),(-.079,-.048,1.703,.012,.008),(-.112,-.060,1.696,.001,.001)],cabello),
    ([(.079,-.041,1.632,.025,.016),(.109,-.054,1.597,.022,.014),(.128,-.078,1.574,.012,.008),(.151,-.091,1.567,.001,.001)],cabello),
    ([(-.073,-.057,1.618,.027,.017),(-.097,-.066,1.564,.024,.014),(-.121,-.081,1.531,.016,.010),(-.143,-.087,1.526,.001,.001)],cabello),
    ([(.007,.012,1.692,.009,.008),(-.030,.050,1.685,.018,.010),(-.069,.079,1.652,.013,.009),(-.094,.073,1.624,.001,.001)],mecha),
    ([(-.053,-.077,1.570,.025,.016),(-.061,-.107,1.532,.028,.013),(-.064,-.111,1.484,.018,.008),(-.080,-.087,1.454,.001,.001)],cabello),
    ([(.015,-.090,1.574,.034,.015),(.006,-.115,1.521,.033,.010),(.015,-.115,1.479,.022,.009),(.039,-.093,1.456,.001,.001)],cabello),
    ([(.056,-.077,1.554,.023,.014),(.071,-.101,1.514,.023,.012),(.082,-.091,1.470,.017,.007),(.103,-.068,1.460,.001,.001)],cabello),
]:
    mechon("Cabello en capas",torso,puntos,acabado)

for lado, inicial in [(-1, "I"), (1, "D")]:
    brazo = ancla("Brazo_" + inicial, torso, (lado*.166,0,1.251))
    volumen("Manga superior", brazo, [(-.288,0,0,.022,.023),(-.265,0,0,.043,.042),(-.224,0,0,.045,.045),
            (-.151,0,0,.050,.050),(-.066,lado*.007,0,.063,.061),
            (-.024,lado*.004,-.003,.059,.053),(.004,-lado*.008,-.009,.055,.045),(.029,-lado*.013,-.011,.038,.036),(.045,-lado*.017,-.012,.012,.015)], lienzo, lados=28, forma=1.0)
    codo = ancla("Codo_" + inicial, brazo, (0,0,-.257))
    volumen("Manga inferior", codo, [(-.211,0,0,.035,.035),(-.157,0,0,.040,.040),
            (-.095,0,0,.043,.043),(-.026,0,0,.044,.043),(.014,0,0,.043,.042),(.038,0,0,.022,.024)], lienzo)
    trazo("Costura de puño",codo,[(-.025,.032,-.165),(0,.043,-.169),(.025,.033,-.169)],.004,tela)
    volumen("Brazal", codo, [(-.229,0,0,.042,.044),(-.181,0,0,.042,.045),(-.16,0,0,.047,.046)], cuero)
    bulbo("Guante sin dedos",codo,(0,.005,-.250),(.030,.025,.034),cuero)
    for n_dedo in range(4):
        x=-.019+n_dedo*.012
        largo=[.017,.022,.020,.016][n_dedo]
        bulbo("Dedo visible",codo,(x,.007,-.275),(.008,.012,largo),piel,segmentos=12,anillos=8)
    bulbo("Pulgar",codo,(-lado*.026,.016,-.250),(.011,.013,.023),piel)

    pierna = ancla("Pierna_" + inicial, None, (lado*.090,0,.858))
    volumen("Muslo", pierna, [(-.453,0,0,.024,.025),(-.419,0,0,.049,.047),(-.378,0,0,.051,.052),
            (-.299,0,0,.057,.061),(-.146,0,0,.071,.076),(.028,0,0,.075,.083)], pantalon, forma=.83)
    rodilla = ancla("Rodilla_" + inicial, pierna, (0,0,-.398))
    volumen("Pantorrilla", rodilla, [(-.330,0,0,.044,.043),(-.245,0,-.008,.047,.051),
            (-.130,0,-.008,.055,.061),(-.060,0,0,.055,.056),(.008,0,0,.050,.051),(.047,0,0,.027,.027)], pantalon)
    bota = ancla("Bota_" + inicial, rodilla, (0,0,-.460))
    volumen("Piel de bota", bota, [(0,0,.046,.061,.118),(.020,0,.048,.066,.123),
            (.054,0,.053,.060,.107),(.079,0,.043,.054,.087),(.100,0,.029,.052,.074),
            (.135,0,-.001,.049,.055),(.234,0,0,.057,.059)], cuero, forma=.76)
    volumen("Suela", bota, [(0,0,.046,.062,.118),(.025,0,.048,.068,.126)], bordes, forma=.77)
    volumen("Doblez de bota", bota, [(.205,0,0,.060,.058),(.229,0,0,.062,.060),(.242,0,0,.058,.057)], cuero_luz)
    for z in [.103,.127,.149]:
        trazo("Cordón", bota, [(-.023,.052,z),(.007,.057,z+.010),(.023,.049,z+.014)], .0034, cuero_luz)

# Agrupar superficies del mismo acabado bajo el mismo pivote. No se
# combinan las partes móviles, así que se conservan los nodos de la carrera.
grupos = {}
for obj in list(scene.objects):
    if obj.type == "MESH":
        key = (obj.parent, obj.data.materials[0])
        grupos.setdefault(key, []).append(obj)
for objetos in grupos.values():
    if len(objetos) < 2:
        continue
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objetos:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objetos[0]
    bpy.ops.object.convert(target="MESH")
    bpy.ops.object.join()

salida = Path(__file__).with_name("aventurero.glb")
bpy.ops.export_scene.gltf(filepath=str(salida), export_format="GLB", export_animations=False, export_materials="EXPORT")

if os.getenv("AOW_VISTA_PREVIA"):
    def orientar(obj, destino):
        obj.rotation_euler = (Vector(destino) - obj.location).to_track_quat("-Z", "Y").to_euler()

    bpy.ops.object.camera_add(location=(1.30, 4.25, 1.50))
    camara = bpy.context.object
    orientar(camara, (0,0,.88))
    camara.data.type = "ORTHO"
    camara.data.ortho_scale = 2.04
    scene.camera = camara
    for posicion, energia, tamano in [((2,4,4),390,4),((-3,2,3),220,3),((1,-3,3),330,3)]:
        bpy.ops.object.light_add(type="AREA", location=posicion)
        lampara = bpy.context.object
        lampara.data.energy = energia
        lampara.data.shape = "DISK"
        lampara.data.size = tamano
        orientar(lampara, (0,0,.9))
    scene.world.color = (.19,.24,.31)
    scene.view_settings.view_transform = "Standard"
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 72
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 576
    scene.render.resolution_y = 640
    scene.render.resolution_percentage = 100
    scene.render.filepath = os.getenv("AOW_VISTA_PREVIA")
    bpy.ops.render.render(write_still=True)
    if os.getenv("AOW_RETRATO"):
        camara.location = (.19,2,1.55)
        orientar(camara, (0,0,1.493))
        camara.data.ortho_scale = .59
        scene.render.resolution_x = scene.render.resolution_y = 640
        scene.render.filepath = os.getenv("AOW_RETRATO")
        bpy.ops.render.render(write_still=True)
    if os.getenv("AOW_ESPALDA"):
        camara.location = (1.62,-4.30,1.56)
        orientar(camara, (0,0,.88))
        camara.data.ortho_scale = 2.04
        scene.render.resolution_x = 576
        scene.render.resolution_y = 640
        scene.render.filepath = os.getenv("AOW_ESPALDA")
        bpy.ops.render.render(write_still=True)
