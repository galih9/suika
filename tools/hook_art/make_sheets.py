"""Draws the sheets of Hook a Fish into assets/summer. Run: python3 make_sheets.py (needs numpy and Pillow).

hook_sea.png     240x172  sky and open sea, its bottom edge is the waterline
hook_water.png   240x300  the water below it
hook_bed.png     240x100  the seabed, its bottom edge is the bottom of the screen
hook_weed.png    26x48    seaweed: four waves across, three heights down, feet on the bottom edge
hook_dock.png    420x150  the dock from x -330 to 90, from 94 above the waterline to 56 below it
hook_cat.png     48x56    the fishing cat: two of it at rest, glad, sad
hook_rod.png     130x110  the rod, the paw at (60, 75): row 0 bent by 0 to 0.9, row 1 raised by 0 to 0.72 rad
hook_fish.png    48x48    the six fish: 24 turns of 15 degrees across, two rows a fish (the tail to one side and the other)
hook_small.png   16x12    the fish on the catch bar, two tails across, a row each
hook_bucket.png  26x25    the bucket: back, front
hook_bits.png    24x24    hook, worm, worm that's gone, float
hook_bar.png     38x182   the frame of the catch bar
hook_zone.png    19x42    its zone: with the float in it, and without
hook_gull.png    36x30    a seagull: four wing beats across, six sizes down
hook_menu.png    140x56   the picture in the island's menu
"""
from art import *
from fish import KINDS,fish
OUT=REPO+'assets/summer/'
def save(im,n):im.save(OUT+'hook_'+n+'.png')
def sheet(cells,w,h):
    im=Image.new('RGBA',(w*len(cells[0]),h*len(cells)))
    for y,row in enumerate(cells):
        for x,c in enumerate(row):im.alpha_composite(c,(x*w,y*h))
    return im
def put(im,w,h,x=0,y=0):
    o=Image.new('RGBA',(w,h));o.paste(im,(x,y));return o
def turn(kind,f,deg):return fish(kind,f).rotate(deg,Image.NEAREST)
def small(kind,f):
    q=fish(kind,f,.4);q=q.crop(q.getbbox());y=max(0,(q.height-12)//2);q=q.crop((0,y,min(16,q.width),min(q.height,y+12)));return put(q,16,12,(16-q.width)//2,(12-q.height)//2)
sea=scenery();save(sea.crop((0,0,FULL,WL)),'sea')
water,bed=seabed();w=water.crop((0,WL,FULL,H));deep=Image.new('RGBA',(FULL,300))
deep.paste(w.crop((0,w.height-1,FULL,w.height)).resize((FULL,300)));deep.paste(w,(0,0));save(deep,'water');save(bed.crop((0,H-100,FULL,H)),'bed')
save(sheet([[put(weed(f,h),26,48,0,44-h) for f in range(4)] for h in(40,34,24)],26,48),'weed')
save(dock(),'dock')
C=cats()[0];save(sheet([C],48,56),'cat')
save(sheet([[rod(70,b)[0] for b in range(10)],[rod(70+8*i,0)[0] for i in range(10)]],130,110),'rod')
save(sheet([[turn(k,f,15*i) for i in range(24)] for k in KINDS for f in(0,1)],48,48),'fish')
save(sheet([[small(k,f) for f in(0,1)] for k in KINDS],16,12),'small')
save(sheet([[bucket(0),bucket(1)]],26,25),'bucket')
save(sheet([[put(i,24,24) for i in(hook(),worm(),worm(False),bobber())]],24,24),'bits')
fr=barframe();save(fr.crop((BX-5,BY-5,BX+BW+18-5+5,BY+BH+5)),'bar')
save(sheet([[band(40,True),band(40,False)]],19,42),'zone')
save(sheet([[put(gull(f,k),36,30) for f in range(4)] for k in(1,.85,.7,.55,.45,.35)],36,30),'gull')
def menu():
    o=Image.new('RGBA',(140,56));o.paste(sea.crop((50,60,190,116)),(0,0));o.paste(water.crop((50,WL,190,WL+9)),(0,47))
    p=pic(140,56,'4A2516');X,Y=D.XX,D.YY;m=(X<62)&(Y>=41);p.put(m&(Y<47),ramp(WO,.8));p.put(m&(Y>=47)&(Y<51),ramp(WO,.3));p.on(m&(Y<47)&(X%8<.9),WO[0]);p.on(m&(np.abs(Y-47)<.5),WO[0]);o.alpha_composite(p.done())
    o.alpha_composite(C[2].crop((6,10,44,56)),(24,1));r,t=rod(70,5);o.alpha_composite(r.crop((8,45,130,110)),(0,0));tx=52+t[0]
    d=ImageDraw.Draw(o);d.line((tx,30+t[1],tx,34),fill=(235,246,252,255));o.alpha_composite(fish('clown'),(int(tx)-40,7))
    o.alpha_composite(bucket(0),(1,23));o.alpha_composite(turn('tang',0,90).crop((8,4,40,26)),(-2,9));o.alpha_composite(bucket(1),(1,23))
    for x in range(62,140):y=47+round(1.2*math.sin(x*.16));d.line((x,y-1,x,y),fill=(255,255,255,255))
    return o
save(menu(),'menu')
