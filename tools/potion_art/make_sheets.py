"""Draws the pictures of Potion Sort (scenes/castle/potion_game.gd) into assets/castle, and the sizes of its bottles
into scripts/castle/potion_bottles.gd. Run: python3 tools/potion_art/make_sheets.py
potion_glass_N.png   CELLxCELL  a bottle for N layers, tilted 5 degrees more in each frame, 9 to a row; its mouth is at MOUTH
potion_liquid_N.png  the same   its inside, in greys: the game paints the rows each colour takes up in that colour
potion_cork.png      13x10      the cork of a finished bottle
potion_shelf.png     176x12     a shelf; bottles stand on its row 2
potion_wall.png      96x64      the castle's wall, can be repeated
potion_torch.png     24x40      a torch with blue fire, four frames
potion_glow.png      96x96      its light on the wall
potion_table.png     240x80     the wizard's table, its edge at row 30; the game's 180 px are its middle
potion_cat.png       48x72      the wizard: still, blinking, happy, sad, worried
potion_hourglass.png 20x30     the hourglass: eleven frames from full to empty
potion_bubbles.png   30x14      what's in the cauldron, four frames
potion_menu.png      140x56     the picture in the castle's menu"""
import os,sys,math,random
import numpy as np
from PIL import Image,ImageDraw
REPO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','')
sys.path.insert(0,REPO+'tools/sip_art')
import drinks as D
from drinks import rgb,ramp,ell,poly,tube
OUT=REPO+'assets/castle/potion_'
def pic(w,h,line='241A38'):D.size(w,h);return D.Pic(line)
def save(im,n):im.save(OUT+n+'.png',optimize=True)
def row(ims):
    s=Image.new('RGBA',(sum(i.width for i in ims),ims[0].height));x=0
    for i in ims:s.paste(i,(x,0));x+=i.width
    return s
# --- the bottles
LAYER={3:13,4:11,5:9,6:8}              # how high a layer stands
CELL=144;MOUTH=(72,72);STEP=5;FRAMES=28;PER_ROW=9
NECK,SHOULDER=7.,14.                   # where the neck and the shoulder end, from the mouth down
RIM,THIN,WIDE=5.4,4.,9.6               # half widths
GLASS=1.5                              # how thick it is
Q=6                                    # finer than a pixel
def outline(v,bottom,inset):
    """half the width of the bottle at v below its mouth, 0 where it isn't"""
    w=np.where(v<2.6,RIM,np.where(v<NECK,THIN,np.clip(THIN+(WIDE-THIN)*np.sin(np.clip((v-NECK)/(SHOULDER-NECK),0,1)*math.pi/2),0,WIDE)))
    r=4.5;d=np.clip(v-(bottom-r),0,r);w=w-(r-np.sqrt(np.maximum(r*r-d*d,0)))
    if inset:
        b=bottom-inset;w=np.where(v<NECK,THIN,w)-inset;r=3.6;d=np.clip(v-(b-r),0,r)
        w=np.where(v>b-r,np.minimum(WIDE-inset-(r-np.sqrt(np.maximum(r*r-d*d,0))),WIDE-inset),w);return np.where((v>=0)&(v<=b),w,-1)
    return np.where((v>=0)&(v<=bottom),w,-1)
def bottle(n,frame):
    bottom=SHOULDER+1+LAYER[n]*n+GLASS
    a=math.radians(frame*STEP);yy,xx=np.mgrid[0:CELL*Q,0:CELL*Q];x=(xx+.5)/Q-MOUTH[0];y=(yy+.5)/Q-MOUTH[1]
    u=x*math.cos(a)+y*math.sin(a);v=-x*math.sin(a)+y*math.cos(a)      # clockwise
    def grid(m,t=.5):return m.reshape(CELL,Q,CELL,Q).mean((1,3))>=t
    mean=lambda f:f.reshape(CELL,Q,CELL,Q).mean((1,3))
    full=grid(np.abs(u)<=outline(v,bottom,0));inner=grid(np.abs(u)<=outline(v,bottom,GLASS));U,V=mean(u),mean(v)
    im=np.zeros((CELL,CELL,4),np.uint8)
    def put(m,c,al=255):im[m]=(*[int(c[i:i+2],16) for i in(0,2,4)],al)
    near=np.zeros_like(full)
    for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):near|=~np.roll(full,(dy,dx),(0,1))
    edge=full&near
    put(full,'BFE6FF',26);put(full&~inner,'A9CFF2',200);put(edge,'2A2148')
    lit=-(U*math.cos(a)-0)                                    # the side of the bottle that looks to the left
    side=1 if math.cos(a)>=0 else -1
    m=inner&(np.abs(U+side*5.6)<.75)&(V>SHOULDER+2)&(V<bottom-6);put(m,'FFFFFF',190)
    m=inner&(np.abs(U+side*5.6)<.75)&(V>bottom-5)&(V<bottom-3.4);put(m,'FFFFFF',190)
    m=inner&(np.abs(U-side*6.6)<.6)&(V>SHOULDER+4)&(V<bottom-4);put(m,'FFFFFF',60)
    m=full&~edge&(V>NECK-2.6)&(V<NECK-.2);put(m,'F2B63C');put(m&(U*side<-1.2),'FFE38A');put(m&(U*side>2.4),'B8741E')      # a gold ring
    put(full&~edge&(V<1.9),'E6F6FF',230)
    # inside: lighter to the left
    g=np.zeros((CELL,CELL,4),np.uint8);s=np.where(U*side<-3.4,255,np.where(U*side>4.2,196,232));g[inner]=np.stack([s,s,s,np.full_like(s,255)],-1)[inner].astype(np.uint8)
    # how much stays in: what lies lower than the lower edge of the mouth, or of the neck's other end
    edge_y=lambda u0,v0:MOUTH[1]+u0*math.sin(a)+v0*math.cos(a)
    brim=min(edge_y(THIN-GLASS,0),edge_y(THIN-GLASS,NECK)) if frame else MOUTH[1]
    use=inner&(V>NECK) if frame*STEP>=90 else inner
    g[~use]=0
    Y=np.mgrid[0:CELL,0:CELL][0]+.5
    hold=int((use&(Y>brim)).sum());area=use.sum(1)
    body=int((inner&(V>SHOULDER+1)).sum())
    lip=(MOUTH[0]+RIM*math.cos(a),MOUTH[1]+RIM*math.sin(a))
    return Image.fromarray(im),Image.fromarray(g),area,hold,body,lip,bottom
def bottles():
    out=['class_name PotionBottles','extends RefCounted','','## Sizes of the bottles on the sheets potion_glass_N.png and potion_liquid_N.png, N being the layers they hold.',
         '## Written by tools/potion_art/make_sheets.py together with them.','',f'const CELL := {CELL}',f'const MOUTH := Vector2i{MOUTH}',f'const PER_ROW := {PER_ROW}',f'const FRAMES := {FRAMES}','const STEP := %.1f  # Degrees from one frame to the next.'%STEP,
         '## "tall": from the mouth to the foot. "layer": pixels a layer takes up. For every frame: "hold", the pixels that stay in the',
         '## bottle, "lips", where it pours, and "first" and "areas", the pixels inside on each row from that row on.','const ALL := {']
    for n in LAYER:
        G=Image.new('RGBA',(CELL*PER_ROW,CELL*math.ceil(FRAMES/PER_ROW)));L=G.copy();holds=[];lips=[];firsts=[];areas=[]
        for f in range(FRAMES):
            g,l,area,hold,b,lip,bottom=bottle(n,f);at=(f%PER_ROW*CELL,f//PER_ROW*CELL);G.paste(g,at);L.paste(l,at)
            if f==0:body=b
            ys=np.nonzero(area)[0];firsts.append(int(ys[0]));areas.append([int(v) for v in area[ys[0]:ys[-1]+1]]);holds.append(hold);lips.append(lip)
        holds=[min(holds[:i+1]) for i in range(FRAMES)];holds[-1]=0
        save(G,f'glass_{n}');save(L,f'liquid_{n}')
        out+=[f'\t{n}: {{',f'\t\t"tall": {int(round(bottom))}, "layer": {body/n:.2f},',f'\t\t"hold": {holds},','\t\t"lips": ['+', '.join(f'Vector2({x:.1f}, {y:.1f})' for x,y in lips)+'],',f'\t\t"first": {firsts},','\t\t"areas": [']
        out+=[f'\t\t\t{a},' for a in areas]+['\t\t],','\t},'];print(n,body/n,holds)
    open(REPO+'scripts/castle/potion_bottles.gd','w').write('\n'.join(out+['}',''] ))
# --- the room
def cork():
    p=pic(13,10,'3A2014');X,Y=D.XX,D.YY
    m=poly([(2,1.2),(11,1.2),(9.8,9),(3.2,9)]);p.put(m,ramp(['9A5E30','C88A4C','EAB878'],.75-.07*(X-4)));p.on(m&(Y<3),'F6D09A')
    for x,y in((5,5),(8,6.4),(7,4)):p.on(ell(x,y,.7,.6),'8A5028')
    return p.done()
def shelf():
    p=pic(176,12,'2A1420');X,Y=D.XX,D.YY;WO=['5E3222','8A4E30','B06C40','D2935A']
    for x in(14,162):
        m=poly([(x-5,7),(x+5,7),(x+1.6,11.6),(x-1.6,11.6)]);p.put(m,ramp(['8A5A1C','D89A34','FFDC7A'],.8-.1*(X-x+3)))
    m=(X>1)&(X<175)&(Y>1)&(Y<8.6);p.put(m,ramp(WO,.52+.09*np.sin(Y*1.9+1.6*np.sin(X*.07))-.03*(Y-5)));p.on(m&(Y<3),ramp(WO,.95+.05*np.sin(X*.3)));p.on(m&(Y>7),WO[0])
    for x in(14,162):p.on(ell(x,5.4,1.5,1.5),'FFDC7A')
    for x in range(36,150,26):p.on(tube([(x-1.6,5.4),(x,4),(x+1.6,5.4),(x,6.8),(x-1.6,5.4)],.35),'6CCBFF')
    return p.done()
def wall():
    im=Image.new('RGBA',(96,64),'#2b2442');d=ImageDraw.Draw(im);r=random.Random(4);C=['#372f54','#3b335a','#332b4f','#40385f']
    for j in range(4):
        x=-12*(j%2)-r.randint(0,6);first=x
        xs=[]
        while x<96:
            w=r.choice((20,24,28));xs.append(x);x+=w
        xs=[v for v in xs if v<96];edges=sorted(v%96 for v in xs if v>=0)
        if len(edges)<3:edges=[8,36,66]
        for i,a in enumerate(edges):
            b=edges[(i+1)%len(edges)]+(96 if i==len(edges)-1 else 0);c=r.choice(C);y=j*16
            for off in(0,-96):
                d.rectangle((a+off+1,y+1,b+off-1,y+14),fill=c);d.line((a+off+2,y+1,b+off-2,y+1),fill='#4b426e');d.line((a+off+1,y+2,a+off+1,y+13),fill='#433a65');d.line((a+off+2,y+14,b+off-2,y+14),fill='#292140')
            for k in range(3):
                px,py=(a+r.randint(3,max(4,b-a-4)))%96,y+r.randint(4,12);d.point((px,py),fill='#2c2545')
    return im
FIRE=['1D4FD0','2F8DF2','5CC9FF','C6F4FF','FFFFFF']
def flame(p,cx,by,h,w,k):
    Y=D.YY;X=D.XX
    for s,c in((1,FIRE[0]),(.8,FIRE[1]),(.58,FIRE[2]),(.34,FIRE[3])):
        t=np.clip((by-Y)/(h*s),0,1);sway=math.sin(k*math.pi/2)*2.2*t**1.5+.8*np.sin(t*5+k*math.pi/2);m=(np.abs(X-cx-sway)<w*s*np.sqrt(np.maximum(t+.12,0))*(1-t)**.75*1.55)&(Y<=by)&(Y>by-h*s);p.put(m,c)
def torch(k):
    p=pic(24,40,'17264E');flame(p,12,23,20,6.4,k)
    a=p.done();p=pic(24,40);X,Y=D.XX,D.YY
    m=poly([(10.4,26),(13.6,26),(13,39),(11,39)]);p.put(m,ramp(['5E3222','8A4E30','B06C40'],.8-.2*(X-11)))
    m=poly([(6,21),(18,21),(15.6,28),(8.4,28)]);p.edge(m);p.put(m,ramp(['3A3F5E','5E668C','98A4C8'],.9-.07*(X-6)));p.on(m&(Y<22.6),'F2B63C')
    a.alpha_composite(p.done());return a
def glow():
    yy,xx=np.mgrid[0:96,0:96];d=np.hypot(xx-47.5,yy-47.5);d=d+np.where((xx+yy)%2,2.5,-2.5);a=np.zeros((96,96,4),np.uint8);a[...,:3]=(70,150,255)
    for r,v in((47,16),(37,30),(27,46),(17,64)):a[d<r,3]=v
    return Image.fromarray(a)
def table():
    p=pic(240,80);X,Y=D.XX,D.YY;WO=['4A2620','6E3C2A','965638','BE7C4C'];cx=120
    m=(Y>42)&(X>-1);p.put(m,ramp(WO,.33+.1*np.sin(Y*.55+2*np.sin(X*.05))));
    for x in range(-1,241,40):p.on(np.abs(X-x)<.6,'371B1A')
    m=(Y>30)&(Y<43);p.edge(m);p.put(m,ramp(WO,.74+.08*np.sin(Y*1.1+2*np.sin(X*.045))));p.on(m&(Y<31.5),'E0A872');p.on(m&(Y>40.6),WO[0])
    # a cloth with stars over the front
    m=poly([(cx-34,31),(cx+34,31),(cx+34,58),(cx+17,64),(cx,58),(cx-17,64),(cx-34,58)]);p.edge(m);p.put(m,ramp(['2A2E86','3C48B4','5870DC'],.62-.012*(Y-31)+.1*np.sin(X*.35)))
    b=poly([(cx-34,54.6),(cx-17,60.6),(cx,54.6),(cx+17,60.6),(cx+34,54.6),(cx+34,58),(cx+17,64),(cx,58),(cx-17,64),(cx-34,58)]);p.on(b,'F2B63C');p.on(m&(Y<32.4),'7E94F0')
    def star(x,y,r,c):
        p.on(poly([(x+(r if k%2==0 else r*.42)*math.sin(k*math.pi/5),y-(r if k%2==0 else r*.42)*math.cos(k*math.pi/5)) for k in range(10)]),c)
    star(cx-20,47,4,'FFDC7A');star(cx+20,47,4,'FFDC7A');q=ell(cx,45.6,5.4,5.4)&~ell(cx+2.4,44.4,4.5,4.5);p.on(q,'FFE9A8')
    for x,y in((-9,39),(10,50),(-27,38),(28,39),(-10,53),(0,36)):p.on(ell(cx+x,y,.7,.7),'DCE6FF')
    im=p.done()
    # books to the left
    p=pic(240,80)
    for x0,x1,y0,c in((36,64,24,('7A1E34','B8324A','E86A70')),(39,62,17,('1E5E4A','2F8E68','64C48C')),(37,60,10,('5A2E86','8448B8','B884E4'))):
        X,Y=D.XX,D.YY;m=(X>x0)&(X<x1)&(Y>y0)&(Y<y0+7.2);p.edge(m);p.put(m,ramp(c,.75-.1*(Y-y0-2)));q=m&(X>x1-5)&(Y>y0+1.4)&(Y<y0+5.8);p.on(q,'F4E6C0');p.on(q&(np.abs(Y-y0-3.6)<.5),'CDB88A');p.on(m&(np.abs(X-x0-4)<.8),'FFDC7A')
    im.alpha_composite(p.done(),(0,0))
    # the cauldron to the right
    p=pic(240,80);X,Y=D.XX,D.YY;kx=190
    for s in(-1,1):p.put(tube([(kx+s*9,27),(kx+s*11,32.6)],1.6),'2C3150')
    m=ell(kx,20,16,12.4)&(Y>11);p.put(m,ramp(['20243E','343A5C','525C86','7E8AB4'],.66-.028*(X-kx+5)-.03*(Y-18)))
    m=ell(kx,11.4,15.4,4.2);p.edge(m);p.put(m,'5E6892');p.on(ell(kx,11.6,13,3),'1B2E22')
    p.on(ell(kx-7,18,1.6,3),'B4C0E4')
    im.alpha_composite(p.done());return im
def bubbles(k):
    p=pic(30,14,'1C6E3E');X,Y=D.XX,D.YY;m=ell(15,10.6,12.6,2.7);p.put(m,ramp(['3CB85A','6CE07A','B4FFA8'],.5+.25*np.sin(X*.6+k*math.pi/2)))
    for i,(x,r) in enumerate(((8,2.2),(15,2.8),(21.5,2))):
        t=(k/4+i*.37)%1;y=9.6-6*t;q=ell(x,y,r*(.5+.5*t),r*(.5+.5*t));p.edge(q);p.put(q,'8CF08C');p.on(ell(x-.6,y-.7,.7,.7),'F0FFE8')
    return p.done()
def hourglass(k):
    t=k/10;p=pic(20,30);X,Y=D.XX,D.YY
    w=lambda y:1.1+5.9*np.clip(np.abs(y-15)/9.5,0,1)**.75
    g=(np.abs(X-10)<w(Y))&(Y>3.6)&(Y<26.4);p.put(g,'CDEBFF')
    i=(np.abs(X-10)<w(Y)-.9)&(Y>4)&(Y<26)
    p.on(i,'8FB8DC');top=5.4+9.2*t;p.on(i&(Y<15)&(Y>top),'FFD45C')
    if 0<k<10:p.on((np.abs(X-10)<.5)&(Y>14)&(Y<26),'FFD45C')
    bot=26-8.4*t;p.on(i&(Y>15)&(Y>bot+np.abs(X-10)*.35),'FFC23A')
    p.on((np.abs(X-10+w(Y)-1.9)<.4)&i,'FFFFFF',.8)
    for y in(2.3,27.7):
        m=(np.abs(X-10)<8.6)&(np.abs(Y-y)<1.7);p.edge(m);p.put(m,ramp(['8A5A1C','D89A34','FFDC7A'],.8-.05*(X-4)))
    for s in(-1,1):p.put((np.abs(X-10-s*7.7)<.6)&(Y>3.6)&(Y<26.4),'D89A34')
    return p.done()
# --- the wizard
HAT=['20246E','343CA6','5264DA','8CA2FF']
def star(p,x,y,r,c,turn=0):
    m=poly([(x+(r if k%2==0 else r*.45)*math.sin(k*math.pi/5+turn),y-(r if k%2==0 else r*.45)*math.cos(k*math.pi/5+turn)) for k in range(10)]);p.edge(m);p.put(m,c)
def cat(f):
    """the island's white cat with a wizard's hat, cloak and wand. f: still, blinking, happy, sad, worried"""
    fr=(0,0,2,3,0)[f];low=(0,0,-1,5,0)[f];a=np.array(Image.open(REPO+'assets/harvest/burrow_cats.png').convert('RGBA').crop((fr*48,112,fr*48+48,168)))
    if fr!=3:a[17:35+low,33:46]=0;a[14:26,34:]=0
    else:a[30:48,33:46]=0
    a[39+low:,:13]=0;a[39+low:,33:]=0;a[36+low:,35:]=0                   # its arms are in the cloak
    if f==1:
        for x0 in(18,27):a[31:38,x0:x0+3]=a[30,23];a[35,x0:x0+3]=(34,28,40,255)
    im=Image.new('RGBA',(48,72));im.paste(Image.fromarray(a),(0,16));o=16+low;cx=23
    p=pic(48,72,'14163E');X,Y=D.XX,D.YY
    m=poly([(cx-7,o+39),(cx+7,o+39),(cx+11,o+52),(cx+12,72),(cx-12,72),(cx-11,o+52)])&~poly([(cx-2.4,o+42),(cx+2.4,o+42),(cx+5,72),(cx-5,72)])
    p.put(m,ramp(HAT,.5-.035*(X-cx)+.06*np.sin(X*.9)));
    for x,y in((-8,49),(8.4,46),(9,54)):p.on(ell(cx+x,o+y,.8,.8),'FFDC7A')
    m=(np.abs(Y-o-40.2+.03*(X-cx)**2)<1.5)&(np.abs(X-cx)<8);p.edge(m);p.put(m,ramp(HAT,.8-.03*(X-cx)));m=ell(cx,o+41,1.9,1.9);p.edge(m);p.put(m,'FFC93A');p.on(ell(cx-.6,o+40.4,.6,.6),'FFF3C0');im.alpha_composite(p.done())
    p=pic(48,72,'14163E');y=o+23.2;bend=(2.6,2.6,1,6,4)[f]
    t=lambda Y:np.clip((y-Y)/23,0,1);mid=cx+bend*t(Y)**2*1.5;m=(np.abs(X-mid)<9.6*(1-t(Y))**.85+.5)&(Y<y)&(Y>y-22)
    p.put(m,ramp(HAT,.66-.05*(X-mid)-.0*(Y-y)));p.on(m&(np.abs((Y-y)+13+.25*(X-mid))<.6),HAT[0]);q=m&(Y>y-4.6);p.on(q,ramp(['B8741E','F2B63C','FFE38A'],.7-.05*(X-cx)))
    q=poly([(cx-2.2,y-4.6),(cx+2.2,y-4.6),(cx+2.2,y-.6),(cx-2.2,y-.6)]);p.edge(q,'8A5A1C',.6);p.on(q,'C83A54')
    b=ell(cx,y+.4,15.4,3.1);p.edge(b);p.put(b,ramp(HAT,.74-.018*(X-cx)-.1*(Y-y)));
    q=ell(cx-3.4,y-9.4,2.5,2.5)&~ell(cx-2.3,y-10,2.1,2.1);p.on(q,'FFE9A8');p.on(ell(cx+3.4,y-8,.9,.9),'FFE9A8');p.on(ell(cx+2.2,y-14.4,.8,.8),'FFE9A8');im.alpha_composite(p.done())
    if f!=3:                                                        # the wand, held by the raised paw
        p=pic(48,72,'14163E');m=tube([(cx+7,o+44),(cx+11.5,o+40.5)],3.2);p.put(m,ramp(HAT,.62-.06*(D.XX-cx-9)));im.alpha_composite(p.done())
        p=pic(48,72,'3A2014');wx,wy=36,o+38;tx,ty=(43,wy-15) if f!=4 else (45,wy-9)
        p.put(tube([(wx-1,wy+2),(tx,ty)],.9),ramp(['6E3C2A','BE7C4C'],.6));star(p,tx,ty-1,4,'FFDC4A',.2);p.on(ell(tx-.8,ty-2,.9,.9),'FFFBE0');im.alpha_composite(p.done())
        p=pic(48,72,'3A3340');p.put(ell(wx-.6,wy+1.4,2.7,2.5),'FFFFFF');im.alpha_composite(p.done())
    else:
        p=pic(48,72,'3A2014');p.put(tube([(36,68),(45,61)],.9),'965638');star(p,45,60,3.4,'B8A878',.5);im.alpha_composite(p.done())
    if f==4:
        d=ImageDraw.Draw(im)
        d.rectangle((8,o+27,9,o+30),fill='#8fd8ff');d.point((9,o+26),fill='#8fd8ff');d.point((8,o+28),fill='#ffffff')
    return im
def paint(im,n,f,x,y,cols,flip=False):
    """a bottle for n layers with the colours in it, bottom first, its mouth at (x, y)"""
    at=(f%PER_ROW*CELL,f//PER_ROW*CELL);cut=lambda k:Image.open(OUT+f'{k}_{n}.png').convert('RGBA').crop((*at,at[0]+CELL,at[1]+CELL))
    l,g=cut('liquid'),cut('glass');a=np.array(l).astype(float);rows=(a[...,3]>0).sum(1);left=rows.sum();unit=(a[int(MOUTH[1]+SHOULDER+1):,:,3]>0).sum()/n if f==0 else 1000
    y0=CELL;out=np.zeros_like(a)
    for c in cols:
        need=unit if f==0 else left/len(cols);got=0
        while y0>0 and got+rows[y0-1]/2<need:
            y0-=1;got+=rows[y0];out[y0]=a[y0]*np.array([*rgb(c)/255,1])
    l=Image.fromarray(out.astype(np.uint8));l.alpha_composite(g)
    if flip:l=l.transpose(Image.FLIP_LEFT_RIGHT)
    t=Image.new('RGBA',im.size);t.paste(l,(x-MOUTH[0],y-MOUTH[1]));im.alpha_composite(t)
RED,YEL,GRN,BLU,PUR,ORA,CYA,PNK=COLORS=['EE3E4C','FFD23C','4CC84E','3A66F0','9A48E0','FF8A2A','58DCEC','FF86C8']
def wizard_bust():
    c=cat(2);return c.crop(c.getbbox())
def menu():
    im=Image.new('RGBA',(140,56));w=wall()
    for x in(0,96):im.paste(w,(x,-4))
    s=shelf();im.alpha_composite(s.crop((0,0,140,12)),(0,46));b=lambda x,c:paint(im,3,0,x,-9,c)
    for x,c in((14,[RED,BLU,YEL]),(38,[GRN,GRN,GRN]),(126,[PUR,CYA,RED]),(102,[BLU,YEL])):b(x,c)
    c=cat(2);im.alpha_composite(c.crop((0,2,48,58)),(46,0));return im
if __name__=='__main__':
    os.makedirs(REPO+'assets/castle',exist_ok=True)
    if len(sys.argv)<2 or 'bottles' in sys.argv:bottles()
    save(cork(),'cork');save(shelf(),'shelf');save(wall(),'wall');save(glow(),'glow');save(row([torch(k) for k in range(4)]),'torch');save(table(),'table')
    save(row([cat(k) for k in range(5)]),'cat');save(menu(),'menu')
    save(row([bubbles(k) for k in range(4)]),'bubbles');save(row([hourglass(k) for k in range(11)]),'hourglass')
