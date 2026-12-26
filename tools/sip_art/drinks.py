# The ten drinks of Juice Slide, used by make_sheets.py. Shapes are described smoothly, shaded as round objects lit from the
# upper left, then reduced to the game's pixel grid with a one pixel tinted outline.
# Each picture is 56x64 with its foot centred at (28,60). One camera angle: every rim is an oval, TILT high.
import math
import numpy as np
from PIL import Image,ImageDraw
W,H,CX,FY,S,TILT=56,64,28,60,8,.34
NAMES=['Cherry Shot','Lemonade','Strawberry Milk','Grape Soda','Orange Juice','Pear Cooler','Apple Cider','Blueberry Shake','Watermelon Punch','Harvest Punch']
def size(w,h):
    """the size of the pictures from here on"""
    global W,H,XX,YY
    W,H=w,h;YY,XX=np.mgrid[0:H*S,0:W*S];XX=(XX+.5)/S;YY=(YY+.5)/S
size(W,H)
def rgb(s):return np.array([int(s[i:i+2],16) for i in(0,2,4)],float)
def ramp(cols,v):
    """v 0..1 dark to light, in clean steps with a short blend between them"""
    c=np.array([rgb(q) for q in cols]);n=len(c)-1;v=np.clip(v,0,1)*n;i=np.minimum(v.astype(int),n-1);f=v-i
    f=np.clip((f-.5)*3.2+.5,0,1)[...,None];return c[i]*(1-f)+c[i+1]*f
def ell(cx,cy,rx,ry):return ((XX-cx)/rx)**2+((YY-cy)/ry)**2<=1
def poly(pts):
    im=Image.new('1',(W*S,H*S));ImageDraw.Draw(im).polygon([(x*S,y*S) for x,y in pts],fill=1);return np.array(im)
def tube(pts,r):
    """a thick smooth line through the points"""
    m=np.full(XX.shape,1e9)
    for (a,b),(c,d) in zip(pts,pts[1:]):
        t=np.clip(((XX-a)*(c-a)+(YY-b)*(d-b))/max(1e-6,(c-a)**2+(d-b)**2),0,1);m=np.minimum(m,np.hypot(XX-a-t*(c-a),YY-b-t*(d-b)))
    return m<=r
def grow(m,r):
    o=m.copy();n=int(round(r*S))
    im=np.pad(m,n)
    for k in range(24):
        dx=int(round(n*math.cos(k*math.pi/12)));dy=int(round(n*math.sin(k*math.pi/12)))
        o|=im[n+dy:n+dy+m.shape[0],n+dx:n+dx+m.shape[1]]
    return o
def spline(ks):
    """smooth half width through (y, width) knots"""
    ys=np.array([k[0] for k in ks],float);ws=np.array([k[1] for k in ks],float)
    d=np.gradient(ws,ys) if len(ks)>2 else np.full(2,(ws[1]-ws[0])/(ys[1]-ys[0]))
    def f(y):
        y=np.clip(y,ys[0],ys[-1]);i=np.clip(np.searchsorted(ys,y,side='right')-1,0,len(ys)-2)
        h=ys[i+1]-ys[i];t=(y-ys[i])/h
        return (2*t**3-3*t*t+1)*ws[i]+(t**3-2*t*t+t)*h*d[i]+(-2*t**3+3*t*t)*ws[i+1]+(t**3-t*t)*h*d[i+1]
    return f
class Pic:
    def __init__(s,line):
        s.c=np.zeros((H*S,W*S,3));s.a=np.zeros((H*S,W*S),bool);s.line=rgb(line)
    def put(s,m,col,a=1.):
        if isinstance(col,str):col=rgb(col)
        if col.ndim==1:col=np.broadcast_to(col,s.c.shape)
        a=(m*a)[...,None];s.c=s.c*(1-a)+col*a;s.a|=m
    def on(s,m,col,a=1.):s.put(m&s.a,col,a)
    def edge(s,m,line=None,w=.95):
        """an inner outline round a part, only where it lies over something"""
        s.on(grow(m,w)&~m,line if line else s.line)
    def ball(s,cx,cy,rx,cols,ry=None,line=None,shine=True):
        ry=ry or rx;m=ell(cx,cy,rx,ry);s.edge(m,line)
        u=(XX-cx)/rx;v=(YY-cy)/ry;z=np.sqrt(np.clip(1-u*u-v*v,0,1));s.put(m,ramp(cols,.42-.38*u-.42*v+.3*z-.05))
        if shine:s.on(ell(cx-rx*.36,cy-ry*.42,rx*.24,ry*.2),'FFFFFF',.9)
        return m
    def done(s,scale=1.):
        """the picture on the pixel grid, `scale` times its size, with its outline"""
        def shrink(m):return np.array(Image.fromarray(m.astype(np.float32)).resize((round(W*scale),round(H*scale)),Image.Resampling.BOX))
        a=shrink(s.a);c=np.stack([shrink(s.c[...,k]*s.a) for k in range(3)],-1)/np.maximum(a,1e-4)[...,None];m=a>=.5
        p=np.pad(m,1);o=(p[:-2,1:-1]|p[2:,1:-1]|p[1:-1,:-2]|p[1:-1,2:])&~m
        out=np.zeros(m.shape+(4,),np.uint8);out[m,:3]=np.clip(c[m]+.5,0,255);out[m,3]=255
        out[o,:3]=s.line;out[o,3]=255
        return Image.fromarray(out)
def vessel(y0,y1,w):
    """silhouette of a round vessel: mouth oval at y0, sides w(y), base oval at y1"""
    r=float(w(np.array(y1)));b=y1-r*TILT
    return (np.abs(XX-CX)<=w(YY))&(YY>=y0)&(YY<=b)|ell(CX,y0,float(w(np.array(y0))),float(w(np.array(y0)))*TILT)|ell(CX,b,r,r*TILT)
GLASS=['7FA6C4','A9CBE0','D3E9F4','F6FCFF']
def light(w,y0,y1):
    """round shading: brighter to the upper left, a soft glow low on the right"""
    u=np.clip((XX-CX)/np.maximum(w(YY),.1),-1,1);t=np.clip((YY-y0)/(y1-y0),0,1)
    return .74-.30*u-.34*u*u-.30*t+.16*np.exp(-((u-.55)/.25)**2-((t-.72)/.22)**2),u,t
def glass(p,y0,y1,ks,liq,top,fill,wall=1.25,base=1.6,shine=(.16,.62)):
    w=spline(ks);out=vessel(y0,y1,w);v,u,t=light(w,y0,y1);R=float(w(np.array(y0)))
    p.put(out,ramp(GLASS,v+.18))
    wi=lambda y:np.maximum(w(y)-wall,.2);rb=float(wi(np.array(y1-base)));yl=y0+fill
    inner=(np.abs(XX-CX)<=wi(YY))&(YY>=yl)&(YY<=y1-base-rb*TILT)|ell(CX,y1-base-rb*TILT,rb,rb*TILT)
    rl=float(wi(np.array(yl)));surf=ell(CX,yl,rl,rl*TILT)
    p.put((inner|surf),ramp(liq,v));p.put(surf,ramp([liq[-2],top],.75-.35*(YY-yl)/(rl*TILT)))
    p.on(surf&~ell(CX,yl-.75,rl,rl*TILT),'FFFFFF',.5)             # the liquid line
    mouth=ell(CX,y0,R,R*TILT);hole=ell(CX,y0,R-1.05,(R-1.05)*TILT)
    p.on(hole&~surf&(YY<yl),'DDEFF7',.75)
    p.shine=(u,t,shine);p.rim=(mouth&~hole,R,y0);return w
def finish(p,behind_front=True):
    u,t,(a,b)=p.shine
    ring,R,y0=p.rim;p.on(ring&(YY>=y0-.2),'FFFFFF');p.on(ring&(YY<y0-.2),'B9D6E6')
    c=(a+b)/2;h=(b-a)/2;p.on(((u+.58)/.13)**2+((t-c)/h)**2<=1,'FFFFFF',.82)
    p.on(((u+.58)/.11)**2+((t-b-.12)/.045)**2<=1,'FFFFFF',.7)
def foot(p,y0,y1,r,sw=1.6):
    """a stem and a round foot"""
    b=y1-r*TILT;f=ell(CX,b,r,r*TILT);p.put(f,ramp(GLASS,.75-.4*(XX-CX)/r-.25*(YY-b)/(r*TILT)))
    p.on(ell(CX-r*.35,b-r*.05,r*.35,r*.09),'FFFFFF',.9)
    m=(np.abs(XX-CX)<=sw+1.6*np.clip((YY-b+2.5)/2.5,0,1)**2)&(YY>=y0)&(YY<=b);p.put(m,ramp(GLASS,.8-.35*(XX-CX)/sw))
def straw(p,pts,cols,r=1.25):
    m=tube(pts,r);p.edge(m);p.put(m,cols[1]);p.on(tube([(x-.55,y-.25) for x,y in pts],.45)&m,cols[0])
def stick(p,pts,r,cols):
    m=tube(pts,r);p.edge(m);p.put(m,cols[1]);p.on(tube([(x-r*.45,y) for x,y in pts],r*.35)&m,cols[0]);p.on(tube([(x+r*.7,y) for x,y in pts],r*.3)&m,cols[2])
def slice_(p,cx,cy,r,rind,pith,flesh,seg=6,line=None):
    m=ell(cx,cy,r,r);p.edge(m,line);p.put(m,rind);p.put(ell(cx,cy,r-.95,r-.95),pith)
    d=np.hypot(XX-cx,YY-cy);a=np.arctan2(YY-cy,XX-cx)+.52;k=np.abs((a/(2*math.pi/seg))%1-.5)
    wedge=(d<r-1.75)&((.5-k)*2*math.pi/seg*d>.42)
    p.put(wedge,ramp(flesh,.75-.3*(XX-cx)/r-.35*(YY-cy)/r))
def leaf(p,x0,y0,x1,y1,wd,cols=('3E8E35','6CC04A')):
    dx=x1-x0;dy=y1-y0;l=math.hypot(dx,dy);a=((XX-x0)*dx+(YY-y0)*dy)/l/l;b=((XX-x0)*-dy+(YY-y0)*dx)/l
    m=(a>=0)&(a<=1)&(np.abs(b)<=wd*np.sin(np.pi*np.clip(a,0,1))**.8);p.edge(m);p.put(m,np.where((b>0)[...,None],rgb(cols[0]),rgb(cols[1])))
def berry(p,cx,cy,r):
    y0=cy-r*.9;h=r*2.1;t=(YY-y0)/h;w=r*1.02*np.sqrt(np.clip(1-((t-.3)/.72)**2,0,1))**np.where(t<.3,1,1.25)
    m=(t>=0)&(t<=1)&(np.abs(XX-cx)<=w);p.edge(m);p.put(m,ramp(['A81632','D42A40','F04A54','FF7C78'],.75-.38*(XX-cx)/r-.45*(t-.3)))
    for a,b in((-.42,.42),(.36,.42),(-.02,.68)) if r>4 else((-.38,.5),(.36,.55)):p.on(ell(cx+a*r,y0+b*h,.42,.6),'FFE08A')
    for a in(-1,0,1):leaf(p,cx,y0+.2,cx+a*r*.95,y0+(.4 if a else -1.6)+abs(a)*1.2,r*.27)
PINK=('FF9DBB','EC4877');BLUE=('9AD6FF','3C97E8');GREEN=('BDF08A','5DB83A');RED=('FF9A94','E23B45');TEAL=('9CEBDD','2BA79A')
def d1():
    p=Pic('5A1F33');glass(p,46.5,FY+1,[(46.5,6.6),(61,5.2)],['9E1530','CC2338','EE4650','FF7F78'],'FF8E86',2.4,wall=1.05,base=1.7,shine=(.3,.6))
    p.ball(30.2,44.2,3.5,['8E1230','C91F38','EC4450','FF8A84']);finish(p)
    p.ball(30.2,44.2,3.5,['8E1230','C91F38','EC4450','FF8A84']);m=tube([(30.6,41),(31.6,38.4),(33.8,36.6)],.62);p.put(m,'4C9A3A');return p
def d2():
    p=Pic('6B4A22');glass(p,40.5,FY+1,[(40.5,8.4),(61,6.7)],['E0981C','F5BE2A','FFDC4C','FFF08C'],'FFF3A0',3)
    straw(p,[(25.5,42.5),(22.8,33),(22.2,31)],BLUE);finish(p);slice_(p,34.2,40.2,5.1,'F5BE22','FFFBE0',['F7CB34','FFE869'],line='6B4A22');return p
def d3():
    p=Pic('6E2A4C');glass(p,35,FY+1,[(35,6.4),(39,6),(46,9),(51,10),(56,9.8),(61,8.6)],['D85A8C','F07FA8','FFA9C4','FFD0DF'],'FFE0EA',3,shine=(.42,.7))
    straw(p,[(30,37),(33.4,26.5),(36.8,24.6)],('FFFFFF','F06A96'));finish(p)
    p.on(ell(28.5-1.45,51.6,1.75,1.6)|ell(28.5+1.45,51.6,1.75,1.6)|poly([(25.5,52.2),(31.5,52.2),(28.5,55.6)]),'FFF6F2')
    berry(p,22.6,32.2,4.3);return p
def d4():
    p=Pic('3B1F5C');glass(p,30.5,FY+1,[(30.5,10.3),(46,9.6),(61,8)],['5B2A9E','7E41C6','A266E4','CB9BF8'],'D4AEFB',3.6)
    for x,y,r in((30,52,1),(26.5,47,.75),(32,43.5,.75),(28.5,40.5,.6)):p.on(ell(x,y,r,r),'E9D6FF')
    straw(p,[(31.5,33),(34.8,20),(38.4,18)],GREEN);finish(p)
    g=['4B1F8A','7335B8','9C59DE','C99AF7'];leaf(p,21.5,22.5,26.5,18.6,1.7)
    for x,y in((18.2,24.2),(23.4,24.2),(20.8,28.4)):p.ball(x,y,2.75,g)
    return p
def d5():
    p=Pic('6B3318');foot(p,51,FY+1,8.4);glass(p,30.5,55,[(30.5,10.4),(35,12.1),(41,13),(47,11.4),(52,6.8),(55,2.6)],['D95F14','F27F1E','FFA136','FFCB74'],'FFD486',3.4,shine=(.18,.55))
    straw(p,[(24,33),(20.4,20.5),(16.4,18.8)],BLUE);finish(p);slice_(p,35.8,28.6,7.1,'F0801C','FFF4D8',['FF9A2A','FFBE55'],line='6B3318');return p
def d6():
    p=Pic('3C4A1E');foot(p,43,FY+1,10,1.5);glass(p,28,49.5,[(28,15.4),(33,14.6),(38,11.8),(43,7.4),(47,3.6),(49.5,1.8)],['6E9E1C','93C22C','B8DE48','DDF58C'],'E4F8A2',3,shine=(.16,.55))
    straw(p,[(19.6,30.5),(15.4,17.5),(11.2,15.6)],TEAL)
    q=poly([(23,25.6),(27.6,23.6),(31.4,26),(31.4,29.6),(26.8,31.4),(23,29)]);p.edge(q,'7FA6C4');p.put(q,'DDF1FA')
    p.put(poly([(23,25.6),(27.6,23.6),(31.4,26),(26.8,28)]),'FFFFFF');p.put(poly([(26.8,28),(31.4,26),(31.4,29.6),(26.8,31.4)]),'B4D6E8');finish(p)
    P=['7D9A1E','A8C22E','CDE052','EDF592'];b=ell(37.6,25,4.7,4.9)|ell(37.2,19.6,2.9,3.6)|poly([(34.4,20),(40,20),(41.6,23.6),(33.4,23.6)])
    p.edge(b);p.put(b,ramp(P,.62-.075*(XX-37.4)-.045*(YY-22)));p.on(ell(35.6,24,1,1.5),'FFFFFF',.8);p.put(tube([(37.3,16.4),(38.2,13.8)],.65),'7A4A24');return p
CREAM=['D9B193','EED0B6','FFEEDC','FFFCF6']
def cloud(p,blobs,line,squash=.86):
    """one soft heap of cream: the blobs melt together, with light creases and no hard lines"""
    z=np.full(XX.shape,-1.);nx=np.zeros(XX.shape);ny=np.zeros(XX.shape)
    for x,y,r in blobs:
        u=(XX-x)/r;v=(YY-y)/(r*squash);q=1-u*u-v*v;h=np.where(q>0,r*np.sqrt(np.clip(q,0,1))+(y-20)*.28,-1);k=h>z;z=np.where(k,h,z);nx=np.where(k&(q>0),u,nx);ny=np.where(k&(q>0),v,ny)
    m=np.zeros(XX.shape,bool)
    for x,y,r in blobs:m|=ell(x,y,r,r*squash)
    p.edge(m,line);p.put(m,ramp(CREAM,.70-.26*nx-.36*ny))
def swirl(p,tiers,line):
    """soft serve: each tier is a tilted roll that sits on the one below"""
    for x,y,rx,ry in tiers:
        q=YY-(XX-x)*.10-y;m=(np.abs((XX-x)/rx)**2.3+np.abs(q/ry)**2.3)<=1
        p.edge(m,line);p.on(grow(m,.8)&~m&(YY>y),'D9B193');p.put(m,ramp(CREAM,.72-.27*(XX-x)/rx-.38*q/ry))
def d7():
    p=Pic('4A2616');WD=['7A431F','9A5C2D','BF7C42','DDA165']
    ring=ell(44,45,8.6,9.4)&~ell(44.2,45,4.9,5.6);p.put(ring,ramp(WD,.6-.03*(XX-44)-.045*(YY-45)))
    w=spline([(30,15.6),(45,17),(61,15.6)]);b=vessel(30,FY+1,w);p.edge(b);v,u,t=light(w,30,61);p.put(b,ramp(WD,v+.06))
    an=np.arcsin(np.clip(u,-1,1))
    for k in(-1.05,-.52,0,.52,1.05):p.on(b&(np.abs(an-k)<.034),'7A431F',.75)
    for y in(39,54.5):                                   # two brass hoops that follow the curve
        d=YY-y-np.sqrt(np.clip(1-u*u,0,1))*15.6*TILT*.55+1.6;h=b&(np.abs(d)<1.75);p.on(grow(h,.55)&b&~h,'5F3318',.85);p.on(h,ramp(['A8680F','D9971F','F8C440','FFEBA0'],v+.1))
    p.on(ell(28,50.6,2.6,2)|ell(24.5,47.6,1.15,1.35)|ell(27,46.3,1.15,1.4)|ell(29.6,46.3,1.15,1.4)|ell(31.9,47.7,1.15,1.35),'FFE9C6')
    stick(p,[(36,28),(41,12.6)],1.9,('C77A45','9C5228','713517'))
    cloud(p,[(20.6,25.4,6.6),(35.4,25.4,6.6),(28,22,7.6),(14.6,29.6,4.4),(41.4,29.4,4.4),(21.4,31,5.4),(28,32,5.4),(34.8,31,5.4)],'8A5F3C')
    p.ball(25.4,17.2,5.1,['99152C','C9283A','EC4B4E','FF8E80'],ry=4.8);p.put(tube([(25.6,13),(26.6,10.4)],.65),'6A3B1C');leaf(p,26.6,11.6,31,9.8,1.35);return p
def d8():
    p=Pic('22306B');foot(p,50,FY+1,13,2.6);glass(p,29,55.5,[(29,18.6),(35,18.2),(42,15.4),(48,10.4),(53,5),(55.5,2.4)],['2F55B8','4474DA','6A9CF2','A3C8FF'],'B8D6FF',3,shine=(.26,.6))
    u,t,_=p.shine;p.on((np.abs(YY-39.5-u*u*-3.2-1.1*np.sin(u*7))<1.15)&(np.abs(u)<.9),'DCEAFF',.9)
    straw(p,[(38,27),(43.4,9.6),(47.6,8)],PINK);finish(p)
    swirl(p,[(28,27,16.6,5.6),(28,20.6,11.6,5),(28,14.6,6.8,4.4)],'8088B4')
    B=['26327E','3C50B4','5E7BE0','A6BEFF']
    for x,y in((28,9),(19.6,18.6),(37.4,20.4)):
        p.ball(x,y,3.7,B,line='22306B');p.on(ell(x+.6,y-.4,1.15,.95),'26327E')
    return p
def d9():
    p=Pic('1C3D2A');R=22.2;yc=29
    m=(YY>=yc)&(np.abs((XX-CX)/R)**2.3+(np.clip(YY-yc,0,40)/32)**2.3<=1)|ell(CX,yc,R,R*TILT);w=lambda y:R*np.clip(1-(np.clip(y-yc,0,32)/32)**2.3,.002,1)**(1/2.3);v,u,t=light(w,yc,61)
    p.put(m,ramp(['2C7A3A','43A047','6CC152','A5DE74'],v));an=np.arcsin(np.clip(u,-1,1))
    for k in(-1.12,-.62,-.12,.38,.88):
        wob=.05*np.sin(YY*.85+k*9);p.on(m&(np.abs(an-k-wob)<.10+.03*np.sin(YY*.6+k*5)),'1F6636',.92)
    p.on(((u+.72)/.07)**2+((t-.36)/.16)**2<=1,'E4FFC8',.7)
    p.put(ell(CX,yc,R,R*TILT),'D9F2B0');p.put(ell(CX,yc+.2,R-1.7,(R-1.7)*TILT),'FFF3E6');p.put(ell(CX,yc+.4,R-3,(R-3)*TILT),ramp(['E5364B','F75A62','FF8C88'],.62-.03*(XX-CX)-.05*(YY-yc)))
    for x,y in((21,31.4),(27.6,33),(33.6,31.6)):p.on(ell(x,y,.65,.95),'4A1524')
    straw(p,[(19.4,29.5),(13,10.6),(8.6,8.8)],BLUE)
    stick(p,[(35.6,29),(38.6,13)],.85,('F2D6A4','D9B074','A87C46'))
    ux,uy,ur=39,14.4,11.6;c=(((XX-ux)/ur)**2+((YY-uy)/9.6)**2<=1)&(YY<=uy+1.7*(1-((XX-ux)/ur)**2))
    p.edge(c);a=np.clip((XX-ux)/np.maximum(ur*np.sqrt(np.clip(1-((YY-uy)/9.6)**2,.01,1)),.1),-1,1);k=np.floor((np.arcsin(a)/math.pi+.5)*5)
    sh=ramp(['B8386F','E85C92','FF86B0'],.72-.45*a-.02*(YY-10));ye=ramp(['DDA02C','FFCF4A','FFE98E'],.72-.45*a);p.put(c,np.where((k%2==0)[...,None],sh,ye));p.put(ell(ux,uy-9.8,1,1),'FFF3C8');return p
def d10():
    p=Pic('5A2412');O=['B8480F','DB6516','F5872A','FFB057'];cy=43.9
    for dx,rx in((-15.2,9.6),(15.2,9.6),(-8.2,10.4),(8.2,10.4),(0,9.6)):
        ry=16.9-abs(dx)*.12;m=ell(CX+dx,cy,rx,ry);p.on(grow(m,.7)&~m,'B2460F')
        U=(XX-CX)/25;V=(YY-cy)/18;lu=(XX-CX-dx)/rx;p.put(m,ramp(O,.76-.30*U-.30*V-.22*lu*lu-.14*lu-.16*U*U))
    p.on(ell(CX-18.6,38,1.5,3.6),'FFE2B0',.85);p.on(ell(CX-18.4,43.6,1,1),'FFE2B0',.8)
    yo=29.4;p.put(ell(CX,yo,19.4,19.4*TILT),'FFC877');p.on(ell(CX,yo,19.4,6.6)&~ell(CX,yo-.8,19.4,6.6),'FFE3AE');p.put(ell(CX,yo,17.6,17.6*TILT),'8C2146');p.put(ell(CX,yo+1,16.6,15.2*TILT),ramp(['A82A56','CE3F6C','EE6E90'],.6-.02*(XX-CX)-.06*(YY-yo)))
    for a in(-1,1):p.on(ell(CX+a*6,45.6,1.5,2),'4A1C10');p.on(ell(CX+a*6-.5,44.8,.55,.65),'FFFFFF');p.on(ell(CX+a*9.6,49,1.7,1),'FF9A6A',.9)
    p.on(poly([(26.8,48.2),(29.2,48.2),(28,49.6)]),'4A1C10');p.on(tube([(24.9,50),(25.8,51.2),(27.1,51.2),(28,49.8),(28.9,51.2),(30.2,51.2),(31.1,50)],.5),'4A1C10')
    straw(p,[(15.4,29),(10.4,11.2),(6.2,9.6)],PINK);straw(p,[(40.6,29),(45.6,11.2),(49.8,9.6)],GREEN)
    for x1,y1 in((22.4,8.6),(33.6,8.6),(28,4.4)):leaf(p,28,16,x1,y1,2.1,('2F7D35','5DB548'))
    m=ell(28,21,5.6,7.6);p.edge(m);p.put(m,ramp(['CF8412','F0AA22','FFCB48','FFE88E'],.62-.05*(XX-28)-.045*(YY-21)))
    for x,y in((26,17.6),(29.6,18.6),(26.6,21.4),(30.4,22.4)):p.on(ell(x,y,.6,.6),'B86E10')
    slice_(p,37,26.4,6.2,'F0801C','FFF4D8',['FF9A2A','FFBE55']);berry(p,19.4,24.6,5);return p
PICS=[f() for f in(d1,d2,d3,d4,d5,d6,d7,d8,d9,d10)]
