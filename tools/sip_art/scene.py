# The table of Juice Slide and the market square around it, used by make_sheets.py. Same way of drawing as drinks.py:
# smooth shapes lit from the upper left, reduced to the pixel grid with one tinted outline each.
import math,random
import numpy as np
from PIL import Image,ImageDraw
import drinks as D
from drinks import Pic,rgb,ramp,ell,poly,tube,leaf
LINE='3A2130'
WOOD=['7C4524','965830','AD6B3A','C07E47','CF9156','DDA669']
TRIM=['6E3B20','8F5229','B5733B','D29550','E9B870','F8D795']
DARK=['2C1A22','3A2229','4C2E2E']
CLOTH={'red':['A82A36','CF3B40','E8574E'],'gold':['C77A1E','E99B2C','F9BC4B'],'green':['3F7D3C','5B9E48','7DBB58'],'plum':['6A3B7C','8A52A0','A86FBC']}
CREAM=['D9BE98','F1DDB8','FFF3D8']

def pic(w,h,line=LINE):
    D.size(w,h);return Pic(line)
def box(p,x0,y0,x1,y1,cols,edge=True,v=.65):
    """a flat board, lighter along its top"""
    m=(D.XX>=x0)&(D.XX<=x1)&(D.YY>=y0)&(D.YY<=y1)
    if edge:p.edge(m)
    p.put(m,ramp(cols,np.where(D.YY<y0+1,1.,np.where(D.YY>y1-1,.15,v))));return m
def post(p,x0,x1,y0,y1,cols):
    m=(D.XX>=x0)&(D.XX<=x1)&(D.YY>=y0)&(D.YY<=y1);p.edge(m);p.put(m,ramp(cols,.95-.95*(D.XX-x0)/(x1-x0)))

# --- Things around the table ------------------------------------------------------------------------
def fruit(p,x,y,r,kind):
    cols={'apple':['9E1C30','CF2F3C','EE5A52','FF9A84'],'orange':['C9601A','EC8424','FFA93C','FFD27A'],'pear':['7E9A2C','A4C23C','C6DC58','E8F296'],
          'plum':['4C2A6C','6E3F96','9160BC','BE95DC'],'lemon':['D29A1E','F2C430','FFDF58','FFF3A4']}[kind]
    p.ball(x,y,r,cols,shine=r>2)
def stall(color,goods):
    p=pic(60,58);b=CLOTH[color]
    box(p,7,18,53,40,DARK,v=.5)                                     # the inside
    for y in(25,):box(p,8,y+5,52,y+7,WOOD[:4])                      # a shelf with jars
    for i,x in enumerate(range(12,52,6)):
        c=[['C94A3E','E8705A','FFA98C'],['D99A2C','F2C04A','FFE08A'],['6E9A3C','94BC54','C0DC84'],['8A52A0','A86FBC','CFA0DC']][(i+len(color))%4]
        m=(np.abs(D.XX-x)<=2)&(D.YY>=25)&(D.YY<=30);p.edge(m,'2C1A22');p.put(m,ramp(c,.8-.2*(D.XX-x)));p.on((np.abs(D.XX-x)<=2)&(D.YY>=24)&(D.YY<=25.3),'F1DDB8')
    for x in(6,51):post(p,x,x+3,16,54,WOOD)
    # fruit heaped in two crates on the counter
    for j,(x0,k) in enumerate(((10,goods[0]),(31,goods[1]))):
        for row,n in((0,3),(1,4)):
            for i in range(n):fruit(p,x0+9.5+(i-(n-1)/2)*4.6,36.5+row*2.6,2.7,k)
        box(p,x0,39.5,x0+19,44,WOOD[1:]);
    box(p,4,43,56,46.5,TRIM)
    for i in range(6):                                              # the front of the counter
        box(p,6+i*8,46.5,14+i*8,55,WOOD[1:5],edge=False,v=.75-.35*(i%2))
        p.on((np.abs(D.XX-6-i*8)<.45)&(D.YY>46.5)&(D.YY<55),'6E3B20')
    # the awning: a sloping roof with round ends to its stripes
    n=7;t=np.clip((D.YY-4)/14,0,1);half=22+6*t;u=(D.XX-30)/half;k=np.floor((u+1)/2*n);f=(u+1)/2*n%1
    m=(np.abs(u)<=1)&(D.YY>=4)&(D.YY<=18)
    drop=(np.abs(D.XX-30)<=28)&(D.YY>18)&(D.YY<=19.5+3.6*np.sqrt(np.clip(1-(2*f-1)**2,0,1)))
    m|=drop;p.edge(m)
    lum=.95-.45*t+.12*(1-f)
    p.put(m&(k%2==0),ramp(b,lum));p.put(m&(k%2==1),ramp(CREAM,lum))
    p.on(m&(D.YY>17.2)&(D.YY<18.3),'8A4A34',.35);p.on(m&(D.YY<5.2),'FFFFFF',.35)
    return p.done()
def stool(c='gold'):
    p=pic(30,36);b=CLOTH[c]
    for x0,x1,y in((9,6,29),(21,24,29),(12,11,33),(18.5,19.5,33)):
        m=tube([(x0,13),(x1,y)],1.5);p.edge(m);p.put(m,ramp(WOOD,.75-.25*(D.XX-(x0+x1)/2)))
    m=tube([(8,23),(22,23)],1.);p.edge(m);p.put(m,WOOD[2])
    m=ell(15,12.5,12,6.2)|ell(15,10.5,12,6.2)|(np.abs(D.XX-15)<=12)&(D.YY>=10.5)&(D.YY<=12.5);p.edge(m);p.put(m,ramp(WOOD,.62-.5*(D.XX-15)/14))
    m=ell(15,10,12,6.2);p.on(m,TRIM[4]);p.on(ell(15,10.3,11.2,5.6),TRIM[2])
    m=ell(15,8.6,9.8,5);p.edge(m);p.put(m,ramp(b,.75-.35*(D.XX-15)/10-.5*(D.YY-8.6)/5));p.on(ell(15,8,1.1,.7),b[0])
    p.on(ell(11.4,6.6,3,1.1),'FFFFFF',.35)
    return p.done()
def pumpkin(r=9,white=False,w=30):
    p=pic(w,w-4);cx,cy=w/2,w-6-r*.8
    cols=['B9A88C','DCCDB2','F4EAD6','FFFBF0'] if white else ['B4501A','DD7420','F6952F','FFBE62']
    m=tube([(cx,cy-r*.6),(cx+.4,cy-r*1.0),(cx+2,cy-r*1.25)],1.5);p.edge(m);p.put(m,ramp(['3F6E30','5E9440','8CBC58'],.6-.3*(D.XX-cx)))
    for off,rx in((-.62,.42),(.62,.42),(-.34,.46),(.34,.46),(0,.42)):
        m=ell(cx+off*r,cy,rx*r,r*.8);p.on(D.grow(m,.6)&~m,cols[0]);u=(D.XX-cx)/r;v=(D.YY-cy)/r;q=(D.XX-cx-off*r)/(rx*r)
        p.put(m,ramp(cols,.62-.3*u-.4*v-.22*q*q))
    return p.done()
def barrel():
    p=pic(32,40);y=(D.YY-20)/16;w=11+2.6*(1-np.clip(y,-1,1)**2)
    m=(np.abs(D.XX-16)<=w)&(D.YY>=8)&(D.YY<=33)|ell(16,33,11,4);u=(D.XX-16)/w
    p.put(m,ramp(WOOD,.72-.5*u-.2*u*u));k=(np.arcsin(np.clip(u,-1,1))/math.pi+.5)*7%1
    p.on(m&(k<.07),WOOD[0],.7)
    for a in(13,27):
        c=a+3.6*np.sqrt(np.clip(1-u*u,0,1));p.on(m&(np.abs(D.YY-c)<1.5),ramp(['6B5A62','94838A','C4B8BA'],.8-.6*u))
    p.on(ell(16,8,11,4),TRIM[4]);p.put(ell(16,8,11,4)&~p.a,TRIM[4]);p.on(ell(16,8.3,9.8,3.2),DARK[2])
    for x,y0 in((10,7),(15,8.4),(21,7.4),(12.5,5),(18,5)):fruit(p,x,y0,3.3,'apple')
    return p.done()
def flowers(c):
    p=pic(28,30);m=poly([(7,16),(21,16),(19,27),(9,27)]);p.put(m,ramp(['8E4226','B85C34','DA8050'],.8-.09*(D.XX-7)));box(p,6,14,22,17.5,['A04C2A','C96C40','E89868'])
    r=random.Random(5)
    for i in range(9):leaf(p,14,14,14+r.uniform(-11,11),r.uniform(5,14),2)
    cols={'gold':['D98A1C','F6B632','FFE07A'],'plum':['7E4696','A468BE','D6A4E4'],'red':['B02C34','DA4A44','FF8C74']}[c]
    for x,y in sorted(((14+9.5*math.sqrt(i/17)*math.cos(i*2.4),8.5+5.6*math.sqrt(i/17)*math.sin(i*2.4)) for i in range(17)),key=lambda q:q[1]):
        a=np.arctan2(D.YY-y,D.XX-x);d=np.hypot(D.XX-x,(D.YY-y)*1.1);m=d<=2.3+.45*np.cos(a*5);p.on(D.grow(m,.45)&~m,'5A3040',.8);p.put(m,ramp(cols,.78-.3*(D.YY-y)/2.3-.2*(D.XX-x)/2.3));p.put(d<=.85,'FFF0B8' if c!='gold' else '9C5A1C')
    return p.done()
def hay():
    p=pic(42,30);H=['B98228','D9A43A','F0C45A','FBE08C']
    m=poly([(3,9),(9,4),(39,4),(33,9)]);p.put(m,ramp(H,.95));m=poly([(33,9),(39,4),(39,20),(33,26)]);p.put(m,ramp(H,.2))
    m=(D.XX>=3)&(D.XX<=33)&(D.YY>=9)&(D.YY<=26);p.put(m,ramp(H,.66-.012*(D.YY-9)*2));r=random.Random(3)
    for i in range(26):
        x=r.uniform(4,30);y=r.uniform(10,25);p.on(tube([(x,y),(x+r.uniform(2,4),y+r.uniform(-.5,.5))],.45)&m,H[r.choice((0,1,3,3))],.8)
    for x in(10,25):p.on((np.abs(D.XX-x)<.8)&(D.YY>=9)&(D.YY<=26),'9C4A32');p.on(tube([(x,9),(x+6,4)],.7),'9C4A32')
    return p.done()
def tree(cols,seed,w=56):
    """many small clumps of leaves"""
    p=pic(w,w,cols[0]);r=random.Random(seed);cx=w/2
    m=tube([(cx,w-2),(cx-1,w*.6)],2.6);p.put(m,ramp(WOOD,.6-.2*(D.XX-cx)))
    b=[]
    for i in range(46):
        a=i*2.39996;d=math.sqrt((i+.5)/46);b.append((cx+(w*.40)*d*math.cos(a),w*.43+(w*.33)*d*math.sin(a),r.uniform(4,5.6)))
    for x,y,q in sorted(b,key=lambda t:-t[1]):
        v=.62-.5*(x-cx)/(w*.5)*.6-.75*(y-w*.43)/(w*.4);m=ell(x,y,q,q*.86)
        p.on(D.grow(m,.5)&~m&(D.YY>y),cols[0],.75);p.put(m,ramp(cols[1:],np.clip(v,0,1)*.75+.18-.28*(D.YY-y)/q-.16*(D.XX-x)/q))
    return p.done()
def tent(c):
    p=pic(56,44);b=CLOTH[c];y=np.clip((D.YY-8)/34,0,1);hw=25*y**1.25+.3;u=(D.XX-28)/hw;m=(np.abs(u)<=1)&(D.YY>=8)&(D.YY<=44);p.put(m,ramp(CREAM,.9-.3*u))
    k=np.floor((np.arcsin(np.clip(u,-1,1))/math.pi+.5)*7);p.on(m&(k%2==0),ramp(b,.8-.45*u))
    m=tube([(28,9),(28,1)],.6);p.edge(m);p.put(m,TRIM[2]);m=poly([(28,1),(37,3.4),(28,6)]);p.edge(m);p.put(m,CLOTH['gold'][2]);return p.done()

# --- The square -------------------------------------------------------------------------------------
STONES=['85736A','98857A','AA9688','BBA897','CAB8A5']
def stones(im,top,bottom):
    """round-cornered paving stones, bigger towards the bottom, evenly joined"""
    r=random.Random(11);S=4;w,h=im.width,bottom-top
    a=np.broadcast_to(rgb('6C5C56'),(h*S,w*S,3)).copy();yy,xx=np.mgrid[0:h*S,0:w*S];xx=(xx+.5)/S;yy=(yy+.5)/S;y=0.;row=0
    while y<h:
        q=6.5+7.5*y/h;x=-r.uniform(2,12)
        while x<w:
            b=q*r.uniform(1.35,2.2);cx,cy=x+b/2,y+q/2;hx,hy=b/2-.55,q/2-.5;x0,x1=max(0,int(x*S)),min(w*S,int((x+b)*S)+1);y0,y1=int(y*S),min(h*S,int((y+q)*S)+1)
            if x1>x0:
                X,Y=xx[y0:y1,x0:x1],yy[y0:y1,x0:x1];rr=q*.3;dx=np.maximum(np.abs(X-cx)-hx+rr,0);dy=np.maximum(np.abs(Y-cy)-hy+rr,0);m=np.hypot(dx,dy)<=rr
                base=r.choice((.36,.44,.5,.56,.64));v=np.where((Y-cy<-hy+1.1),base+.24,np.where(Y-cy>hy-1.1,base-.24,base));a[y0:y1,x0:x1][m]=ramp(STONES,v)[m]
            x+=b
        y+=q;row+=1
    out=Image.fromarray(a.astype(np.uint8)).resize((w,h),Image.Resampling.BOX);im.paste(out,(0,top))
def fallen(im,x,y,c,flip):
    """a small leaf lying on the ground"""
    P=['..aab','.abba','aabb.','.aa..','c....'] if flip else ['baa..','abba.','.bbaa','..aa.','....c'];cols={'a':rgb(c[0]),'b':rgb(c[1]),'c':rgb('6E3B20')}
    for j,l in enumerate(P):
        for i,q in enumerate(l):
            if q!='.' and 0<=x+i<im.width and 0<=y+j<im.height:im.putpixel((x+i,y+j),tuple(int(v) for v in cols[q])+(255,))
def shadow(im,cx,cy,rx,ry,a=80):
    s=Image.new('RGBA',im.size);d=ImageDraw.Draw(s);d.ellipse((cx-rx,cy-ry,cx+rx,cy+ry),fill=(44,26,40,a));im.alpha_composite(s)
def field(old,side=False):
    """240x400: the sky of the old field, trees, tents, stalls and the paved square, with the table's shadow and seats
    along it, or for the `side`s of wide screens with other things in the middle"""
    im=Image.new('RGBA',(240,400));im.paste(old.crop((0,0,240,46)),(0,0));d=ImageDraw.Draw(im)
    sky=old.getpixel((2,43));d.rectangle((0,44,239,120),fill=sky)
    for y0,amp,ph,c in((52,5,.4,'D9A04C'),(60,4,2.,'BE8138')):
        for x in range(240):d.line((x,y0-round(amp*math.sin((x*2*math.pi/240)+ph)*.5+amp*.5),x,120),fill=tuple(int(v) for v in rgb(c))+(255,))
    R=['8E2430','B8323A','D84C3E','EE7448','FFA060'];O=['9C4A1C','CC6A20','EC8A2C','FBAA44','FFD078'];Y=['A06A18','D0921E','EEB430','FBD052','FFEC90']
    for c,x,y,w,s in((Y,34,30,44,1),(O,150,32,42,2),(R,-24,18,58,3),(O,78,28,46,4),(R,196,18,58,5),(Y,170,28,46,6),(O,16,34,38,7),(R,116,36,36,8)):im.alpha_composite(tree(c,s,w),(max(x,0),y)) if x>=0 else im.alpha_composite(tree(c,s,w).crop((-x,0,w,w)),(0,y))
    im.alpha_composite(tent('red'),(94,38));im.alpha_composite(tent('green').crop((0,0,56,30)),(36,46))
    # a low hedge closes the square behind the stalls
    for x in range(-4,244,7):
        p=pic(14,16,'2F5A34');p.ball(7,8,6,['3A6E38','4E8A42','6AA850','8CC465'],shine=False);h=p.done()
        for yy in(88,96):im.alpha_composite(h.crop((max(0,-x),0,14,16)),(max(0,x),yy+(x%3)))
    stones(im,112,400)
    for y in range(112,118):                                                         # shade by the hedge
        for x in range(240):
            q=im.getpixel((x,y));k=.62+.06*(y-112);im.putpixel((x,y),tuple(int(v*k) for v in q[:3])+(255,))
    for x,c,g in((36,'red',('apple','lemon')),(92,'green',('orange','plum')),(148,'gold',('pear','apple')),(204,'plum',('lemon','orange'))):
        shadow(im,x,117,28,5);im.alpha_composite(stall(c,g),(x-30,62))
    r=random.Random(4)
    for i in range(46):
        x,y=r.randrange(2,236),r.randrange(124,388);fallen(im,x,y,r.choice((('C23B34','EA6A4A'),('D9781F','FBAE48'),('CF9A20','FBD55A'))),r.random()<.5)
    for i in range(34):                                                              # grass between the stones
        x,y=r.randrange(4,232),r.randrange(126,386)
        for a,b,c in((0,0,'4E7A38'),(1,0,'4E7A38'),(2,0,'4E7A38'),(-1,-1,'74A548'),(1,-1,'74A548'),(3,-1,'74A548'),(1,-2,'9CC860')):im.putpixel((x+a,y+b),tuple(int(v) for v in rgb(c))+(255,))
    for k in range(0 if side else 3):                                                # the table's shadow
        s=Image.new('RGBA',im.size);ImageDraw.Draw(s).polygon([(46-k*2,166+k),(196+k*2,166+k),(208+k*2,398),(32-k*2,398)],fill=(44,26,40,38));im.alpha_composite(s)
    def put(p,x,y):                                                                  # standing on (x, y)
        b=p.getbbox();shadow(im,x+2,y-1,(b[2]-b[0])*.5,3.5);q=p.crop(b);X=x-q.width//2;Y=y-q.height;im.alpha_composite(q.crop((max(0,-X),0,q.width,q.height)),(max(0,X),Y))
    # Along the table: the phone shows x 30 to 210, and the table hides 48 to 192 at its far end, 34 to 206 at the near one.
    for s in(0,1):
        X=(lambda x:239-x) if s else (lambda x:x)
        put(flowers('plum' if s else 'gold'),X(37),158);put(pumpkin(6.5,not s,24),X(28),163)
        for y,c in() if side else((206,'gold'),(262,'red'),(318,'gold')):put(stool(c),X(33-(y-206)//22),y)
        put(barrel(),X(15),192);put(hay(),X(3),244);put(pumpkin(9,s,30),X(11),228);put(barrel(),X(15),306);put(flowers('red'),X(14),352)
    if side:                                                                         # barrels to sit at, and the harvest
        for x,y,c in((92,196,'red'),(156,328,'gold')):
            put(stool(c),x-26,y-2);put(stool(c),x+26,y-2);put(barrel(),x,y);put(stool(c),x+3,y+20)
        put(hay(),172,226);put(hay(),144,236);put(hay(),158,214);put(pumpkin(8,True,28),134,242);put(pumpkin(6.5,False,24),182,234)
        put(pumpkin(9,False,30),62,298);put(pumpkin(8,True,28),84,302);put(pumpkin(6.5,False,24),71,310);put(flowers('plum'),44,304);put(flowers('gold'),104,298)
    for y in range(392,400):                                                         # the kerb by the player's cat
        for x in range(240):
            c='CAB8A5' if y==393 else '6C5C56' if y==392 or y>393 and x%30==14 else 'A08D80';im.putpixel((x,y),tuple(int(v) for v in rgb(c))+(255,))
    return im
def lights():
    """240x24: a string of lamps, from post to post"""
    im=Image.new('RGBA',(240,24));y=lambda x:5+9*(1-((x%80)/40-1)**2)
    for x in range(240):im.putpixel((x,int(y(x+.5))),(58,33,48,255))
    for i in range(15):
        x=8+16*i;b=int(y(x+.5))+1;g=Image.new('RGBA',im.size);d=ImageDraw.Draw(g);d.ellipse((x-5,b-3,x+5,b+8),fill=(255,214,110,60));im.alpha_composite(g);d=ImageDraw.Draw(im)
        d.rectangle((x-1,b,x+1,b),fill=(58,33,48,255));d.ellipse((x-2,b+1,x+2,b+5),fill=(255,206,84,255));d.rectangle((x-1,b+2,x,b+3),fill=(255,250,220,255))
    return im

# --- The table --------------------------------------------------------------------------------------
def table():
    """180x400, cut to rows 150 to 400 by make_sheets.py"""
    TOP,NEAR,S=154,362,4;H,W=400,180
    yy,xx=np.mgrid[0:H*S,0:W*S];xx=(xx+.5)/S;yy=(yy+.5)/S
    im=Image.new('RGBA',(W,H))
    a=np.zeros((H*S,W*S,3));A=np.zeros((H*S,W*S),bool)
    t=(yy-TOP)/(NEAR-TOP);w=66+16*t;u=(xx-90)/w;n=6;k=np.clip(np.floor((u+1)/2*n),0,n-1).astype(int);f=(u+1)/2*n-k
    r=np.random.default_rng(7);tone=np.array([.56,.47,.60,.50,.58,.46])
    v=tone[k]
    # grain: a few long lines that bend round the knots
    knots=[(0,.62,.30),(2,.36,.67),(3,.62,.22),(5,.42,.80),(1,.55,.90)]
    ph=r.uniform(0,6,n)[k];g=f*3.4+.22*np.sin(t*7+ph)+.10*np.sin(t*17+ph*2);near=np.zeros_like(v)
    for kk,kx,ky in knots:
        q=((f-kx)*w/n*2/3.4)**2+((t-ky)*208/8.)**2;e=np.exp(-q/2.2)*(k==kk);g+=np.where(f>kx,1,-1)*e*.42;near=np.maximum(near,(q<1.)*(k==kk)*1.);near=np.maximum(near,(np.abs(np.sqrt(q)-1.55)<.22)*(k==kk)*.5)
    line=np.abs(g%1-.5)<.055;fade=np.sin(t*9+ph*3+np.floor(g)*2.1)>-.35
    v=v-np.where(line&fade,.13,0)-near*.2
    # soft daylight: brighter far away, with two pale stripes across the wood
    v+=.10*(1-t)-.03;s=(xx-90)*.8+(yy-250)*.55
    v+=.075*(np.abs(s+22)<17)+.05*(np.abs(s-18)<6)
    px=w/n*2                                           # a plank in pixels
    v=np.where(f*px<.9,v-.34,np.where(f*px<1.9,v+.14,np.where((1-f)*px<.8,v-.12,v)))
    for kk,js in enumerate(((.36,.86),(.62,),(.17,.74),(.50,),(.30,.90),(.58,))):   # where boards end, with their nails
        for j in js:
            y=(t-j)*208;v=np.where((k==kk)&(np.abs(y)<.5),.02,v);v=np.where((k==kk)&(y>.5)&(y<1.5),v+.14,v)
            for sy in(-4,4.5):
                for fx in(.22,.78):
                    q=np.hypot((f-fx)*px,y-sy);v=np.where((k==kk)&(q<.95),.0,v)
    # a paw print burned into the middle
    paw=((xx-90)/11)**2+((yy-262)/8)**2<1
    for x,y,rx,ry in((-13,250,4.2,5),(-5,243,4.4,5.4),(5,243,4.4,5.4),(13,250,4.2,5)):paw|=((xx-90-x)/rx)**2+((yy-y)/ry)**2<1
    ring=np.abs(np.hypot((xx-90)/29,(yy-253)/23)-1)<.035;v=np.where(paw|ring,v-.17,v)
    inside=(np.abs(u)<=1)&(yy>=TOP+6)&(yy<NEAR)
    # the frame's shadow falls on the wood
    lx=(u+1)*w;v=np.where((yy<TOP+9)|(lx<3),v-.22,np.where((yy<TOP+11)|(lx<4.5),v-.1,v))
    a[inside]=ramp(WOOD,v)[inside];A|=inside
    # frame: outer edge catches the light, the inner one is dark; its corners are mitred
    o=w+6;fr=(np.abs(xx-90)<=o)&(yy>=TOP)&(yy<NEAR+7)&~inside
    side=np.where(xx<90,(xx-90+o)/6,(90+o-xx)/6);top=(yy-TOP)/6;bot=(NEAR+7-yy)/7
    e=np.minimum(np.minimum(side,top),bot);isb=(bot<=side)&(bot<=top);ist=(top<side)&~isb
    fv=np.where(e<.34,.98,np.where(e<.78,.72,.3));fv=np.where((xx>90)&~isb&~ist,fv-.16,fv);fv=np.where(isb,np.where(yy<NEAR+1.2,.95,np.where(yy<NEAR+5.6,.70,.45)),fv)
    fv-=.12*((np.sin(yy*.23+np.sin(yy*.07)*3)>.93)&~ist&~isb)+.12*((np.sin(xx*.19+np.sin(xx*.06)*3)>.95)&(ist|isb))
    mitre=(np.abs(side-np.minimum(top,bot))<.13)&(np.minimum(top,bot)<1.1);fv=np.where(mitre,.12,fv)
    a[fr]=ramp(TRIM,fv)[fr];A|=fr
    # brass on the corners
    BR=['8A5A1C','C98F2C','F2C24C','FFEFA8']
    for sx in(-1,1):
        for y0,h in((TOP,11),(NEAR+7,13)):
            ww=66+16*(y0-TOP)/208+6;q=np.abs(yy-y0);cx=90+sx*(66+16*(yy-TOP)/208+6);qx=(cx-xx)*sx
            m=(qx>=0)&(fr)&((qx+q)<h);a[m]=ramp(BR,.92-.055*(qx+q)-.1*(sx>0))[m];m2=fr&(np.abs(qx+q-h)<.55);a[m2]=rgb('7A4A20')
            m=np.hypot(qx-3.1,q-3.3)<1.25;a[m]=rgb('8A5A1C');m=np.hypot(qx-2.8,q-3.0)<.75;a[m]=rgb('FFF6CC')
    # below: apron, the shelf with bottles and the legs
    low=(yy>=NEAR+7)&(yy<394)&(np.abs(xx-90)<=84);a[low]=rgb('2C1A22')[None];A|=low
    m=low&(yy<379);av=np.where(yy<NEAR+9,.02,np.where(yy>377.8,.12,np.where(yy<371.2,.72,.5)));a[m]=ramp(WOOD,av-.10*(np.floor((xx+4)/28)%2))[m]
    m=low&(np.abs((xx+4)%28)<.6)&(yy<379);a[m]=rgb(WOOD[0])
    sh=low&(yy>=391);a[sh]=ramp(TRIM,np.where(yy<392,.9,.45))[sh]
    def done():
        def sk(m):return np.array(Image.fromarray(m.astype(np.float32)).resize((W,H),Image.Resampling.BOX))
        q=sk(A);c=np.stack([sk(a[...,i]*A) for i in range(3)],-1)/np.maximum(q,1e-4)[...,None];m=q>=.5;P=np.pad(m,1);ol=(P[:-2,1:-1]|P[2:,1:-1]|P[1:-1,:-2]|P[1:-1,2:])&~m
        out=np.zeros((H,W,4),np.uint8);out[m,:3]=c[m];out[m,3]=255;out[ol]=(58,33,48,255);return Image.fromarray(out)
    im.alpha_composite(done())
    # bottles on the shelf
    r=random.Random(9);cs=[['7A2630','B83C40','E87468'],['8A5A18','CF9428','F9D060'],['3E6E34','68A048','A8D474'],['4C3470','7A56A8','B796DC'],['2E5C80','4C8CB8','94CCE8']];x=17
    while x<160:
        i=r.randrange(5);p=pic(12,16,'1E1218');c=cs[i]
        m=(np.abs(D.XX-6)<=3.2)&(D.YY>=7.6)&(D.YY<=14)|(np.abs(D.XX-6)<=1.2)&(D.YY>=4)&(D.YY<=8)|ell(6,7.6,3.2,1.8);p.put(m,ramp(c,.62-.17*(D.XX-6)));p.on((np.abs(D.XX-6)<=1.2)&(D.YY<5.2),'D9BE98')
        p.on((np.abs(D.XX-6)<=3.2)&(D.YY>10)&(D.YY<12),'F1DDB8',.6);im.alpha_composite(p.done(),(x,376));x+=r.choice((9,9,10,13))
    for x in(3,161):                                                                 # turned legs
        p=pic(16,32);y=D.YY;hw=np.where(y<8,6.4,np.where(y<10,4.6,np.where(y<20,5.4+.9*np.sin((y-10)/10*math.pi),np.where(y<22,4.4,6.2))));m=(np.abs(D.XX-8)<=hw)&(y>=1)&(y<=26);p.put(m,ramp(TRIM[:5],.72-.6*(D.XX-8)/hw*.6-.25*(np.abs(y-9)<1)-.25*(np.abs(y-21)<1)));im.alpha_composite(p.done(),(x,369))
    return im
