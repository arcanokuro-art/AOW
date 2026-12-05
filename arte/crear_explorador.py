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
N=36
PARTS=[]

def pieza(nombre, filas, hueso, tile=None, arco=None, fisico=None):
    PARTS.append(dict(nombre=nombre, filas=filas, hueso=hueso,
                      tile=len(PARTS) if tile is None else tile, arco=arco, fisico=fisico))

# Row: height, mesh center X, mesh width radius, depth radius, mesh center Y;
# front illustration vertical/center/radius; rear illustration vertical/center/radius.
# The head has continuous silhouette and a separate cranium/hair.
pieza("Cabeza",[
 (1.478,.000,.014,.020,.033,153,321,9,0,0,0),
 (1.489,.000,.031,.034,.027,149,321,21,0,0,0),
 (1.503,.000,.045,.042,.023,143,321,32,0,0,0),
 (1.519,.000,.055,.049,.018,132,321,39,0,0,0),
 (1.536,.000,.060,.049,.014,122,321,43,0,0,0),
 (1.553,.000,.064,.056,.008,112,321,46,0,0,0),
 (1.570,.000,.067,.059,.003,102,321,48,0,0,0),
 (1.591,.000,.069,.064,-.002,90,321,52,0,0,0),
 (1.614,.000,.071,.068,-.007,78,321,50,0,0,0),
 (1.640,.000,.068,.065,-.009,65,321,44,0,0,0),
 (1.661,.000,.055,.054,-.011,63,321,37,0,0,0),
 (1.672,.000,.030,.039,-.012,64,321,27,0,0,0),
 (1.681,.000,.007,.009,-.012,65,321,7,0,0,0),
],"Torso",fisico="cabeza")

pieza("Cuello",[
 (1.373,0,.059,.048,-.005,0,0,0,0,0,0),
 (1.401,0,.049,.046,-.002,0,0,0,0,0,0),
 (1.434,0,.043,.044,.000,0,0,0,0,0,0),
 (1.459,0,.042,.041,.004,0,0,0,0,0,0),
 (1.480,0,.043,.041,.005,0,0,0,0,0,0),
 (1.493,0,.046,.046,.001,0,0,0,0,0,0),
],"Torso",fisico="cuello")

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
        ax=abs(xf)
        # Front landmarks laid out to match the concept: angled jaw slope, brow
        # shelf, orbital recess, nasal bridge, and the shallow mouth plane.
        linea_ojos=smooth(1.533,1.555,z)*(1-smooth(1.579,1.603,z))
        orbita=.010*math.exp(-((ax-.034)/.015)**2)*linea_ojos
        pomulo=.0045*math.exp(-((ax-.047)/.018)**2-((z-1.536)/.014)**2)
        nariz=.018*math.exp(-((z-1.538)/.009)**2-((xf-.001)/.011)**2)
        puente=.008*math.exp(-((z-1.558)/.020)**2-(xf/.011)**2)
        labios=.003*math.exp(-((z-1.506)/.006)**2-(xf/.024)**2)
        frente=smooth(1.494,1.558,z)*.20
        y=cy+ry*(adelante**(1-frente))+(nariz+puente+labios+pomulo-orbita)*adelante
    if p["fisico"]=="faldon":
        f=1-smooth(.643,.980,z)
        z+=f*(.050*abs(adelante)**2+.027*max(0,u))
        if adelante>0:
            y+=f*.023*adelante
    if p["fisico"]=="cabeza":
        xf*=1.025
        z-=.021
    return xf,y,z

def atlas(concepto):
    import numpy as np
    from scipy.ndimage import distance_transform_edt, map_coordinates, binary_dilation
    from PIL import Image
    from PIL import ImageDraw
    a=np.asarray(Image.open(concepto).convert("RGB").resize((1220,1289)),dtype=np.float32)
    S=5
    detail=Image.new("RGBA",(160*S,118*S))
    plant=ImageDraw.Draw(detail)
    def point(x,y):return ((x-240)*S,(y-52)*S)
    def pol(points,color):plant.polygon([point(x,y) for x,y in points],fill=color)
    def disk(x,y,rx,ry,color):plant.ellipse([point(x-rx,y-ry),point(x+rx,y+ry)],fill=color)
    def curve(points,color,w):
        all_pts=[]
        for a0,b0,c0,d0 in points:
            for i in range(13):
                t=i/12
                all_pts.append(point(*[(1-t)**3*a0[k]+3*(1-t)**2*t*b0[k]
                      +3*(1-t)*t*t*c0[k]+t**3*d0[k] for k in (0,1)]))
        plant.line(all_pts,fill=color,width=max(1,round(w*S)),joint="curve")
    # Deliberately adult almond-shaped eyes with tapered upper lashes.
    for sign in (-1,1):
        def mx(*pairs):return [(321+sign*x,105+(y-105)*.71) for x,y in pairs]
        pol(mx((8,105),(12,102),(17,99),(25,98),(31,99),(37,101),(42,103),
               (39,108),(32,111),(25,112),(18,111),(12,109)),"#e8ddd5")
        pol(mx((10,104),(16,101),(23,99),(31,99),(38,102),(40,104),(29,103),(19,104)),"#b5a9ab")
        cx=321+sign*24.5
        disk(cx,105.1,6.6,4.9,"#273946")
        disk(cx,106.4,5.6,3.05,"#518395")
        disk(cx,107.4,4.0,2.05,"#6899a1")
        disk(cx-sign*.4,104.2,3.0,3.6,"#192734")
        disk(cx-sign*2.3,102.7,1.36,1.20,"#e7eef0")
        pol(mx((8,105),(12,101),(17,99),(25,97.5),(31,98),(37,99.5),(42,101),
               (44,99.5),(43,103),(39,104),(32,102),(24,101),(17,102),(12,104)), "#33313a")
        curve([mx((13,109),(21,112),(30,113),(37,109))],"#86605c",1.05)
        pol(mx((7,93),(11,91),(18,89.8),(28,88),(38,88.2),(41,90),
               (31,90),(24,91.2),(16,94),(10,95)),"#352f36")
    curve([((320,128),(321,130),(321,131),(323.6,131.4))],"#9a655c",1.6)
    curve([((311,142.6),(318,142.1),(325,142.5),(331,143.0))],"#78504d",1.35)
    curve([((317.5,146.7),(320,146.9),(324,147.2),(326,146.6))],"#b57e70",1.25)
    detail=np.asarray(detail,dtype=np.float32)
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
        if p["fisico"] in ("cabeza","cuello"):
            nt=np.clip((nz[None,:]+.25)/1.05,0,1)
            sp=np.clip((z[:,None]-1.475)/.100,0,1)
            bronce=np.array([176,123,102])[None,None,:]
            claro=np.array([233,181,148])[None,None,:]
            variacion=.37+.49*nt*nt+.14*sp
            skin=bronce+(claro-bronce)*variacion[:,:,None]
            if p["fisico"]=="cabeza":
                us=(x1-240)*S
                vs=(y1-52)*S
                dibujo=np.stack([map_coordinates(detail[:,:,c],[vs,us],order=1,mode="constant",cval=0)
                                 for c in range(4)],axis=-1)
                blend=np.clip((nz[None,:]-.36)/.44,0,1)
                strength=blend*dibujo[:,:,3]/255
                patch=skin*(1-strength[:,:,None])+dibujo[:,:,:3]*strength[:,:,None]
                # Scalp coverage under the movable silhouette: skin never flashes
                # between two locks when seen above the temple from the side.
                lateral=np.clip((.54-nz[None,:])/.32,0,1)
                linea=np.clip((z[:,None]-1.598)/.012,0,1)
                cobertura=(lateral*linea)[:,:,None]
                raiz=np.array([39,40,50])[None,None,:]
                patch=(patch*(1-cobertura)+raiz*cobertura).astype(np.uint8)
            else:
                patch=skin.astype(np.uint8)
        ty,tx=divmod(t,4);out[ty*TILE:(ty+1)*TILE,tx*TILE:(tx+1)*TILE]=patch
    # Hair: broad, tapered highlight bands and deeper sides, independently of the skin UV.
    q=np.linspace(0,1,TILE)[None,:]
    yq=np.linspace(0,1,TILE)[:,None]
    co=(1+np.cos(q*math.tau))/2
    veta=.04*np.cos(q*math.tau*4.0+yq*5.2)+.035*np.sin(q*math.tau*7.0-yq*6.8)
    banda=np.exp(-((yq-.36-.065*np.sin(q*math.tau))/.16)**4)
    brillo=.14+.24*co+.27*banda*co+veta
    cabello=np.array([24,25,34])[None,None,:]+np.array([44,44,50])[None,None,:]*brillo[:,:,None]
    out[512:768,768:1024]=cabello.astype(np.uint8)
    pliegue=.72+.19*np.sin(yq*math.pi*2.9+.40*np.sin(q*math.tau))**2+.075*np.cos(q*math.tau)
    out[256:512,0:256]=(np.array([154,64,58])[None,None,:]*pliegue[:,:,None]).astype(np.uint8)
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
    secciones=[]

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
        inicio_material=len(faces)
        L=p["filas"];rows=[]
        if p["arco"]:
            signo,ini,fin=p["arco"];a0=signo*ini;a1=signo*fin; num=22
        else:
            a0=-math.pi*.5;a1=math.pi*1.5;num=N;signo=1
        if p["fisico"] in ("cabeza","cuello"):
            nuevas=[]
            for k,(b,c) in enumerate(zip(L,L[1:])):
                a=L[max(k-1,0)]; d=L[min(k+2,len(L)-1)]
                for n in range(3):
                    t=n/3
                    q=[.5*(2*vb+(-va+vc)*t+(2*va-5*vb+4*vc-vd)*t*t
                             +(-va+3*vb-3*vc+vd)*t*t*t)
                       for va,vb,vc,vd in zip(a,b,c,d)]
                    q[0]=lerp(b[0],c[0],t)
                    nuevas.append(q)
            L=nuevas+[L[-1]]
            num=52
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
        if p["fisico"] in ("cabeza","cuello"):
            secciones.append((inicio_material,len(faces),1))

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
    def lock(claves, normal, variante=0):
        """Sección ovalada y curva tangente. La punta termina en el silueteado."""
        vnormal=Vector(normal)
        rr=[]
        for k,(b,c) in enumerate(zip(claves,claves[1:])):
            a=claves[max(0,k-1)]; d=claves[min(len(claves)-1,k+2)]
            for n in range(5):
                f=n/5
                rr.append(tuple(.5*(2*vb+(-va+vc)*f+(2*va-5*vb+4*vc-vd)*f*f
                    +(-va+3*vb-3*vc+vd)*f*f*f) for va,vb,vc,vd in zip(a,b,c,d)))
        rr.append(claves[-1])
        section=[]
        for i,(x,y,z,w,d) in enumerate(rr):
            tang=(Vector(rr[min(i+1,len(rr)-1)][:3])-Vector(rr[max(i-1,0)][:3])).normalized()
            lat=tang.cross(vnormal).normalized(); nor=lat.cross(tang).normalized()
            st=[]
            for j in range(13):
                a=j*math.tau/12
                # A flattened root with a sculpted spine, thinning sharply at the ends.
                cresta=max(0,math.cos(a))**2
                lateral=math.sin(a)
                p=Vector((x*.995,y,z-.021))+lat*(lateral*max(.0007,w)*.84)
                p+=nor*(math.cos(a)*max(.0007,d)*.74+cresta*max(.0003,d)*.16)
                uv_=( (768+5+j*245/12)/SIZE,1-(512+10+i*219/(len(rr)-1) + variante)/SIZE )
                st.append(v(tuple(p),uv_,[("Torso",1.)]))
            section.append(st)
        for a,b in zip(section,section[1:]):
            for j in range(12):faces.append((a[j],a[j+1],b[j+1],b[j]))
        faces.append(tuple(reversed(section[0][:-1])));faces.append(tuple(section[-1][:-1]))

    # Crown shell over the skull. Each sculpted ribbon has its own flow and tip.
    inicio_pelo=len(faces)
    cap=[]
    for k in range(14):
        t=k/14
        f=math.cos(t*math.pi/2)
        ar=math.sin(t*math.pi/2)
        ring=[]
        for j in range(49):
            a=j*math.tau/48
            ca=math.cos(a);sa=math.sin(a)
            linea=1.539+.065*max(0,ca)**.75+.008*sa*max(0,ca)+.007*math.sin(5*a)
            x=(.092-.003*(1-t)**5)*sa*f-.005*t
            y=-.009+(.083-.002*(1-t)**6)*ca*f
            z=linea+(1.693-linea)*ar-.021
            ring.append(v((x,y,z),((786+(j/48)*203)/SIZE,1-(531+t*167)/SIZE),[("Torso",1.)]))
        cap.append(ring)
    cima=v((-.006,-.009,1.672),(.85,.37),[("Torso",1.)])
    for a,b in zip(cap,cap[1:]):
        for j in range(48):faces.append((a[j],a[j+1],b[j+1],b[j]))
    for j in range(48):faces.append((cap[-1][j],cap[-1][j+1],cima))
    for idx,(rs, normal) in enumerate([
        ([(.034,.008,1.692,.014,.008),(.018,.043,1.687,.029,.012),(-.011,.071,1.652,.024,.011),(-.026,.075,1.608,.013,.009),(-.011,.075,1.574,.001,.001)],(0,1,0)),
        ([(.010,.008,1.693,.011,.009),(-.021,.040,1.681,.027,.010),(-.056,.065,1.645,.026,.010),(-.077,.051,1.615,.018,.009),(-.074,.048,1.590,.001,.001)],(0,1,0)),
        ([(-.009,-.011,1.695,.014,.010),(-.050,.012,1.674,.025,.010),(-.078,.035,1.642,.029,.012),(-.092,.029,1.613,.018,.010),(-.099,.010,1.600,.001,.001)],(-.6,.8,0)),
        ([(.038,-.003,1.690,.014,.012),(.057,.037,1.666,.025,.011),(.072,.051,1.630,.023,.013),(.073,.050,1.601,.011,.009),(.053,.058,1.569,.001,.001)],(.4,1,0)),
        ([(.050,-.030,1.674,.017,.011),(.083,.001,1.650,.021,.013),(.092,.017,1.612,.019,.012),(.093,.025,1.574,.011,.010),(.074,.042,1.551,.001,.001)],(.7,.5,0)),
        ([(-.049,-.044,1.674,.018,.010),(-.084,-.010,1.642,.021,.014),(-.096,.009,1.596,.023,.014),(-.087,.018,1.562,.016,.009),(-.064,.040,1.544,.001,.001)],(-1,.45,0)),
        ([(.032,-.050,1.678,.017,.010),(.066,-.071,1.645,.028,.014),(.079,-.070,1.595,.021,.012),(.095,-.076,1.574,.001,.001)],(.65,-.8,0)),
        ([(-.018,-.031,1.686,.019,.009),(-.046,-.064,1.660,.029,.014),(-.073,-.074,1.614,.029,.013),(-.087,-.076,1.580,.001,.001)],(-.6,-.9,0)),
        ([(.018,-.027,1.690,.017,.011),(.022,-.065,1.660,.027,.013),(.012,-.084,1.616,.028,.013),(.020,-.086,1.576,.020,.008),(.008,-.069,1.549,.001,.001)],(0,-1,0)),
        ([(-.014,-.058,1.666,.015,.011),(-.027,-.077,1.624,.027,.011),(-.042,-.072,1.582,.018,.009),(-.057,-.061,1.543,.001,.001)],(-.45,-1,0)),
        ([(.057,-.043,1.660,.014,.010),(.074,-.065,1.621,.022,.011),(.072,-.061,1.576,.017,.009),(.065,-.046,1.540,.001,.001)],(.65,-1,0)),
        ([(.014,-.016,1.682,.013,.009),(.003,-.007,1.696,.010,.008),(-.023,.000,1.708,.007,.006),(-.038,-.016,1.704,.001,.001)],(0,1,.2)),
        ([(.053,-.033,1.645,.015,.010),(.085,-.039,1.618,.016,.011),(.098,-.044,1.588,.013,.009),(.107,-.037,1.572,.001,.001)],(1,-.35,0)),
        ([(-.054,-.031,1.644,.017,.011),(-.081,-.039,1.613,.018,.010),(-.098,-.033,1.586,.011,.009),(-.104,-.018,1.568,.001,.001)],(-1,-.35,0)),
        ([(.019,-.061,1.615,.017,.011),(.022,-.084,1.574,.027,.012),(.034,-.084,1.539,.019,.011),(.050,-.065,1.512,.001,.001)],(0,-1,0)),
        ([(-.013,-.061,1.604,.016,.010),(-.031,-.081,1.570,.023,.012),(-.049,-.078,1.534,.017,.011),(-.064,-.059,1.514,.001,.001)],(-.4,-1,0)),
        ([(.068,-.047,1.615,.015,.010),(.081,-.061,1.565,.017,.011),(.076,-.061,1.531,.010,.009),(.074,-.046,1.514,.001,.001)],(.8,-1,0)),
        ([(-.011,.043,1.683,.009,.006),(-.046,.065,1.657,.013,.007),(-.081,.056,1.629,.014,.006),(-.104,.038,1.609,.001,.001)],(-.30,.9,0)),
        ([(.052,.028,1.680,.010,.006),(.081,.036,1.663,.013,.008),(.098,.027,1.638,.015,.008),(.111,.005,1.623,.001,.001)],(.7,.7,0)),
        ([(-.072,-.015,1.640,.011,.007),(-.096,-.011,1.610,.013,.008),(-.104,-.015,1.581,.009,.008),(-.098,-.006,1.552,.001,.001)],(-.96,.15,0)),
        ([(.011,.047,1.687,.009,.007),(.003,.065,1.665,.013,.008),(-.011,.073,1.631,.010,.008),(-.008,.079,1.592,.001,.001)],(0,1,0)),
        ([(.052,-.036,1.676,.009,.008),(.072,-.049,1.647,.015,.012),(.086,-.052,1.610,.016,.010),(.095,-.038,1.584,.001,.001)],(.8,-.58,0)),
        ([(-.051,-.032,1.677,.010,.008),(-.070,-.044,1.647,.017,.011),(-.087,-.048,1.612,.014,.010),(-.094,-.039,1.586,.001,.001)],(-.8,-.58,0)),

    ]):
        lock(rs,normal,(idx%5)*2.4)
    secciones.append((inicio_pelo,len(faces),2))
    # Ears are volumes, not part of the facial projection.
    comienzo_orejas=len(faces)
    for side in (-1,1):
        accent([(side*.064,.006,1.513,.005,.005),(side*.071,.006,1.523,.008,.011),
                (side*.069,.002,1.534,.010,.013),(side*.067,-.001,1.544,.009,.010),
                (side*.064,-.003,1.551,.003,.004)],"Torso",(864,864))
    secciones.append((comienzo_orejas,len(faces),1))
    # Folded scarf around the lower neck. Its top edge leaves the jaw free.
    anillos=[]
    for k,(z,rx,ry) in enumerate([(1.372,.073,.057),(1.383,.081,.066),(1.395,.079,.067),
              (1.402,.072,.060),(1.409,.076,.064),(1.424,.068,.059),(1.433,.060,.054),
              (1.442,.062,.054),(1.451,.056,.049),(1.454,.051,.047)]):
        rv=[]
        for j in range(41):
            an=j*math.tau/40
            delta_z=.006*math.cos(an)+.008*math.sin(an)+.003*math.sin(3*an+k*.23)
            x=rx*math.sin(an)-.002
            y=.001+ry*math.cos(an)
            rv.append(v((x,y,z+delta_z),((5+j*245/40)/SIZE,1-(264+k*235/9)/SIZE),
                        [("Torso",1.)]))
        anillos.append(rv)
    for u,w in zip(anillos,anillos[1:]):
        for j in range(40):faces.append((u[j],w[j],w[j+1],u[j+1]))
    # The knot interrupts the ring's otherwise uniform outline.
    accent([(-.079,.047,1.395,.002,.004),(-.073,.050,1.400,.010,.007),
            (-.064,.052,1.413,.017,.012),(-.060,.050,1.425,.018,.013),
            (-.058,.047,1.437,.014,.011),(-.056,.039,1.447,.007,.006),
            (-.054,.033,1.450,.002,.002)],"Torso",red)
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
    atlas_img=bpy.data.images.load(str(ATLAS));atlas_img.pack()
    for nombre in ("Ilustracion_vestuario","Ilustracion_piel","Ilustracion_cabello"):
        mat=bpy.data.materials.new(nombre);mat.use_nodes=True
        b=mat.node_tree.nodes.get("Principled BSDF")
        b.inputs["Metallic"].default_value=0
        b.inputs["Roughness"].default_value=.92
        image=mat.node_tree.nodes.new('ShaderNodeTexImage');image.image=atlas_img
        mat.node_tree.links.new(image.outputs["Color"],b.inputs["Base Color"]);data.materials.append(mat)
    for primero,ultimo,mat in secciones:
        for pol in range(primero,ultimo):data.polygons[pol].material_index=mat
    for n in bones:ob.vertex_groups.new(name="Rig_"+n)
    for idx,dim in enumerate(pesos):
        for n,w in dim:
            if w>.0001:ob.vertex_groups["Rig_"+n].add([idx],w,"REPLACE")
    mod=ob.modifiers.new("Deformación continua","ARMATURE");mod.object=rig;mod.use_deform_preserve_volume=True
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"explorador.glb"),export_format="GLB",
                              export_animations=False,export_yup=True,export_texcoords=True,
                              export_skins=True,export_def_bones=True,export_image_format="AUTO")
    print("Export:", len(vertices),"vertices/",len(faces),"faces")

if __name__=="__main__":
    if "--atlas" in sys.argv:
        parser=argparse.ArgumentParser();parser.add_argument("--atlas",required=True)
        atlas(parser.parse_args().atlas)
    else:
        armar()
