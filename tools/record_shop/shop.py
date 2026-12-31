"""The Record Shop, three merge levels: python3 shop.py [OUT]. Writes record_1..3.png (FRAMES pictures side by
side: the records turn), the same in night/ with only what shines at night, and record_props.png (the records that
cats pick from the crates). Drawn with the solid renderer of the Desert Cat Empire, so nothing faces the camera."""
import os,sys,math
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','desert_empire'))
import numpy as np
from PIL import Image
import iso
from iso import C,box,slab,rod,lathe,slope,gable,Solid,Field,flat,round_,pick,light
FRAMES=8
LINE='#2E1A3A'; WLINE='#4E2A1C'
WOOD=('#D99A5B','#B97640','#8C5230'); DARKWOOD=('#A8683C','#8A4F2E','#673722')
CREAM=('#FFF6E0','#F6E3BF','#D9BC96'); PLUM=('#A77BE0','#8558C4','#623C9C'); INK=('#4A4258','#2C2638','#201B2A')
GOLD=('#FFE08A','#F2B63C','#C07E22'); TEAL=('#8FE6DA','#3FBFB4','#278B8C'); CORAL=('#FF9A86','#F4664F','#C43F42')
SLEEVES=['#F4664F','#FFD04A','#3FBFB4','#FF8DB5','#5AA0F0','#FFF6E0','#9BD45A','#F59A3C']
def tint(h,k): return np.clip(C(h)*k,0,255)
def start(n,h):
    """n tiles wide, h pixels high; the middle of its tiles is u = v = 0."""
    iso.W,iso.H=32*n,h; iso.CX,iso.CY=16*n,h-8*n; s=iso.Scene(); s.shine={}; return s
def shine(s,keep):
    """What was drawn last is lit at night, where keep(colours) says so. Whatever is drawn in front later hides it."""
    s.shine[s.n]=(s.id==s.n)&~s.line&keep(s.rgb)
def one_of(*cols): return lambda a:np.any([np.abs(a-C(q)).sum(-1)<3 for q in cols],0)
def vinyl(r,label,turn,z=1.45):
    """Colours of a record by the distance from its middle, with a shine that lies still and a label that turns."""
    def f(a,b):
        d=np.hypot(a,b); g=np.arctan2(b,a); k=d/r; out=np.tile(C('#2A2436'),(len(d),1))
        out[(k>.62)&(k<.72)]=C('#3D3550'); out[k>.93]=C('#3D3550')
        s=np.abs(np.sin(g-2.3))<.20; out[s&(k<.94)&(k>.42)]=C('#8E84AE'); s2=np.abs(np.sin(g-2.3))<.08; out[s2&(k<.94)&(k>.42)]=C('#CFC8E6')
        l=k<.40; out[l]=C(label); m=l&(np.sin(g-turn)>.25)&(k>.12); out[m]=C('#FFE9B8'); out[k<.10]=C('#2A2436'); return out
    return f
def disc_flat(u,v,z,r,h,label,turn):
    p=vinyl(r,label,turn)
    def paint(c):
        o=p(c.u-u,c.v-v); o[c.n[:,2]<.8]=C('#1E1A28'); return o
    return Field(lambda a,b,c:np.maximum(np.hypot(a-u,b-v)-r,np.maximum(z-c,c-z-h)/iso.ZK),((u-r,v-r,z),(u+r,v+r,z+h)),paint,.1)
def disc_wall(u,v,z,r,th,label,turn,rim='#1E1A28'):
    """A record that stands along the wall that looks to +v: its round face is as slanted as the wall."""
    p=vinyl(r,label,turn); K=iso.ZK                   # as many z as a unit of u is long
    def paint(c):
        o=p(c.u-u,-(c.z-z)/K); o[c.v<v+th-.12]=C(rim); return o
    return Field(lambda a,b,c:np.maximum(np.hypot(a-u,(c-z)/K)-r,np.maximum(v-b,b-v-th)),((u-r,v,z-r*K),(u+r,v+th,z+r*K)),paint,.1)
def crate(s,u,v,z,ex,ey,h,seed,along_u=True,pal=WOOD):
    """A wooden crate full of records: sleeves stand in it one behind the other and rise over its edge."""
    def wood(c):
        o=pick(c.face,[C(q) for q in pal]); k=c.z-z; g=(np.floor(k)%4==3)&(c.face>0); o[g]=o[g]*.78; return o
    s.add([box(u-ex/2,v-ey/2,z,u+ex/2,v+ey/2,z+h,wood)],WLINE)
    along_u=not along_u                                  # sleeves stand one behind the other along the long side
    L=(ey if along_u else ex)-1.; n=max(int(L/.95),2); ps=[]
    for i in range(n):
        q=-L/2+(i+.5)*L/n; col=SLEEVES[(i*3+seed)%8]; up=[3,4,3,5,3,4][(i+seed)%6]; pt=flat(tint(col,1.12),tint(col,1.),tint(col,.76))
        if along_u: ps.append(box(u-ex/2+.6,v+q-.34,z+h-1,u+ex/2-.6,v+q+.34,z+h+up,pt))
        else: ps.append(box(u+q-.34,v-ey/2+.6,z+h-1,u+q+.34,v+ey/2-.6,z+h+up,pt))
    s.add(ps,LINE)
def horn(s,a,b,r0,r1):
    """The horn of a gramophone, from a to its wide mouth b."""
    K=np.array([1,1,1/iso.ZK]); A=np.array(a,float)*K; B=np.array(b,float)*K; D=B-A; L=np.linalg.norm(D); D/=L; R=r1+.3
    def f(u,v,z):
        x,y,w=u-A[0],v-A[1],z/iso.ZK-A[2]; k=x*D[0]+y*D[1]+w*D[2]; d=np.sqrt(np.maximum((x-k*D[0])**2+(y-k*D[1])**2+(w-k*D[2])**2,0)); q=np.clip(k/L,0,1)
        return np.maximum(d-(r0+(r1-r0)*q**2.2),np.maximum(-k,k-L))
    def paint(c):
        x,y,w=c.u-B[0],c.v-B[1],c.z/iso.ZK-B[2]; k=x*D[0]+y*D[1]+w*D[2]; d=np.sqrt(np.maximum(x*x+y*y+w*w-k*k,0))
        o=round_([GOLD[0],GOLD[1],'#DC9A2E',GOLD[2]],(.6,.2,-.2))(c); m=k>-.25; o[m]=C(GOLD[0]); o[m&(d<r1*.74)]=C('#C07E22'); o[m&(d<r1*.42)]=C('#7A4420'); return o
    lo=np.minimum(a,b)-np.array([R,R,R*iso.ZK]); hi=np.maximum(a,b)+np.array([R,R,R*iso.ZK]); s.add([Field(f,(tuple(lo),tuple(hi)),paint,.12)],WLINE); shine(s,one_of(GOLD[0],'#C07E22','#7A4420'))
def brick(pal,z0,seed=0):
    P=[C(q) for q in pal]
    def f(c):
        o=pick(c.face,P); a=np.where(c.face==1,c.u,c.v); r=np.floor((c.z-z0)/3); e=((c.z-z0)%3<1)&(c.face>0)&(((np.floor(a*2)+r*3)%7)<4)&(iso.noise(np.floor(a/3.5+r*.5),r,seed)>.55); o[e]=o[e]*.90; return o
    return f
def window(s,face,at,a0,a1,z0,z1,show,door=False):
    """A framed window or door on the wall that looks to +v (face 1) or +u (face 2)."""
    d=.35; G=['#FFF3C0','#FFDC86','#F5B95E'] if not door else ['#F4664F','#C43F42','#9A2F3C']
    def paint(c):
        a=c.u if face==1 else c.v; f=c.face==face; o=pick(c.face,[C(q) for q in CREAM]); i=f&(a>a0+.55)&(a<a1-.55)&(c.z>z0+1)&(c.z<z1-1); A=a-a0-.55; Z=c.z-z0-1; W=a1-a0-1.1; H=z1-z0-2
        if door:
            o[i]=C(G[0 if face==1 else 1]); g=i&(Z>H*.5)&(A>.5)&(A<W-.5)&(Z<H-1); o[g]=C(G2[0]); h=i&(A>W-1.05)&(A<W-.5)&(np.floor(Z)==np.floor(H*.38)); o[h]=C(GOLD[0]); return o
        o[i]=C(G[0 if face==1 else 1]); o[i&(Z>H-2)]=C(G[1 if face==1 else 2])
        if show:                                     # a row of sleeves on a shelf
            k=np.floor(A/1.5).astype(int); w=A-k*1.5; low=i&(Z>=1)&(Z<5)&(w>.25)&(A<np.floor(W/1.5)*1.5); cols=np.array([tint(q,1. if face==1 else .84) for q in SLEEVES]); o[low]=cols[(k[low]*3+show)%8]; o[i&(Z<1)]=C(WOOD[1])
        return o
    G2=['#FFE7A0']
    s.add([box(a0,at-.1,z0,a1,at+d,z1,paint) if face==1 else box(at-.1,a0,z0,at+d,a1,z1,paint)],LINE)
    trim=one_of(*CREAM,*(G if door else ())); shine(s,lambda a:~trim(a))
def awning(s,face,at,a0,a1,z,out,drop,cols=(CORAL,CREAM)):
    def paint(c):
        a=c.u if face==1 else c.v; k=(np.floor((a-a0)/2.)%2).astype(int); f=np.minimum(c.face,2); P=np.array([[C(q) for q in p] for p in cols]); o=P[k,f]; return o
    sh=slope(a0,at,a1,at+out,z,z-drop,2,False,paint) if face==1 else slope(at,a0,at+out,a1,z,z-drop,2,True,paint); s.add([sh],LINE); s.noshade[s.id==s.n]=True   # the roof's shade makes stripes muddy
def speaker(s,u,v,z,ex,ey,h):
    def paint(c):
        o=pick(c.face,[C(q) for q in ('#6E5F92','#4A3E68','#372D50')])
        for f,a,m,e in ((1,c.u,u,ex),(2,c.v,v,ey)):
            for zz,r in ((z+h*.32,e*.40),(z+h*.74,e*.25)):
                d=np.hypot(a-m,(c.z-zz)/2.2); g=(c.face==f)&(d<r); o[g]=C(GOLD[1] if f==1 else GOLD[2]); o[g&(d<r-.5)]=C(INK[1]); 
        return o
    s.add([slab(u,v,z,ex,ey,h,paint)],LINE)
def pave(s,n,h=2,a='#CFC3DA',b='#BDAFCB'):
    e=4*n-.6
    def paint(c):
        o=pick(c.face,[C(a),C('#9A8BAE'),C('#7C6D94')]); t=(c.face==0)&((np.floor((c.u+e)/3.7)+np.floor((c.v+e)/3.7))%2==0); o[t]=C(b); return o
    s.add([box(-e,-e,0,e,e,h,paint)],LINE)
def note(s,u,v,z,col):
    p=flat(tint(col,1.1),col,tint(col,.75)); s.add([box(u-.5,v-.35,z,u+.5,v+.35,z+2,p),box(u+.1,v-.35,z,u+.5,v+.35,z+7,p),box(u+.1,v-.35,z+5,u+1.4,v+.35,z+7,p)],LINE)

def level1(k):
    """One tile: a small counter with a gramophone that plays and a crate of records."""
    s=start(1,46); t=k*2*math.pi/FRAMES
    def wood(c):
        o=pick(c.face,[C(q) for q in PLUM]); o[(c.face>0)&(c.z>7)]=pick(c.face,[C(q) for q in CREAM])[(c.face>0)&(c.z>7)]; o[(c.face>0)&(c.z<2)]=pick(c.face,[C(q) for q in ('#623C9C','#623C9C','#472A78')])[(c.face>0)&(c.z<2)]; return o
    s.add([box(-3.3,-3.3,0,3.3,3.3,9,wood)],LINE)
    s.add([box(-3.7,-3.7,9,3.7,3.7,11,flat(*WOOD))],WLINE)
    s.add([disc_wall(0,3.3,4.4,1.45,.3,'#F4664F',0)],LINE,cast=False)
    crate(s,1.75,.1,11,2.4,5.4,4,1,False)
    s.add([box(-3.3,-2.9,11,.2,1.,15,flat(*DARKWOOD))],WLINE)
    s.add([disc_flat(-1.5,-.9,15,1.75,1,'#F4664F',t)],LINE)
    s.add([rod((-1.5,-2.8,15),(-1.5,-3.,23),.35,round_(GOLD,(.6,.1)))],WLINE)
    horn(s,(-1.5,-3.2,23),(-1.5,1.4,26.5),.4,2.7)
    s.shadows(); return s
def level2(k):
    """Four tiles: a small shop with a record that stands on its roof."""
    s=start(2,88); t=k*2*math.pi/FRAMES; pave(s,2)
    U0,U1,V0,V1,Z=-6.6,4.4,-6.6,3.6,27
    s.add([box(U0,V0,2,U1,V1,Z,brick(PLUM,2))],LINE)
    s.add([box(U0-.2,V0-.2,2,U1+.2,V1+.2,4,flat('#623C9C','#54328A','#40256C'))],LINE,outline=False)
    s.add([box(U0-.6,V0-.6,Z,U1+.6,V1+.6,Z+4,flat(*CREAM))],LINE)
    s.add([box(U0+.5,V0+.5,Z+4,U1-.5,V1-.5,Z+4.6,flat('#8C7AA8','#8C7AA8','#8C7AA8'))],LINE,outline=False,cast=False)
    window(s,1,V1,U0+.9,U0+6.6,6,18,2); window(s,1,V1,U0+7.3,U1-.6,2,18,0,True); window(s,2,U1,V0+1.6,V1-1.4,6,18,5)
    awning(s,1,V1,U0-.2,U1+.2,23,2.6,4); awning(s,2,U1,V0+.6,V1-.4,23,2.2,4.8)
    s.add([box(-3.6,-2.4,Z+4,1.4,-.4,Z+7,flat(*GOLD))],LINE)
    s.add([disc_wall(-1.1,-1.8,Z+18.4,5.0,.9,'#F4664F',t)],LINE)
    shine(s,LABEL); crate(s,-4.3,6.1,2,3.6,2.2,4,0); crate(s,6.1,-3.8,2,2.2,3.8,4,4,False)
    s.shadows(); return s
def level3(k):
    """Nine tiles: the full shop. Its roof is a giant record player."""
    s=start(3,126); t=k*2*math.pi/FRAMES; pave(s,3)
    U0,U1,V0,V1,F,Z=-10.6,6.4,-10.6,6.4,25,47
    s.add([box(U0,V0,2,U1,V1,Z,brick(PLUM,2,3))],LINE)
    s.add([box(U0-.2,V0-.2,2,U1+.2,V1+.2,4,flat('#623C9C','#54328A','#40256C'))],LINE,outline=False)
    s.add([box(U0-.4,V0-.4,F+1,U1+.4,V1+.4,F+4,flat(*CREAM))],LINE)
    # the ground floor
    window(s,1,V1,U0+1,U0+6.6,6,19,2); window(s,1,V1,U0+7.4,U0+11,2,19,0,True); window(s,1,V1,U0+11.8,U1-.8,6,19,6)
    window(s,2,U1,V0+1.2,V0+7.6,6,19,3); window(s,2,U1,V0+9.2,V1-1.2,6,19,7)
    awning(s,1,V1,U0-.1,U1+.1,24,2.8,5); awning(s,2,U1,V0+.2,V1-.3,24,2.4,5)
    # upstairs: warm windows and records on the wall
    for a in (U0+1.2,U1-4.8): window(s,1,V1,a,a+3.6,F+7,Z-4,0)
    for a in (V0+1.2,V1-4.8): window(s,2,U1,a,a+3.6,F+7,Z-4,0)
    s.add([disc_wall((U0+U1)/2,V1,(F+Z)/2+1.5,2.4,.35,'#3FBFB4',0)],LINE,cast=False)
    g=flat(GOLD[0],GOLD[0],GOLD[1]); w=U1; b=F+8; y=(V0+V1)/2
    s.add([box(w,y-1.9,b,w+.35,y-.6,b+3,g),box(w,y+.9,b,w+.35,y+2.2,b+3,g),box(w,y-1.1,b,w+.35,y-.6,b+10,g),box(w,y+1.7,b,w+.35,y+2.2,b+10,g),box(w,y-1.1,b+8,w+.35,y+2.2,b+10,g)],LINE,cast=False); shine(s,lambda a:a[...,0]>=0)
    # the record player on the roof
    s.add([box(U0-.9,V0-.9,Z,U1+.9,V1+.9,Z+7,lambda c:np.where(((c.face>0)&(np.floor(c.z-Z)==5))[:,None],pick(c.face,[C(q) for q in GOLD]),pick(c.face,[C(q) for q in WOOD])))],WLINE)
    s.add([box(U0-.3,V0-.3,Z+7,U1+.3,V1+.3,Z+8,flat('#FFF1D2',CREAM[1],CREAM[2]))],WLINE,outline=False,cast=False)
    m=(-3.1,-1.7); T=Z+8
    s.add([lathe(m[0],m[1],T,2,lambda q:0*q+7.5,round_(['#E9E4F2','#B9B0CC','#8C82A6','#6E6488'],(.8,.4,0)))],LINE)
    s.add([disc_flat(m[0],m[1],T+2,7.1,1,'#F4664F',t)],LINE); shine(s,LABEL)
    s.add([lathe(m[0],m[1],T+3,2.5,lambda q:0*q+.45,flat('#FFFFFF','#CFC8E6','#8C82A6'))],LINE)
    pv=(4.7,-8.4); ar=round_(['#FFFFFF','#DAD4E8','#A79DC0','#7C7298'],(.7,.3,-.1))
    s.add([lathe(*pv,T,5,lambda q:0*q+1.4,flat(*GOLD))],LINE)
    s.add([rod((*pv,T+7),(4.3,-.6,T+6),.42,ar),rod((4.3,-.6,T+6),(1.1,2.2,T+4.5),.42,ar)],LINE); s.add([slab(.9,2.4,T+3.2,1.7,1.7,2.4,flat(*CORAL))],LINE)
    for i,(a,q) in enumerate(((-9.4,5.2),(5.2,5.2))): s.add([lathe(a,q,T,2,lambda q:0*q+.75,round_((TEAL,CORAL)[i],(.8,.3)))],LINE)
    # outside: crates to look through, and speakers that play
    crate(s,-8.4,9.7,2,3.6,2.4,5,0); crate(s,3.2,9.7,2,3.2,2.4,5,3); crate(s,9.7,-5.6,2,2.4,4.4,5,5,False); crate(s,9.7,1.4,2,2.4,4.4,5,2,False)
    speaker(s,9.4,9.4,2,3.4,3.4,15)
    s.shadows(); return s
LABEL=one_of('#F4664F','#FFE9B8')
LEVELS=(level1,level2,level3)
def picture(i,k=0,night=False):
    s=LEVELS[i](k); a=s.a; rgb=np.clip(s.rgb,0,255)
    if night:
        a=np.zeros_like(s.a)
        for n,m in s.shine.items(): a|=m&(s.id==n)&~s.line
        rgb=np.where((s.dark&~s.noshade)[...,None],rgb/np.array([.80,.72,.80]),rgb); rgb=np.clip(rgb*1.08+8,0,255)*a[...,None]
    return Image.fromarray(np.dstack([rgb,a*255]).astype('uint8'))
def props():
    """A record in its sleeve, as a cat holds it: 4 colours, in frames like those of the cats."""
    S=Image.new('RGBA',(24*4,20))
    for i,h in enumerate(('#F4664F','#3FBFB4','#FFD04A','#8558C4')):
        for x in range(8):
            for y in range(8):                          # the sleeve leans like everything on the island
                c=C(LINE) if x in (0,7) or y in (0,7) else C('#2A2436') if (x-3.5)**2+(y-3.5)**2<4 else tint(h,1.12 if y<3 else 1.)
                S.putpixel((24*i+15+x,7+y-x//2),(*[int(w) for w in c],255))
    return S
if __name__=='__main__':
    out=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/merge')
    os.makedirs(out+'/night',exist_ok=True); props().save(out+'/record_props.png')
    for i in range(3):
        for night in (False,True):
            f=[picture(i,k,night) for k in range(FRAMES)]; w,h=f[0].size; S=Image.new('RGBA',(w*FRAMES,h))
            for k,q in enumerate(f): S.paste(q,(w*k,0))
            S.save(f"{out}/{'night/' if night else ''}record_{i+1}.png")
