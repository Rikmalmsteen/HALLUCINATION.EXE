"""Generate original game material maps. Requires Python, NumPy, Pillow and SciPy."""
from pathlib import Path
import math
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import map_coordinates, gaussian_filter

OUT = Path(sys.argv[1])
OUT.mkdir(exist_ok=True, parents=True)
rng = np.random.default_rng(413)
H, W = 1024, 2048
y,x = np.mgrid[0:H,0:W].astype('f')
X,Y = (x/W-.5)*4.16, (.5-y/H)*2.0


def field(px, py, warp=0):
    cells = rng.standard_normal((int(H/py)+6,int(W/px)+6)).astype('f')
    return map_coordinates(cells, [(y+warp)/py+2, x/px+2], order=1, mode='reflect')


def clamp(a):
    return np.clip(a,0,1)


def rgb(data):
    return Image.fromarray(np.uint8(np.clip(data,0,255)))


def marks(n, long=False):
    strokes = Image.new("L",(W,H))
    pen = ImageDraw.Draw(strokes)
    for i in range(n):
        xx, yy = rng.uniform([0,0],[W,H])
        if i%2 == 0:
            yy = rng.normal(920,68)
        angle = rng.uniform(-math.pi,math.pi)
        length = (12 if long else 2) + rng.exponential(45 if long else 6)
        dx,dy = math.cos(angle)*length, math.sin(angle)*length
        p = [(xx+t*dx,yy+t*dy+math.sin(t*3)*length*.023) for t in (0,.25,.5,.75,1)]
        pen.line(p, fill=int(rng.uniform(32,185)),width=rng.choice([1,1,1,2]))
    return np.asarray(strokes).astype('f')/255


# Irregular growth rings and narrow pores run parallel to the long apron.
warp = field(306,151)*13+field(135,82)*3+field(78,33)*.99+field(21,8)*.48
for cx,cy,r in [(228,181,70),(695,793,80),(1753,560,60),(1392,275,96)]:
    dx,dy=(x-cx)/r,(y-cy)/(.44*r)
    warp += 21*dy*np.exp(-(dx*dx+dy*dy))
pore = field(10,1,warp)
curl = field(187,9,warp)
grain = (y+warp)*.47+curl*.37
fine = field(1,1)
mottle = field(81,69)*.56 + field(24,16)*.36 + field(6,5)*.24
value = (field(237,49,warp)*7+field(160,3,warp)*3.9+curl*3.2+pore*5
         -clamp(.24-np.cos(grain))*4-clamp(-pore-1)*12+mottle*6+fine*4.8)
# Edge coordinates unfold around the rounded lip down onto the front face.
distance = np.minimum(1.96-np.abs(X), .86-np.abs(Y))
edge = np.exp(-np.abs(distance-.008)*39)
contact = np.exp(-((X/1.04)**2+((Y+.744)/.23)**2)*1.7)
foot = np.maximum(abs(X)/.57,abs(Y-.026)/.43)
abrasion = edge*(.7+field(142,46)*.32) + .27*contact+.14*np.exp(-((foot-1)*9)**2)
scuff = clamp(1.36*abrasion+field(14,4)*.26+field(3,2)*.34+fine*.21-.76)
chips = clamp(scuff*2.7)*clamp(abrasion*1.9)
cut = marks(232,True)*.64+marks(3150)
cut *= .48+.7*clamp(.46+fine*.43)
wear = clamp(chips*.86 + cut*.92)
# Dry water marks at the mug's former positions and a few small ink stains.
stain = np.zeros_like(x)
for cx,cy,r in [(-1.34,-.53,.145),(-1.332,-.538,.141),(-1.64,.24,.135),
                (1.55,-.482,.071),(1.603,-.505,.015),(1.59,-.552,.009)]:
    radius = np.hypot(X-cx,Y-cy)+field(5,5)*.0019
    stain += (np.exp(-((radius-r)/.005)**2)*.47+.12*(radius<r))*clamp(.78+field(36,28)*.43)
base = np.array([94.,48.,29.])+value[:,:,None]*[1,.76,.53]
base += (abrasion*19)[:,:,None]*[1,.77,.48]
base += wear[:,:,None]*[92,70,43]
base *= (1-clamp(stain*.85)[:,:,None])
base -= (np.roll(cut,1,axis=0)*31)[:,:,None]
rgb(base).save(OUT/'Walnut.jpg',quality=94,subsampling=0)
rough = .39+.04*mottle+.026*pore+.028*fine-.105*contact+.19*wear+.22*stain
# Packed glTF ORM and tangent normal maps.
packed = np.stack([np.ones_like(x),clamp(rough),np.zeros_like(x)],axis=2)
rgb(255*packed).resize((1024,512),Image.Resampling.LANCZOS).save(OUT/'Finish.png')
height = (pore*.044 + value*.0019 - cut*.47 - chips*.3 + fine*.017)
dy,dx = np.gradient(gaussian_filter(height,.56))
norm = np.stack([-dx,dy,np.ones_like(x)],axis=2)
norm /= np.linalg.norm(norm,axis=2)[:,:,None]
rgb(127.5+127.5*norm).resize((1024,512),Image.Resampling.LANCZOS).save(OUT/'Pores.png')


# One sheet atlas contains the forms, drawer inserts, inventory plate and stamp pad.
paper=Image.new("RGB",(1024,1024),(199,170,119))
pen=ImageDraw.Draw(paper)
ink=(62,49,34)
red=(121,29,25)


def label(x,y,words,size,fill=ink,heavy=False,anchor='lt'):
    font=ImageFont.truetype("DejaVuSansMono"+("-Bold" if heavy else "")+".ttf",size)
    pen.text((x,y),words,font=font,fill=fill,anchor=anchor)


def seal(x,y,w,words):
    pen.rectangle((x,y,x+w,y+53),outline=red,width=4)
    pen.rectangle((x+5,y+5,x+w-5,y+48),outline=red,width=1)
    label(x+w/2,y+26,words,25,red,True,"mm")


for col in (0,512):
    a=col+32
    pen.rectangle((col,0,col+511,735),fill=(209,187,145) if col==0 else (193,161,114))
    label(a,42,"C.I.B.",37,heavy=True)
    label(a+150,40,"CIVIL IMAGE BUREAU",20,heavy=True)
    label(a+150,67,"DEPT. OF RECONSTRUCTION",14)
    pen.line((a,94,a+446,94),fill=ink,width=4)
    label(a,110,["OPERATOR PRESENCE REGISTER","CORRECTION REQUEST"][col//512],23,heavy=True)
    label(a,148,"STATION  04             FILE  0001",16,red,True)
    pen.rectangle((a,184,a+446,558),outline=ink,width=2)
    for j in (65,262,335):
        pen.line((a+j,184,a+j,558),fill=ink,width=2)
    for off,t in zip((6,74,270,344),("REF","RECORD","TIME","STATUS")):
        label(a+off,197,t,14,heavy=True)
    for j in range(10):
        row=218+j*34
        pen.line((a,row,a+446,row),fill=ink,width=1)
        if j<6:
            for off,t in zip((7,74,271,344),(f"{j+1:03d}","SUBJECT 0001",f"00:{[4,11,14,20,39,58][j]:02d}",["OPEN","MISSING","MISSING","PRESENT","FOUND","PENDING"][j])):
                label(a+off,row+10,t,14)
    label(a,584,"SIGNATURE OF OPERATOR",13)
    pen.line((a,635,a+194,635),fill=ink,width=2)
    seal(a+225,579,217,"UNRESOLVED" if not col else "REJECTED")
    label(a,672,"CIB / 43-B     RETAIN BOTH COPIES     01/01",14)

for j,name in enumerate(["INTAKE","PENDING","RETURNED","APPROVED","REJECTED","C.I.B.   04"]):
    u,v=(j%3)*340,740+(j//3)*100
    pen.rectangle((u,v,u+339,v+99),fill=ink if j==5 else (180,151,108))
    label(u+170,v+49,name,38,(207,171,105) if j==5 else ink,True,"mm")
pen.rectangle((0,940,1023,1023),fill=(125,92,60))
label(42,965,"EVIDENCE   /   0001",33,ink,True)
seal(515,953,429,"PRESENCE RECORDED")
fibres = (fine[:,:1024]*6 + field(12,10)[:,:1024]*3+field(148,130)[:,:1024]*5)
rgb(np.asarray(paper)+fibres[:,:,None]).save(OUT/'Bureau.jpg',quality=95,subsampling=0)

