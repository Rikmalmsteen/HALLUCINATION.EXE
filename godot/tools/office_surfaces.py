"""Packed game surfaces for the C.I.B. records room. Run with system Python."""
from pathlib import Path
import sys
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter

out = Path(sys.argv[1])
out.mkdir(exist_ok=True, parents=True)
rng = np.random.default_rng(411)
dice = random.Random(411)


def noise(scale, sy=None):
    a = rng.standard_normal((max(2, round(h/(sy or scale))), max(2, round(w/scale)))).astype("f")
    return np.asarray(Image.fromarray(a).resize((w, h), Image.Resampling.BICUBIC))


def save(file, array):
    Image.fromarray(np.uint8(array.clip(0, 255))).save(out/file, quality=91, subsampling=0)


# Unevenly distempered plaster, nicotine above the dado and drips below it.
h, w = 1024, 2048
y, x = np.indices((h, w), dtype="f")
coarse = noise(125)*10 + noise(27)*6 + noise(6)*4 + noise(1)*7
leaks = noise(3, 92)*.26 + noise(25, 182)*.48 + noise(100)*.53
chips = noise(11) + noise(3)*.65 + noise(1)*.52
edge = 1 - np.exp(-np.minimum(x,w-x)/94)*.42 - np.exp(-np.minimum(y,h-y)/87)*.32
dirty = leaks + np.maximum(0,(90-y)/79) + .62*np.exp(-abs(568-y)/19)
light = (edge - np.maximum(0,dirty-.28)*.18).clip(.25,1)
a = np.where((y+noise(4)*1.8 < 568)[:,:,None], [159,140,105], [80,87,68])
a = a*light[:,:,None] + coarse[:,:,None]
a[(chips + dirty*.77) > 3.75] *= .46
a[(chips + dirty*.77) < -3.4] += 33
fractures = Image.new("L", (w,h))
pen = ImageDraw.Draw(fractures)


def crack(x,y,angle,n,strength):
    for i in range(n):
        d = dice.uniform(-.78,.78)
        nx,ny = x+np.sin(angle+d)*5, y+np.cos(angle+d)*5
        pen.line((x,y,nx,ny), int(strength*(1-i/n)**.36))
        x,y = nx,ny
        if n>14 and dice.random()<.085:
            crack(x,y,angle+d*1.67,int(n*.26),strength*.67)


for i in range(24):
    crack(dice.randrange(w),dice.choice([4,568,84]),dice.uniform(-1.1,1.1),dice.randint(24,92),dice.randint(36,80))
f = np.asarray(fractures,dtype='f')
save("Distemper.jpg",a-(f+gaussian_filter(f,3)*1.5)[:,:,None])

# Shared abrasion multiplier. The second map has extra edge wear and ghost handles.
h = w = 1024
y, x = np.indices((h,w),dtype='f')
m = noise(100)*6 + noise(19)*6 + noise(4)*5 + noise(1)*10 + noise(2,79)*3
wear = noise(8)*.6 + noise(2)*.7 + noise(1)*.56
m -= (wear>2.16)*70
scratches = Image.new("L",(w,h))
pen = ImageDraw.Draw(scratches)
for _ in range(475):
    u,v = dice.randrange(w),dice.randrange(h)
    pen.line((u,v,u+dice.uniform(-56,56),v+dice.gauss(0,8)),dice.randint(20,93))
scratch = np.array(scratches,dtype="f")
save("Grime.jpg", (m-scratch+222)[:,:,None]*[1,.996,.981])
edges = np.minimum(np.minimum(x,w-1-x),np.minimum(y,h-1-y)*.51)
peel = np.exp(-edges/20)
marks = m*.61 + noise(4,148)*2.5
for u,v,dx,dy in [(512,240,174,90),(390,620,50,80),(634,620,50,80)]:
    marks -= 37*np.exp(-((x-u)/dx)**2-((y-v)/dy)**2)
panel = (marks+scratch*.5)[:,:,None] + [92,96,73]
panel += (peel*19)[:,:,None]
panel[wear+peel*2.7>3.1] = [62,45,29]
panel[wear+peel*2.7>3.55] = [166,142,107]
save("Patina.jpg",panel)

# Paper atlas. The room on the plan has no entrance.
page = Image.new("RGB",(w,h),(204,178,132))
p = ImageDraw.Draw(page)
ink = (57,49,39)
red = (123,45,24)


def txt(x,y,s,pt,color=ink):
    font=ImageFont.truetype("DejaVuSansMono-Bold.ttf",pt)
    p.text((x,y),s,font=font,fill=color,anchor="lt")


def form(x,y,width,height,title,code):
    p.rectangle((x,y,x+width,y+height),(223,199,154))
    txt(x+15,y+16,title,17)
    txt(x+15,y+44,"C.I.B.   /   "+code,12,red)
    p.line((x+15,y+63,x+width-15,y+63),ink,3)
    for i in range(y+82,y+height-32,32):
        p.line((x+15,i+15,x+width-15,i+15),ink)
        for j in range(3):
            u = x+15+j*(width-30)//3
            if j:
                p.line((u,i-17,u,i+15),ink)
            for k in range(dice.randrange(3,12)):
                p.rectangle((u+6+k*5,i,u+9+k*5,i+dice.randrange(4,9)),ink)


form(0,0,320,472,"REGISTER OF ABSENCES","A   04-11")
form(329,0,320,472,"STAFF RETENTION","INDEX 37")
p.rectangle((362,329,607,384),fill=(215,186,142),outline=red,width=4)
txt(378,345,"DISCONTINUED",27,red)
p.rectangle((0,485,500,1023),(204,184,139))
txt(26,505,"04    /    RECONSTRUCTION PLAN",19)
p.rectangle((28,546,471,949),outline=ink,width=2)
for i in range(39):
    p.line((50+10*i,552,50+10*i,941),(182,164,119))
    p.line((32,552+10*i,462,552+10*i),(182,164,119))
for x0,y0,x1,y1 in [(59,584,218,748),(218,584,432,668),(279,666,432,914),
                     (59,807,279,914),(59,748,152,808),(156,666,218,748)]:
    p.rectangle((x0,y0,x1,y1),outline=ink,width=8)
    p.rectangle((x0+14,y0+31,x0+36,y0+53),outline=ink,width=3)
    p.line((x0+7,y0+11,x0+49,y0+11),ink,2)
p.ellipse((114,629,253,777),outline=red,width=7)
p.line((181,706,329,869,392,869),red,4)
txt(26,971,"ACCESS   /   NO CORRESPONDING DOOR",17,red)
# A single vanishing point and repeated doors for the instant print.
p.rectangle((660,0,1023,425),(228,207,167))
for i in range(162):
    c = i/162
    p.rectangle((679+i,16+i,1004-i,349-i),outline=tuple(int(k*(.33+c*.69)) for k in (93,76,45)))
    p.line((679+i,16+i,679+i,349-i),tuple(int(k*(.33+c*.69)) for k in (112,91,54)))
for i in (0,81,125):
    u=679+i
    v=1004-i
    d=(163-i)*.30
    for side,k in [(u,1),(v,-1)]:
        p.polygon([(side,44+i*.83),(side+k*d,44+i*.83+d*.83),
                   (side+k*d,349-i-d),(side,349-i)],(21,19,14))
    p.rectangle((809+i*.2,57+i*.74,873-i*.2,70+i*.68),(245,207,132))
    p.rectangle((822+i*.1,292-i*.70,860-i*.1,299-i*.70),(134,106,65))
p.rectangle((827,167,854,202),(22,18,14))
txt(684,368,"04-B     /     03:17",22)
for i,s in enumerate(["A   /   0001","B   /   0001","C   /   0001","D   /   0001","REMAINS","FAMILY  04","C I B   -   08"]):
    row=432+84*i
    p.rectangle((660,row,1023,row+76),[(193,160,103),(221,195,152)][i%2])
    txt(691,row+20,s,34)
# Perforated fanfold paper seen unrolled at the back of the printer.
p.rectangle((509,485,652,1023),(235,216,178))
for i in range(495,1016,14):
    for u in (514,646):
        p.ellipse((u-2,i-2,u+2,i+2),ink)
    if i%7==5:
        p.line((525,i,635,i),(184,159,112))
for i in range(25):
    p.line((527,531+i*5,dice.randrange(556,634),531+i*5),ink)
save("Registry.jpg",np.asarray(page,dtype="f")+(m*1.08+noise(12)*4)[:,:,None])
