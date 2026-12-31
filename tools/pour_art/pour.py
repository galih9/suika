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
def two(p,m,base,dark,cx,cy,rx,ry):
    """A flat colour with one soft-edged shadow on the lower right."""
    p.put(m,base); p.on(m&~ell(cx-rx*.16,cy-ry*.18,rx,ry),dark)
# --- the customers: 124 x 150, the head round (HX, HY)
HX,HY=52,56
FUR={'orange':('F0963C','CC6F28','FFE2BC','B85A20'),'black':('4C495E','353246','8A86A0','2A2838'),'white':('F4EEE6','CFC4C4','FFFFFF','B8AAAC'),'grey':('98A2B8','737D96','D8DEEA','5E6880')}
@functools.lru_cache(None)
def cat(kind,face,scale=1.):
    """bored: waiting; eager: the drink is close to the line; wink: close enough; bliss: perfect; cross: too little; soaked."""
    F,K,B,S=FUR[kind]; p=pic(124,150); X,Y=D.XX,D.YY; x,y=HX,HY; I=INK; eager=face=='eager'; T=lambda pts,r,c=I:p.on(tube([(x+a,y+b) for a,b in pts],r),c)
    lean={'eager':5,'bored':0}.get(face,0); body=((np.abs(X-x+3)<30+.10*(Y-y))&(Y>y+16)); two(p,body,F,K,x-6,y+70,35,90); p.on(ell(x+4,y+74,20,38),B)
    x+=lean; flat=face in('soaked','cross')
    for s in(-1,1):
        tip=(x+s*(33 if not flat else 43),y-(44 if not flat else 21)); e=poly([(x+s*7,y-22),tip,(x+s*36,y-4)]); p.edge(e,w=1.3); p.put(e,F if s<0 else K); p.on(poly([(x+s*15,y-22),(tip[0]-s*3,tip[1]+7),(x+s*31,y-10)]),'E88A9A')
    h=(np.abs((X-x)/37)**2.4+np.abs((Y-y)/27)**2.4)<1; p.edge(h,w=1.3); p.put(h,F); p.on(h&~((np.abs((X-x+5)/37)**2.4+np.abs((Y-y+4)/27)**2.4)<1),K)
    if kind in('orange','grey'):
        for a in(-9,0,9): p.on(tube([(x+a,y-29),(x+a*.8,y-(17 if a else 13))],2.1)&h,S)
    if kind=='white': p.on(ell(x+22,y-20,18,15)&h,'E8A050')
    # muzzle
    big=face in('wink','bliss'); mw,mh=(20,11) if not eager else (18,12); my=y+13
    m=ell(x-7,my,mw*.62,mh)|ell(x+7,my,mw*.62,mh); p.on(m,B)
    ex=15; ey=y-4
    def eye(s,rx,ry,px,py,lid=0,pr=2.9):
        c=x+s*ex; o=ell(c,ey,rx,ry); p.edge(o,w=1.1); p.put(o,'FFFFFF'); p.on(o&ell(c+px,ey+py,pr,pr),I)
        if lid: l=o&(Y<ey-ry+lid*2*ry); p.on(l,F); q=ey-ry+lid*2*ry; p.on(D.grow(o,1)&(np.abs(Y-q)<.95),I)
    for s in(-1,1): p.on(ell(x+s*28,y+8,5,3),'F08C8C',.55 if kind!='black' else .4)
    if face=='bored':
        for s in(-1,1): eye(s,8,7.4,2.2,1.6,.52)
        T([(-5+0,20),(0,17.4),(5,20)],1.1); 
    elif eager:
        for s in(-1,1): eye(s,9.4,10.4,4.2,2.4,0,2.6)
        for s in(-1,1): T([(s*20,-20),(s*11,-22.5)],1.2)
        o=((np.abs(X-x)/11.5)**2+(np.maximum(Y-(y+15),0)/13)**2<1)&(Y>y+15); p.edge(o,w=1.1); p.put(o,'6E1E34'); p.on(o&(Y>y+22),'F07C90'); d=tube([(x+9,y+20),(x+9.4,y+31)],1.7); p.edge(d,w=.8); p.put(d,'9ADCF8')
    elif face=='wink':
        T([(-22,-2),(-15,-6),(-8,-2)],1.4); eye(1,8.4,7.4,1.6,.6,.36); T([(8,-17),(22,-14)],1.4)
        o=((np.abs(X-x)/16)**2+(np.maximum(Y-(y+12),0)/12)**2<1)&(Y>y+12+((X-x)/16)**2*-3); p.edge(o,w=1.1); p.put(o,'6E1E34'); p.on(o&(Y<y+17),'FFFFFF'); p.on(o&(Y>y+20),'F07C90')
    elif face=='bliss':
        for s in(-1,1): T([(s*ex-8*math.cos(q),-6+6*math.sin(q)) for q in np.linspace(0,math.pi,12)],1.4); p.on(tube([(x+s*(ex+4),y+2),(x+s*(ex+5),y+9)],1.7),'9ADCF8')
        [T([(g*6-6*math.cos(q),12.5+6*math.sin(q)) for q in np.linspace(0,math.pi,12)],1.2) for g in(-1,1)]
    elif face=='cross':
        for s in(-1,1): eye(s,7.6,6.4,1.6,1.4,.30); T([(s*23,-15),(s*7,-8.6)],1.7)
        T([(-8,22),(-4,18.4),(0,20),(4,18.4),(8,22)],1.2)
    else:
        for s in(-1,1): T([(s*8,-5+0),(s*20,-9)],1.5); T([(s*8,-5),(s*20,-.5)],1.5)
        T([(-9,20),(-5,17.6),(0,20.4),(5,17.6),(9,20)],1.2)
    p.on(poly([(x-3.4,y+4.6),(x+3.4,y+4.6),(x,y+8.6)]),'D8566E')
    for s in(-1,1):
        for b in(9,14): p.on(tube([(x+s*24,y+b),(x+s*35,y+b+(b-11)*.6)],.6),S if kind!='white' else 'A89A9E')
    if face=='wink':                                       # one short paw on the heart
        m=tube([(x-15,y+55),(x-6,y+51)],8.2); p.edge(m,w=1.2); p.put(m,F); p.put(ell(x-3,y+49,8,7.4),B)
        for a in(-3,1.6): p.on(tube([(x+a,y+45.5),(x+a+1,y+49.5)],.8),S)
    if face=='bliss':
        for s in(-1,1):
            m=tube([(x+s*28,y+35),(x+s*24,y+27)],8.8); p.edge(m,w=1.2); p.put(m,F if s<0 else K); m=ell(x+s*23,y+25,8.6,8); p.put(m,B)
            for a in(-3,3): p.on(tube([(x+s*23+a,y+18),(x+s*23+a*.8,y+22)],.8),S)
    if face=='soaked':
        for a,b,l in((-27,-14,9),(-8,-24,8),(13,-22,10),(31,-4,9),(-20,24,8),(20,26,9)): m=tube([(x+a,y+b),(x+a,y+b+l)],2.3)|ell(x+a,y+b+l,3,3); p.edge(m,'1A3E78',.8); p.put(m,SODA[2]); p.on(ell(x+a-1,y+b+l-1,.9,.9),'FFFFFF')
    return p.done(scale)
@functools.lru_cache(None)
def paw(kind,up):
    """The paw that shows the line: it comes up from behind the bar, short and thick. 44 x 80; its toe points at row 20."""
    F,K,B,S=FUR[kind]; p=pic(44,80); X,Y=D.XX,D.YY; m=(np.abs(X-16)<8.6)&(Y>20)&(Y<80); p.put(m,F); p.on(m&(X>20.5),K)
    m=ell(17,20,12,10.4); p.edge(m,w=1.2); p.on((np.abs(X-16)<7.6)&(Y>26)&(Y<31.5),F); p.put(m,F); p.on(m&~ell(15.4,18.6,12,10.4),K)
    t=tube([(26,20),(35,20)],3.7); p.edge(t,w=1.1); p.put(t,F); p.on(ell(36.4,20,2.4,2.6),B)
    for a in(24.5,): 
        for b in(12.6,27.4): p.on(tube([(a-4,b+(1 if b<20 else -1)),(a+1,b+(3 if b<20 else -3))],.8),S)
    return p.done()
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
