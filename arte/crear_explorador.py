"""AOW: character mesh from the approved original ZASKAR concept.
1. python3 crear_explorador.py --atlas AOW-Aventurero-Concepto-Anime.png
2. blender -b --python-exit-code 1 -P crear_explorador.py
Atlas requires Pillow, NumPy and SciPy. The shipped Godot model needs none of them.
Coordinates: +Y forward; Z up; approved sheet is 1220 x 1289 px.
"""
from pathlib import Path
import argparse
import math
import sys

ROOT=Path(__file__).resolve().parent
ATLAS=ROOT/"explorador_atlas.png"
SIZE=1024
TILE=256
PAD=3
N=32
PARTS=[]

def pieza(nombre, filas, hueso, tile=None, arco=None, fisico=None):
    PARTS.append(dict(nombre=nombre, filas=filas, hueso=hueso,
                      tile=len(PARTS) if tile is None else tile, arco=arco, fisico=fisico))

# Row: height, mesh center X, mesh width radius, depth radius, mesh center Y;
# front illustration vertical/center/radius; rear illustration vertical/center/radius.
pieza("Cabeza",[
 (1.471,.000,.008,.014,.023,153,319,8,159,898,12),
 (1.486,.000,.030,.036,.021,145,321,28,149,897,39),
 (1.506,.000,.051,.052,.015,130,321,45,134,898,53),
 (1.534,.000,.067,.062,.007,111,320,57,115,895,62),
 (1.563,.000,.071,.069,-.002,92,319,59,95,895,61),
 (1.597,.000,.086,.074,-.009,70,321,68,70,893,70),
 (1.633,.000,.086,.071,-.013,47,323,65,47,895,64),
 (1.657,.000,.073,.064,-.016,37,322,56,40,898,58),
 (1.680,.000,.043,.043,-.018,30,321,37,33,900,42),
 (1.694,.000,.019,.023,-.021,25,320,15,29,899,17),
 (1.701,.000,.003,.008,-.021,27,319,5,29,899,7),
],"Torso")

pieza("Gola",[
 (1.386,0,.093,.062,-.003,238,320,87,236,899,87),
 (1.407,0,.085,.062,0,225,322,78,219,899,73),
 (1.429,0,.069,.053,.003,202,322,60,198,897,61),
 (1.450,0,.050,.043,.006,175,322,33,177,897,50),
 (1.479,0,.036,.038,.011,155,322,17,160,897,32),
],"Torso")

pieza("Chaqueta",[
 (.956,0,.126,.082,0,523,314,102,512,886,106),
 (1.000,0,.134,.087,0,493,313,108,489,887,108),
 (1.041,0,.139,.091,0,466,313,112,461,888,114),
 (1.088,0,.128,.088,0,432,312,96,430,888,98),
 (1.155,0,.143,.095,0,384,310,103,379,888,106),
 (1.233,0,.167,.108,0,328,309,111,319,888,121),
 (1.305,0,.178,.113,-.001,272,316,128,268,889,132),
 (1.349,0,.180,.094,-.006,240,321,131,238,891,128),
 (1.378,0,.139,.081,-.007,233,322,97,232,891,99),
 (1.402,0,.086,.061,-.008,225,322,71,224,896,78),
],"Torso")

# Separate overlapping coat panels, open on the front and the back.
for sg in [-1,1]:
    fil=[
      (.643,0,.188,.118,0,772,318,126,775,889,131),
      (.699,0,.183,.119,0,730,318,137,735,889,139),
      (.765,0,.170,.115,0,681,316,129,678,889,133),
      (.833,0,.155,.104,0,616,316,117,615,887,117),
      (.909,0,.144,.099,0,551,315,110,550,887,111),
      (.980,0,.137,.093,0,500,313,107,503,888,111)]
    pieza("Faldón "+str(sg),fil,"Torso",tile=3,
          arco=(sg,.075,math.pi-.095),fisico="faldon")

for sg,nombre in [(-1,"I"),(1,"D")]:
    # Front view is opposed to the back view; paired reference columns are intentionally mirrored.
    src=([
     (694,131,10,694,1073,12),(671,137,17,671,1069,19),(642,137,22,641,1070,22),
     (604,138,19,601,1070,21),(571,141,20,570,1069,24),(521,148,22,522,1061,23),
     (477,159,25,473,1051,25),(431,170,24,433,1044,26),(399,171,25,403,1042,28),
     (353,182,26,353,1030,26),(307,192,29,307,1020,27),(265,196,25,266,1013,25),
     (238,203,15,236,1011,15)] if sg<0 else [
     (694,486,10,694,725,13),(671,491,18,671,720,18),(642,490,22,641,720,21),
     (604,492,19,601,722,21),(571,490,20,570,719,23),(521,485,22,522,728,22),
     (477,477,25,473,736,25),(431,465,24,433,746,25),(399,462,25,403,753,26),
     (353,454,26,353,763,26),(307,447,28,307,775,28),(265,441,24,266,780,23),
     (238,435,15,236,781,15)])
    geo=[
     (.742,.227,.010,.012,0),(.770,.226,.021,.017,.001),(.805,.222,.025,.020,.004),
     (.857,.217,.024,.023,.003),(.892,.215,.027,.027,.001),(.953,.210,.032,.035,0),
     (1.012,.203,.035,.037,0),(1.075,.196,.038,.038,0),(1.118,.192,.044,.042,0),
     (1.182,.185,.045,.045,0),(1.244,.179,.053,.053,0),(1.309,.172,.056,.056,-.004),
     (1.363,.162,.034,.043,-.008)]
    pieza("Manga y mano "+nombre,[(z,sg*x,rx,ry,y,*row) for (z,x,rx,ry,y),row in zip(geo,src)],
          "Brazo_"+nombre,fisico="brazo")

    src=([
     (1132,199,29,1086,1007,30),(1076,197,30,1035,1006,32),(1030,205,33,993,1004,32),
     (961,210,37,934,1001,36),(892,220,33,878,998,32),(839,225,32,829,993,35),
     (789,231,36,778,986,41),(777,233,34,799,984,29),(769,240,35,797,983,30),
     (762,242,31,795,982,32)] if sg<0 else [
     (1132,421,29,1086,783,32),(1076,420,32,1035,782,33),(1030,412,34,993,786,32),
     (961,405,38,934,791,36),(892,395,33,878,795,34),(839,391,33,829,799,35),
     (789,383,36,778,805,40),(777,382,36,799,807,31),(769,379,35,797,811,30),
     (762,377,32,795,814,31)])
    geo=[
     (.142,.103,.034,.037,0),(.220,.101,.039,.043,0),(.282,.100,.044,.048,-.002),
     (.368,.097,.050,.054,-.006),(.436,.095,.048,.049,.001),(.484,.094,.050,.049,.003),
     (.547,.092,.057,.064,0),(.643,.090,.066,.075,0),(.758,.086,.071,.081,0),
     (.902,.080,.067,.081,-.007)]
    pieza("Pantalón "+nombre,[(z,sg*x,rx,ry,y,*row) for (z,x,rx,ry,y),row in zip(geo,src)],
          "Pierna_"+nombre,fisico="pierna")

    xf=188 if sg<0 else 432
    xb=1001 if sg<0 else 779
    pieza("Bota "+nombre,[
     (.003,sg*.101,.062,.102,.035,1258,xf+17*sg,38,1254,xb-15*sg,36),
     (.028,sg*.101,.064,.106,.040,1243,xf+14*sg,39,1240,xb-13*sg,38),
     (.054,sg*.104,.058,.095,.043,1224,xf+8*sg,34,1212,xb-9*sg,32),
     (.084,sg*.105,.048,.067,.020,1180,xf,27,1164,xb,28),
     (.108,sg*.105,.041,.048,-.001,1152,xf+4,26,1139,xb,29),
     (.157,sg*.103,.042,.045,-.005,1109,xf+5,29,1096,xb,30),
     (.203,sg*.101,.048,.048,-.006,1077,xf+12,35,1075,xb,39),
     (.216,sg*.101,.046,.045,-.005,1063,xf+12,34,1062,xb,37),
    ],"Bota_"+nombre)

def smooth(a,b,v):
    t=max(0,min(1,(v-a)/(b-a)))
    return t*t*(3-2*t)

def lerp(a,b,t):
    return a+(b-a)*t

def coords(p,angulo,fila):
    z,cx,rx,ry,cy,*_=fila
    u=math.sin(angulo); adelante=math.cos(angulo)
    xf=cx+rx*u
    y=cy+ry*adelante
    if p["nombre"]=="Cabeza" and adelante>0:
        # Subtle real nose and cheek bridge. The line art supplies the facial detail.
        y+=.012*math.exp(-((z-1.521)/.017)**2-((xf-.002)/.015)**2)*adelante
    if p["fisico"]=="faldon":
        f=1-smooth(.643,.980,z)
        z+=f*(.050*abs(adelante)**2+.027*max(0,u))
        if adelante>0:
            y+=f*.023*adelante
    return xf,y,z

def atlas(concepto):
    import numpy as np
    from scipy.ndimage import distance_transform_edt, map_coordinates, binary_dilation
    from PIL import Image
    a=np.asarray(Image.open(concepto).convert("RGB").resize((1220,1289)),dtype=np.float32)
    r,g,b=np.moveaxis(a,-1,0)
    fondo=(b-r>11)&(g-r>6)&(b>137)&(r>98)
    fondo=binary_dilation(fondo,iterations=3)
    ind=distance_transform_edt(fondo,return_distances=False,return_indices=True)
    a=a[ind[0],ind[1]]
    out=np.empty((SIZE,SIZE,3),dtype=np.uint8); out[:]=[29,35,49]
    col=np.arange(TILE)
    u=np.clip((col-PAD)/(TILE-1-2*PAD),0,1)
    theta=(u-.25)*math.tau
    sx=np.sin(theta); nz=np.cos(theta)
    mask=np.clip((nz+.54)/1.08,0,1); mask=mask*mask*(3-2*mask)
    done=set()
    for p in PARTS:
        t=p["tile"]
        if t in done: continue
        done.add(t)
        rows=np.array(p["filas"])
        vz=np.clip((np.arange(TILE)-PAD)/(TILE-1-2*PAD),0,1)
        z=rows[-1,0]-(rows[-1,0]-rows[0,0])*vz
        vals=[np.interp(z,rows[:,0],rows[:,k]) for k in range(5,11)]
        ya,xa,ra,yb,xb,rb=vals
        x1=xa[:,None]+ra[:,None]*sx[None,:]
        x2=xb[:,None]-rb[:,None]*sx[None,:]
        y1=np.broadcast_to(ya[:,None],x1.shape); y2=np.broadcast_to(yb[:,None],x2.shape)
        ag=[]
        for c in range(3):
            front=map_coordinates(a[:,:,c],[y1,x1],order=1,mode="nearest")
            back=map_coordinates(a[:,:,c],[y2,x2],order=1,mode="nearest")
            ag.append(front*mask[None,:]+back*(1-mask[None,:]))
        patch=np.stack(ag,axis=-1).astype(np.uint8)
        ty,tx=divmod(t,4);out[ty*TILE:(ty+1)*TILE,tx*TILE:(tx+1)*TILE]=patch
    # Scraps are also used for accents modelled outside the projection.
    out[784:816,784:816]=[39,39,45]
    out[784:816,848:880]=[158,68,61]
    out[784:816,912:944]=[111,51,45]
    out[784:816,976:1008]=[137,99,73]
    out[848:880,784:816]=[61,53,48]
    out[848:880,848:880]=[194,149,120]
    out[848:880,912:944]=[50,49,54]
    Image.fromarray(out).save(ATLAS,optimize=True)
    print(ATLAS)

def armar():
    import bpy
    from mathutils import Vector
    bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
    scene=bpy.context.scene
    origin=bpy.data.objects.new("Explorador",None);scene.collection.objects.link(origin)
    def anchor(n,pa,loc):
        ob=bpy.data.objects.new(n,None);scene.collection.objects.link(ob);ob.parent=pa;ob.location=loc
        return ob
    torso=anchor("Torso",origin,(0,0,0))
    bones={"Torso":((0,0,0),(0,0,.25),None)}
    for s,i in [(-1,"I"),(1,"D")]:
        br=anchor("Brazo_"+i,torso,(s*.165,0,1.341))
        anchor("Codo_"+i,br,(0,0,-.255))
        pi=anchor("Pierna_"+i,origin,(s*.090,0,.858))
        ro=anchor("Rodilla_"+i,pi,(0,0,-.398))
        anchor("Bota_"+i,ro,(0,0,-.460))
        bones.update({
            "Brazo_"+i:((s*.165,0,1.341),(s*.165,0,1.086),"Torso"),
            "Codo_"+i:((s*.165,0,1.086),(s*.165,0,.830),"Brazo_"+i),
            "Pierna_"+i:((s*.090,0,.858),(s*.090,0,.460),None),
            "Rodilla_"+i:((s*.090,0,.460),(s*.090,0,0),"Pierna_"+i),
            "Bota_"+i:((s*.090,0,0),(s*.090,.150,0),"Rodilla_"+i),
        })
    arm=bpy.data.armatures.new("Esqueleto de explorador")
    rig=bpy.data.objects.new("RigExplorador",arm);scene.collection.objects.link(rig);rig.parent=origin
    bpy.context.view_layer.objects.active=rig;rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for n,(head,tail,par) in bones.items():
        b=arm.edit_bones.new("Rig_"+n);b.head=head;b.tail=tail
        if par:b.parent=arm.edit_bones["Rig_"+par]
    bpy.ops.object.mode_set(mode="OBJECT")
    vertices=[];faces=[];uv=[];pesos=[]

    def v(pos,tex,weight):
        n=len(vertices);vertices.append(pos);uv.append(tex);pesos.append(weight);return n

    def weights(p,z,frac=0):
        n=p["hueso"]; tipo=p["fisico"]; i=n[-1]
        if tipo=="brazo":
            codo=smooth(1.140,1.025,z); hombro=.40*smooth(1.28,1.36,z)
            return [(n,(1-codo)*(1-hombro)),("Codo_"+i,codo),("Torso",(1-codo)*hombro)]
        if tipo=="pierna":
            rod=smooth(.511,.398,z); bota=smooth(.232,.155,z)
            return [(n,(1-rod)*(1-bota)),("Rodilla_"+i,rod*(1-bota)),("Bota_"+i,bota)]
        if tipo=="faldon":
            s="D" if p["arco"][0]>0 else "I"
            pierna=.57*(1-smooth(.655,.930,z))
            return [(n,1-pierna),("Pierna_"+s,pierna)]
        return [(n,1.)]

    def tex(p,a,z):
        tx=p["tile"]%4; ty=p["tile"]//4
        L=p["filas"];vr=(L[-1][0]-z)/(L[-1][0]-L[0][0])
        u=(a/math.tau+.25)%1.
        if abs(a-1.5*math.pi)<1e-7:u=1.
        return ((tx*TILE+PAD+u*(TILE-1-2*PAD)+.5)/SIZE,1-(ty*TILE+PAD+vr*(TILE-1-2*PAD)+.5)/SIZE)

    for p in PARTS:
        L=p["filas"];rows=[]
        if p["arco"]:
            signo,ini,fin=p["arco"];a0=signo*ini;a1=signo*fin; num=22
        else:
            a0=-math.pi*.5;a1=math.pi*1.5;num=N;signo=1
        for f in L:
            ring=[]
            for j in range(num+1):
                a=lerp(a0,a1,j/num);pos=coords(p,a,f)
                aa=a
                if p["arco"] and a<-math.pi*.5:aa+=math.tau
                ring.append(v(pos,tex(p,aa,f[0]),weights(p,f[0])))
            rows.append(ring)
        for k in range(len(rows)-1):
            a,b=rows[k:k+2]
            for j in range(num):
                face=(a[j],b[j],b[j+1],a[j+1])
                faces.append(face if signo==1 else tuple(reversed(face)))
        if not p["arco"]:
            faces.append(tuple(rows[0][:-1]))
            faces.append(tuple(reversed(rows[-1][:-1])))

    def accent(rings,weight,col):
        # Swept thick tapered sections on cloth, hair and satchel.
        face_idx=[];n=10
        cx,cy=col
        for k,(x,y,z,rx,ry) in enumerate(rings):
            curr=[]
            for j in range(n):
                a=j*math.tau/n
                curr.append(v((x+rx*math.cos(a), y+ry*math.sin(a),z),(cx/SIZE,1-cy/SIZE),[(weight,1.)]))
            face_idx.append(curr)
        for k in range(len(face_idx)-1):
            a,b=face_idx[k:k+2]
            for j in range(n):
                q=(j+1)%n
                faces.append((a[j],a[q],b[q],b[j]))
        faces.append(tuple(reversed(face_idx[0])));faces.append(tuple(face_idx[-1]))
    h=(800,800); red=(864,800); shadow=(928,800); bag=(992,800)
    accent([(0,-.008,.764,.075,.061),(0,-.007,.828,.139,.075),(0,-.003,.919,.137,.081),
            (0,-.002,.974,.123,.078)],"Torso",(928,864))
    # Broken, combed silhouette, actual volume from a side view.
    for rs in [
      [(-.103,-.015,1.607,.002,.003),(-.092,-.015,1.624,.010,.015),(-.081,-.017,1.644,.014,.025),(-.063,-.020,1.661,.013,.024),(-.039,-.023,1.675,.008,.014)],
      [(-.096,-.024,1.561,.002,.003),(-.088,-.019,1.577,.009,.015),(-.078,-.017,1.593,.012,.022),(-.069,-.019,1.613,.011,.021)],
      [(.100,-.022,1.576,.002,.003),(.089,-.018,1.588,.009,.016),(.078,-.018,1.603,.012,.025),(.068,-.019,1.626,.013,.028)],
      [(.104,-.038,1.627,.002,.003),(.088,-.027,1.639,.009,.017),(.078,-.020,1.653,.014,.022),(.060,-.020,1.669,.013,.024)],
      [(-.072,-.086,1.534,.003,.004),(-.051,-.078,1.556,.021,.024),(-.032,-.074,1.594,.034,.021)],
      [(.071,-.080,1.532,.004,.003),(.050,-.076,1.558,.025,.024),(.026,-.076,1.599,.033,.021)],
    ]:accent(rs,"Torso",h)
    # Scarf stays physically on the shoulder even when the player changes direction.
    accent([(.243,-.185,1.133,.002,.002),(.226,-.185,1.190,.020,.009),(.185,-.158,1.263,.033,.011),
            (.131,-.101,1.325,.030,.012),(.095,-.068,1.371,.022,.017),(.070,-.038,1.390,.007,.011)],"Torso",red)
    accent([(.203,-.206,1.103,.002,.002),(.175,-.186,1.175,.017,.008),(.145,-.154,1.247,.025,.009),
            (.116,-.107,1.320,.021,.009),(.092,-.064,1.372,.017,.014)],"Torso",shadow)
    accent([(-.091,-.120,.930,.031,.019),(-.087,-.131,.957,.057,.036),(-.085,-.135,1.019,.059,.036),
            (-.082,-.130,1.066,.046,.027),(-.080,-.114,1.075,.031,.019)],"Torso",bag)

    data=bpy.data.meshes.new("Malla del aventurero")
    data.from_pydata(vertices,[],faces);data.update()
    import bmesh
    m=bmesh.new();m.from_mesh(data)
    bmesh.ops.recalc_face_normals(m,faces=list(m.faces));m.to_mesh(data);m.free()
    ob=bpy.data.objects.new("AventureroModelado",data);scene.collection.objects.link(ob);ob.parent=rig
    for poly in data.polygons:poly.use_smooth=True
    uvl=data.uv_layers.new(name="UV"); 
    for loop in data.loops:uvl.data[loop.index].uv=uv[loop.vertex_index]
    mat=bpy.data.materials.new("Ilustración del explorador");mat.use_nodes=True
    b=mat.node_tree.nodes.get("Principled BSDF")
    b.inputs["Metallic"].default_value=0
    b.inputs["Roughness"].default_value=.92
    image=mat.node_tree.nodes.new('ShaderNodeTexImage');image.image=bpy.data.images.load(str(ATLAS));image.image.pack()
    mat.node_tree.links.new(image.outputs["Color"],b.inputs["Base Color"]);data.materials.append(mat)
    for n in bones:ob.vertex_groups.new(name="Rig_"+n)
    for idx,dim in enumerate(pesos):
        for n,w in dim:
            if w>.0001:ob.vertex_groups["Rig_"+n].add([idx],w,"REPLACE")
    mod=ob.modifiers.new("Deformación continua","ARMATURE");mod.object=rig;mod.use_deform_preserve_volume=True
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"explorador.glb"),export_format="GLB",
                              export_animations=False,export_yup=True,export_texcoords=True,
                              export_skins=True,export_def_bones=True,export_image_format="JPEG",export_jpeg_quality=95)
    print("Export:", len(vertices),"vertices/",len(faces),"faces")

if __name__=="__main__":
    if "--atlas" in sys.argv:
        parser=argparse.ArgumentParser();parser.add_argument("--atlas",required=True)
        atlas(parser.parse_args().atlas)
    else:
        armar()
