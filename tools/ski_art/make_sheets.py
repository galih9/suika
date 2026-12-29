"""Draws the sheets of the ski race into assets/ski. Run it from the project's folder, with Pillow and
numpy installed: python3 tools/ski_art/make_sheets.py
Don't run it over sheets that were edited by hand.

  race_cats.png    46x66, a row per cat, columns: skiing (2), leaning left (2), leaning right (2), boost (2),
              tumbling, cheering (2). The skis stand on row 48, the middle is at x 23
  race_heads.png   28x26, the six cats' heads
  race_things.png  everything else on and beside the track; the regions are written to
              scripts/ski/ski_things.gd by this script
  race_track.png   164x256, the track with the banks on its sides; goes on without a seam from top to bottom
  race_snow.png    128x256, the snow beside it; goes on without a seam both ways
  race_menu.png    140x56, the picture for the resort's menu
"""
import os,sys
import numpy as np
from PIL import Image,ImageDraw
import pictures as P
OUT='assets/ski/';os.makedirs(OUT,exist_ok=True)
LANE=35;HALF=LANE*2
POSES=[('run',0,0),('run',1,0),('run',0,-1),('run',1,-1),('run',0,1),('run',1,1),('boost',0,0),('boost',1,0),('hit',0,0),('cheer',0,0),('cheer',1,0)]

def cats():
    s=Image.new('RGBA',(P.W*len(POSES),P.H*6))
    for k in range(6):
        for i,a in enumerate(POSES):s.paste(P.cat(k,*a),(i*P.W,k*P.H))
    s.save(OUT+'race_cats.png')
    h=Image.new('RGBA',(28*6,26))
    for k in range(6):h.paste(P.head(k),(28*k,0))
    h.save(OUT+'race_heads.png')

def shadow(rx,ry):
    im=Image.new('RGBA',(rx*2+1,ry*2+1));ImageDraw.Draw(im).ellipse((0,0,rx*2,ry*2),fill=(96,130,184,85));return im

def gate(cols,check):
    """a beam with a cap of snow on two posts; the game writes the word on it"""
    w=LANE*4+22;im=Image.new('RGBA',(w,40));d=ImageDraw.Draw(im)
    for x in(2,w-8):d.rectangle((x-1,6,x+6,39),fill='#33222E');d.rectangle((x,7,x+5,38),fill='#85502E');d.rectangle((x,7,x+1,38),fill='#CB9560')
    d.rectangle((0,4,w-1,23),fill='#33222E');d.rectangle((1,5,w-2,22),fill=cols[0]);d.rectangle((1,5,w-2,8),fill=cols[1]);d.rectangle((1,20,w-2,22),fill=cols[2])
    if check:
        for i in range(0,w-2):
            for y in range(5,23):
                if i<26 or i>w-29:im.putpixel((1+i,y),(255,255,255,255) if ((i//4 if i<26 else (w-3-i)//4)+(y-5)//4)%2 else (47,59,92,255))
    d.rectangle((0,1,w-1,5),fill='#5E86B8');d.rectangle((1,0,w-2,4),fill='white')
    for i in range(3,w-3,9):d.rectangle((i,4,i+4,5+(i%3)),fill='white')
    return im

def line():
    im=Image.new('RGBA',(LANE*4,15));d=ImageDraw.Draw(im)
    for i in range(LANE*4//5):
        for j in range(3):d.rectangle((i*5,j*5,i*5+4,j*5+4),fill='#2F3B5C' if (i+j)%2 else 'white')
    return im

def things():
    t={}
    for i in range(3):t['rock_%d'%i]=P.rock(i)
    t['log']=P.log();t['ice']=P.ice()
    for f in(0,1):
        t['ball_%d'%f]=P.ball(f);t['bolt_%d'%f]=P.bolt(f)
        for c in 'rb':
            for q in(0,1):t['flag_%s%d%d'%(c,q,f)]=P.flag(c,q,f)
        for k in range(6):t['fan_%d%d'%(k,f)]=P.fan(k,f)
    t['snowman']=P.snowman();t['line']=line()
    t['start']=gate(('#3C8BD8','#6DB6F4','#2563A8'),False);t['finish']=gate(('#E2434A','#FF7C74','#A8262E'),True)
    for n,r in dict(pine=(15,5),snowman=(11,4),fan=(8,3),rock=(18,6),log=(34,5),ball=(15,5),bolt=(9,3),cat=(14,9),jump=(14,5)).items():t['shadow_'+n]=shadow(*r)
    width=256;x=y=row=0;at={}
    for n,im in sorted(t.items(),key=lambda q:(-q[1].height,q[0])):
        if x+im.width>width:x=0;y+=row+1;row=0
        at[n]=(x,y,im.width,im.height);x+=im.width+1;row=max(row,im.height)
    s=Image.new('RGBA',(width,y+row))
    for n,im in t.items():s.paste(im,at[n][:2])
    s.save(OUT+'race_things.png')
    with open('scripts/ski/ski_things.gd','w',newline='\n') as f:
        f.write('class_name SkiThings\nextends RefCounted\n\n## Where everything is on assets/ski/race_things.png. Written by tools/ski_art/make_sheets.py.\n\nconst AT := {\n')
        for n in sorted(at):f.write('\t"%s": Rect2(%d, %d, %d, %d),\n'%((n,)+at[n]))
        f.write('}\n')
    return t

def lumps(a,r,x0,x1,n,cols):
    hh,w=a.shape[:2];Y,X=np.mgrid[0:hh,0:w]
    for i in range(n):
        for c,al,rx,ry in cols:
            cx=r.uniform(x0,x1);cy=r.uniform(0,hh);rx=r.uniform(*rx);ry=r.uniform(*ry)
            for o in(-hh,0,hh):
                for q in(-w,0,w) if x0==0 else(0,):
                    m=((X-cx-q)/rx)**2+((Y-cy-o)/ry)**2<1;a[m]=a[m]*(1-al)+np.array(c)*al

def ground():
    hh=256;r=np.random.RandomState(4)
    a=np.zeros((hh,128,3));a[:]=(238,245,254)
    lumps(a,r,0,128,40,[((206,223,243),.55,(6,14),(3,6)),((255,255,255),.8,(6,12),(2,5))])
    snow=a.astype(np.uint8);Image.fromarray(snow).save(OUT+'race_snow.png')
    w=HALF*2+24;mid=w/2;b=np.zeros((hh,w,4));Y,X=np.mgrid[0:hh,0:w];u=X-mid+.5;t=np.abs(u)<HALF
    c=np.zeros((hh,w,3));c[:]=(247,251,255);c[(X%5)==1]=(230,240,251)               # groomed snow
    for i in range(26):
        cx=r.uniform(12,w-12);cy=r.uniform(0,hh)
        for o in(-hh,0,hh):m=((X-cx)/12.5)**2+((Y-cy-o)/7)**2<1;c[m]=c[m]*.75+np.array((214,230,248))*.25
    for l in(1,2,3):                                                                  # lane lines sprayed blue on the snow
        x=int(mid+(l-2)*LANE);m=((X==x)|(X==x-1))&(Y%32<16);c[m]=(150,196,238)
    b[...,:3]=c;b[...,3]=np.where(t,255,0)
    for s in(-1,1):                                                                   # the bank of snow along the edge
        q=u*s-HALF+(1.2*np.sin(Y*2*np.pi/64)+.8*np.sin(Y*2*np.pi/32+1)).round()
        b[(u*s>0)&(q<0),3]=255
        for lo,hi,col in((-4,0,(196,216,240) if s<0 else(214,229,247)),(0,1,(140,172,214)),(1,5,(255,255,255)),(5,7,(222,234,249)),(7,9,(188,209,236))):
            m=(u*s>0)&(q>=lo)&(q<hi);b[m]=col+(255,)
        b[(u*s>0)&(q>=9),3]=0
    Image.fromarray(b.astype(np.uint8)).save(OUT+'race_track.png')
    return Image.fromarray(b.astype(np.uint8)),Image.fromarray(snow).convert('RGBA')

def menu(t,track,snow):
    """three cats side by side on the track; the top 8 rows are cut off in the resort's menu"""
    im=Image.new('RGBA',(140,56));im.paste(snow,(0,0));im.paste(snow,(128,0));im.alpha_composite(track.crop((12,0,152,56)))
    def put(p,x,y):
        q=Image.new('RGBA',im.size);q.paste(p,(x,y));im.alpha_composite(q)
    put(t['shadow_rock'],1,46);put(t['rock_0'],-3,23)
    for k,pose,x,y in((1,('run',0,1),18,-2),(0,('boost',0,0),48,-4),(2,('run',0,-1),80,-2)):put(t['shadow_cat'],x+11,y+42);put(P.cat(k,*pose),x,y)
    put(t['shadow_bolt'],116,46);put(t['bolt_0'],111,20)
    im.convert('RGB').save(OUT+'race_menu.png')

os.makedirs('scripts/ski',exist_ok=True)
cats();t=things();track,snow=ground();menu(t,track,snow)
