"""The Midnight Pub, three merge levels: python3 pub.py [OUT]. Writes pub_1..3.png (FRAMES pictures side by side: bubbles rise
in the big mug, the sign swings, the chimney smokes) and night/pub_1..3.png with only what shines at night. A complete, closed
old pub: pale stone, a midnight blue wooden front with gold trim, a wine red roof, and a giant mug of blue moon soda on top.
Walls, windows and lanterns come from the Lantern Shop. The cats are the game's own and only in the previews; SPOTS says where."""
import os,sys,math
HERE=os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode=True
sys.path.insert(0,os.path.join(HERE,'..','lantern_shop'))
import shop as L
from shop import np,Image,iso,C,box,slab,rod,ball,frustum,flat,round_,pick,MERGE,FRAMES,LINE,BEAM,STONE,BRASS,IRON,GLASS,start,glow,pave,lantern,hung,window,step,post
from iso import lathe,gable
SPOTS=([(3.4,-1.,2,0)],[(-1.6,7.,2,0),(6.8,2.6,2,1)],[(-4.4,10.2,2,0),(4.2,9.8,2,1),(10.2,4.4,2,0)])
WALL=('#F3E6CC','#E6D3B2','#B79F8C'); NAVY=('#5068A8','#34487F','#243260'); GOLD=('#FFE08A','#E8B445','#A9752E')
WINE=('#B4505A','#933B4A','#6A2A3C'); WOOD=('#D09A62','#A87043','#7A4A34')
SODA=('#9BE8FF','#4FB6F2','#2F7FD6','#2358A8'); FOAM=('#FFFFFF','#EAF4FF','#B9CBE6')
def ashlar(z0):
    """Pale stone blocks with quiet joints."""
    def f(c):
        o=pick(c.face,[C(q) for q in WALL]); a=np.where(c.face==1,c.u,c.v); r=np.floor((c.z-z0)/4); x=np.floor(a*2+r*4); m=c.face>0
        o=o*(.95+.09*iso.noise(np.floor(x/8),r,3))[:,None]; o[m&(((c.z-z0)%4<1)|(x%8==0))]*=.90; return np.minimum(o,255)
    return f
def shingles(z):
    def f(c):
        o=pick(c.face,[C(q) for q in WINE]); r=np.floor((c.z-z)/3); a=np.where(c.face==1,c.u,c.v); m=c.face>0
        o=o*(.94+.14*iso.noise(np.floor((a+(r%2)*.75)/1.5),r,7))[:,None]; o[m&((c.z-z)%3<1)]*=.80; return np.minimum(o,255)
    return f
def front(s,u0,v0,u1,v1,z0,z1,step_=3.):
    """The painted wooden pub front: boards, a gold line and a sign board all round the ground floor."""
    def paint(c):
        o=pick(c.face,[C(q) for q in NAVY]); lo=np.where(c.face==1,u0,v0); a=np.where(c.face==1,c.u,c.v)-lo; m=c.face>0; q=z1-c.z
        o[m&(np.floor(a*2)%int(step_*2)==0)&(q>5)]*=.80; g=m&(((q>=4)&(q<5))|(q<1)); o[g]=pick(c.face,[C(x) for x in GOLD])[g]; o[c.face==0]=C(GOLD[0]); return o
    s.add([box(u0,v0,z0,u1,v1,z1,paint)],LINE)
def moon(x,y,r):
    """A crescent round (0, 0)."""
    return (x*x+y*y<r*r)&((x+r*.55)**2+(y-r*.30)**2>(r*.86)**2)
def mug(s,u,v,z,r,h,k):
    """The giant mug: blue soda that glows from below, bubbles, a gold crescent, a glass handle, and foam."""
    K=iso.ZK; A=1/math.sqrt(2); hu,hv=u+A*r*1.02,v-A*r*1.02; R=h*.30/K; zc=z+h*.52
    # the handle stands to the right on the screen
    s.add([iso.Field(lambda a,b,c:np.hypot(np.hypot(((a-hu)*A-(b-hv)*A),(c-zc)/K)-R,(a-hu)*A+(b-hv)*A)-max(r*.17,.45),((hu-R-1,hv-R-1,zc-R*K-3),(hu+R+1,hv+R+1,zc+R*K+3)),round_('#EAFBFF','#B7E3F6','#7FB4DC') if False else (lambda c:pick(np.clip((iso.light(c.n)<.5).astype(int)+(iso.light(c.n)<0),0,2),[C('#EAFBFF'),C('#B7E3F6'),C('#7FB4DC')])),.12)],LINE)
    G=[C('#EAFBFF'),C('#BFE6F8'),C('#86B8DE')]
    def paint(c):
        q=(c.z-z)/h; l=iso.light(c.n); i=np.clip((l<.6).astype(int)+(l<.05),0,2); o=pick(i,[C(x) for x in SODA[1:]])
        m=q>.72; o[m]=pick(i,[C(x) for x in SODA[:3]])[m]; g=np.arctan2(c.v-v,c.u-u)
        rim=(c.z-z<max(1.6,h*.07)); o[rim]=pick(i,G)[rim]
        o[(np.abs(g-2.02)<.15)&(q>.16)&(q<.90)]=C('#E4F8FF')
        x=-(g-math.pi/4)*r*2*A*1.4; y=(c.z-z-h*.48)
        if r>1.8: o[moon(x,y,r*1.12)]=C('#FFE27A')
        return o
    s.add([lathe(u,v,z,h,lambda q:0*q+r,paint)],LINE); glow(s,[C(x) for x in SODA]+[C('#FFE27A'),C('#E4F8FF')]); n=s.n

    for i,(g,p) in enumerate(((.15,0),(1.45,3),(2.5,5),(.62,6))):
        q=.14+.70*((k+p)%FRAMES)/FRAMES; x,y=iso.scr(u+math.cos(g)*r,v+math.sin(g)*r,z+q*h); x,y=int(x),int(y)
        if s.id[y,x]==n and not s.line[y,x] and np.abs(s.rgb[y,x]-C('#FFE27A')).sum()>3: s.rgb[y,x]=C(SODA[0])
    top=z+h; f=lambda c:pick(np.clip((iso.light(c.n)<.45).astype(int)+(iso.light(c.n)<-.05),0,2),[C(x) for x in FOAM])
    b=[(0,0,.2,.72)]+[(math.cos(a)*.66,math.sin(a)*.66,0,.50) for a in np.arange(6)*math.pi/3+.35]
    if r>1.8: b+=[(.12,-.1,.62,.42)]
    s.add([ball(u+a*r,v+b_*r,top+w*r*K,e*r,f) for a,b_,w,e in b],LINE)
def cask(s,u,v,z,r,h):
    def p(c):
        i=np.clip((iso.light(c.n)<.6).astype(int)+(iso.light(c.n)<.05),0,2); o=pick(i,[C(q) for q in WOOD]); q=(c.z-z)/h
        g=np.arctan2(c.v-v,c.u-u); o[np.floor(g*4)%2==0]*=.93; m=(np.abs(q-.22)<.075)|(np.abs(q-.78)<.075); o[m]=pick(i,[C('#8E8AA0'),C('#66627A'),C('#48445C')])[m]
        t=c.face==0; o[t]=C('#E0B078'); o[t&(np.hypot(c.u-u,c.v-v)>r*.86)]=C('#8A5A3C'); return o
    s.add([lathe(u,v,z,h,lambda q:r*(.88+.14*np.sin(np.pi*np.clip(q/h,0,1))),p)],LINE)
def cup(s,u,v,z,col):
    """A small mug on a table."""
    c0={'blue':('#9BE8FF','#4FB6F2','#2F7FD6'),'gold':('#FFF0A0','#FFCB45','#E09A24'),'green':('#D0F79A','#8AD65A','#4FA644')}[col]
    def p(c): o=pick(c.face,[C(q) for q in c0]); o[c.z>z+3]=C('#FFFFFF'); return o
    s.add([slab(u,v,z,1.3,1.3,4.4,p)],LINE); glow(s,[C(q) for q in c0])
def sign(s,u,v,z,k,e=3.4,h=9):
    """An iron arm out of the front wall with a hanging board: a gold crescent on midnight blue. v: the wall."""
    d=.25*round(1.2*math.sin(2*math.pi*k/FRAMES)); a,b=v+.9,v+.9+e
    s.add([box(u-.3,v-.2,z,u+.3,b+.4,z+1.2,flat(*IRON))],LINE)
    for q in (a+.5,b-.5): s.add([rod((u,q,z-1.6),(u,q,z),.15,flat(*IRON))],LINE,outline=False)
    m=(a+b)/2; zc=z-1.6-h/2
    def p(c):
        o=pick(c.face,[C(GOLD[0]),C(GOLD[1]),C(GOLD[2])]); X=(m-c.v)*2; Y=c.z-zc; f=c.face==2; i=f&(np.abs(X)<e-1)&(np.abs(Y)<h/2-1); o[i]=C(NAVY[1]); o[i&moon(X,Y,min(e,h/2)*.80)]=C('#FFE27A'); return o
    s.add([box(u-.45+d,a,z-1.6-h,u+.45+d,b,z-1.6,p)],LINE); glow(s,[C('#FFE27A')])
def door(s,at,a0,a1,z0,z1):
    lit=C('#FFE7A0'); D=C('#A8434E')
    def paint(c):
        o=pick(c.face,[C(q) for q in GOLD]); X=np.floor((c.u-a0)*2)-1; Z=np.floor(c.z-z0); W=int(round((a1-a0)*2))-2; H=int(z1-z0)-1
        i=(c.face==1)&(X>=0)&(X<W)&(Z<H); o[i]=D; o[i&(X%2==1)&(Z<H*.5)]=D*.84; o[i&(Z>H*.55)&(Z<H-1)&(X>=1)&(X<W-1)]=lit; o[i&(X==W-2)&(Z==H*4//10)]=C(GOLD[0]); return o
    s.add([box(a0,at-.1,z0,a1,at+.35,z1,paint)],LINE); glow(s,[lit])
def bottles(s,at,a0,a1,z0,z1,face=1):
    """The pub window: a warm room and a row of coloured bottles on the sill."""
    P=[C('#FFE7A0'),C('#FFCB62')]; k_=1. if face==1 else .9; P=[p*k_ for p in P]; B=[C(q)*k_ for q in ('#2F7FD6','#D2404E','#3F9E46')]
    def paint(c):
        a=(c.u if face==1 else c.v)-a0; o=pick(c.face,[C(q) for q in GOLD]); X=np.floor(a*2)-1; Z=np.floor(c.z-z0)-1; W=int(round((a1-a0)*2))-2; H=int(z1-z0)-2
        i=(c.face==face)&(X>=0)&(X<W)&(Z>=0)&(Z<H); o[i]=P[0]; o[i&(Z>=H-2)]=P[1]; x=(X-1)%4; n=np.floor((X-1)/4).astype(int)%3; w=i&(X>=1)&(X<1+(W-1)//4*4)
        b=w&(x<3)&(Z<5); o[b]=np.array(B)[n][b]; b=w&(x==1)&(Z>=5)&(Z<7); o[b]=np.array(B)[n][b]; o[w&(x==0)&(Z>0)&(Z<4)]*=1.0; o[i&(X==W//2)&(Z>=7)]=C(GOLD[face]); return o
    s.add([box(a0,at-.1,z0,a1,at+.5,z1,paint) if face==1 else box(at-.1,a0,z0,at+.5,a1,z1,paint)],LINE); glow(s,P+B)
def chimney(s,u,v,z,h,k,e=2.4):
    def p(c):
        o=pick(c.face,[C('#D98A6A'),C('#B9654E'),C('#874438')]); r=np.floor((c.z-z)/2); a=np.where(c.face==1,c.u,c.v)*2+(r%2)*2; o[(c.face>0)&(((c.z-z)%2<.6)|(np.floor(a)%4==0))]*=.86; return o
    s.add([slab(u,v,z,e,e,h,p)],LINE); s.add([slab(u,v,z+h,e+.7,e+.7,1.6,flat(*STONE))],LINE)
    f=lambda c:pick((iso.light(c.n)<.3).astype(int),[C('#F4F2F6'),C('#D2CEDC')])
    for i in range(2):
        t=((k+i*4)%FRAMES)/FRAMES; s.add([ball(u-t*1.6,v+t*.6,z+h+4+t*13,.55+.75*math.sin(math.pi*min(t*1.1+.12,1)),f)],'#A8A2B8',cast=False)
def hip(s,u0,v0,u1,v1,z,h,top,eave):
    """A steep hipped roof that ends in a gold platform for the mug."""
    u,v=(u0+u1)/2,(v0+v1)/2; a,b=(u1-u0)/2+eave,(v1-v0)/2+eave
    s.add([box(u-a,v-b,z-1.5,u+a,v+b,z+1,flat(*GOLD))],LINE); s.add([frustum(u,v,z+1,a,b,top/2+.3,top/2+.3,h,shingles(z+1))],LINE); s.add([slab(u,v,z+1+h,top+1.2,top+1.2,2,flat(*GOLD))],LINE); return u,v,z+3+h

def level1(k):
    """One tile: a tiny closed pub hut with a counter that sells two drinks."""
    s=start(1,68); pave(s,1); u0,u1,v0,v1,Z=-3.,2.6,-3.,-.2,20
    s.add([box(u0,v0,2,u1,v1,Z,ashlar(2))],LINE); front(s,u0-.1,v0-.1,u1+.1,v1+.1,2,Z)
    bottles(s,v1+.1,u0+.5,u0+5.,9,18)
    u,v,z=hip(s,u0,v0,u1,v1,Z,7,2.6,.75); mug(s,u,v,z,1.75,12,k)
    s.add([box(u0+.1,v1,2,u1-.1,v1+1.8,7.5,flat(*WOOD))],LINE); cup(s,-2.,v1+.95,7.5,'gold'); cup(s,1.5,v1+.95,7.5,'green')
    return s
def level2(k):
    """Four tiles: a small pub with a bottle window, a red door, a hanging sign, and a cask as a table."""
    s=start(2,106); pave(s,2); u0,u1,v0,v1,Z=-6.4,3.6,-6.8,1.2,31
    s.add([box(u0,v0,2,u1,v1,Z,ashlar(2))],LINE); front(s,u0-.2,v0-.2,u1+.2,v1+.2,2,24)
    chimney(s,u0+1.6,v1-1.6,Z+1,15,k)
    bottles(s,v1+.2,u0+.6,u0+6.1,7,18); door(s,v1+.2,.1,3.,2,19); step(s,-.3,v1+.2,3.4,v1+1.7); bottles(s,u1+.2,v0+1.4,v0+5.9,8,18,2)
    u,v,z=hip(s,u0,v0,u1,v1,Z,12,4.6,1.6); mug(s,u,v,z,2.9,20,k)
    sign(s,u0+.2,v1+.2,28,k,3.6,9)
    cask(s,-5.6,6.2,2,1.5,8); cup(s,-5.9,6.4,10,'blue'); cask(s,6.2,-5.6,2,1.4,8); cask(s,6.3,-2.6,2,1.4,8)
    return s
def level3(k):
    """Nine tiles: a full pub, two floors under a steep roof with dormers, casks as tables, and the giant mug."""
    s=start(3,170); pave(s,3); u0,u1,v0,v1,F,Z=-10.2,5.8,-10.4,3.2,28,48
    s.add([box(u0,v0,2,u1,v1,Z,ashlar(2))],LINE); front(s,u0-.3,v0-.3,u1+.3,v1+.3,2,F)
    chimney(s,u0+2.2,v1-2.6,Z+1,21,k,2.8)
    w=v1+.3; bottles(s,w,u0+.6,u0+7.1,7,20); door(s,w,-2.2,1.4,2,21); step(s,-2.8,w,2.,w+1.8); bottles(s,w,u0+12.4,u0+15.9,8,20)
    w=u1+.3; bottles(s,w,v0+1.6,v0+6.1,8,20,2); bottles(s,w,v0+7.8,v0+12.3,8,20,2)
    for a in (u0+1.8,u0+6.2,u0+10.8): window(s,1,v1,a,a+3.4,F+5,Z-3,1)
    for b in (v0+2.,v0+8.): window(s,2,u1,b,b+3.6,F+5,Z-3,1)
    u,v,z=hip(s,u0,v0,u1,v1,Z,19,6.8,1.7)
    d=v1+.9; s.add([box(u-2.,d-6,Z+2,u+2.,d,Z+10,flat(*WALL))],LINE); window(s,1,d,u-1.6,u+1.6,Z+3,Z+10,1); s.add([gable(u-2.7,d-7,Z+10,u+2.7,d+.8,6,False,shingles(Z+10))],LINE)
    d=u1+.9; s.add([box(d-6,v-2.,Z+2,d,v+2.,Z+10,flat(*WALL))],LINE); window(s,2,d,v-1.6,v+1.6,Z+3,Z+10,1); s.add([gable(d-7,v-2.7,Z+10,d+.8,v+2.7,6,True,shingles(Z+10))],LINE)
    mug(s,u,v,z,4.3,30,k)
    sign(s,u0+.3,v1+.3,33,k,4.4,11)
    hung(s,-2.8,v1+1.2,F,k,1,'amber',2.1,4.5,1.5); hung(s,u1+1.2,v1-.4,F,k,4,'amber',2.1,4.5,1.5)
    cask(s,-9.6,8.6,2,1.8,9); cup(s,-10.1,8.4,11,'blue'); cup(s,-8.9,9.2,11,'gold')
    cask(s,9.6,-9.4,2,1.7,9); cask(s,9.6,-5.8,2,1.7,9); cask(s,9.6,-7.6,11,1.7,9); cask(s,9.8,-.6,2,1.8,9); cup(s,9.8,-.6,11,'green')
    return s
LEVELS=(level1,level2,level3)
L.LEVELS=LEVELS; L.SPOTS=SPOTS           # scene(), picture(), night() and preview.py of the Lantern Shop now draw the pub
from shop import scene,picture,night,sheet
if __name__=='__main__':
    out=sys.argv[1] if len(sys.argv)>1 else MERGE; os.makedirs(f'{out}/night',exist_ok=True)
    for i in range(3):
        S=sheet([picture(i,k) for k in range(FRAMES)]); assert not np.asarray(S)[0,:,3].any(),f'level {i+1} sticks out at the top'
        S.save(f'{out}/pub_{i+1}.png'); sheet([night(i,k) for k in range(FRAMES)]).save(f'{out}/night/pub_{i+1}.png'); print(i+1,'halos for MergeNight:',scene(i,0).halos)
