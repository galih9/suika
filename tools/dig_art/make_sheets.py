"""Draws the pictures of Treasure Dig (scenes/desert/dig_game.gd) into assets/desert. Run: python3 tools/dig_art/make_sheets.py
dig_field.png      240x400  the desert behind it all; the game's 180 px are its middle
dig_frame.png      177x202  the wooden edge and the ground inside, its top left at (2, 129) of the game's 180
dig_sand.png       23x28    five looks of a square of sand, seen from above, with 5 px of its front
dig_treasures.png  48x48    mask, vase, collar, ruby, scarab; rows: found, small, small and still buried
dig_scorpion.png   27x29    two frames, then two happy ones
dig_flag.png       21x25    three frames
dig_shovel.png     40x40    digging in, pulled out, further out; its tip is at (20, 34)
dig_cats.png       48x56    explorer, fez, pharaoh's cloth; still, blinking, happy, sad
dig_tray.png       116x40   for the treasures, its top left at (4, 333)
dig_buttons.png    26x40    rows: shovel, flag; columns: off, on
dig_menu.png       140x56   the picture in the empire's menu"""
import os
from art import *
OUT=REPO+'assets/desert/'
def save(im,n):im.save(OUT+'dig_'+n+'.png',optimize=True)
def sheet(w,h,rows):
    s=Image.new('RGBA',(w*max(map(len,rows)),h*len(rows)))
    for y,r in enumerate(rows):
        for x,i in enumerate(r):s.alpha_composite(i,(x*w+(w-i.width)//2,y*h+(h-i.height)//2))
    return s
def tray():
    p=pic(116,40);X,Y=D.XX,D.YY;m=np.hypot(np.maximum(np.maximum(5-X,X-111),0),np.maximum(np.maximum(6-Y,Y-34),0))<=4
    p.put(m,ramp(WO,.70+.10*np.sin(Y*.5+2*np.sin(X*.05))));p.on(m&(Y<3.4),WO[3])
    for x in(5,111):
        for y in(6.5,33.5):p.on(ell(x,y,1.2,1.2),'5A3018')
    return p.done()
def button(k,on):
    p=pic(26,40,'6E3E10' if on else '6E5A44');X,Y=D.XX,D.YY;rr=lambda a,b,c,d,r:np.hypot(np.maximum(np.maximum(a+r-X,X-(c-r)),0),np.maximum(np.maximum(b+r-Y,Y-(d-r)),0))<=r
    y=1 if on else 2;p.put(rr(1,y,25,39,5),'C87A1C' if on else 'BDAF9C');t=rr(1,y,25,36.4,5);p.put(t,ramp(['FFB62E','FFD25A'],.9-.03*Y) if on else ramp(['EFE4D0','FFFBF2'],.9-.02*Y));p.on(t&~rr(2.2,y+1.2,23.8,35.2,4),'FFF3C0' if on else 'FFFFFF')
    im=p.done();i=shovel(.74) if k==0 else flag(0)
    im.alpha_composite(i,(13-i.width//2+(2 if k else 0),y+(0 if k else 2)));return im
def spade(tilt):
    i=shovel().rotate(-tilt,Image.NEAREST,expand=True);a=np.array(i);ys,xs=np.nonzero(a[...,3]);y=ys.max();x=int(np.median(xs[ys==y]))
    s=Image.new('RGBA',(40,40));s.alpha_composite(i.crop(i.getbbox()),(max(0,20-x+i.getbbox()[0]),34-y+i.getbbox()[1]));return s
def menu():
    im=Image.new('RGBA',(140,56));fl=frame().crop((BX,BY,BX+C*NX,BY+C*NY));im.paste(fl.crop((0,0,140,56)),(0,0))
    dug={(1,1),(2,1),(2,0),(3,0),(3,1),(1,2),(2,2),(3,2),(4,1),(4,0)}
    i=treasure('mask');im.alpha_composite(i,(48,6));i=scorpion(0)
    for y in range(-1,3):
        for x in range(-1,7):
            if (x,y) not in dug and not(x==0 and y==1):im.alpha_composite(tile((x*3+y*5)%5),(max(0,x*C+1),max(0,y*C+4))) if x*C+1>=0 and y*C+4>=0 else im.alpha_composite(tile((x*3+y*5)%5).crop((max(0,-x*C-1),max(0,-y*C-4),C,C+5)),(max(0,x*C+1),max(0,y*C+4)))
    im.alpha_composite(i,(-1+0,20)) if 0 else im.alpha_composite(i,(2,19))
    im.alpha_composite(flag(0),(118,20));s=spade(18);im.alpha_composite(s,(82,6))
    r=random.Random(3)
    for _ in range(12):x,y=r.randint(92,116),r.randint(24,44);ImageDraw.Draw(im).rectangle((x,y,x+1,y+1),fill=r.choice(['#FADD9E','#E0AC5E']))
    return im
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    save(scenery(),'field');save(frame().crop((2,129,179,331)),'frame')
    save(sheet(C,C+5,[[tile(v) for v in range(5)]]),'sand')
    K=list(KINDS);save(sheet(48,48,[[treasure(k) for k in K],[treasure(k,.5) for k in K],[ghost(k,.5) for k in K]]),'treasures')
    save(sheet(27,29,[[scorpion(0),scorpion(1),scorpion(0,True),scorpion(1,True)]]),'scorpion')
    save(sheet(21,25,[[flag(f) for f in range(3)]]),'flag');save(sheet(40,40,[[spade(18),spade(30),spade(42)]]),'shovel')
    k=cats()
    for f in range(4):                                             # the explorer's own little shovel
        i=Image.new('RGBA',(48,56));i.alpha_composite(shovel(.62),(4,31+0));i.alpha_composite(k[0][f]);k[0][f]=i
    save(sheet(48,56,k),'cats');save(tray(),'tray');save(sheet(26,40,[[button(b,o) for o in(0,1)] for b in(0,1)]),'buttons');save(menu(),'menu')
