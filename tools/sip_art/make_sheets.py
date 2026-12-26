"""Draws the sheets of Slide & Sip into assets/harvest. Run it from the project's folder, with Pillow and
numpy installed: python3 tools/sip_art/make_sheets.py
Don't run it over sheets that were edited by hand.

  sip_drinks.png  56x64, the ten drinks, foot at (28, 60)
  sip_orders.png  40x46, the same for the order bubbles and the next drink, foot at (20, 43)
  sip_small.png   24x26, the same in a cat's paw, foot at (12, 23)
  sip_table.png   180x250, the table: rows 150 to 400 of sip_field.png
  sip_field.png   240x400, the market square, with the sky of burrow_field.png
  sip_side.png    240x400, the square next to it, for wide screens
  sip_lights.png  240x24, a string of lamps; it goes on without a seam
  sip_cats.png    40x32, 2 columns (waiting; happy with a paw up) x 5 cats, middle at x 18, paws on row 24
"""
import math
from PIL import Image
from drinks import PICS
from scene import table,field,lights
OUT='assets/harvest/'
LINE=(42,31,46,255)
h=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4))+(255,)

def sheet(name,w,hh,foot,scale):
    s=Image.new('RGBA',(w*len(PICS),hh))
    for k,p in enumerate(PICS):
        z=scale(k);i=p.done(z);b=i.getbbox()
        # the foot of every picture ends up on the same row
        s.alpha_composite(i.crop((0,b[1],i.width,b[3])),(k*w+foot[0]-round(28*z),foot[1]+2-(b[3]-b[1])))
    s.save(OUT+name)

def scenery():
    table().crop((0,150,180,400)).save(OUT+'sip_table.png')
    old=Image.open(OUT+'burrow_field.png').convert('RGBA')
    field(old).save(OUT+'sip_field.png');field(old,True).save(OUT+'sip_side.png')
    lights().save(OUT+'sip_lights.png')

def tint(i,m):
    p=i.load()
    for y in range(i.height):
        for x in range(i.width):
            r,g,b,a=p[x,y]
            if a and r+g+b>250 and not(r>g+70 and b>g):p[x,y]=(int(r*m[0]),int(g*m[1]),int(b*m[2]),a)
    return i

def cats():
    B=Image.open(OUT+'burrow_cats.png').convert('RGBA');out=Image.new('RGBA',(80,160))
    # the row of burrow_cats.png and a tint for its fur
    for n,(row,m) in enumerate(((0,None),(2,None),(2,(.70,.74,.84)),(0,(.72,.62,.62)),(2,(1,.9,.72)))):
        for col,(f,top) in enumerate(((0,22),(2,21))):
            # the head, made even from its left half
            half=B.crop((f*48+12,row*56+top,f*48+24,row*56+top+18))
            hd=Image.new('RGBA',(24,18));hd.paste(half,(0,0));hd.paste(half.transpose(Image.Transpose.FLIP_LEFT_RIGHT),(12,0));q=hd.load()
            if f==2:
                for y in range(12,18):
                    for x in range(24):
                        if min(x,23-x)<(2 if y<14 else 3):q[x,y]=(0,0,0,0)
            fur,dk,pw=(h('F29A40'),h('D07A2A'),h('FFE3C2')) if row==0 else (h('F3F0EC'),h('D5CEC9'),h('FFFFFF'))
            z=Image.new('RGBA',(40,32));zp=z.load()
            for y in range(12,28):
                for x in range(40):
                    u=x+.5-18;a=abs(u)
                    if 15<=y<24 and a<9-max(0,18-y)*.6:zp[x,y]=dk if u>5 else fur
                    if y>=20 and 4<a<10 and not(y==27 and(a<5 or a>9)) and not(col and u>0):zp[x,y]=pw if y>=24 else fur
                    if col:                              # one arm goes up from the shoulder
                        t=max(0,min(1,((u-6)*8+(y+.5-21)*-6)/100));r=math.hypot(u-6-8*t,y+.5-21+6*t)
                        if r<2.6:zp[x,y]=pw if t>.72 else fur
            e=z.copy();ep=e.load()                       # one outline round body and limbs together
            for y in range(32):
                for x in range(40):
                    if zp[x,y][3]==0 and any(0<=x+a<40 and 0<=y+b<32 and zp[x+a,y+b][3] for a,b in((1,0),(-1,0),(0,1),(0,-1))):ep[x,y]=LINE
            for x in((10,12) if col else (10,12,23,25)):ep[x,26]=dk
            e.alpha_composite(hd,(6,0));out.alpha_composite(tint(e,m) if m else e,(col*40,n*32))
    out.save(OUT+'sip_cats.png')

sheet('sip_drinks.png',56,64,(28,60),lambda k:1.)
sheet('sip_orders.png',40,46,(20,43),lambda k:.68)
sheet('sip_small.png',24,26,(12,23),lambda k:(12.5+k*.55)/[27,34,41,47,46,51,55,58,60,59][k])
scenery();cats()
