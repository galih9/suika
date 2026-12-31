"""The Guitar Shop, three merge levels: python3 shop.py [OUT]. Writes guitar_1..3.png (FRAMES pictures side by
side: the busking cats strum and notes float up), the same in night/ with only what shines at night, and
guitar_props.png (the guitars that cats try out). Drawn with the solid renderer of the Desert Cat Empire, so nothing
but the cats faces the camera. The cats are the band's own (cat_band.png), so their paws follow kiki's rule."""
import os,sys,math
HERE=os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0,os.path.join(HERE,'..','desert_empire'))
import numpy as np
from PIL import Image
import iso
from iso import C,box,slab,rod,lathe,slope,gable,Field,flat,round_,pick
FRAMES=8
LINE='#2B1A22'; WLINE='#4E2A1C'
WOOD=('#E0A562','#C07F45','#935832'); DARKWOOD=('#A8683C','#8A4F2E','#673722')
CREAM=('#FFF6E0','#F6E3BF','#D9BC96'); BRICK=('#D9785A','#C4603F','#96432F'); COAL=('#5B5668','#423D4E','#2F2B39')
GOLD=('#FFE08A','#F2B63C','#C07E22'); SLATE=('#6F7C93','#5C6880','#444E65')
SUNB=('#FFC65C','#E8892E','#A84E1E'); SEA=('#7FE8DC','#35C2B8','#1F8C8E')
def tint(h,k): return np.clip(C(h)*k,0,255)
def tint_hex(h,k): return '#'+''.join('%02X'%int(round(q)) for q in tint(h,k))
def start(n,h):
    """n tiles wide, h pixels high; the middle of its tiles is u = v = 0."""
    iso.W,iso.H=32*n,h; iso.CX,iso.CY=16*n,h-8*n; s=iso.Scene(); s.shine={}; return s
def shine(s,keep=lambda a:a[...,0]>=0):
    """What was drawn last is lit at night, where keep(colours) says so. Whatever is drawn in front later hides it."""
    s.shine[s.n]=(s.id==s.n)&~s.line&keep(s.rgb)
def one_of(*cols): return lambda a:np.any([np.abs(a-C(q)).sum(-1)<3 for q in cols],0)

# --- guitars: x to the right and y up from the middle of the body, both in the guitar's own size ---
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def rect(x,y,x0,y0,x1,y1): return np.maximum(np.abs(x-(x0+x1)/2)-(x1-x0)/2,np.abs(y-(y0+y1)/2)-(y1-y0)/2)
def acoustic(x,y): return smin(np.hypot(x,y+.35)-1.12,np.hypot(x,y-1.05)-.80,.16)
def electric(x,y):
    b=smin(np.hypot(x,y+.35)-.98,np.hypot(x,y-.7)-.72,.3)
    for sx,ty in ((-1,1.75),(1,1.45)):                 # the two horns
        ax,ay,bx,by=sx*.45,.6,sx*.72,ty; k=np.clip(((x-ax)*(bx-ax)+(y-ay)*(by-ay))/((bx-ax)**2+(by-ay)**2),0,1)
        b=smin(b,np.hypot(x-ax-k*(bx-ax),y-ay-k*(by-ay))-(.40-.16*k),.12)
    return b
def guitar(u,v,z,r,tilt,kind,th=.8,neck=4.1,nw=.2):
    """A guitar whose face lies along the wall that looks to +v; r is the size of its body, tilt leans the neck."""
    K=iso.ZK; ca,sa=math.cos(tilt),math.sin(tilt); body=acoustic if kind=='acoustic' else electric; hy=neck+.95
    def loc(a,c): x,y=(a-u)/r,(c-z)/K/r; return x*ca-y*sa,x*sa+y*ca
    head=lambda x,y:rect(x,y,-.36,neck,.36,hy)
    def f(a,b,c):
        x,y=loc(a,c); d=np.minimum(body(x,y),np.minimum(rect(x,y,-nw,.5,nw,neck+.1),head(x,y))); return np.maximum(d*r,np.maximum(v-b,b-v-th))
    P=SUNB if kind=='acoustic' else SEA
    def paint(c):
        x,y=loc(c.u,c.z); d=body(x,y); o=np.tile(C(P[1]),(len(x),1)); o[d<-.20]=C(P[0])
        if kind=='acoustic':
            o[(d>-.10)]=C(P[2]); h=np.hypot(x,y-.45); o[h<.46]=C(CREAM[0]); o[h<.34]=C('#4A2418'); o[rect(x,y,-.48,-.75,.48,-.50)<0]=C('#6B3420')
        else:
            g=(d<-.16)&(x>-.42)&(y<1.1)&(y>-.75); o[g]=C(CREAM[0])
            for yy in (.45,-.1): o[rect(x,y,-.42,yy-.12,.42,yy+.12)<0]=C(COAL[2])
            o[rect(x,y,-.42,-.72,.42,-.48)<0]=C('#C9CED8')
            for q in ((.62,-.55),(.42,-.95)): o[np.hypot(x-q[0],y-q[1])<.14]=C(GOLD[1])
        n=(np.abs(x)<nw+.02)&(y>(.8 if kind=='acoustic' else .75))&(y<=neck); o[n]=C('#6B3420'); o[n&(((y-.8)%.62)<.2)]=C(GOLD[0])
        m=(y>neck)&(d>.3); o[m]=C(DARKWOOD[0] if kind=='acoustic' else CREAM[1]); o[m&(np.abs(x)>.2)&(((y-neck)%.42)>.2)]=C('#FFF6E0' if kind=='acoustic' else GOLD[1])
        o[c.n[:,1]<.7]=C(P[2] if kind=='acoustic' else SEA[2]); return o
    R=r*(hy+.2); return Field(f,((u-R,v,z-1.5*r*K),(u+R,v+th,z+R*K)),paint,.1)

# --- the shop ---
def brick(z0,seed=0,pal=BRICK):
    P=[C(q) for q in pal]
    def f(c):
        o=pick(c.face,P); a=np.where(c.face==1,c.u,c.v); r=np.floor((c.z-z0)/3); e=((c.z-z0)%3<1)&(c.face>0)&(((np.floor(a*2)+r*3)%7)<4)&(iso.noise(np.floor(a/3.5+r*.5),r,seed)>.4); o[e]=o[e]*.87; return o
    return f
def window(s,face,at,a0,a1,z0,z1,show,door=False):
    """A framed window (show: guitars hang in it) or door on the wall that looks to +v (face 1) or +u (face 2)."""
    d=.35; k=1. if face==1 else .86; GU=['#F2A03C','#E8503F','#35B8B0','#5AA0F0','#8E62D0']
    fr=CREAM if not door else DARKWOOD
    def paint(c):
        a=c.u if face==1 else c.v; o=pick(c.face,[C(q) for q in fr]); i=(c.face==face)&(a>a0+.55)&(a<a1-.55)&(c.z>z0+1)&(c.z<z1-1)
        X=np.floor((a-a0-.55)*2); Z=np.floor(c.z-z0-1); W=int((a1-a0-1.1)*2); H=z1-z0-2
        if door:
            o[i]=tint('#F2B63C',k); o[i&(Z>H*.45)&(X>=1)&(X<W-1)&(Z<H-1)]=tint('#FFF3C0',k); o[i&(X==W-2)&(Z==int(H*.3))]=C(COAL[2]); return o
        o[i]=tint('#FFF3C0',k); o[i&(Z>=H-2)]=tint('#FFDC86',k)
        if show:
            n=max(W//5,1); off=(W-n*5)//2; q=np.floor((X-off)/5).astype(int); x=X-off-q*5; ok=i&(q>=0)&(q<n); col=np.array([tint(g,k) for g in GU])[(q*2+show)%5]
            b=ok&(((Z>=1)&(Z<=3)&(x>=0)&(x<=3))|((Z>=4)&(Z<=5)&(x>=1)&(x<=2)|((Z==4)&(x<=3)))); o[b]=col[b]
            o[ok&(Z==3)&((x==1)|(x==2))]=C('#4A2418'); nk=ok&(Z>=6)&(Z<=H-2)&((x==1)|((x==2)&(Z>=H-3))); o[nk]=C('#6B3420')
        return o
    s.add([box(a0,at-.1,z0,a1,at+d,z1,paint) if face==1 else box(at-.1,a0,z0,at+d,a1,z1,paint)],LINE)
    trim=one_of(*fr,'#F2B63C',tint_hex('#F2B63C',.86),COAL[2]); shine(s,lambda a:~trim(a))
def awning(s,face,at,a0,a1,z,out,drop,cols=(COAL,CREAM)):
    def paint(c):
        a=c.u if face==1 else c.v; k=(np.floor((a-a0)/2.)%2).astype(int); return np.array([[C(q) for q in p] for p in cols])[k,np.minimum(c.face,2)]
    s.add([slope(a0,at,a1,at+out,z,z-drop,2,False,paint) if face==1 else slope(at,a0,at+out,a1,z,z-drop,2,True,paint)],LINE); s.noshade[s.id==s.n]=True
def amp(s,u,v,z,ex,ey,h):
    """A guitar amplifier: a gold strip with knobs over a cloth front."""
    def paint(c):
        o=pick(c.face,[C(q) for q in COAL])
        for f,a,m,e in ((1,c.u,u,ex),(2,c.v,v,ey)):
            g=(c.face==f)&(np.abs(a-m)<e/2-.45); Z=c.z-z; cl=g&(Z>1.2)&(Z<h-5); o[cl]=C(('#D9BC96','#B08F6C')[f-1]); o[cl&((np.floor(a*2)+np.floor(Z))%2==0)]=C(('#C4A47E','#9A7A5A')[f-1])
            b=g&(Z>h-4)&(Z<h-1); o[b]=C(GOLD[f]); o[b&(np.floor(Z)==h-3)&(np.floor(a*2)%2==0)]=C(COAL[2])
        return o
    s.add([slab(u,v,z,ex,ey,h,paint)],LINE); shine(s,one_of(GOLD[1],GOLD[2])); s.add([box(u-ex*.22,v-.3,z+h,u+ex*.22,v+.3,z+h+1.4,flat(*DARKWOOD))],LINE,cast=False)
def case(s,u,v,z):
    """The busker's open guitar case: a dark tray with red velvet and coins."""
    def paint(c):
        o=pick(c.face,[C(q) for q in COAL]); i=(c.face==0)&(np.abs(c.u-u)<2.1)&(np.abs(c.v-v)<.85); o[i]=C('#C43F42')
        x,y=np.floor((c.u-u)*2),np.floor((c.v-v)*2); o[i&((x*3+y*5)%7<2)]=C(GOLD[0]); return o
    s.add([box(u-2.6,v-1.3,z,u+2.6,v+1.3,z+2,paint)],LINE)
def plectrum(s,face,at,m,z,r,col):
    """A guitar pick as a sign on the wall, as slanted as the wall."""
    K=iso.ZK
    def shape(a,c):
        x,y=(a-m)/r,(c-z)/K/r; return np.maximum(np.hypot(x,y-.1)-1.05,np.maximum(np.abs(x)*.86-y*.5-.62,y-.72))
    def f(a,b,c): p,q=(a,b) if face==1 else (b,a); return np.maximum(shape(p,c)*r,np.maximum(at-q,q-at-.35))
    def paint(c):
        d=shape(c.u if face==1 else c.v,c.z); k=1. if face==1 else .85; o=np.tile(tint(col[0],k),(len(d),1)); o[d>-.28]=tint(col[1],k); return o
    e=1.1*r; s.add([Field(f,((m-e,at,z-e*K),(m+e,at+.35,z+e*K)) if face==1 else ((at,m-e,z-e*K),(at+.35,m+e,z+e*K)),paint,.1)],LINE,cast=False); shine(s)
def pave(s,n,h=2,a='#E8D3B0',b='#DBC198'):
    e=4*n-.6
    def paint(c):
        o=pick(c.face,[C(a),C('#B58F68'),C('#94704F')]); t=(c.face==0)&((np.floor((c.u+e)/3.7)+np.floor((c.v+e)/3.7))%2==0); o[t]=C(b); return o
    s.add([box(-e,-e,0,e,e,h,paint)],WLINE)
def planks(pal):
    def f(c):
        o=pick(c.face,[C(q) for q in pal]); g=((np.floor(c.u*1.)%2==0)&(c.face==0)); o[g]=o[g]*.93; return o
    return f

NOTE=("..11.",  "..1.1", "..1..", "111..", "111..")
def note(img,x,y,col,night=False):
    px={(x+i,y+j) for j,r in enumerate(NOTE) for i,q in enumerate(r) if q=='1'}
    for (i,j) in {(a+d,b+e) for a,b in px for d,e in ((1,0),(-1,0),(0,1),(0,-1))}-px:
        if 0<=i<img.width and 0<=j<img.height: img.putpixel((i,j),(0,0,0,0) if night else (*C(LINE).astype(int),255))
    for i,j in px:
        if 0<=i<img.width and 0<=j<img.height: img.putpixel((i,j),(*C(col).astype(int),255))
BAND=Image.open(os.path.join(HERE,'../../assets/merge/cat_band.png')).convert('RGBA')
def busker(row,blue,k):
    """The band's guitar cat, cut to its cell; it strums on every beat."""
    c=(4 if blue else 2)+k%2; return BAND.crop((c*52,row*48,c*52+52,row*48+48))
def on(u,v,z=0): return iso.scr(u,v,z)
def done(s,k,cats,night=False):
    """The solids as a picture, with cats (row, blue, u, v, z) before them and the notes they play. At night only what
    shines, less what the cats stand in front of, and the notes."""
    s.shadows(); a=s.a; rgb=np.clip(s.rgb,0,255)
    if night:
        a=np.zeros_like(s.a)
        for n,m in s.shine.items(): a|=m&(s.id==n)&~s.line
        rgb=np.where((s.dark&~s.noshade)[...,None],rgb/np.array([.80,.72,.80]),rgb); rgb=np.clip(rgb*1.08+8,0,255)*a[...,None]
    im=Image.fromarray(np.dstack([rgb,a*255]).astype('uint8'))
    for i,(r,b,u,v,z) in enumerate(cats):
        x,y=on(u,v,z); c=CELL(im.size,busker(r,b,(k//2+i)%2),int(x)-FOOT[0],int(y)-FOOT[1])
        if night: im.paste((0,0,0,0),(0,0),c.getchannel('A').point(lambda q:255 if q>128 else 0))
        else: im.alpha_composite(c)
    for i,(r,b,u,v,z) in enumerate(cats):
        x,y=on(u,v,z); t=(k+i*2)%8
        if t<7: note(im,int(x)-12+(t//2)%2,int(y)-15-t*2,'#FF8DB5' if i or r==4 else GOLD[0],night)
    return im
def CELL(size,c,x,y): o=Image.new('RGBA',size); o.paste(c,(x,y)); return o
FOOT=(24,35)

def level1(k,night=False):
    """One tile: a busker's little wooden stage with an amplifier and a guitar on a post."""
    s=start(1,66)
    s.add([box(-3.7,-3.7,0,3.7,3.7,5,planks(WOOD))],WLINE)
    s.add([box(-3.72,-3.72,3,3.72,3.72,4,flat(*BRICK))],WLINE,outline=False)
    s.add([box(-2.9,-2.9,5,-2.1,-2.1,20,flat(*DARKWOOD))],WLINE)
    amp(s,1.8,-2.,5,3.2,2.6,11)
    s.add([guitar(-2.3,-2.1,25,2.3,.12,'acoustic')],LINE); shine(s)
    return done(s,k,[(0,False,.9,1.6,5)],night)
def level2(k,night=False):
    """Four tiles: a brick shop with a slate roof and a guitar on the ridge."""
    s=start(2,118); pave(s,2); U0,U1,V0,V1,Z=-6.6,4.4,-6.8,2.6,29
    s.add([box(U0,V0,2,U1,V1,Z,brick(2))],LINE)
    s.add([box(U0-.2,V0-.2,2,U1+.2,V1+.2,4,flat(*COAL))],LINE,outline=False)
    def roof(c):
        o=pick(c.face,[C(q) for q in SLATE]); w=(c.face==2)&(np.abs(c.n[:,2])<.1); o[w]=C(BRICK[2]); m=~w; q=np.floor(c.z/3); g=m&(c.z%3<1); o[g]=o[g]*.86; g=m&((np.floor(c.u+q*1.5)%3)==0)&(c.z%3>=1); o[g]=o[g]*1.07; return np.minimum(o,255)
    s.add([gable(U0-.7,V0-.9,Z,U1+.7,V1+.9,13,True,roof)],LINE)
    window(s,1,V1,U0+.7,U0+6.9,6,20,2); window(s,1,V1,U0+7.5,U1-.4,2,20,0,True); window(s,2,U1,V0+1.2,V1-1.6,6,20,1)
    awning(s,1,V1,U0-.2,U1+.2,27,2.2,4)
    m=(V0+V1)/2
    s.add([box(-2.3,m-.8,Z+11,-.3,m+.8,Z+17,flat(*DARKWOOD))],LINE)
    s.add([guitar(-1.3,m-.5,Z+25,3.4,.14,'acoustic',1.)],LINE); shine(s)
    amp(s,6.1,-3.,2,2.4,3.2,9); case(s,-3.6,6.1,2)
    return done(s,k,[(4,False,5.8,6.,2)],night)
def level3(k,night=False):
    """Nine tiles: the full shop, two floors, with a giant electric guitar on the roof and two buskers."""
    s=start(3,164); pave(s,3); U0,U1,V0,V1,F,Z=-10.6,6.2,-10.6,4.6,28,49
    s.add([box(U0,V0,2,U1,V1,Z,brick(2,3))],LINE)
    s.add([box(U0-.2,V0-.2,2,U1+.2,V1+.2,4,flat(*COAL))],LINE,outline=False)
    s.add([box(U0-.4,V0-.4,F+1,U1+.4,V1+.4,F+4,flat(*CREAM))],LINE)
    window(s,1,V1,U0+.9,U0+7.1,6,21,2); window(s,1,V1,U0+7.6,U0+11.2,2,21,0,True); window(s,1,V1,U0+11.7,U1-.6,6,21,4)
    window(s,2,U1,V0+.9,V0+7.1,6,21,3); window(s,2,U1,V0+8,V1-1,6,21,1)
    awning(s,1,V1,U0-.1,U1+.1,27.5,2.5,4.5); awning(s,2,U1,V0+.2,V1-.3,27.5,2.2,4.5)
    for a in (U0+1.2,U1-4.8): window(s,1,V1,a,a+3.6,F+7,Z-4,0)
    for a in (V0+1,V1-4.6): window(s,2,U1,a,a+3.6,F+7,Z-4,0)
    plectrum(s,1,V1,(U0+U1)/2,(F+Z)/2+2,2.1,GOLD); plectrum(s,2,U1,(V0+V1)/2,(F+Z)/2+2,1.9,('#7FE8DC','#35C2B8'))
    s.add([box(U0-.8,V0-.8,Z,U1+.8,V1+.8,Z+5,flat(*COAL))],LINE)
    s.add([box(U0-.82,V0-.82,Z+3,U1+.82,V1+.82,Z+4,flat(*GOLD))],LINE,outline=False,cast=False)
    s.add([box(U0+.2,V0+.2,Z+5,U1-.2,V1-.2,Z+5.6,flat(*(SLATE[0],)*3))],LINE,outline=False,cast=False)
    mu,mv=-3.6,-3.4
    s.add([box(mu-4.2,mv-1.3,Z+5,mu+4.2,mv+1.9,Z+8,flat(*WOOD))],WLINE)
    s.add([guitar(mu,mv-.4,Z+23,5.2,.2,'electric',1.5,4.0,.19)],LINE); shine(s)
    amp(s,9.4,-7.,2,2.8,4.,12); amp(s,9.4,-1.6,2,2.8,4.,12); case(s,-2.4,9.6,2)
    return done(s,k,[(3,True,-7.6,9.0,2),(0,False,8.6,8.8,2)],night)
LEVELS=(level1,level2,level3)
def picture(i,k=0,night=False): return LEVELS[i](k,night)
def props():
    """A small guitar, as a cat holds it in its paws: 4 colours, in frames like those of the cats."""
    S=Image.new('RGBA',(24*4,20)); L=(*[int(q) for q in C(LINE)],255)
    shape=("......22","......22",".....3..","....3...",".113....","11113...","114411..","114411..",".1111...")
    for i,h in enumerate(('#F2A03C','#E8503F','#35C2B8','#8E62D0')):
        px={}
        for y,r in enumerate(shape):
            for x,q in enumerate(r):
                if q!='.': px[x,y]={'1':tint(h,1.12 if y<6 else .95),'2':C(CREAM[0]),'3':C('#8A4F2E'),'4':C('#4A2418')}[q]
        for (x,y) in {(x+d,y+e) for x,y in px for d,e in ((1,0),(-1,0),(0,1),(0,-1))}-set(px): S.putpixel((24*i+14+x,6+y),L)
        for (x,y),c in px.items(): S.putpixel((24*i+14+x,6+y),(*[int(min(w,255)) for w in c],255))
    return S
if __name__=='__main__':
    out=sys.argv[1] if len(sys.argv)>1 else os.path.join(HERE,'../../assets/merge')
    os.makedirs(out+'/night',exist_ok=True); props().save(out+'/guitar_props.png')
    for i in range(3):
        for night in (False,True):
            f=[picture(i,k,night) for k in range(FRAMES)]; w,h=f[0].size; S=Image.new('RGBA',(w*FRAMES,h))
            for k,q in enumerate(f): S.paste(q,(w*k,0))
            S.save(f"{out}/{'night/' if night else ''}guitar_{i+1}.png")
