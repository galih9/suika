# Drawings of Hook a Fish, the Summer Melon Island's fishing game, used by make_sheets.py. Drawn like the drinks of Juice
# Slide (tools/sip_art): smooth shapes lit from the upper left, reduced to the pixel grid with a tinted outline.
import sys,math,random,functools,os
import numpy as np
from PIL import Image,ImageDraw
REPO=os.path.dirname(os.path.abspath(__file__))+'/../../'
sys.path.insert(0,REPO+'tools/sip_art')
import drinks as D
from drinks import Pic,rgb,ramp,ell,poly,tube
W,H=180,390
FULL,LEFT=240,30                # the backgrounds go from x -30 to 210
SEA,WL=106,172                 # far edge of the sea, the waterline in front
LX=108                         # the line goes down here
BX,BW,BY,BH=147,15,190,172     # inside of the catch bar
L=lambda n:Image.open(REPO+'assets/'+n+'.png').convert('RGBA')
def pic(w,h,line='33222E'):D.size(w,h);return Pic(line)
def wide(h,line='33222E'):
    p=pic(FULL,h,line);D.XX=D.XX-LEFT;return p
def wpoly(pts):return poly([(x+LEFT,y) for x,y in pts])
def hard(im):a=np.array(im);a[...,3]=np.where(a[...,3]>120,255,0);return Image.fromarray(a)
GR=['2C7A34','4AA83E','7CD052','B6EE7C']
# --- behind: sky and the open sea
def scenery():
    yy,xx=np.mgrid[0:H,0:FULL];im=Image.fromarray(ramp(['D8F6F4','AEE6F6','86D2F4','62BCEE'],1-yy/104).astype(np.uint8)).convert('RGBA')
    # clouds: small ones far off over the horizon, bigger ones higher up
    far=wide(112,'C4E8F6')
    for x,y,r in((-26,105,7),(-15,106,5),(196,106,6),(206,107,5),(-2,104,9),(10,101,8),(22,104,7),(33,106,5),(70,106,5),(79,103,7),(90,105,6),(100,107,4),(138,106,5),(148,102,8),(160,99,10),(173,103,9),(184,105,8)):far.put(ell(x,y,r,r*.62),ramp(['D2EFF9','EAF9FD'],.9-.10*(D.YY-y+2)))
    im.alpha_composite(hard(far.done()))
    s=wide(112,'BFE4F6')
    for x,y,r in((22,60,7),(33,54,11),(47,50,13),(61,55,10),(72,60,6),(47,60,10),(126,78,6),(136,73,9),(148,71,10),(159,75,8),(168,79,5),(146,79,9)):s.put(ell(x,y,r,r*.68),ramp(['CDEBF8','EEFAFE','FFFFFF'],.95-.055*(D.YY-y+r*.68)))
    im.alpha_composite(s.done())
    # sea, seen from a little above; darker towards the horizon
    a=np.array(im);y=(yy-SEA)/(WL-SEA);v=.95-.75*y+.05*np.sin((xx-LEFT)*.05+yy*.3);g=yy>=SEA;a[g,:3]=ramp(['5CCBE4','3FB2E2','2E97D8','2A86CC'],v)[g];im=Image.fromarray(a)
    ImageDraw.Draw(im).line((0,SEA,FULL,SEA),fill=(206,242,250,255));return im
@functools.lru_cache(None)
def gull(f,k):
    """a seagull from the side, flying right; f 0..3 wing beat, k its size"""
    w,h=round(34*k),round(28*k);p=pic(w,h,'4E6A8C' if k>.6 else '7C9CBC');X,Y=D.XX/k,D.YY/k;c=ramp(['B4CADC','E6F0F8','FFFFFF'],.95-.07*(Y-12))
    P=lambda q:poly([(x*k,y*k) for x,y in q]);T=lambda q,r:tube([(x*k,y*k) for x,y in q],r*k);E=lambda x,y,a,b:((X-x)/a)**2+((Y-y)/b)**2<=1
    z=(-11,-4,7,-3)[f];wg=lambda dx:P([(13+dx,14),(20+dx,14),(14+dx,14+z*.75),(7+dx,14+z),(10+dx,14+z*.5)])
    m=wg(4);p.put(m,ramp(['8FA8C0','B4CADC'],.6))
    m=E(17,15,8,3.3)|P([(10,14),(3,13),(4,17),(11,17)])|E(25,12.8,3.5,3.1);p.put(m,c)
    q=P([(27.6,12.2),(32.4,13.8),(27.6,14.8)]);p.put(q,'F8A72C');p.on(E(26,12.2,.8,.8),'2A2430')
    m=wg(0);p.edge(m,None,.6);p.put(m,ramp(['9DB6CC','C2D4E4','E4EEF6'],.75-.03*(Y-8)));p.on(m&(X<10.4),'46566E');return p.done()
def seabed():
    """the water in front, cut open: the water itself, and the seabed with its rocks and corals"""
    yy,xx=np.mgrid[0:H,0:FULL];d=(yy-WL)/(H-WL);v=1-d*.95+.05*np.sin((xx-LEFT)*.045+yy*.035)
    ray=np.zeros(v.shape)
    for x0,w in((-14,7),(196,6),(20,9),(52,5),(84,12),(126,6),(160,10)):ray+=(np.abs(xx-LEFT-(x0-(yy-WL)*.22))<w*(1+d*.7))*np.clip(.9-d*1.25,0,1)
    c=ramp(['155A96','1E74B4','2C92CC','48B4DE','74D4EA'],np.clip(v,0,1));c=c+ray[...,None]*np.array([16,22,14]);a=np.zeros((H,FULL,4),np.uint8);a[...,:3]=np.clip(c,0,255);a[...,3]=np.where(yy>=WL,255,0)
    water=Image.fromarray(a);im=Image.new('RGBA',(FULL,H));p=wide(H,'2A85C0');X,Y=D.XX,D.YY
    # far rocks, only as shades
    for pts in([(-40,390),(-40,340),(-22,330),(-4,318),(10,306),(22,316),(30,336),(46,346),(56,390)],[(104,390),(112,352),(126,338),(140,318),(156,322),(184,300),(200,312),(214,330),(214,390)]):
        m=wpoly(pts)&(Y>300+2*np.sin(X*.5));p.put(m,ramp(['1B69A6','237CB8'],.9-.012*(Y-310)))
    im.alpha_composite(p.done())
    p=wide(H,'A8713A');X,Y=D.XX,D.YY;top=362+3*np.sin(X*.045+1)+1.4*np.sin(X*.13);m=Y>top;p.put(m,ramp(['C08A4E','DDB06C','F2D093','FFE9BC'],.98-.045*(Y-top)+.10*np.sin(X*.18+Y*.5)))
    r=random.Random(4)
    for i in range(80):x,y=r.uniform(-30,210),r.uniform(368,389);p.on(ell(x,y,.8,.5),r.choice(['B07C44','FFF3D2']))
    im.alpha_composite(p.done())
    def coral(cx,by,cols,ln,seed,n=5,h=26):
        p=wide(H,ln);r=random.Random(seed)
        for i in sorted(range(n),key=lambda i:-abs(i-(n-1)/2)):
            a=(i-(n-1)/2)*.34;l=h*(1-.13*abs(i-(n-1)/2))*r.uniform(.85,1.1);x1,y1=cx+math.sin(a)*l*.55,by-l*.5;x2,y2=cx+math.sin(a*1.5)*l,by-l*math.cos(a*.6)
            m=tube([(cx,by),(x1,y1),(x2,y2)],2.2);
            for t in(.35,.7):
                xa,ya=x1+(x2-x1)*t,y1+(y2-y1)*t;m|=tube([(xa,ya),(xa+(4 if i%2 else -4),ya-4)],1.5)
            p.edge(m);p.put(m,ramp(cols,.72-.045*(D.XX-cx)-.02*(D.YY-by+h)))
        return p.done()
    im.alpha_composite(coral(20,372,['C23A6E','EE5F8E','FF93B0','FFC6D2'],'7C1E48',1,5,32))
    im.alpha_composite(coral(121,374,['D8661A','F98C34','FFB266','FFD9A4'],'8A3E0C',3,5,23))
    p=wide(H,'33222E');X,Y=D.XX,D.YY
    for cx,by,rx,ry in((192,377,10,7),(3,376,11,9),(46,378,9,6),(136,379,7,5)):
        m=ell(cx,by,rx,ry)&(Y<by+ry*.6);p.edge(m,'3E4A66');p.put(m,ramp(['5A6C8C','7C90B0','A6B8D0','D4E2EE'],.75-.4*(X-cx)/rx-.4*(Y-by)/ry))
    m=np.zeros(X.shape,bool)                                       # starfish
    for i in range(5):a=i*2*math.pi/5-1.4;m|=tube([(80,379),(80+6*math.cos(a),379+4*math.sin(a))],1.7)
    p.edge(m,'8A1F2A');p.put(m,ramp(['E2434A','FF7C6C','FFB09A'],.8-.07*(X-76)));p.on(ell(79.6,378.4,1,.8),'FFE0B0')
    m=ell(100,383,4.4,3.4)&(Y<385);p.edge(m,'8A4A6A');p.put(m,ramp(['E89AB8','FFD0DC','FFF2F2'],.9-.10*(X-96)));p.on(m&(np.abs(((X-100)/(388.6-Y))*3%1-.5)<.12),'D87A9E')     # shell
    im.alpha_composite(p.done());return water,im
@functools.lru_cache(None)
def weed(f,h=44):
    p=pic(26,h+4,'14503C');X,Y=D.XX,D.YY
    for x0,l,c in((7,h*.72,.35),(18,h*.62,.5),(12.5,h,.7)):
        q=[(x0+(2.6*math.sin(i*.75+f*math.pi/2+x0))*min(1,i/3),h+3-i*l/10) for i in range(11)]
        m=tube(q,1.7);p.edge(m);p.put(m,ramp(GR,c+.004*(h-Y)))
        for i in(3,5,7,9):
            x,y=q[i];s=1 if i%4==1 else -1;m=ell(x+s*2.6,y-1,2.5,1.4);p.put(m,ramp(GR,c+.15))
    return p.done()
WO=['8E5229','B87A42','D79C5E','F0C48A']
DL,DT,DW,DH=330,78,420,150       # the dock's picture: from x -330 to 90, y 78 to 228
def dpic(line):p=pic(DW,DH,line);D.XX=D.XX-DL;D.YY=D.YY+DT;return p
def dock():
    """the boards the cat stands on; and its posts, which go down into the water"""
    p=dpic('4A2516');X,Y=D.XX,D.YY
    for x in range(-348,73,60):
        m=(np.abs(X-x)<3.6)&(Y>158)&(Y<(214 if x%120==72 else 226));p.edge(m);p.put(m,ramp(WO,.62-.13*(X-x)-.004*(Y-158)))
        for y in(178,192,206):p.on(m&(np.abs(Y-y-.8*np.sin(X))<.5),WO[0],.7)
    posts=p.done();a=np.array(posts).astype(float);yy=np.mgrid[0:DH,0:DW][0]+DT;g=yy>=WL
    f=np.clip((yy-WL)/62,0,1)[...,None]*.75+.34;a[...,:3]=np.where(g[...,None],a[...,:3]*(1-f)+rgb('2F8FC8')*f,a[...,:3])
    pt=Image.fromarray(np.clip(a,0,255).astype(np.uint8))
    p=dpic('4A2516');X,Y=D.XX,D.YY;y0,y1=145,160                 # deck, seen from a little above, corner at the right
    top=(Y>=y0)&(Y<y1)&(X<84+(Y-y0)*.35);xs=X-(Y-y0)*.35
    front=(Y>=y1)&(Y<y1+6)&(X<89.2);p.put(front,ramp(WO,.30-.03*(Y-y1)));p.edge(top);p.put(top,ramp(WO,.72+.10*np.sin(np.floor(xs/8.4)*2.4)-.008*(Y-y0)))
    p.on(top&((xs+84)%8.4<.8),WO[0]);p.on(top&((xs+84)%8.4>.8)&((xs+84)%8.4<1.7),WO[3],.8)
    p.on(front&(np.abs(Y-y1-.5)<.5),WO[3],.7)
    for i in range(-40,10):
        x=i*8.4+3.8
        for y in(y0+2.2,y1-2.2):p.on(ell(x+(y-y0)*.35,y,.75,.65)&top,'5E3018')
    r=random.Random(8)
    for i in range(80):x,y=r.uniform(-330,80),r.uniform(y0+2,y1-2);p.on(top&tube([(x,y),(x+1.4,y+3.4)],.33),WO[0],.55)
    q=p.done();pt.alpha_composite(q)
    # corner post with rope, and the blue lamp of the island's dock
    p=dpic('4A2516');X,Y=D.XX,D.YY
    m=(np.abs(X-84.5)<3)&(Y>138)&(Y<161);p.edge(m);p.put(m,ramp(WO,.62-.14*(X-84.5)));m=ell(84.5,138.4,3,1.5);p.edge(m);p.put(m,WO[3])
    for y in(146.5,149):m=(np.abs(X-84.5)<3.5)&(np.abs(Y-y-.12*(X-84))<1.);p.edge(m,'9A7A44');p.put(m,'F2DDA8')
    pt.alpha_composite(p.done())
    p=dpic('1E3C78');m=(np.abs(X-6)<1.7)&(Y>96)&(Y<151);p.put(m,ramp(['2C5CB0','4A86DC','8CBCF8'],.7-.2*(X-6)));m=(np.abs(X-6)<3.4)&(Y>147)&(Y<151);p.edge(m);p.put(m,'4A86DC')
    m=(np.abs(X-6)<4.6)&(Y>84)&(Y<96);p.edge(m);p.put(m,ramp(['FFD25A','FFF0B0','FFFFFF'],.9-.1*(X-3)));m=poly([(x+DL,y-DT) for x,y in((-.5,85),(3,80),(9,80),(12.5,85))]);p.edge(m);p.put(m,ramp(['2C5CB0','4A86DC','8CBCF8'],.8-.07*X));m=(np.abs(X-6)<5.4)&(Y>95)&(Y<97.4);p.edge(m);p.put(m,'4A86DC')
    pt.alpha_composite(p.done());return pt
@functools.lru_cache(None)
def bucket(part):
    """back (0) and front (1) of the bucket, so that the catch sits inside; opening centred at (13,7)"""
    p=pic(26,25,'2A3A5C');X,Y=D.XX,D.YY;C=['3E78B8','5C9CDC','90C4F4','D2EAFF']
    if part==0:
        m=ell(13,7,10.4,3.4);p.put(m,ramp(['1C3C66','2C6CA4','58B4E0'],.2+.12*(Y-3)));return p.done()
    m=(poly([(2.6,7),(23.4,7),(20.8,21),(5.2,21)])|ell(13,21,7.8,2.2))&~(ell(13,7,10.4,3.4)|(Y<7));p.put(m,ramp(C,.82-.05*(X-3)))
    p.on(m&(np.abs(Y-15-.5*np.sqrt(np.clip(100-(X-13)**2,0,99))*.2)<.8),'FFFFFF',.8);return p.done()
# --- the cat
def straw_hat(s,fr,col):
    """burrow cat without its flower, in a straw hat and a flower garland"""
    low={0:0,1:0,2:-1,3:5}[fr];a=np.array(s)
    if fr!=3:a[17:39+low,33:46]=0;a[14:26,34:]=0
    else:a[30:48,33:46]=0
    s=Image.fromarray(a);p=pic(48,56,'6E4312');X,Y=D.XX,D.YY;cx=23;y=22+low;R=['C98A2E','E8B24A','FAD47A','FFF0B8']
    m=ell(cx,y+4.6,14.6,3.7);p.put(m,ramp(R,.75-.022*(X-cx)-.09*(Y-y-4)));p.on(m&((np.hypot((X-cx)/14.6,(Y-y-4.6)/3.7)*4)%1<.16),R[0],.6)
    m=(ell(cx,y+.6,8.2,7.4)&(Y<y+4.2));p.edge(m);p.put(m,ramp(R,.82-.045*(X-cx+4)-.03*(Y-y)));p.on(m&((Y+.05*(X-cx)**2)%2.6<.55),R[0],.5)
    b=m&(Y>y+.8-.02*(X-cx)**2+.8)&(Y<y+4.2);p.on(b,col[1]);p.on(b&(Y<y+2.2),col[2],.8)
    s.alpha_composite(p.done())
    p=pic(48,56,'7A2848');X,Y=D.XX,D.YY;n=40+low;fl=['FF7FA8','FFFFFF','FFC93E','FF7FA8','FFFFFF']
    for i,c in enumerate(fl):x=cx+(i-2)*3.6;yy=n+2.4-.55*(i-2)**2*.5;q=ell(x,yy,2.3,2.1);p.edge(q);p.put(q,c);p.on(ell(x,yy,.8,.8),'F29A1E' if c!='FFC93E' else 'FFFFFF')
    s.alpha_composite(p.done());return s
def cats():
    B=L('harvest/burrow_cats');col=(['A8303C','DB4A4A','FF8272'],['1F7F86','37B4B4','92E6DC'],['3C56A8','5B7FD8','8FB0F4'])
    return [[straw_hat(B.crop((f*48,r*56,f*48+48,r*56+56)),f,col[r]) for f in range(4)] for r in range(3)]
def rodpts(px,py,ang,bend,n=9,l=56):
    """from the paw to the tip; bend 0..1 pulls the tip down"""
    q=[];x,y=px-4*math.cos(ang),py+4*math.sin(ang);a=ang+.10*bend
    for i in range(n+1):q.append((x,y));b=a-bend*1.35*(i/n)**1.6;x+=l/n*math.cos(b);y-=l/n*math.sin(b)
    return q
@functools.lru_cache(400)
def rod(ang,bend):
    """ang in hundredths of a radian, bend in tenths; paw at (60,75) of a 130x110 picture"""
    q=rodpts(60,75,ang/100,bend/10);p=pic(130,110,'4A2516');m=np.zeros(D.XX.shape,bool)
    for i in range(len(q)-1):m|=tube(q[i:i+2],1.15-.55*i/len(q))
    p.put(m,ramp(['A8662E','DB9A4E','F6C67E'],.6));p.on(tube(q[:2],2.),'EE5A50')
    for i in(3,5,7):p.on(tube([(q[i][0]-.3,q[i][1]),(q[i][0]+.3,q[i][1])],1.),'FFFFFF')
    x,y=q[1];r=ell(x+1.5,y+3.6,2.9,2.9);p.edge(r);p.put(r,ramp(['5A6C8C','A6B8D0','F0F6FC'],.8-.14*(D.XX-x)));p.on(ell(x+1.5,y+3.6,.9,.9),'33405C')
    return p.done(),(q[-1][0]-60,q[-1][1]-75)
@functools.lru_cache(None)
def hook():
    p=pic(11,17,'3A4460');X,Y=D.XX,D.YY
    q=[(6,2),(6,9)]+[(4+2.*math.cos(a/8*math.pi),9+3*math.sin(a/8*math.pi)) for a in range(9)]+[(2,7.6)];m=tube(q,.75);p.put(m,ramp(['94A5BE','E8F0FA'],.8-.1*(X-2)));m=tube([(4,12.4),(7.6,12.2),(8.4,14.6)],1.3);p.edge(m,'8A2C4A');p.put(m,ramp(['E0688C','FF9CB4'],.8-.1*(Y-11)));return p.done()
@functools.lru_cache(None)
def worm(on=True):
    p=pic(13,13,'8A2C4A' if on else '3C6E98');X,Y=D.XX,D.YY;q=[(2.6,9.6),(5,9.9),(6.4,7.8),(5.2,5.6),(6.4,3.4),(9.4,3.4)];m=tube(q,1.6)
    p.put(m,ramp(['D8547E','FF8CAC','FFC4D2'],.85-.10*(Y-3)) if on else '5E9CC8')
    if on:
        for a,b in(((4,8),(4,12)),((4.4,7.2),(8.2,7.2)),((3.4,5),(7,4.8))):p.on(tube([a,b],.35),'D8547E')
        p.on(ell(9.6,3,.6,.7),'2A1C28')
    return p.done()
# --- the catch bar
def barframe():
    p=pic(W,H,'4A2516');X,Y=D.XX,D.YY;x0,x1,y0,y1=BX-5,BX+BW+13,BY-5,BY+BH+5
    def rr(a,b,c,d,r):return (np.hypot(np.maximum(np.maximum(a+r-X,X-(c-r)),0),np.maximum(np.maximum(b+r-Y,Y-(d-r)),0))<=r)
    m=rr(x0,y0,x1,y1,5);p.put(m,ramp(WO,.72-.024*(X-x0)+.06*np.sin(Y*.16+1.4*np.sin(X*.4))));p.on(m&~rr(x0+1.4,y0+1.4,x1,y1,4.6),WO[3])
    for a,b in((BX-1,BX+BW+1),(BX+BW+4,BX+BW+10)):q=rr(a,BY-1,b,BY+BH+1,2.6);p.on(D.grow(q,.9),'4A2516');p.on(q,ramp(['0F3A66','164C80','20639A'],.95-.8*(Y-BY)/BH))
    return p.done()
@functools.lru_cache(None)
def band(h,ok):
    p=pic(BW+4,h+2,'1C6A34' if ok else '8A6410');X,Y=D.XX,D.YY;C=['3CB85A','64D872','A2F29A','E6FFD8'] if ok else ['E8A41E','FFC83C','FFE07E','FFF6D0']
    q=(np.hypot(np.maximum(np.maximum(4.-X,X-(BW)),0),np.maximum(np.maximum(4-Y,Y-(h-2)),0))<=3)
    p.put(q,ramp(C,.62-.03*(X-2)+.10*np.cos((Y-h/2)/h*6)));p.on(q&(np.abs(Y-3)<.6)&(X>4)&(X<BW),'FFFFFF',.8);return p.done()
@functools.lru_cache(None)
def bobber():
    p=pic(21,17,'5A1722');X,Y=D.XX,D.YY;cx,cy=10.5,8.5;m=ell(cx,cy,7.4,6.6);w=ramp(['CBD8EA','FFFFFF'],.95-.07*(X-4));r=ramp(['B02434','E8404A','FF8078'],.8-.06*(X-4)-.05*(Y-2));p.put(m,np.where((Y<cy)[...,None],r,w))
    p.on(m&(np.abs(Y-cy)<.7),'5A1722');p.on(ell(cx-3,cy-3.4,1.6,1),'FFFFFF')
    for s in(-1,1):q=poly([(cx+s*9.8,cy-2.6),(cx+s*9.8,cy+2.6),(cx+s*7,cy)]);p.put(q,'FFFFFF')
    return p.done()
