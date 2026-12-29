# The art of Build the Igloo, used by make_sheets.py. Drawn like the drinks of Juice Slide (tools/sip_art): smooth shapes lit
# from the upper left, reduced to the pixel grid with a tinted outline. Needs Pillow, numpy and scipy.
import sys,os,math,random,functools
import numpy as np
from scipy.ndimage import distance_transform_edt as edt
from PIL import Image,ImageDraw
REPO=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/'
sys.path.insert(0,REPO+'tools/sip_art')
import drinks as D
from drinks import Pic,rgb,ramp,ell,poly,tube
W,H=180,400     # the middle of the field; the whole field is FW wide, 30 more on both sides
FW,OX=240,30
L=lambda n:Image.open(REPO+'assets/'+n+'.png').convert('RGBA')
def pic(w,h,line='35507E'):D.size(w,h);return Pic(line)

# --- ice blocks: outline, dark, mid, light, shine
PAL={'I':('8A1F4E','D93C7C','FF6FA5','FFA6C8','FFE3EE'),   # pink
     'O':('8A5A08','E09A12','FFC533','FFDF7A','FFF6D0'),   # yellow
     'T':('43237E','7440C4','9C6BEA','C4A0FA','EEE2FF'),   # purple
     'S':('17603A','2C9E55','54C975','97E8A4','E0FFE2'),   # green
     'Z':('86202A','D63A40','F86460','FF9F94','FFE4DE'),   # red
     'J':('1C3A8C','2F62D4','5088F4','8FB6FF','DDE9FF'),   # blue
     'L':('8C3D0C','E06A1C','FF9240','FFBC80','FFECD6'),   # orange
     '*':('5E8FC0','A9D2EE','D3ECFA','F0FAFF','FFFFFF')}   # frozen
@functools.lru_cache(None)
def cell(kind,mask,n=12,var=0):
    """one n x n cell; mask holds which of the 8 neighbours belong to the same piece"""
    S=8;K=n*S;big=np.zeros((3*K,3*K),bool);big[K:2*K,K:2*K]=1
    for i,(dx,dy) in enumerate(((0,-1),(1,-1),(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1))):
        if mask>>i&1:big[(1+dy)*K:(2+dy)*K,(1+dx)*K:(2+dx)*K]=1
    r=2.2*S*n/12
    core=edt(big)>r;big=edt(~core)<=r-.5                       # rounded outer corners
    d,ix=edt(big,return_indices=True);yy,xx=np.mgrid[0:3*K,0:3*K]
    nx=(ix[1]-xx)/np.maximum(d,1);ny=(ix[0]-yy)/np.maximum(d,1);d=d/S
    c=slice(K,2*K);d,nx,ny,m=d[c,c],nx[c,c],ny[c,c],big[c,c];y,x=np.mgrid[0:K,0:K]/S;q=n/12.;x=x/q;y=y/q
    o,dk,md,lt,sh=PAL[kind];cols=[dk,md,lt,sh]
    # the middle glows towards the lower right, the way light gathers in ice
    v=.34+.24*((x+y)/24)
    bev=np.clip((3.3*q-d)/(1.2*q),0,1);v=v*(1-bev)+bev*np.where(-nx-ny>.15,.86,np.where(-nx-ny<-.15,.04,.45))*1.
    col=ramp(cols,v)
    def on(mm,cc,a):
        a=(mm*a)[...,None];return col*(1-a)+rgb(cc)*a
    inn=d>2.6*q
    s=x+y;col=on(inn&(np.abs(s-8.4)<1.25),sh,.62);col=on(inn&(np.abs(s-11.6)<.5),sh,.45)
    for bx,by,br in (((8.6,8.2,.8),(6.6,9.4,.5)),((9.0,6.6,.55),(7.8,9.,.85)),((8.4,9.2,.6),(9.3,7.6,.5)))[var%3]:
        col=on(inn&(np.hypot(x-bx,y-by)<br),sh,.6)
    # a faint seam where cells of a piece meet
    for i,e in((0,y),(2,12-x),(4,12-y),(6,x)):
        if mask>>i&1:col=on((e<.5)&(d>1*q),dk,.55)
    if kind=='*':                                              # frost crystals
        for a in(0,60,120):
            t=math.radians(a+90);px=x-6;py=y-6;u=px*math.cos(t)+py*math.sin(t);w=-px*math.sin(t)+py*math.cos(t)
            col=on((np.abs(w)<.42)&(np.abs(u)<3.1),'8FC4E8',.8)
    col[d<1.02]=rgb(o)
    a=m.astype(np.float32);sk=lambda z:np.array(Image.fromarray(z.astype(np.float32)).resize((n,n),Image.Resampling.BOX))
    A=sk(a);C=np.stack([sk(col[...,k]*a) for k in range(3)],-1)/np.maximum(A,1e-3)[...,None]
    out=np.zeros((n,n,4),np.uint8);out[...,:3]=np.clip(C+.5,0,255);out[...,3]=np.where(A>=.5,255,0);return Image.fromarray(out)
def frost(kind,mask,f,n=12,var=0):
    """a cell on its way (f 0..1) from its colour to ice"""
    return Image.blend(cell(kind,mask,n,var),cell('*',0,n,var),f)

# --- the igloo
RX,HH,TL=38,45,.30                     # half width, height, tilt
RINGS=[0,14,28,41,53,64,74]            # degrees up the dome at which the courses end
def igloo(rings,cap=False,tunnel=False,warm=False,tone=0.):
    """rings 0..6 finished courses; the result is 96x72 with the middle of its floor at (48,54)"""
    p=pic(96,82,'3F62A0');cx,by=48,54;ICE=['7FA6DA','A3C4EA','C5DDF5','E2F0FC','FFFFFF']
    X,Y=D.XX,D.YY
    if rings==0:                       # the building plot: a trodden circle with a dotted ring
        m=ell(cx,by,RX+3,(RX+3)*TL+1);p.put(m,ramp(['B4CDEA','CFE0F3','E4EFFA'],.35+.4*(Y-by+12)/24));p.on(ell(cx,by,RX-3,(RX-3)*TL-1),'DCE9F7')
        a=np.arctan2((Y-by)/TL,X-cx);p.on(m&~ell(cx,by,RX-2,(RX-2)*TL-.6)&((a*9/math.pi)%1<.5),'7FA6DA')
        i=p.done();q=np.array(i);ol=(q[...,:3]==np.array([0x3F,0x62,0xA0])).all(-1);q[ol,:3]=(168,196,230);return Image.fromarray(q)
    top=90. if cap else RINGS[rings]
    m=ell(cx,by,RX+4,(RX+4)*TL+1.4);p.put(m&~p.a,'C2D7EF')     # snow heaped round the foot
    ph=np.full(X.shape,-1.)
    for a in np.arange(0,top+.01,.5):
        r=RX*math.cos(math.radians(a));z=HH*math.sin(math.radians(a))
        ph[ell(cx,by-z,max(r,.6),max(r*TL,.5))]=a
    body=ph>=0;p.edge(body);ar=np.radians(np.clip(ph,0,90));R=np.maximum(RX*np.cos(ar),.6)
    th=np.arcsin(np.clip((X-cx)/R,-1,1))
    lum=.70-.42*np.sin(th)*np.cos(ar)+.34*np.sin(ar)-.16*np.cos(ar)-tone
    k=np.searchsorted(np.array(RINGS[1:]),ph,side='left')      # course
    k=np.clip(k,0,6);cnt=np.array([15,14,13,11,9,7,1])[k];f=(th/math.pi*cnt/1.+.5*(k%2)+20)%1
    r_=np.random.default_rng(3).uniform(-.07,.07,(7,40));br=np.floor(th/math.pi*cnt+.5*(k%2)+20).astype(int);lum=lum+np.where(k<6,r_[k,br%40],0)
    p.put(body,ramp(ICE,lum))
    lo=np.array(RINGS)[k];hi=np.array(RINGS[1:]+[91])[k]
    pxw=R*math.pi/cnt*np.maximum(np.cos(th),.25)
    seam=((f*pxw<.95)&(k<6))|((ph-lo<1.35*1.)&(k>0))
    lit=((f*pxw<1.9)&(k<6))|((hi-ph<1.6)&(k<6))
    p.on(body&lit,'FFFFFF',.55);p.on(body&seam,'7C9FD2',.95)
    if not cap:                                                # open top: thick wall, blue inner wall behind, snow floor
        a=math.radians(top);r=RX*math.cos(a);z=HH*math.sin(a);y=by-z
        rim=ell(cx,y,r,r*TL);p.edge(rim);p.put(rim,ramp(['BBD3EE','E6F1FC','FFFFFF'],.75-.3*(X-cx)/r))
        n=max(6,int([15,14,13,11,9,7,7][min(rings,6)]*2));an=np.arctan2((Y-y)/TL,X-cx);p.on(rim&((an/math.pi/2*n)%1<.09),'8FB0DC')
        ri=r-4.2;ii=ell(cx,y,ri,ri*TL);p.on(D.grow(ii,.8),'3F62A0')
        p.on(ii,ramp(['2E4B86','4668AA','6C8FCB','8FB0E0'],.62+.35*(X-cx)/ri-.55*(Y-y)/(ri*TL)))
        dep=min(z,ri*TL*1.25);fl=ii&ell(cx,y+dep,ri+1.5,ri*TL+.5)
        p.on(fl,ramp(['3A5996','A9C6E8','CFE1F4'],.95-z/HH*1.3))
        p.on(ii&~ell(cx,y+1.3,ri,ri*TL),'2E4B86',.6)
    # door
    dw,dh=8.2,min(17.,HH*math.sin(math.radians(top))-1.5);fy=by+RX*TL-.4
    def arch(w,h,ox,oy):return (np.abs(X-cx-ox)<=w)&(Y<=oy)&(Y>=oy-h+w)|(np.hypot(X-cx-ox,Y-(oy-h+w))<=w)&(Y<=oy)
    full=rings>=3 or cap
    inside=['16264F','24407C'] if not warm else ['C76A1E','FFB84A','FFE08C']
    if full:
        o=arch(dw+3,dh+3,0,fy);p.edge(o);p.put(o,ramp(ICE,.86-.03*(X-cx+8)));p.on(D.grow(arch(dw,dh,0,fy),.8)&o,'3F62A0')
        an=np.arctan2(Y-(fy-dh+dw),X-cx);p.on(o&((an/math.pi*7)%1<.10)&(Y<fy-dh+dw),'7C9FD2')
        p.put(arch(dw,dh,0,fy),ramp(inside,np.clip((fy-Y)/dh,0,1)*.9) if not warm else ramp(inside,.95-np.hypot(X-cx,Y-fy+3)/16))
    else:
        # a gap in the low wall: you look onto the snow floor between two thick wall ends
        t0=fy-HH*math.sin(math.radians(top));o=(np.abs(X-cx)<=dw)&(Y<=fy+1)&(Y>=t0-6)&body
        p.on(o,ramp(['A9C6E8','CFE1F4','E6F1FC'],(Y-t0+6)/12));u=np.abs(X-cx)
        for sg,c1 in((-1,'8FB0E0'),(1,'BBD3EE')):
            q=o&((X-cx)*sg>dw-3.2)&(Y>t0-3);p.on(q,c1);p.on(o&((X-cx)*sg>dw-3.9)&((X-cx)*sg<dw-3.1)&(Y>t0-3),'3F62A0');p.on(o&((X-cx)*sg>dw-.9)&(Y>t0-1),'3F62A0')
            p.on(q&(Y<t0-1.6),'FFFFFF')
    if tunnel:
        w,h=dw+4.2,dh+4;n=9
        for q in np.arange(0,n+.1,.5):
            m=arch(w,h,0,fy+q);p.put(m,ramp(ICE,.95-.055*(X-cx+w)+.02*0));
        side=arch(w,h,0,fy)
        for q in np.arange(0,n+.1,.5):side=side|arch(w,h,0,fy+q)
        p.edge(side);
        roof=side&~arch(w,h,0,fy+n);p.on(roof,ramp(ICE,.98-.03*(X-cx+w)))
        for q in(3,6):p.on(roof&arch(w,h,0,fy+q)&~arch(w,h,0,fy+q+.9),'9DBCE4')
        fr=arch(w,h,0,fy+n);p.edge(fr);p.on(fr,ramp(ICE,.80-.022*(X-cx+w)));an=np.arctan2(Y-(fy+n-h+w),X-cx)
        p.on(fr&((an/math.pi*7)%1<.10)&(Y<fy+n-h+w),'7C9FD2');p.on(fr&(np.abs(Y-(fy+n-6))<.5),'7C9FD2')
        ho=arch(dw-.4,dh-1,0,fy+n);p.on(D.grow(ho,.9),'3F62A0');p.on(ho,ramp(inside,.95-np.hypot(X-cx,Y-fy-n+3)/16) if warm else ramp(inside,(fy+n-Y)/dh*.9))
    if cap:                                                    # snow on the crown and the flag
        c=(ph>66);p.on(c&(Y<by-HH+7+1.2*np.sin(X*1.1)),'FFFFFF',.9)
        if tunnel:
            m=tube([(cx,by-HH),(cx,by-HH-7.5)],.7);p.edge(m);p.put(m,'8A5230')
            m=poly([(cx+.6,by-HH-8),(cx+10,by-HH-5.6),(cx+.6,by-HH-2.6)]);p.edge(m);p.put(m,ramp(['B8323A','F0554C'],.9-.08*(X-cx)))
    return p.done()
STAGE=[(0,0,0)]+[(k,0,0) for k in range(1,7)]+[(6,1,0),(6,1,1)]   # 8 rows make one igloo
@functools.lru_cache(None)
def stage(k,warm=False):r,c,t=STAGE[k];return igloo(r,bool(c),bool(t),warm)

# --- the board
BX,BY,CS,COLS,ROWS=8,124,12,10,18
def frame():
    im=Image.new('RGBA',(W,H));w,h=COLS*CS,ROWS*CS
    # inside: deep blue ice, lighter above
    yy,xx=np.mgrid[0:h,0:w];v=.95-.8*yy/h;v=v+.05*(((xx//CS)+(yy//CS))%2);v=v[...,None];col=rgb('1C2856')*(1-v)+rgb('30498C')*v
    s=xx*1.+yy*.6;col=col+10.*((np.abs((s%190)-60)<14)|(np.abs((s%190)-84)<4))[...,None]
    g=(xx%CS==0)|(yy%CS==0);col=np.where(g[...,None],col*.90+rgb('5F80C8')*.10,col)
    im.paste(Image.fromarray(np.clip(col,0,255).astype(np.uint8)),(BX,BY))
    p=pic(W,H,'3A2130');X,Y=D.XX,D.YY
    WOOD=['6B3A20','8E5229','B06E38','CB8A4A','E3AC68']
    x0,x1,y0,y1=BX,BX+w,BY,BY+h
    def log(m,u,seed):
        p.edge(m);r=random.Random(seed);p.put(m,ramp(WOOD,.92-.85*u+.05*np.sin((X+Y)*.9+seed)))
    for a,b,sd in((x0-5.5,x0-.6,1),(x1+.6,x1+5.5,2)):log((X>=a)&(X<=b)&(Y>=y0-3)&(Y<=y1+6),(X-a)/(b-a),sd)
    log((X>=x0-7)&(X<=x1+7)&(Y>=y1+.6)&(Y<=y1+6),(Y-y1)/6,3);log((X>=x0-7)&(X<=x1+7)&(Y>=y0-6)&(Y<=y0-.6),(Y-y0+6)/6,4)
    r=random.Random(2)
    for i in range(22):                                          # bark
        x=r.uniform(x0,x1);y=r.choice((y0-3.2,y1+3));p.on(tube([(x,y),(x+r.uniform(3,7),y)],.4),WOOD[0],.7)
        y=r.uniform(y0,y1);x=r.choice((x0-3,x1+3));p.on(tube([(x,y),(x,y+r.uniform(3,7))],.4),WOOD[0],.7)
    for x in(x0-3,x1+3):                                         # rope at the corners
        for y in(y0-3,y1+3):
            for k in(-2,0,2):m=tube([(x-4,y+k+1),(x+4,y+k-1)],.75);p.on(m,['C9A264','E9CB8C'][k==0])
    f=p.done();f.paste((0,0,0,0),(BX,BY,BX+w,BY+h));im.alpha_composite(f)
    s=pic(W,H,'8FB0DC');X,Y=D.XX,D.YY                            # snow and icicles along the top
    top=y0-9.2+1.5*np.sin(X*.13)+.9*np.sin(X*.31+1);bot=y0-3.4+1.1*np.sin(X*.42)+.8*np.sin(X*.23+2)
    m=(X>x0-8)&(X<x1+8)&(Y>top)&(Y<bot);s.put(m,ramp(['BBD3EE','E6F1FC','FFFFFF'],1.05-(Y-top)/7))
    r=random.Random(6);x=x0+3.
    while x<x1:
        l=r.uniform(3,8);m=(np.abs(X-x)<1.5*(1-np.clip((Y-y0+4)/l,0,1)))&(Y>=y0-4)&(Y<y0-4+l);s.put(m,ramp(['9CC6EC','D6ECFB','FFFFFF'],.6-.35*(X-x)));x+=r.uniform(4,13)
    for a,b in((x0-7.5,x0-.2),(x1+.2,x1+7.5)):
        m=(X>a)&(X<b)&(Y>y1+5+.8*np.sin(X))&(Y<y1+9)
    im.alpha_composite(s.done());return im

# --- the place around it
def pine(h,seed=1):
    """a snowy pine made of small clumps"""
    w=int(h*.72);p=pic(w,h,'1F4A44');r=random.Random(seed);cx=w/2
    m=(np.abs(D.XX-cx)<1.8)&(D.YY>h-8)&(D.YY<h-2);p.put(m,ramp(['6B3A20','A2663A'],.7-.25*(D.XX-cx)))
    G=['1F5A4C','2B7A5C','3F9A6C','62B880'];Sn=['B9D3EE','E3F0FB','FFFFFF'];n=max(4,h//9)
    for t in range(n):
        q=(n-1-t)/(n-1) if n>1 else 0;y=h-7-(h-15)*(1-q) if 0 else 0
    for t in range(n):                                             # from the lowest tier up
        q=t/(n-1);y=h-9-(h-18)*q;hw=(w*.46)*(1-q)**.85+2.
        k=max(2,int(hw/2.1)*2+1)
        for i in sorted(range(k),key=lambda i:-abs(i-(k-1)/2)):
            u=(i/(k-1)*2-1) if k>1 else 0;x=cx+u*(hw-1.5);yy=y+2.2*abs(u)**1.5-1+r.uniform(-.5,.5);m=ell(x,yy,2.9,3.3)
            p.on(D.grow(m,.5)&~m&(D.YY>yy),'1F4A44',.8);p.put(m,ramp(G,.62-.4*u-.24*(D.YY-yy)/3));p.on(m&(D.YY<yy-.6+.6*math.sin(i*2.1)),ramp(Sn,.75-.3*u))
    m=ell(cx,7.5,2.2,4.2);p.put(m,ramp(Sn,.8-.2*(D.XX-cx)));return p.done()
def drift(im,y0,amp,ph,cols):
    d=ImageDraw.Draw(im)
    for x in range(im.width):
        u=x-OX;y=round(y0-amp*(.5+.5*math.sin(u*.035+ph)+.18*math.sin(u*.11+ph*2)));d.line((x,y,x,im.height),fill=tuple(int(v) for v in rgb(cols[0]))+(255,));im.putpixel((x,y),tuple(int(v) for v in rgb(cols[1]))+(255,))
def shadow(im,cx,cy,rx,ry,a=70):
    s=Image.new('RGBA',im.size);ImageDraw.Draw(s).ellipse((cx-rx,cy-ry,cx+rx,cy+ry),fill=(70,110,170,a));im.alpha_composite(s)
def stand(im,p,x,foot,sh=0):
    """p with the middle of its foot at (x, foot); what's outside of the picture is left out"""
    if sh:shadow(im,x+2,foot-1,sh,sh*.26)
    X=x-p.width//2;Y=foot-p.height;im.alpha_composite(p.crop((max(0,-X),0,p.width,min(p.height,im.height-Y))),(max(0,X),Y))
def field(side=False):
    """the whole place, 240x400, or for the `side`s of wide screens. Both have the same trees across their edges,
    so they can stand next to each other, mirrored, without a seam."""
    im=Image.new('RGBA',(FW,H));yy,xx=np.mgrid[0:H,0:FW];c=ramp(['CFEAF8','A9D9F4','86C6EE','6DB4E6'],1-yy/72);im.paste(Image.fromarray(c.astype(np.uint8)),(0,0))
    s=pic(FW,80,'D9EEFA')
    for x,y,r in((48,44,7),(57,41,9),(68,45,7),(180,34,7),(190,31,9),(201,35,7)) if not side else ((90,40,7),(100,36,10),(112,41,8),(160,30,6),(168,28,7)):s.put(ell(x,y,r,r*.6),'F4FBFF')
    im.alpha_composite(s.done())
    if not side:                                               # the resort's own mountain, far away
        m=L('merge/ski_5').crop((150,12,480,330));m=m.resize((round(m.width*.44),round(m.height*.44)),Image.Resampling.LANCZOS);a=np.array(m).astype(float)
        a[...,:3]=a[...,:3]*.74+rgb('BFE2F6')*.26;a[...,3]=np.where(a[...,3]>120,255,0);im.alpha_composite(Image.fromarray(a.astype(np.uint8)),(OX+24,22))
    drift(im,70,7,.3,('D6E6F6','EEF6FD'))
    edge=((0,36,69,11),(13,28,70,12),(226,30,69,13),(239,38,71,14))
    for x,h,y,sd in(edge+((32,34,68,1),(45,26,72,2),(57,20,75,3),(183,20,74,4),(195,26,72,5),(208,34,69,6)) if not side else edge+((60,24,74,21),(74,32,72,22),(90,20,75,23),(128,22,74,24),(142,34,72,25),(157,26,73,26),(172,18,75,27))):
        stand(im,pine(h,sd),x,y)
    drift(im,80,4,2.1,('E6F0FA','FFFFFF'))
    # snow with soft waves, down to the bottom
    y,x=np.mgrid[0:H,0:FW];x=x-OX;v=.62+.20*np.sin(y*.075+1.1*np.sin(x*.03+y*.01))+.10*np.sin(x*.055+y*.03);cs=ramp(['C6DAF0','D8E7F6','E8F1FB','F8FCFF'],v);a=np.array(im);g=y>84;a[g,:3]=cs[g];im=Image.fromarray(a)
    r=random.Random(3)
    for i in range(94):
        X,Y=r.randrange(2,FW-3),r.randrange(90,H-3);c=(255,255,255,255) if r.random()<.6 else (178,204,234,255);im.putpixel((X,Y),c)
        if r.random()<.4:im.putpixel((X+1,Y),c)
    if side:                                                   # a corner of the woods to look at
        for x,h,y in((200,64,150),(172,48,138),(40,56,146),(70,72,196),(24,60,232),(210,70,246),(120,52,170),(150,66,262),(60,58,300),(190,62,330),(110,72,352),(24,56,372)):stand(im,pine(h,x),x,y,h*.26)
        stand(im,L('merge/snowman'),120,224,11);stand(im,L('merge/decor_ice_cat'),96,262,13)
        return im
    for i in range(6):                                         # paw tracks from the woods to the plot
        X=OX+150-i*5;Y=86+i*3+(i%2)*2
        for a,b in((0,0),(1,0),(0,1),(1,1),(-1,-1),(1,-2),(2,-1)):im.putpixel((X+a,Y+b),(176,201,232,255))
    shadow(im,OX+BX+COLS*CS/2+4,BY+ROWS*CS+7,72,5)
    stand(im,pine(58,8),OX+178,326,15);sm=L('merge/snowman');shadow(im,OX+152,336,11,3);im.alpha_composite(sm,(OX+140,338-sm.height))
    for x,h,y in((-15,38,168),(-15,40,236),(-15,36,318),(195,38,176),(195,40,246)):stand(im,pine(h,x+99),OX+x,y,h*.2)   # beside it, on phones that show more
    return im
def small(im,s):return im.resize((round(im.width*s),round(im.height*s)),Image.Resampling.LANCZOS)
def hard(im):a=np.array(im);a[...,3]=np.where(a[...,3]>120,255,0);return Image.fromarray(a)
def hut(k=.36):return hard(small(stage(8,True),k))

# --- the builders
def brick():
    p=pic(14,12,'3F62A0');m=(D.XX>=2)&(D.XX<=12)&(D.YY>=2)&(D.YY<=10);p.put(m,ramp(['8FB4E2','C5DDF5','E8F4FD'],.75-.05*(D.XX-2)-.04*(D.YY-2)));m=(D.XX>=2)&(D.XX<=12)&(D.YY>=2)&(D.YY<=4.4);p.on(m,'FFFFFF');return p.done()
BRICK=brick()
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
