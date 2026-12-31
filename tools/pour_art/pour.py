"""Pictures of the pouring mini-game of the Midnight Pub, 180 x 320. The arrangement follows the video kiki sent (Root Bear on
Playdate): a big customer on the left, a paw that shows the line, one tap and one big glass on the right, a tip jar and a
watch on the bar, and a plain wall. The cats, the tap and the colours are our own. Smooth shapes from tools/sip_art/drinks.py."""
import os,sys,math,functools
REPO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..',''); sys.dont_write_bytecode=True
sys.path.insert(0,REPO+'tools/sip_art')
import numpy as np
from PIL import Image,ImageDraw,ImageFont
import drinks as D
from drinks import rgb,ramp,ell,poly,tube
D.TILT=.16; D.S=5                                                 # we look at the bar almost from the front
W,H=180,320; BAR=254                                       # the bar hides everything below this row
INK='1C1220'; WALL=('38222E','44293A','553446'); BRASS=['8A5420','C98A2E','F2BE4C','FFE7A0']; WOOD=['5A3024','82492F','AE6B42','D0905C']
SODA=['1F5FB8','2E86E0','55B4F6']; FOAM=['B9D8EE','E4F3FB','FFFFFF']
def pic(w,h,line=INK): D.size(w,h); return D.Pic(line)
hx=lambda c:tuple(int(v) for v in rgb(c))
from cats import cat,paw,WHO,HX,HY                         # the customers are drawn in cats.py
# --- one big glass: 64 x 106, its foot's middle at (32, 100)
KS=[(8,19.5),(26,21.5),(50,18.6),(100,13.6)]; BRIM,FLOOR=12.5,94.; prof=D.spline(KS)
def width(y): return prof(np.asarray(y,float))
@functools.lru_cache(None)
def glass(level,foam,line):
    """level: the row of the soda's top; foam: how thick the foam on it is; line: the row the cat asks for."""
    D.CX=32; p=pic(64,106,'E4F0F8'); X,Y=D.XX,D.YY; w=width(Y); out=D.vessel(8,100,prof); p.put(out,'76647C'); u=(X-32)/w
    inn=(np.abs(X-32)<w-2.2)&(Y<FLOOR); p.on(inn&(Y>9),'5E4660'); p.on(out&(Y>FLOOR+.4),'A8B8CC')
    L=min(level,FLOOR); liq=inn&(Y>L); p.on(liq,SODA[1]); p.on(liq&(u>.45),SODA[0]); p.on(liq&(u<-.62),SODA[2])
    for a,b in((-.35,5),(.2,11),(-.1,19),(.4,24),(-.5,30),(.1,37),(-.25,45),(.3,52)):
        yy=FLOOR-b; 
        if yy>L+3: p.on(ell(32+a*float(width(yy)),yy,1.1,1.1),'BFE6FF')
    if foam>.6:
        f=inn&(Y<=L+.6)&(Y>L-foam); p.on(f,FOAM[1]); p.on(f&(u>.5),FOAM[0]); 
        for i in range(9):                                # bubbly edges
            a=-.86+i*.215; q=32+a*float(width(L-foam)); p.on(ell(q,L-foam+.6,2.5,1.5)&(np.abs(X-32)<w-2.2),FOAM[2]); p.on(ell(q+2,L+.6,1.9,1.5)&(np.abs(X-32)<w-2.2),FOAM[1])
            if foam>8: p.on(ell(32+((i*7)%9-4)*3.5,L-foam*(.25+.5*((i*5)%7)/7),1.2,1.1)&f,FOAM[2] if i%2 else FOAM[0])
    mouth=ell(32,8,19.5,3.1); p.put(mouth,'E4F0F8'); p.put(ell(32,8,17.6,1.9),'5E4660')
    p.on((np.abs(u+.70)<.075)&(Y>18)&(Y<62),'FFFFFF',.75); p.on((np.abs(u+.70)<.075)&(Y>66)&(Y<72),'FFFFFF',.75)
    if line:
        for q in np.arange(-.9,.9,.36): m=(u>q)&(u<q+.235)&(np.abs(Y-line)<1.05); p.on(D.grow(m,1),INK); 
        for q in np.arange(-.9,.9,.36): p.on((u>q)&(u<q+.235)&(np.abs(Y-line)<1.05),'FFE27A')
    D.CX=28; return p.done()
# --- the tap: 96 x 76; the spout's end at (42, 72)
@functools.lru_cache(None)
def tap(pull):
    """pull 0..1: the lever comes down."""
    p=pic(96,76,'2A1614'); X,Y=D.XX,D.YY; f=lambda a:np.clip(a,0,1)
    m=(X>42)&(X<84)&(np.abs(Y-44)<6); p.put(m,ramp(BRASS,.86-.085*(Y-38))); m=(X>60)&(X<65)&(np.abs(Y-44)<8.4); p.edge(m); p.put(m,ramp(BRASS,.88-.062*(Y-36)))
    m=(np.abs((X-80)/7)**2.4+np.abs((Y-44)/17)**2.4)<1; p.edge(m); p.put(m,ramp(BRASS,.84-.026*(Y-29)-.01*(X-80)))
    m=(np.abs(X-42)<6.4-.10*np.clip(Y-50,0,18))&(Y>44)&(Y<70); p.edge(m); p.put(m,ramp(BRASS,.72-.075*(X-42))); m=(np.abs(X-42)<6.6)&(Y>66)&(Y<72); p.edge(m); p.put(m,ramp(BRASS,.80-.07*(X-42)))
    m=(np.abs((X-42)/12)**2.6+np.abs((Y-44)/11.5)**2.6)<1; p.edge(m); p.put(m,ramp(BRASS,.72-.030*(X-42)-.040*(Y-44))); p.on(ell(37.6,38.6,2.8,1.9),'FFFBE2')
    m=(np.abs(X-42)<3.6)&(Y>26)&(Y<34); p.edge(m); p.put(m,ramp(BRASS,.74-.09*(X-42))); m=ell(42,22,7.6,7.2); p.edge(m); p.put(m,ramp(BRASS,.72-.045*(X-42)-.05*(Y-22))); 
    p.on(ell(42.4,22.4,4.4,4.2)&~ell(40.2,20.9,3.8,3.6),'7A4418')
    a=-.52+pull*.98; c,s=-math.cos(a),math.sin(a); d=(X-38)*c+(Y-44)*s; e=-(X-38)*s+(Y-44)*c      # the lever, to the left
    m=(d>0)&(d<16)&(np.abs(e)<2.3); p.edge(m); p.put(m,ramp(BRASS,.68+.12*e)); g=np.clip((d-14)/22,0,1); m=(d>14)&(d<34)&(np.abs(e)<3.4+1.9*np.sin(g*2.2))|ell(38+34*c,44+34*s,4.8,4.8); p.edge(m); p.put(m,ramp(WOOD,.66+.085*e)); m=(d>13)&(d<16.5)&(np.abs(e)<4); p.edge(m); p.put(m,ramp(BRASS,.7+.09*e))
    return p.done()
SPOUT=(42,72)
FONT=REPO+'assets/fonts/Fredoka-Bold.ttf'
def pixtext(im,t,x,y,size,col):
    """Text in whole pixels."""
    f=ImageFont.truetype(FONT,size); m=Image.new('L',im.size); ImageDraw.Draw(m).text((x,y),t,font=f,fill=255,anchor='mm'); im.paste(Image.new(im.mode,im.size,hx(col)+((255,) if im.mode=='RGBA' else ())),(0,0),m.point(lambda v:255*(v>110)))
def wall():
    """A plain, dark wall with lamplight on it, and the tall sign board that the tap comes out of."""
    yy,xx=np.mgrid[0:H,0:W]; k=np.clip(1-np.hypot((xx-84)/118,(yy-168)/132),0,1)*2.3; bay=(xx%2*.5+(yy%2)*.75)%1; i=np.clip(np.floor(k+bay*.55-.2),0,2).astype(int)
    im=Image.fromarray(np.array([rgb(c) for c in WALL])[i].astype('uint8')).convert('RGBA'); p=pic(30,176,'2A1614'); X,Y=D.XX,D.YY
    m=(X>2)&(Y>2)&(Y<172); p.put(m,ramp(BRASS,.62-.03*X)); m=(X>5)&(Y>5.4)&(Y<168.6); p.put(m,'243564'); p.on(m&(X<7),'18244A'); im.alpha_composite(p.done(),(156,12))
    for j,ch in enumerate('MOON SODA'): pixtext(im,ch,171,30+j*11,13,'FFE9B0') if ch!=' ' else None
    return im
def bar():
    im=Image.new('RGBA',(W,H-BAR)); d=ImageDraw.Draw(im); r=__import__('random').Random(8); d.rectangle((0,0,W,H-BAR),fill=hx(INK)); d.rectangle((0,1,W,46),fill=hx('B4703F'))
    d.line((0,1,W,1),fill=hx('E8AE72')); d.line((0,2,W,2),fill=hx('CC8850'))
    for y in(14,30): d.line((0,y,W,y),fill=hx('7E4629')); d.line((0,y+1,W,y+1),fill=hx('C88450'))
    for _ in range(30): x,y=r.randrange(-20,W),r.choice((6,8,10,19,22,26,35,38,42)); d.line((x,y,x+r.randrange(10,44),y),fill=hx(r.choice(('9C5C34','C07C48'))))
    for x,y in((58,22),(118,37)): d.ellipse((x,y,x+9,y+4),fill=hx('8A4E2C')); d.ellipse((x+2,y+1,x+7,y+3),fill=hx('6E3B22'))
    d.rectangle((0,46,W,48),fill=hx('D89A5E')); d.line((0,49,W,49),fill=hx(INK)); d.rectangle((0,50,W,H-BAR),fill=hx('7A452C')); d.line((0,50,W,50),fill=hx('5A3024'))
    for x in range(20,W,40): d.line((x,51,x,H-BAR),fill=hx('5A3024'))
    return im
@functools.lru_cache(None)
def jar(n):
    """The tip jar: it fills with coins."""
    p=pic(40,48); X,Y=D.XX,D.YY; m=(np.abs((X-20)/16)**3+np.abs((Y-28)/17)**3)<1; p.put(m,'8CA6BC'); q=(np.abs((X-20)/14)**3+np.abs((Y-28)/15)**3)<1; p.on(q,'5E4660'); h=min(24,4+n*.42); p.on(q&(Y>43-h),'E0A030')
    for i in range(26): a,b=(i*11)%27-13,(i*7)%24; c=ell(20+a,42-b,3.4,1.9); (p.on(D.grow(c,.8)&q,'8A5420'),p.on(c&q,'FFD25A')) if b<h-1 else None
    m=ell(20,9.6,12.6,3.4)|((np.abs(X-20)<12.6)&(Y>9.6)&(Y<13)); p.edge(m); p.put(m,'C4DAE8'); p.on(ell(20,9.4,10,1.9),'5E4660'); m=ell(20,28,10.8,8.6); p.edge(m); p.put(m,'FFF3D8'); im=p.done(); pixtext(im,str(n),20,28,13,INK); return im
@functools.lru_cache(None)
def watch(n):
    p=pic(44,52); X,Y=D.XX,D.YY; m=ell(22,8,5.6,5.2)&~ell(22,8,3.2,2.9); p.put(m,BRASS[1]); m=(np.abs(X-22)<3.4)&(Y>11)&(Y<16); p.edge(m); p.put(m,BRASS[2]); m=ell(22,31,18,17.4); p.edge(m); p.put(m,ramp(BRASS,.68-.02*(X-22)-.026*(Y-31))); m=ell(22,31,14.4,13.8); p.edge(m); p.put(m,'FFF7E4' if n>10 else 'FFC4B4')
    for i in range(12): a=i*math.pi/6; p.on(ell(22+12*math.sin(a),31-11.6*math.cos(a),.8,.8),'A88A6A')
    im=p.done(); pixtext(im,str(n),22,31,15,INK if n>10 else 'C02A3A'); return im
