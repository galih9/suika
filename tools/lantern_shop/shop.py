"""The Lantern Shop, three merge levels: python3 shop.py [OUT]. Writes lantern_shop_1..3.png (FRAMES pictures side by side:
the lanterns swing and their flames flicker), and night/lantern_shop_1..3.png with only what shines at night. An old timber
house with a steep slate roof and a giant brass lantern on top. Uses the solid renderer of the Desert Cat Empire, so nothing
faces the camera. The cats are the game's own and only in the previews; SPOTS says where they are."""
import os,sys,math
HERE=os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode=True
sys.path.insert(0,os.path.join(HERE,'..','desert_empire'))
import numpy as np
from PIL import Image
import iso
from iso import C,box,slab,rod,ball,frustum,flat,round_,pick
MERGE=os.path.join(HERE,'../../assets/merge/')
FRAMES=8
LINE='#22172A'
PLASTER=('#F6E9D2','#EFDDC0','#C4A898'); BEAM=('#80543F','#5F3B33','#432933'); SLATE=('#8C93A4','#626A7D','#434859')
STONE=('#B9B4B8','#918B95','#6A6473'); BRASS=('#FFE08A','#DFA63C','#9C6426'); IRON=('#5D5568','#3F384C','#2B2537'); DOOR=('#3E8C88','#2B6C70','#1F4E58')
# glass: edge, middle, heart
GLASS={'amber':('#FF9F2E','#FFC94A','#FFF3B8'),'red':('#E8413C','#FF7A5A','#FFE0B0'),'teal':('#1FA79A','#58DCC0','#E2FFF0'),'violet':('#8E5ADC','#BC90F6','#F6E8FF')}
# Where visiting cats sit, per level: u, v, z from the middle of the footprint, and whether they look the other way.
SPOTS=([(3.2,-1.2,2,0)],[(-.8,6.8,2,0),(6.6,1.4,2,1)],[(-3.4,10.,2,0),(5.6,9.8,2,1),(9.8,3.,2,0)])
def start(n,h):
    iso.W,iso.H=32*n,h; iso.CX,iso.CY=16*n,h-8*n; s=iso.Scene(); s.shine=[]; s.halos=[]; return s
def glow(s,cols):
    """Marks what was just drawn in one of these colours as shining at night."""
    m=(s.id==s.n)&~s.line; s.shine.append((s.n,m&np.any([np.abs(s.rgb-q).sum(-1)<2 for q in cols],0))); s.noshade[s.id==s.n]=True
def pave(s,n):
    """Old cobbles."""
    e=4*n-.6
    def paint(c):
        o=pick(c.face,[C(q) for q in STONE]); t=c.face==0; r=np.floor(c.v/1.5); a=c.u+(r%2)*1.1; i=np.floor(a/2.2)
        o[t]=(o*(.93+.12*iso.noise(i,r,5))[:,None])[t]; j=t&((c.v/1.5-r<.3)|(a/2.2-i<.2)); o[j]=C('#989198'); return np.minimum(o,255)
    s.add([box(-e,-e,0,e,e,2,paint)],LINE)
def lantern(s,u,v,z,e,h,col='amber',k=0,hang=0,rays=True):
    """A brass lantern that stands on z: e wide, its glass h high. hang: the chain above it. The flame flickers with k."""
    g=[C(q) for q in GLASS[col]]; g=g+[(g[1]+g[2])/2]; r=e/2; big=e>3; f=(0,.5,1,.4,-.2,.6,.2,-.4)[k%8]
    b=1 if not big else 2.5; zg=z+b
    def paint(c):
        a=np.where(c.face==1,c.u-u,c.v-v); y=(c.z-zg)/h; o=pick(c.face,[C(q) for q in BRASS]); m=(c.face>0)&(np.abs(a)<r-(.42 if not big else .5)); o[m]=g[0]
        w=r*(.62 if big else .6); d=np.hypot(a/w,(y-.42)/(.46+.04*f)); o[m&(d<1)]=g[1]; o[m&(d<.62)]=g[3]
        tip=np.clip((y-.08)/(.62+.10*f),0,1); fl=(y>.08)&(y<.70+.10*f)&(np.abs(a+.25*f*tip)<r*.30*np.sqrt(np.clip(np.sin(np.pi*np.clip(tip,0,1)**.65),0,1))) if big else d<.42
        o[m&fl]=g[2]
        if big: o[m&(np.abs(y-.80)<.028)]=C(BRASS[1])*(1 if True else 1)
        return o
    s.add([slab(u,v,z,e+.5,e+.5,b,flat(*BRASS)),slab(u,v,zg,e,e,h,paint),frustum(u,v,zg+h,*((r+.55,r+.55,r*.35,r*.35,6) if big else (r+.2,r+.2,.25,.25,3)),flat(*IRON))]
        +([slab(u,v,zg+h+6,e*.42,e*.42,2.5,flat(*BRASS))] if big else []),LINE)
    glow(s,g); x,y=iso.scr(u,v,zg+h/2); s.halos.append([int(x),int(y),int(9+e*(2.8 if big else 2.2))])
    top=zg+h+(3 if not big else 8.5)
    if hang: s.add([rod((u,v,top),(u,v,top+hang),.2,flat(*IRON))],LINE,outline=False)
    if big:                                             # the ring it is carried by
        R=e*.30
        s.add([iso.Field(lambda a,q,c:np.hypot(np.hypot(a-u,(c-top-R*2.0)/iso.ZK)-R,q-v)-.34,((u-R-.5,v-.5,top-2),(u+R+.5,v+.5,top+R*5)),flat(*BRASS),.12)],LINE)
def swing(k,i): return .25*round(math.sin(2*math.pi*(k/FRAMES+i*.23)))     # whole pixels, so a lantern keeps its shape
def hung(s,u,v,top,k,i,col,e=1.7,h=5,chain=2):
    """A small lantern on a chain below top; it swings a pixel to either side."""
    d=swing(k,i); lantern(s,u+d,v-d,top-chain-h-4,e,h,col,k+i*3,chain)
def timber(z0,z1,u0,u1,v0,v1,step,brace=True):
    """Plaster between dark beams; posts every step, with braces in the corners."""
    P=[C(q) for q in PLASTER]; B=[C(q) for q in BEAM]
    def f(c):
        o=pick(c.face,P); lo=np.where(c.face==1,u0,v0); hi=np.where(c.face==1,u1,v1); a=np.where(c.face==1,c.u,c.v)-lo; W=hi-lo; q=c.z-z0; H=z1-z0; m=c.face>0
        n=np.maximum(np.round(W/step),1); t=a/W*n; j=np.abs(t-np.round(t))*W/n
        g=m&((j<.42)|(a<.8)|(a>W-.8)|(q<1.6)|(q>H-2))
        if brace: g|=m&((np.abs(a-.8-(q)*.33)<.45)|(np.abs(W-a-.8-(q)*.33)<.45))&(q<H*.62)
        o[g]=pick(c.face,B)[g]; return o
    return f
def stones(z0):
    def f(c):
        o=pick(c.face,[C(q) for q in STONE]); a=np.where(c.face==1,c.u,c.v); r=np.floor((c.z-z0)/3); x=a*2+r*3; m=c.face>0
        o=o*(.94+.12*iso.noise(np.floor(x/6),r,2))[:,None]; j=m&(((c.z-z0)%3<1)|(np.floor(x)%6==0)); o[j]*=.82; return np.minimum(o,255)
    return f
def slates(z,wall=False):
    def f(c):
        o=pick(c.face,[C(q) for q in SLATE]); r=np.floor((c.z-z)/3); a=np.where(c.face==1,c.u,c.v); m=c.face>0; x=a*1.0+(r%2)*.75
        o=o*(.95+.13*iso.noise(np.floor(x/1.5),r,7))[:,None]; o[m&((c.z-z)%3<1)]*=.78; return np.minimum(o,255)
    return f
def roof(s,u0,v0,u1,v1,z,h,top,eave=1.3):
    """A steep hipped slate roof that ends in a flat iron platform, top wide."""
    u,v=(u0+u1)/2,(v0+v1)/2; a,b=(u1-u0)/2+eave,(v1-v0)/2+eave
    s.add([box(u-a,v-b,z-1.5,u+a,v+b,z+1,flat(*BEAM))],LINE)
    s.add([frustum(u,v,z+1,a,b,top/2+.3,top/2+.3,h,slates(z+1))],LINE)
    s.add([slab(u,v,z+1+h,top+1.2,top+1.2,2,flat(*BRASS))],LINE)
    return u,v,z+3+h
def window(s,face,at,a0,a1,z0,z1,bars=1,sill=True):
    """A lit window with lead bars."""
    P=[C('#FFE7A0'),C('#FFCB62')]; k=1. if face==1 else .88; P=[p*k for p in P]
    def paint(c):
        a=c.u if face==1 else c.v; o=pick(c.face,[C(q) for q in BEAM]); X=np.floor((a-a0)*2)-1; Z=np.floor(c.z-z0)-1; W=int(round((a1-a0)*2))-2; H=int(z1-z0)-2
        i=(c.face==face)&(X>=0)&(X<W)&(Z>=0)&(Z<H); o[i]=P[0]; o[i&(Z>=H-2)]=P[1]
        q=(W+1)/(bars+1); o[i&(np.floor((X+1)%q)==0)&(X>0)]=C(BEAM[face]); o[i&(Z==H//2)]=C(BEAM[face]); return o
    s.add([box(a0,at-.1,z0,a1,at+.35,z1,paint) if face==1 else box(at-.1,a0,z0,at+.35,a1,z1,paint)],LINE); glow(s,P)
def show(s,at,a0,a1,z0,z1,cols):
    """The shop window in the front wall: lanterns of coloured glass on its shelf, before a warm light."""
    P=[C('#FFE7A0'),C('#FFCB62')]; G=[[C(x) for x in GLASS[q]] for q in cols]; n=len(cols)
    def paint(c):
        o=pick(c.face,[C(q) for q in BEAM]); X=np.floor((c.u-a0)*2)-1; Z=np.floor(c.z-z0)-1; W=int(round((a1-a0)*2))-2; H=int(z1-z0)-2
        i=(c.face==1)&(X>=0)&(X<W)&(Z>=0)&(Z<H); o[i]=P[0]; o[i&(Z>=H-2)]=P[1]; w=W/n; j=np.clip(np.floor(X/w),0,n-1).astype(int); x=np.floor(X-np.floor(j*w)-(w-4)/2)
        l=i&(x>=0)&(x<4)&(Z>=1)&(Z<6); o[l]=np.array([g[0] for g in G])[j][l]; l&=(x>=1)&(x<3)&(Z>=2)&(Z<5); o[l]=np.array([g[2] for g in G])[j][l]
        o[i&(Z==0)]=C(BEAM[0]); o[i&(x>=0)&(x<4)&(Z==6)]=C(IRON[1]); o[i&(x>=1)&(x<3)&(Z==7)]=C(IRON[1]); return o
    s.add([box(a0,at-.1,z0,a1,at+.8,z1,paint)],LINE); glow(s,P+[g[i] for g in G for i in (0,2)])
def door(s,face,at,a0,a1,z0,z1):
    lit=C('#FFE7A0')*(1 if face==1 else .88)
    def paint(c):
        a=c.u if face==1 else c.v; o=pick(c.face,[C(q) for q in BEAM]); X=np.floor((a-a0)*2)-1; Z=np.floor(c.z-z0); W=int(round((a1-a0)*2))-2; H=int(z1-z0)-1
        i=(c.face==face)&(X>=0)&(X<W)&(Z<H); o[i]=C(DOOR[face]); o[i&(X%2==1)&(Z<H*.55)]=C(DOOR[face])*.86; o[i&(Z>H*.58)&(Z<H-1)&(X>=1)&(X<W-1)]=lit; o[i&(X==W-2)&(Z==H*4//10)]=C(BRASS[0]); return o
    s.add([box(a0,at-.1,z0,a1,at+.35,z1,paint) if face==1 else box(at-.1,a0,z0,at+.35,a1,z1,paint)],LINE); glow(s,[lit])
def step(s,u0,v0,u1,v1): s.add([box(u0,v0,2,u1,v1,3.6,flat(*STONE))],LINE)
def post(s,u,v,z,h,k,i,col,du=2.2):
    """An iron lamp post with an arm, and a lantern that hangs from it."""
    s.add([slab(u,v,z,1.6,1.6,2,flat(*STONE)),slab(u,v,z,.7,.7,h,flat(*IRON)),box(u-.35,v-.3,z+h-1.5,u+du+.3,v+.3,z+h,flat(*IRON))],LINE); hung(s,u+du,v,z+h-1.5,k,i,col,2.,5.5,1.5)
def crate(s,u,v,z,e,h):
    def p(c): o=pick(c.face,[C('#C98F58'),C('#A56C40'),C('#7C4C34')]); a=np.where(c.face==1,c.u-u,c.v-v); m=(c.face>0)&(np.floor(c.z-z)%3==0); o[m]*=.8; o[(c.face>0)&(np.abs(a)>e/2-.5)]=C(BEAM[1]); return o
    s.add([slab(u,v,z,e,e,h,p)],LINE)

def level1(k):
    """One tile: a tiny closed lantern stall, with its wares on the counter and under the eaves."""
    s=start(1,68); pave(s,1); u0,u1,v0,v1,Z=-3.,2.6,-3.,-.2,20
    s.add([box(u0,v0,2,u1,v1,Z,timber(2,Z,u0,u1,v0,v1,5.6,False))],LINE)
    u,v,z=roof(s,u0,v0,u1,v1,Z,7,2.2,.75); lantern(s,u,v,z,3.2,8,'amber',k)
    s.add([box(u0+.1,v1,2,u1-.1,v1+1.7,7,flat('#C98F58','#8A5638','#66392F'))],LINE)
    for i,(a,c) in enumerate(((-1.9,'red'),(1.5,'teal'))): lantern(s,a,v1+.85,7,1.7,4,c,k+i*3)
    return s
def level2(k):
    """Four tiles: a small timber shop with a show window, and a big lantern on its roof."""
    s=start(2,106); pave(s,2); u0,u1,v0,v1,Z=-6.4,3.6,-6.8,1.2,30
    s.add([box(u0,v0,2,u1,v1,Z,timber(7,Z,u0,u1,v0,v1,5))],LINE); s.add([box(u0-.25,v0-.25,2,u1+.25,v1+.25,7,stones(2))],LINE,outline=False)
    show(s,v1,u0+.9,u0+6.3,8,20,('red','amber','teal')); door(s,1,v1,.2,2.9,2,20); step(s,-.2,v1,3.3,v1+1.5)
    window(s,2,u1,v0+1.3,v0+4.8,11,22,1)
    u,v,z=roof(s,u0,v0,u1,v1,Z,13,3.6,1.7); lantern(s,u,v,z,4.6,12,'amber',k)
    hung(s,u1+1.1,v1-.8,Z-1.5,k,3,'amber',2,4,1.5)
    crate(s,6.0,-6.,2,2.6,6); lantern(s,6.0,-6.,8,2,5,'teal',k+2)
    post(s,-6.4,6.4,2,21,k,2,'amber',2.)
    return s
def level3(k):
    """Nine tiles: the full shop, two floors under a steep roof with dormers, and a giant lantern on top."""
    s=start(3,170); pave(s,3); u0,u1,v0,v1,F,Z=-10.2,5.2,-10.4,2.6,29,52; j=1.5
    s.add([box(u0,v0,2,u1,v1,F,stones(2))],LINE)
    s.add([box(u0,v0,F,u1+j,v1+j,F+3,flat(*BEAM))],LINE)              # the upper floor stands out over the street
    s.add([box(u0,v0,F+3,u1+j,v1+j,Z,timber(F+3,Z,u0,u1+j,v0,v1+j,5.2))],LINE)
    show(s,v1,u0+.8,u0+8.2,5,18,('red','amber','teal','violet')); door(s,1,v1,.3,3.7,2,21); step(s,-.2,v1,4.2,v1+1.8)
    window(s,2,u1,v0+4.6,v1-3.8,9,20,2)
    for a in (u0+6.6,): window(s,1,v1+j,a,a+4.0,F+7,Z-3,1)
    for b in (v0+5.4,): window(s,2,u1+j,b,b+4.0,F+7,Z-3,1)
    u,v,z=roof(s,u0,v0,u1+j,v1+j,Z,19,5.6,1.6)
    # dormers, one on each side that can be seen
    d=v1+j+1.2; s.add([box(u-2.,d-6,Z+2,u+2.,d,Z+10,flat(*PLASTER))],LINE); window(s,1,d,u-1.6,u+1.6,Z+3,Z+10,1); s.add([iso.gable(u-2.7,d-7,Z+10,u+2.7,d+.8,6,False,slates(Z+10))],LINE)
    d=u1+j+1.2; s.add([box(d-6,v-2.,Z+2,d,v+2.,Z+10,flat(*PLASTER))],LINE); window(s,2,d,v-1.6,v+1.6,Z+3,Z+10,1); s.add([iso.gable(d-7,v-2.7,Z+10,d+.8,v+2.7,6,True,slates(Z+10))],LINE)
    lantern(s,u,v,z,7.2,19,'amber',k)
    for i,(a,c) in enumerate(((u0+.4,'amber'),(6.1,'violet'))): hung(s,a,v1+j-.4,F,k,i,c,2.1,4.5,1.5)
    for i,(b,c) in enumerate(((-2.2,'teal'),(v0+1.2,'amber'))): hung(s,u1+j-.4,b,F,k,i+4,c,2.1,4.5,1.5)
    post(s,-10,9.6,2,27,k,2,'amber',2.4)
    s.add([box(8.,-10.2,2,10.8,-2.6,8,flat('#C98F58','#A56C40','#7C4C34'))],LINE)            # a stall with more wares
    for i,(b,c) in enumerate(((-8.8,'violet'),(-6.4,'amber'),(-4.,'red'))): lantern(s,9.4,b,8,1.9,5,c,k+i*2)
    return s
LEVELS=(level1,level2,level3); _made={}
def scene(i,k):
    if (i,k) not in _made: s=LEVELS[i](k); s.size=(iso.W,iso.H); s.shadows(); _made[i,k]=s
    return _made[i,k]
def picture(i,k=0): s=scene(i,k); return Image.fromarray(np.dstack([np.clip(s.rgb,0,255),s.a*255]).astype('uint8'))
def night(i,k=0):
    s=scene(i,k); a=np.zeros_like(s.a)
    for n,m in s.shine: a|=m&(s.id==n)
    return Image.fromarray(np.dstack([np.clip(s.rgb,0,255)*a[...,None],a*255]).astype('uint8'))
def sheet(fr):
    w,h=fr[0].size; S=Image.new('RGBA',(w*len(fr),h)); [S.paste(p,(w*k,0)) for k,p in enumerate(fr)]; return S
if __name__=='__main__':
    out=sys.argv[1] if len(sys.argv)>1 else MERGE; os.makedirs(f'{out}/night',exist_ok=True)
    for i in range(3):
        S=sheet([picture(i,k) for k in range(FRAMES)]); assert not np.asarray(S)[0,:,3].any(),'sticks out at the top'
        S.save(f'{out}/lantern_shop_{i+1}.png'); sheet([night(i,k) for k in range(FRAMES)]).save(f'{out}/night/lantern_shop_{i+1}.png')
        print(i+1,'halos for MergeNight:',scene(i,0).halos)
