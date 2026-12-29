# Art of Patch the Ice, used by make_sheets.py. Drawn like the drinks of Juice Slide (../sip_art): smooth shapes lit from the
# upper left, reduced to the pixel grid with a tinted outline. Needs numpy, scipy and Pillow.
import sys,os,math,random,functools
import numpy as np
from scipy.ndimage import distance_transform_edt as edt
from PIL import Image,ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__));REPO=os.path.join(HERE,'..','..','')
sys.path.insert(0,os.path.join(HERE,'..','sip_art'))
import drinks as D
from drinks import Pic,rgb,ramp,ell,poly,tube
W,H=240,400                                # the field; its middle 180 columns are what a phone shows
OX=30                                      # the first of them
L=lambda n:Image.open(REPO+'assets/'+n+'.png').convert('RGBA')
def pic(w,h,line='35507E'):D.size(w,h);return Pic(line)
N=20;GX,GY,GN=10,126,8                     # cell size, corner of the grid (counted from OX), cells per side
DEPTH=3                                    # of a block of ice

def pine(h,seed=1):
    """a snowy pine made of small clumps"""
    w=int(h*.72);p=pic(w,h,'1F4A44');r=random.Random(seed);cx=w/2
    m=(np.abs(D.XX-cx)<1.8)&(D.YY>h-8)&(D.YY<h-2);p.put(m,ramp(['6B3A20','A2663A'],.7-.25*(D.XX-cx)))
    G=['1F5A4C','2B7A5C','3F9A6C','62B880'];Sn=['B9D3EE','E3F0FB','FFFFFF'];n=max(4,h//9)
    for t in range(n):                                             # from the lowest tier up
        q=t/(n-1);y=h-9-(h-18)*q;hw=(w*.46)*(1-q)**.85+2.
        k=max(2,int(hw/2.1)*2+1)
        for i in sorted(range(k),key=lambda i:-abs(i-(k-1)/2)):
            u=(i/(k-1)*2-1) if k>1 else 0;x=cx+u*(hw-1.5);yy=y+2.2*abs(u)**1.5-1+r.uniform(-.5,.5);m=ell(x,yy,2.9,3.3)
            p.on(D.grow(m,.5)&~m&(D.YY>yy),'1F4A44',.8);p.put(m,ramp(G,.62-.4*u-.24*(D.YY-yy)/3));p.on(m&(D.YY<yy-.6+.6*math.sin(i*2.1)),ramp(Sn,.75-.3*u))
    m=ell(cx,7.5,2.2,4.2);p.put(m,ramp(Sn,.8-.2*(D.XX-cx)));return p.done()

def drift(im,y0,amp,ph,cols,fr=1.):
    d=ImageDraw.Draw(im)
    for x in range(im.width):
        y=round(y0-amp*(.5+.5*math.sin(x*.035*fr+ph)+.18*math.sin(x*.11+ph*2)));d.line((x,y,x,im.height),fill=tuple(int(v) for v in rgb(cols[0]))+(255,));im.putpixel((x,y),tuple(int(v) for v in rgb(cols[1]))+(255,))

def shadow(im,cx,cy,rx,ry,a=70):
    s=Image.new('RGBA',im.size);ImageDraw.Draw(s).ellipse((cx-rx,cy-ry,cx+rx,cy+ry),fill=(70,110,170,a));im.alpha_composite(s)

def small(im,s):return im.resize((round(im.width*s),round(im.height*s)),Image.Resampling.LANCZOS)

def dress(s,hat,scarf,fr):
    s=s.copy();low={0:0,1:0,2:-1,3:5}[fr];a=np.array(s)
    if fr!=3:
        a[18:39+low,33:44]=0
    else:a[30:48,33:46]=0
    s=Image.fromarray(a);p=pic(48,56,'2A1F2E');X,Y=D.XX,D.YY;y=23+low;cx=23
    m=ell(cx,y+5,8.6,7.4)&(Y<y+4.4);p.put(m,ramp(hat,.8-.055*(X-cx+6)-.04*(Y-y)));p.on(m&((X-cx+30)%4<.9),hat[0],.6)
    b=(np.abs(X-cx)<=9.2)&(Y>=y+2.6)&(Y<=y+5.6);p.edge(b);p.put(b,ramp(['CBD8EA','FFFFFF'],.9-.06*(X-cx+5)))
    p.ball(cx,y-3,2.9,['CBD8EA','F0F6FD','FFFFFF'],shine=False)
    o=np.array(s);yy,xx=np.mgrid[0:56,0:48];ears=(yy<y+6)&(np.abs(xx+.5-cx)>4.6)&(np.abs(xx+.5-cx)<11)&(yy>=y-4)&(yy<y+3.5-(np.abs(xx+.5-cx)<6)*2);EAR=Image.fromarray(o*ears[...,None].astype(np.uint8))
    n=39+low;m=(np.abs(X-cx)<=8.6)&(Y>=n)&(Y<=n+3.2)|(X>=cx-7)&(X<=cx-3.4)&(Y>=n)&(Y<=n+9);p.edge(m);p.put(m,ramp(scarf,.85-.05*(X-cx+6)));p.on((X>=cx-7)&(X<=cx-3.4)&(np.abs(Y-n-7)<.7),'FFFFFF')
    s.alpha_composite(p.done());s.alpha_composite(EAR);return s

def cats():
    B=L('harvest/burrow_cats');out=[]
    for row,hat,sc in((0,['2A7A55','3FA06C','6CC98C'],['2F6E50','55B47C']),(1,['A8303C','DB4A4A','FF8272'],['B03038','EE5A50']),(2,['3C56A8','5B7FD8','8FB0F4'],['3C56A8','6E92E6'])):
        out.append([dress(B.crop((f*48,row*56,f*48+48,row*56+56)),hat,sc,f) for f in range(4)])
    return out

SHAPES={'1':['#'],'2':['##'],'3':['###'],'V':['##','#.'],'I':['####'],'O':['##','##'],'L':['#..','###'],'J':['..#','###'],
 'T':['###','.#.'],'S':['.##','##.'],'Z':['##.','.##'],'P':['##','##','#.'],'U':['#.#','###'],'W':['#..','#..','###'],'B':['###','###']}
KIND={'1':'straw','2':'straw','3':'berry','V':'melon','I':'berry','O':'lemon','L':'orange','J':'orange','T':'grape','S':'kiwi','Z':'kiwi','P':'melon','U':'grape','W':'orange','B':'lemon'}
# ice round the fruit: outline, side, shade, body, light
TINT={'straw':('8E2140','D8587A','F58AA2','FFB9C8','FFE6EC'),'orange':('8F4210','DE8334','F9AE62','FFD19B','FFF0DC'),'lemon':('80600E','D0A324','F3D256','FFEC9A','FFFBE0'),
 'kiwi':('2C5E1E','68A33C','97CF62','C6EDA0','F0FCE2'),'berry':('24408C','5078CC','83A6EE','B7CEFF','E8F0FF'),'grape':('4A2684','8656C6','AF86E6','D5BBFA','F5ECFF'),'melon':('1D6656','3FA288','76CDB2','B2EDD9','E8FCF5')}
def fruit(p,k,cx,cy,r):
    X,Y=D.XX,D.YY;ln=TINT[k][0];small=r<5
    if k=='straw':
        t=(Y-(cy-r*.62))/(r*1.75);w=r*.95*np.sqrt(np.clip(1-((t-.28)/.74)**2,0,1));m=(t>=0)&(t<=1)&(np.abs(X-cx)<=w);p.edge(m,ln);p.put(m,ramp(['B01834','DB2C44','F4525E','FF8A86'],.75-.35*(X-cx)/r-.4*(t-.3)))
        if not small:
            for a,b in((-.45,.0),(.42,.0),(0,.28),(-.3,.55),(.3,.52),(0,.85)):p.on(ell(cx+a*r,cy+b*r-.6,.55,.8),'FFE08A')
        for a in(-1,0,1):
            m=tube([(cx,cy-r*.62),(cx+a*r*.62,cy-r*(.62+(0 if a else .32)))],r*.17);p.edge(m,'2F6B28',.6);p.put(m,'62BE46')
    if k in('orange','lemon'):
        q=(['F0801C','FFF4D8',['FF9222','FFB950']],['EDB414','FFFBE0',['FFD22E','FFE96A']])[k=='lemon'];D.slice_(p,cx,cy,r,*q,seg=6 if small else 8,line=ln)
    if k=='kiwi':
        m=ell(cx,cy,r,r);p.edge(m,ln);p.put(m,'9A6A38');d=np.hypot(X-cx,Y-cy);p.put(d<r-.9,ramp(['4C9E28','6FC23C','9ADF5C'],.75-.25*(X-cx)/r-.35*(Y-cy)/r));p.put(d<r*.3,'F4FBD8')
        for i in range(5 if small else 9):
            a=i*2*math.pi/(5 if small else 9);p.on(ell(cx+math.cos(a)*r*.52,cy+math.sin(a)*r*.52,.6,.6),'22331A')
    if k=='berry':
        p.ball(cx,cy,r*.95,['2C3F9E','4560CC','6E8CEE','A9C0FF'],line=ln,shine=not small);m=np.zeros(X.shape,bool)
        for i in range(5):
            a=i*2*math.pi/5-1.57;m|=tube([(cx,cy+r*.1),(cx+math.cos(a)*r*.42,cy+r*.1+math.sin(a)*r*.42)],r*.14)
        p.on(m,'22307C');p.on(ell(cx,cy+r*.1,r*.17,r*.17),'5B76DA')
    if k=='grape':
        for x,y in((-.5,-.35),(.5,-.35),(0,.45)):p.ball(cx+x*r,cy+y*r+.4,r*.52,['5B2A9E','8443CC','AC6CEE','D9B0FF'],line=ln)
        if not small:D.leaf(p,cx,cy-r*.62,cx+r*.62,cy-r*1.02,1.1)
    if k=='melon':
        m=ell(cx,cy-r*.5,r*1.08,r*1.4)&(Y>cy-r*.5);p.edge(m,ln);p.put(m,'2F9A4C');p.put(ell(cx,cy-r*.5,r*1.08-1,r*1.4-1)&(Y>cy-r*.5),'EAFBD8');p.put(ell(cx,cy-r*.5,r*1.08-1.8,r*1.4-1.8)&(Y>cy-r*.5),ramp(['E8385A','FF5C74','FF8C98'],.8-.35*(Y-cy)/r-.2*(X-cx)/r))
        for a,b in((-.4,0),(.35,0),(0,.35)):p.on(ell(cx+a*r,cy+b*r,.55,.85),'3A1626')

def cells(s):return [(x,y) for y,r in enumerate(SHAPES[s]) for x,c in enumerate(r) if c=='#']

def region(cs,n,r,ox=0,oy=0,inset=.0):
    """rounded union of cells, inner and outer corners both soft"""
    X,Y=D.XX,D.YY;m=np.zeros(X.shape,bool)
    for x,y in cs:m|=(X>=ox+x*n)&(X<ox+(x+1)*n)&(Y>=oy+y*n)&(Y<oy+(y+1)*n)
    S=8;k=int(3*r*S);m=np.pad(m,k);a=edt(m)>(r+inset)*S;a=edt(~a)<=r*S
    m=~(edt(~(edt(~a)>r*S*.8))<=r*S*.8);return m[k:-k,k:-k]

@functools.lru_cache(None)
def block(s,n=N,frozen=False):
    """a piece of ice with fruit in it, seen from a little above; the grid corner of the piece is at (1,1)"""
    cs=cells(s);k=KIND[s];w=max(c[0] for c in cs)+1;h=max(c[1] for c in cs)+1;dp=DEPTH if n>12 else 2
    o,sd,sh,bd,lt=TINT[k] if not frozen else ('6C9CCB','9CC4E6','C3DEF4','DDEFFB','FFFFFF')
    p=pic(w*n+2,h*n+2+dp,o);X,Y=D.XX,D.YY;r=3.4*n/20
    m=region(cs,n,r,1,1,.35);S=8
    side=m.copy()
    for q in range(1,dp*S+1,3):side[q:]|=m[:-q]
    p.put(side,ramp([o,sd,bd],.55+.12*np.sin(X*.8)));p.edge(m,o,.55)
    d,ix=edt(m,return_indices=True);yy,xx=np.mgrid[0:m.shape[0],0:m.shape[1]];nx=(ix[1]-xx)/np.maximum(d,1);ny=(ix[0]-yy)/np.maximum(d,1);d=d/S
    v=.60+.10*np.sin((X+Y)*.21);b=np.clip((2.5*n/20-d)/.5,0,1);v=v*(1-b)+b*np.where(-nx-ny>.1,.98,np.where(-nx-ny<-.1,.30,.7))
    p.put(m,ramp([sd,sh,bd,lt],1-v if 0 else v))
    for i,(x,y) in enumerate(cs):                       # score lines between the cells
        for dx,dy in((1,0),(0,1)):
            if (x+dx,y+dy) in cs:
                a=1+(x+dx)*n;b=1+(y+dy)*n
                q=(np.abs(X-a)<.55)&(np.abs(Y-1-(y+.5)*n)<n*.5-1.6*n/20) if dx else (np.abs(Y-b)<.55)&(np.abs(X-1-(x+.5)*n)<n*.5-1.6*n/20);p.on(q&m,sh)
    for i,(x,y) in enumerate(cs):
        cx=1+(x+.5)*n;cy=1+(y+.5)*n
        if not frozen:
            p.on(ell(cx,cy+.7*n/20,n*.37,n*.37),sh,.55);fruit(p,k,cx,cy,n*.31)
            g=ell(cx,cy,n*.44,n*.44)
            if n>12:
                p.on(tube([(x*n+4.6,y*n+8),(x*n+8.2,y*n+4.4)],.75),'FFFFFF',.95);p.on(tube([(x*n+4.4,y*n+11.4),(x*n+5.2,y*n+10.6)],.6),'FFFFFF',.8)
        else:
            for a in(0,60,120):
                t=math.radians(a+90);u=(X-cx)*math.cos(t)+(Y-cy)*math.sin(t);z=-(X-cx)*math.sin(t)+(Y-cy)*math.cos(t);p.on((np.abs(z)<.5)&(np.abs(u)<n*.27),'FFFFFF')
                for e in(-1,1):p.on((np.hypot(u-e*n*.2,z)<.9),'FFFFFF')
    return p.done()

def fish(f):
    p=pic(17,9,'0F3A66');X,Y=D.XX,D.YY;w=.9 if f else -.9
    m=ell(9.5,4.5,5.4,2.5)|poly([(4.6,4.5),(1.2,2+w),(1.4,7.2+w)]);p.put(m,ramp(['E0701A','FF9A34','FFC878'],.8-.18*(Y-2.5)));p.on(ell(12.6,4,.6,.6),'2A1C28');p.on(tube([(8.8,3.4),(8.2,5.6)],.4),'FFE2B0')
    im=p.done();a=np.array(im).astype(float);a[...,:3]=a[...,:3]*.84+np.array([32,105,154])*.16;return Image.fromarray(a.astype(np.uint8))

def tent():
    """a closed ice fishing tent"""
    p=pic(58,56,'6A2A18');X,Y=D.XX,D.YY;P=poly
    R=['B8481E','E2662A','FA8A44','FFB070'];m=P([(6,48),(24,8),(38,51)]);p.put(m,ramp(R,.80-.012*(X-6)-.004*(Y-8)))
    m=P([(38,51),(24,8),(38,9),(54,46)]);p.edge(m);p.put(m,ramp(R,.34-.007*(X-38)))
    m=P([(22.6,9),(24,6.2),(38.4,7.4),(39,10.4)]);p.edge(m);p.put(m,'FFF4E0')
    for a in(.33,.62):
        q=tube([(24+(38-24)*a,8+(51-8)*a),(38+(54-38)*a,9+(46-9)*a)],.45);p.on(q,R[0],.7)
    d=P([(15,49),(23.6,22),(30,50)]);p.edge(d);p.put(d,ramp(['8C3014','B8481E','D8602C'],.7-.03*(X-15)));p.on(tube([(23.6,22),(22.6,49.6)],.55),'FFE0A8')      # zipped door
    for y in(30,37,44):p.on(ell(22.9,y,.9,.8),'FFF4E0')
    w=P([(42,24),(47,24.4),(50,35),(43.4,35.6)]);p.edge(w);p.put(w,ramp(['F2A93C','FFD978','FFF3C0'],.9-.05*(Y-22)))
    p.on(tube([(45,24),(46.8,35.4)],.5),R[0]);p.on(tube([(42.6,29.8),(48.6,29.6)],.5),R[0])
    p.on((Y<20+1.5*np.sin(X*.7)-.35*np.abs(X-30))&(Y<17.4),'FFFFFF',.95)
    sn=(ell(30,51,27,3.6)&(Y>48+.9*np.sin(X*.6)));p.put(sn,ramp(['BCD5EE','E6F1FC','FFFFFF'],.95-.13*(Y-47)))
    return p.done()

def bucket():
    p=pic(24,32,'3A4460');X,Y=D.XX,D.YY-6
    for x,y,c in((8,8,['3C83C8','66AEEA','B4DDFF']),(15.5,6.5,['E0701A','FF9A34','FFD08A'])):
        m=ell(x,y+8-6,2.9,5.2)|poly([(x,y+5),(x-4,y),(x,y+1.6),(x+4,y)]);p.edge(m);p.put(m,ramp(c,.75-.2*(X-x)));p.on(tube([(x-1,y+1),(x+1,y+1)],.4),c[0])
    m=poly([(3,16),(21,16),(18.6,28),(5.4,28)])|ell(12,22,6.6,2);p.edge(m);p.put(m,ramp(['6B7A94','94A5BE','C3D1E4','EEF4FC'],.85-.055*(X-3)));m=(np.abs(Y-10)<1.2)&(np.abs(X-12)<9.6);p.edge(m);p.put(m,'DDE7F4');p.on((np.abs(Y-17)<.6),'6B7A94',.8);return p.done()

def sled():
    """the sled at the bottom that carries the three blocks"""
    p=pic(172,72,'4A2516');X,Y=D.XX,D.YY
    WO=['9A5A2C','C07A3E','DB9A56','F0BC7C'];RD=['8E1F2A','C8323C','EE5A54','FF938A']
    for y in(6.4,63.2):                                 # runners, curled up in front (left)
        m=tube([(14,y),(166,y)],2.7);p.edge(m);p.put(m,ramp(RD,.85-.2*(Y-y+2)))
    m=tube([(14,6.4),(7,9),(4,18),(4,52),(7,60.6),(14,63.2)],2.7);p.edge(m);p.put(m,ramp(RD,.7-.05*(X-3)))
    for x in(26,86,146):
        m=(np.abs(X-x)<4)&(Y>5)&(Y<65);p.edge(m);p.put(m,ramp(WO,.25))
    for i in range(6):
        y=12+i*9;m=(X>13)&(X<167)&(np.abs(Y-y-.2)<4.15);p.edge(m,'5E3018',.7);p.put(m,ramp(WO,.72-.10*(Y-y)+.10*np.sin(X*.05+i*2.1)+(.05*(i%2))))
        r=random.Random(i)
        for j in range(4):x=r.uniform(16,140);p.on(tube([(x,y+r.uniform(-2,2)),(x+r.uniform(8,22),y+r.uniform(-2,2))],.35),WO[0],.55)
        for x in(26,86,146):p.on(ell(x,y,1.,1.),'5E3018');p.on(ell(x-.3,y-.4,.45,.45),'FFE9C4')
    m=tube([(4,30),(-6,34)],1.);p.put(m,'E9CB8C')
    return p.done()

def paw():
    """the finger in the mock-up: a knitted mitten"""
    p=pic(34,64,'5A1722');X,Y=D.XX,D.YY;R=['A8262E','D43C44','EE625C','FF9A8E']
    m=tube([(8,29),(5.5,22)],4.2);p.put(m,ramp(R,.75-.05*(X-3)))
    m=ell(18.5,14,9.6,12)|(np.abs(X-18.5)<9.6-.05*np.clip(Y-20,0,20))&(Y>14)&(Y<42);p.edge(m);p.put(m,ramp(R,.98-.045*(X-9)-.006*Y))
    for y in range(8,40,4):
        for x in range(11,29,4):p.on(m&(np.abs(np.abs(X-x-.5)-(Y-y)*.6-.1)<.45)&(np.abs(Y-y-1)<1.3),R[1],.55)
    k=(np.abs(Y-29)<2.6)&m;p.on(k,'FFF4EE');p.on(k&((X+30)%4<2)&(np.abs(Y-29)<1.1),'5B7FD8')
    m=(np.abs(X-18.5)<11)&(np.abs(Y-43.5)<4.2);p.edge(m);p.put(m,ramp(['CBD8EA','F0F6FD','FFFFFF'],.95-.05*(X-9)));p.on(m&((X+30)%3.4<.7),'B4C6DE')
    return p.done()

def fisher(s,fr,f):
    """a dressed cat with a fishing rod in its raised paw"""
    im=Image.new('RGBA',(70,70));low={0:0,1:0,2:-1,3:5}[fr];im.alpha_composite(s,(0,14))
    p=pic(70,70,'4A2516');up=-3 if fr==2 else 0;x,y=36.5,44+low
    m=tube([(x-2,y+3),(x+18,y-20+up)],.95);p.put(m,ramp(['8E5229','CB8A4A'],.6));p.on(tube([(x-2,y+3),(x+3,y-3)],1.3),'EE5A50')
    im.alpha_composite(p.done());return im,(x+18,y-20+up)

def skates(s):
    """a cat without its rod, on skates"""
    s=s.copy();d=ImageDraw.Draw(s);b=np.array(s)[...,3];y=max(np.nonzero(b[:,16:30].any(1))[0])
    for x in(16,24):
        d.rectangle((x,y,x+6,y+1),fill=(74,70,88,255));d.line((x-1,y+3,x+7,y+3),fill=(150,172,200,255));d.point([(x+1,y+2),(x+5,y+2)],fill=(74,70,88,255))
    return s

# --- the water: one 20x20 picture for every corner of the grid, by which of the four cells around it are open
PER=60                                     # the ragged edge and the ripples repeat after this many pixels
def corner(case,vx,vy):
    """case: 1 upper left, 2 upper right, 4 lower left, 8 lower right"""
    p=pic(60,60,'FFFFFF');X,Y=D.XX,D.YY;k=2*math.pi/PER;x=(X-30+vx*N)*k;y=(Y-30+vy*N)*k;S=8
    q=[c for b,cs in((1,((0,0),(0,1),(1,0),(1,1))),(2,((2,0),(2,1),(3,0),(3,1))),(4,((0,2),(1,2),(0,3),(1,3))),(8,((2,2),(3,2),(2,3),(3,3)))) if case&b for c in cs]
    m=region(q,N,4.,-10,-10,-.5);do=edt(~m)/S;di=edt(m)/S
    jag=.7*np.sin(9*x+4*y)+.5*np.sin(4*x-8*y+1);rim=do<3.3+jag*.55
    p.put(do<4.0+jag*.6,'A9CBE8');p.put(rim,ramp(['DCEBF8','F5FAFF','FFFFFF'],.9-.12*do));p.on(D.grow(m,.95),'3C74AE')
    v=np.clip(.30+np.clip(1-di/6,0,1)*.28+.08*np.sin(2*x+1.3*np.sin(y)),0,1);p.put(m,ramp(['0F3A66','17507F','20699A','2F86B4','4BA6CC'],v))
    def below(d):t=np.zeros_like(m);d=int(d*S);t[d:]=m[:-d];return t
    t=below(4.6);t2=below(5.7);t3=below(7.6)
    p.on(m&~t,ramp(['5F9FD0','8CC2E6','BCE0F5','E2F4FD'],.60+.21*np.sin(5*x+2*np.sin(2*x))));p.on(m&t&~t2,'0E3157');p.on(m&t2&~t3,'63B6DA',.55)
    u=X-30;w=Y-30                          # dots between two open cells
    if case&3==3:p.on((np.abs(u)<.5)&(w<0)&((w+40)%4<2)&t3,'5FB0D6',.75)
    if case&12==12:p.on((np.abs(u)<.5)&(w>0)&((w+40)%4<2)&t3,'5FB0D6',.75)
    if case&5==5:p.on((np.abs(w)<.5)&(u<0)&((u+40)%4<2)&t3,'5FB0D6',.75)
    if case&10==10:p.on((np.abs(w)<.5)&(u>0)&((u+40)%4<2)&t3,'5FB0D6',.75)
    return p.done().crop((20,20,40,40))

# --- the place
CATX=(42,81,120);HOLES=tuple((x+47,112,7,3) for x in CATX)      # where the cats stand and fish, counted from OX
def scenery(mountain=True):
    im=Image.new('RGBA',(W,H));yy,xx=np.mgrid[0:H,0:W];c=ramp(['CFEAF8','A9D9F4','86C6EE','6DB4E6'],1-yy/72);im.paste(Image.fromarray(c.astype(np.uint8)),(0,0))
    s=pic(W,80,'D9EEFA')                                          # soft clouds
    for x,y,r in((18,44,7),(27,41,9),(38,45,7),(150,34,7),(160,31,9),(171,35,7)):s.put(ell(x+OX,y,r,r*.6),'F4FBFF')
    im.alpha_composite(s.done())
    if mountain:
      m=L('merge/ski_5').crop((150,12,480,330));m=m.resize((round(m.width*.44),round(m.height*.44)),Image.Resampling.LANCZOS);a=np.array(m).astype(float)
      a[...,:3]=a[...,:3]*.74+rgb('BFE2F6')*.26;a[...,3]=np.where(a[...,3]>120,255,0);im.alpha_composite(Image.fromarray(a.astype(np.uint8)),(24+OX,22))
    drift(im,70,7,.3-OX*.035,('D6E6F6','EEF6FD'))
    for x,h,y,sd in((-29,30,61,7),(-15,24,62,9),(2,34,56,1),(15,26,60,2),(27,20,63,3),(153,20,62,4),(165,26,60,5),(178,34,57,6),(192,25,61,8),(207,32,60,10)):
        t=pine(h,sd);x+=OX;im.alpha_composite(t.crop((max(0,-(x-t.width//2)),0,t.width,t.height)),(max(0,x-t.width//2),y+12-h))
    drift(im,80,4,2.1,('E6F0FA','FFFFFF'))
    y,x=np.mgrid[0:H,0:W];v=.62+.20*np.sin(y*.075+1.1*np.sin(x*.03+y*.01))+.10*np.sin(x*.055+y*.03);cs=ramp(['C6DAF0','D8E7F6','E8F1FB','F8FCFF'],v);a=np.array(im);g=y>84;a[g,:3]=cs[g];im=Image.fromarray(a)
    r=random.Random(3)
    for i in range(95):
        X,Y=r.randrange(2,W-3),r.randrange(90,H-3);c=(255,255,255,255) if r.random()<.6 else (178,204,234,255)
        im.putpixel((X,Y),c)
        if r.random()<.4:im.putpixel((X+1,Y),c)
    return im
def lake(im):
    """the frozen lake, the tent, the bucket and the cats' own little holes"""
    p=pic(W,200,'86AEDA');X,Y=D.XX-OX,D.YY;y0=10
    L_=2.2+1.3*np.sin(Y*.09)+.8*np.sin(Y*.23+1);R_=177.6+1.2*np.sin(Y*.08+2)+.8*np.sin(Y*.21)
    top=y0+2.4*np.sin(X*.05+.6)+1.1*np.sin(X*.17);bot=184+2.*np.sin(X*.06+2)+1.*np.sin(X*.19)
    m=(X>L_)&(X<R_)&(Y>top)&(Y<bot);v=.62-.0016*Y+.13*np.sin((X*.8+Y*1.6)*.030)+.07*np.sin(X*.07-Y*.05)
    p.put(m,ramp(['9CCBEA','B2DAF2','C8E7F8','DDF2FC'],v));s=X+Y*.55
    for c,w_ in((70,9),(88,2.5),(196,6),(206,1.6),(262,8)):p.on(m&(np.abs(s-c)<w_),'FFFFFF',.26)
    p.on(m&(edt(m)/8<2.6),'8DBFE2',.6);r=random.Random(5)
    for i in range(9):                                    # old skate marks
        cx,cy=r.uniform(0,180),r.uniform(20,190);rr=r.uniform(24,60);a0=r.uniform(0,6);q=np.abs(np.hypot(X-cx,(Y-cy)*1.4)-rr)<.36;an=np.arctan2(Y-cy,X-cx);p.on(m&q&(np.cos(an-a0)>.6),'FFFFFF',.75)
    for i in range(GN+1):                                   # small marks at the corners of the grid
        for j in range(GN+1):
            x=GX+i*N;y=GY-114+j*N;p.on(m&((np.abs(X-x)<2.1)&(np.abs(Y-y)<.5)|(np.abs(Y-y)<2.1)&(np.abs(X-x)<.5)),'86B8DE')
    im.alpha_composite(p.done(),(0,114));d=ImageDraw.Draw(im)
    for i in range(6):                                    # paw tracks
        X=150-i*5;Y=86+i*3+(i%2)*2
        for a,b in((0,0),(1,0),(0,1),(1,1),(-1,-1),(1,-2),(2,-1)):im.putpixel((X+a+OX,Y+b),(176,201,232,255))
    for cx,cy,rx,ry in HOLES:
        cx+=OX;d.ellipse((cx-rx-2,cy-ry-1,cx+rx+2,cy+ry+2),fill=(255,255,255,255));d.ellipse((cx-rx,cy-ry,cx+rx,cy+ry),fill=(60,116,174,255));d.ellipse((cx-rx+1,cy-ry+2,cx+rx-1,cy+ry),fill=(23,80,127,255))
    shadow(im,32+OX,106,27,4);im.alpha_composite(tent(),(OX-3,53));im.alpha_composite(bucket(),(154+OX,282));shadow(im,92+OX,379,80,5);im.alpha_composite(sled(),(4+OX,310));return im
