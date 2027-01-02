"""The Grand Summer Tournament on the summer land: a big stadium, two beach volleyball courts, a striped tent and juice
stands. Drawn with the solid renderer of the Desert Cat Empire. 25 x 25 tiles, u and v from -100 to 100, on a land of 32 x 32.
python3 arena.py OUT.png [show] draws a test picture without cats (film.py adds those)."""
import sys,os,math
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path+=[os.path.join(HERE,'..','desert_empire')]
import iso
SIZE=(1072,772,536,482); iso.W,iso.H,iso.CX,iso.CY=SIZE
import big,town
from town import *
W,H,CX,CY=SIZE
OUTL='#2B2A44'
STONE=P('#FFFDF4','#FFF3DE','#E4CFBE','#BFA39C','#8F7880'); AQUA=P('#B5F2EC','#5FD6D3','#2FAEBB','#1F7F99','#1D5A78'); CORAL=P('#FFB09A','#FF7C6B','#E4524F','#AE3446'); SUNNY=P('#FFF0A0','#FFD54A','#F4AC2C','#C47A22')
GRASSF=P('#8FDB62','#7ACB55','#5FB04A','#469040'); TRK=P('#F08A5C','#DF6F49','#C2553C','#9A3E33'); SANDP=P('#FFF0C2','#FBE0A2','#EFCB82','#D6A862'); PAVING=P('#FFF6E2','#F8E8CC','#E6CFAF','#C9AD90'); GREY=P('#F2F4F8','#CDD4DF','#98A2B4','#667088')
# --- the shape of the stadium: a ring round a field with round ends ---------------------------------------
CU,CV=-17.,-31.; KU,KV,RR=22.,8.,34.; DEEP=24.; ROWS=7; LOW,HIGH,FOOT=23.,60.,7.
QL=KV+(RR+12)*math.pi/2+KU; ROUND=4*QL; BAY=ROUND/24
def ring(u,v):
    """Distance from the edge of the track, outwards."""
    x,y=np.abs(u-CU)-KU,np.abs(v-CV)-KV; return np.hypot(np.maximum(x,0),np.maximum(y,0))+np.minimum(np.maximum(x,y),0)-RR
def arc(u,v):
    """Where along the ring, 0 to ROUND, clockwise from the right end."""
    a,b=u-CU,v-CV; x,y=np.abs(a),np.abs(b); q=np.where(y<=KV,y,np.where(x<=KU,KV+(RR+12)*math.pi/2+KU-x,KV+(RR+12)*np.arctan2(y-KV,np.maximum(x-KU,1e-6))))
    return np.where(b>=0,np.where(a>=0,q,2*QL-q),np.where(a<0,2*QL+q,4*QL-q))%ROUND
def at(s,d):
    """The place at s along the ring and d outwards, and the way out (nu, nv)."""
    s=s%ROUND; k=int(s//QL); q=s-k*QL; q=q if k%2==0 else QL-q; su=1 if k in(0,3) else -1; sv=1 if k<2 else -1
    if q<=KV: x,y,n=KU+RR+d,q,(1,0)
    elif q>=QL-KU: x,y,n=QL-q,KV+RR+d,(0,1)
    else: a=(q-KV)/(RR+12); n=(math.cos(a),math.sin(a)); x,y=KU+(RR+d)*n[0],KV+(RR+d)*n[1]
    return CU+su*x,CV+sv*y,su*n[0],sv*n[1]
def lift(u,v):
    """0 along the low front, 1 at the back."""
    q=(u-CU)/80.+(v-CV)/66.; k=np.clip((.12-q)/1.05,0,1); return k*k*(3-2*k)
def rim(u,v): return LOW+(HIGH-LOW)*lift(u,v)
def tread(u,v,d):
    i=np.clip(np.floor((d-.9)/3.),-1,ROWS-1)+1; return np.where(d>DEEP-2,rim(u,v)+3,FOOT+(rim(u,v)-FOOT)*i/ROWS)
def grad(u,v): e=.3; g=np.stack([ring(u+e,v)-ring(u-e,v),ring(u,v+e)-ring(u,v-e)],-1); return g/np.maximum(np.linalg.norm(g,axis=-1,keepdims=True),1e-9)
class Bowl(Field):
    """The stands: closed walls outside, steps inside."""
    def __init__(s,paint,top=None):
        s.top=top or tread; f=lambda u,v,z:np.where((lambda d:(d>=0)&(d<=DEEP))(ring(u,v)),z-s.top(u,v,ring(u,v)),9.)
        super().__init__(f,((CU-81,CV-67,0),(CU+81,CV+67,HIGH+4)),paint,.3)
    def normals(s,p,who):
        u,v,z=p; d=ring(u,v); g=grad(u,v); up=(z>s.top(u,v,d)-.9)&(d>.35)&(d<DEEP-.35); out=d>DEEP-1.2; n=np.stack([np.where(up,0,np.where(out,1,-1)*g[...,0]),np.where(up,0,np.where(out,1,-1)*g[...,1]),np.where(up,1.,0.)],-1); return n
def skin(n,pal): return pick(np.clip(sum((light(n)<k).astype(int) for k in (.62,.38,.05,-.25)),0,len(pal)-1),pal)
SECT=[CORAL,SUNNY,AQUA]
def stands(c):
    d=ring(c.u,c.v); s=arc(c.u,c.v); up=c.n[:,2]>.8; out=(d>DEEP-1.2)&~up; b=np.floor(s/BAY).astype(int); x=s-b*BAY
    o=np.zeros((len(d),3)); pal=np.array([[p[0]*.35+p[1]*.65,p[1],p[2]] for p in SECT])[b%3]
    o=np.where(up[:,None],pal[:,0],np.where((light(c.n)>.2)[:,None],pal[:,1],pal[:,2]))
    m=(s%2.1<.35)&up; o[m]*=.90
    ais=(x<2.3); o[ais]=np.where(up[:,None],STONE[1],np.where((light(c.n)>.2)[:,None],STONE[2],STONE[3]))[ais]
    edge=(d<1.0)|(d>DEEP-2.1); o[edge]=np.where(up[:,None],STONE[0],skin(c.n,STONE))[edge]
    # boards with coloured waves round the track
    m=(d<.6)&~up&(c.z>1)&(c.z<FOOT-1.2); k=np.floor(s/17).astype(int)%4; q=pick(k,[AQUA[2],CORAL[1],SUNNY[1],C('#4A7DE0')]); o[m]=q[m]; w=m&(np.abs(c.z-3.2-1.1*np.sin(s*.75))<.7); o[w]=C('#FFFFFF')
    # the outside: pillars, arches with glass and a band of waves
    if out.any():
        h=rim(c.u,c.v)+3; bay=BAY/2; y=(s%bay)-bay/2; a=np.abs(y); z=c.z; w=skin(c.n,STONE); g=w.copy(); R=np.clip(c.n[:,0]-c.n[:,1],-1,1)
        m=z<4.2; g[m]=skin(c.n,[AQUA[1],AQUA[2],AQUA[3],AQUA[3]])[m]; m=(z>=4.2)&(z<5.2); g[m]=STONE[0]
        for lo in (5.8,24.,41.):
            hi=lo+12.5; ok=h-7.2>hi; top=hi-(a/2.7)**2*3.6; inn=ok&(a<2.7)&(z>lo)&(z<top); fr=ok&(a<3.5)&(z>lo-1.5)&(z<top+2.2)&~inn; g[fr]=(w*.5+C('#FFFFFF')*.5)[fr]
            gl=np.where((z-lo>6)[:,None],PANE[0],PANE[1]); gl=np.where((R>.1)[:,None],gl*.82,gl); g[inn]=gl[inn]; m=inn&((a<.3)|(np.abs(z-lo-6)<.5)); g[m]=STONE[1]
        m=a>bay/2-.95; g[m]=(w*.55+C('#FFFFFF')*.45)[m]; m=(a>bay/2-1.25)&(a<bay/2-.95); g[m]*=.85
        m=(z>h-6.5)&(z<h-1.5); cb=skin(c.n,[CORAL[1],CORAL[1]*.6+CORAL[2]*.4,CORAL[2],CORAL[3]]); g[m]=cb[m]; m=m&(np.abs(z-h+4+1.2*np.sin(s*.72))<.75); g[m]=C('#FFF6DC')
        m=(np.abs(z-h+7)<.55); g[m]*=.84; o[out]=g[out]
    return o
# --- the roof over the high stands ---------------------------------------------------------------------
def rooff(u,v):
    k=lift(u,v); q=np.clip((k-.30)/.35,0,1); q=q*q*(3-2*q); return q
def roof(sc):
    top=lambda u,v,d:rim(u,v)+3+15*rooff(u,v)+(DEEP-d)*.42*rooff(u,v)
    inn=lambda u,v:DEEP+1-16.5*rooff(u,v)
    def f(u,v,z):
        d=ring(u,v); t=top(u,v,d); q=rooff(u,v); sh=np.maximum(np.maximum(z-t,t-2.4-z),np.maximum(inn(u,v)-d,d-DEEP-1.)); wall=np.maximum(np.maximum(DEEP-1.8-d,d-DEEP),z-t+1); return np.where(q>.02,np.minimum(sh,wall),9.)
    def pt(c):
        d=ring(c.u,c.v); s=arc(c.u,c.v); t=top(c.u,c.v,d); up=c.n[:,2]>.45; b=(np.floor(s/(BAY/2)).astype(int))%2==0; x=(s%(BAY/2))
        o=np.where(up[:,None],np.where(b[:,None],C('#FFFFFF'),AQUA[0]*.35+AQUA[1]*.65),skin(c.n,STONE)); m=up&(x<.5); o[m]*=.86; e=(d<inn(c.u,c.v)+1.3); o[e]=np.where(b[:,None],CORAL[1],C('#FFF6DC'))[e]; l=(d<inn(c.u,c.v)+.5)&(s%4.26<1.5)&LIT; o[l]=C('#FFF3B0')
        m=~up&~e&(d>DEEP-.5)&(c.z<t-3); o[m]=skin(c.n,[STONE[0],STONE[1],STONE[2],STONE[3]])[m]; return o
    sc.add([Field(f,((CU-82,CV-68,20),(CU+82,CV+68,HIGH+30)),pt,.3)],OUTL)
# --- the ground ----------------------------------------------------------------------------------------
COURTS=((-95,48,-37,92),(67,-90,97,-34)); SHOW='football'; LIT=False
GL=lambda: .6 if LIT else 0.           # what shines in the dark is drawn a touch brighter, so that film.py can find it
def land(sc):
    t=Image.open(big.A+'land_summer.png').convert('RGBA'); im=Image.new('RGBA',(W,H)); r=np.random.RandomState(4)
    for s in range(63):
        for i in range(32):
            j=s-i
            if 0<=j<32: f=(i+j)%2+(2 if r.rand()<.06 else 0); im.alpha_composite(t.crop((f*32,0,f*32+32,28)),(CX+16*(i-j)-16,CY-256+8*(i+j)))
    a=np.asarray(im).astype(float); sc.rgb[:]=a[...,:3]; sc.a[:]=a[...,3]>128; sc.t[sc.a]=0
    u,v,_=sc.o; m=(abs(u)<=128)&(abs(v)<=128); sc.noshade[sc.a&~m]=True; sc.t[sc.a&~m]=-60
BEDS=((-98,40,-86,46),(-4,86,2,97),(44,40,64,50),(68,-28,80,-20),(86,34,98,46),(46,88,60,97))
def sandy(U,V,rect,g,lines=True):
    u0,v0,u1,v1=rect; e=np.minimum(np.minimum(U-u0,u1-U),np.minimum(V-v0,v1-V)); ins=e>0
    n=smooth(U/5,V/5,7)*.6+smooth(U/2,V/2,3)*.4; q=pick(np.digitize(n,[.34,.66]),[SANDP[0],SANDP[1],SANDP[1]*.5+SANDP[2]*.5]); p=noise(U*1.2,V*1.2,9); q[p>.975]=SANDP[2]; q[p<.02]=C('#FFFFFF')
    g[ins]=q[ins]; m=(e>0)&(e<1.5); g[m]=AQUA[2]; m=(e>.5)&(e<1.0); g[m]=AQUA[1]
    if not lines: return
    cu,cv=(u0+u1)/2,(v0+v1)/2; a,b=court(rect); m=(np.abs(np.abs(U-cu)-a)<.42)&(np.abs(V-cv)<b+.4)|(np.abs(np.abs(V-cv)-b)<.42)&(np.abs(U-cu)<a+.4); g[m&ins]=C('#3F7FD8')
def court(r): a,b=(r[2]-r[0])/2,(r[3]-r[1])/2; return (a-7,b-9) if a>b else (b and a-4,b-7)
def ground(sc,finished=True):
    u,v,_=sc.o; m=(abs(u)<100)&(abs(v)<100)&(sc.t==0); U,V=u[m],v[m]; d=ring(U,V)
    # a promenade of pale slabs, in two tones
    row=np.floor(V/5); a=U+3.5*(row%2); q=noise(np.floor(a/7),row,11); g=pick(np.digitize(q,[.2,.8]),[PAVING[1]*.6+PAVING[2]*.4,PAVING[1],PAVING[0]]); g[((a%7)<.5)|((V%5)<.5)]=PAVING[2]
    e=np.maximum(abs(U),abs(V)); g[e>98.6]=PAVING[3]; k=(e>96.8)&(e<=98.6); g[k]=np.where((np.floor((U+V)[k]/4)%2==0)[:,None],CORAL[1],C('#FFF6E2'))
    k=(d>DEEP)&(d<DEEP+4.5); g[k]=np.where((np.floor(arc(U,V)[k]/4.26)%2==0)[:,None],AQUA[0],PAVING[0]); k=(d>DEEP+4.5)&(d<DEEP+5.2); g[k]=AQUA[2]
    # the red carpet of tiles to the gate, with suns
    k=(np.abs(U-CU)<9)&(V>35)&(V<96.8); g[k]=np.where(((np.floor(U[k]/3)+np.floor(V[k]/3))%2==0)[:,None],SUNNY[0]*.8+SUNNY[1]*.2,C('#FFF9EA')); k=(np.abs(np.abs(U-CU)-9)<.8)&(V>35)&(V<96.8); g[k]=CORAL[1]
    for r in COURTS: sandy(U,V,r,g)
    for u0,v0,u1,v1 in BEDS:
        e=np.minimum(np.minimum(U-u0,u1-U),np.minimum(V-v0,v1-V)); n=smooth(U/2.5,V/2.5,5); k=e>0; g[k]=pick(np.digitize(n,[.4,.66]),[GREEN[2],GREEN[1],GREEN[0]])[k]; k=(e>0)&(e<1); g[k]=STONE[2]
    pitch(U,V,d,g); sc.rgb[m]=g
def pitch(U,V,d,g):
    k=(d<=0); g[k]=pick(np.digitize(noise(U*1.1,V*1.1,3),[.06,.95]),[TRK[2]*.4+TRK[1]*.6,TRK[1],TRK[0]])[k]; x=(-d)%2.75; m=(d>-11.3)&(d<=.0)&(x<.42); g[m]=C('#FFE9DC'); m=(d>-11)&(d<0)&(np.abs(U-CU-14)<.6)&(V>CV); g[m]=C('#FFFFFF')
    f=d<-11.2; st=np.floor((U-CU+60)/8)%2==0; q=np.where(st[:,None],GRASSF[0],GRASSF[1]); p=noise(U*1.3,V*1.3,6); q[p>.97]=GRASSF[2]; g[f]=q[f]; m=(d<-11.2)&(d>-12); g[m]=GRASSF[3]
    a,b=U-CU,V-CV; w=C('#F6FFF0'); L=lambda m:g.__setitem__(m&f,w); A,B=36,23
    if SHOW=='football':
        L((np.abs(np.abs(a)-A)<.45)&(np.abs(b)<B+.4)); L((np.abs(np.abs(b)-B)<.45)&(np.abs(a)<A+.4)); L((np.abs(a)<.45)&(np.abs(b)<B)); L(np.abs(np.hypot(a,b)-7)<.45); L(np.hypot(a,b)<.9)
        L((np.abs(np.abs(a)-A+9)<.45)&(np.abs(b)<11)); L((np.abs(np.abs(b)-11)<.45)&(np.abs(a)>A-9)&(np.abs(a)<A))
    if SHOW=='athletics':
        m=(np.abs(b-15)<3)&(a>-4)&(a<27); g[m]=TRK[1]; m=(np.abs(b-15)<4.2)&(a>6)&(a<28); g[m]=STONE[1]; m=(np.abs(b-15)<3.4)&(a>7)&(a<27); g[m]=SANDP[1]; m=m&(noise(U*1.2,V*1.2,9)>.9); g[m]=SANDP[2]; m=(np.abs(b-15)<1.9)&(a>-32)&(a<=6); g[m]=TRK[1]; m=(np.abs(a-4.6)<.6)&(np.abs(b-15)<1.9); g[m]=w
        m=(np.hypot(a+6,(b+6))<12)&(a<-4)&(b>-9)&(b<4); g[m]=TRK[1]
    if SHOW=='games':
        m=np.abs(np.hypot(a/1.5,b-6)-17)<.5; L(m); L((np.abs(a)<.5)&(np.abs(b-6)<5)); L((np.abs(np.abs(a)-6)<.4)&(np.abs(b-6)<4))
    if SHOW=='ceremony':
        m=(np.abs(a)<3.6)&(b>-9)&(b<25); g[m]=CORAL[2]; m=(np.abs(np.abs(a)-3.2)<.4)&(b>-9)&(b<25); g[m]=SUNNY[1]
        r=np.hypot(a,b-3); L(np.abs(r-20)<.5)
# --- things on the field --------------------------------------------------------------------------------
class Open(Solid): cast=False
def sheet(b,paint): p=box(*b,paint); q=Open.__new__(Open); q.__dict__=p.__dict__; return q
WP=lambda:flat(C('#FFFFFF'),STONE[1],STONE[2])
def goal(sc,s):
    u=CU+s*36; w=round_([C('#FFFFFF'),C('#FFFFFF'),STONE[2],STONE[3]]); net=lambda c:np.where((((np.where(c.face==2,c.v,c.u)+np.where(c.face==0,c.v*0,0))%1.2<.4)|(np.where(c.face==0,c.v*2,c.z)%2.4<.8))[:,None],C('#FFFFFF'),C('#A9CDB4'))
    a,b=sorted((u,u+s*4)); sc.add([box(a,CV-5.5,0,b,CV+5.5,13,net)],OUTL,outline=False); sc.add([rod((u,CV-5.5,0),(u,CV-5.5,13.5),.5,w),rod((u,CV+5.5,0),(u,CV+5.5,13.5),.5,w),rod((u,CV-5.5,13.5),(u,CV+5.5,13.5),.5,w)],OUTL)
HURD=[s%ROUND for c in (QL,3*QL) for s in (c-16,c,c+16)]
def hurdle(sc,s):
    for l in range(4):
        u,v,_,_=at(s,-1.5-2.75*l); sc.add([slab(u,v-.9,0,.5,.5,6,WP()),slab(u,v+.9,0,.5,.5,6,WP()),slab(u,v,5,.7,2.5,2,lambda c:np.where((np.abs(c.v-v)<.5)[:,None],C('#FFFFFF'),pick(c.face,[CORAL[1],CORAL[1],CORAL[2]])))],OUTL)
def mat(sc,u,v,ex,ey,h,p): sc.add([slab(u,v,0,ex,ey,h,lambda c:np.where(((c.face>0)&(np.abs(c.z-h*.5)<.8))[:,None],C('#FFFFFF'),pick(c.face,p[:3])))],OUTL)
def drum_(sc,u,v,r,h,side,top): 
    def f(c): o=skin(c.n,side); t=c.n[:,2]>.8; q=np.hypot(c.u-u,c.v-v); o[t]=np.where((q<r-1.6)[:,None],top,side[0])[t]; return o
    sc.add([lathe(u,v,0,h,lambda k:r+0*k,f)],OUTL)
JUMPER=(CU-6,CV-8); LIFTERS=(CU+18,CV-12); TRAMP=((CU-24,CV-13),(CU,CV-15),(CU+24,CV-13)); PODIUM=(CU,CV-10)
def props(sc):
    if SHOW=='football': goal(sc,-1); goal(sc,1)
    if SHOW=='athletics':
        for s in HURD: hurdle(sc,s)
        u,v=JUMPER; mat(sc,u-7,v-7,11,9,5,AQUA[1:]); sc.add([slab(u-7-6.5,v-1.6,0,1,1,17,WP()),slab(u-7+6.5,v-1.6,0,1,1,17,WP()),rod((u-13.5,v-1.6,12.5),(u-.5,v-1.6,12.5),.45,lambda c:np.where((c.u%3<1.5)[:,None],CORAL[1],C('#FFFFFF')))],OUTL)
        u,v=LIFTERS; sc.add([slab(u,v,0,20,10,2.5,lambda c:np.where(((c.face==0)&(np.abs(np.abs(c.u-u)-8.6)<.4))[:,None],CORAL[1],pick(c.face,[WOOD[0]*.5+CREAM*.5,WOOD[0],WOOD[1]])))],OUTL)
    if SHOW=='games':
        for i,(u,v) in enumerate(TRAMP): drum_(sc,u,v,5.6,5,[SECT[i][0],SECT[i][1],SECT[i][2],SECT[i][3]],C('#39415E'))
    if SHOW=='ceremony':
        u,v=PODIUM; 
        def st(n,x,h,p):
            num=[[" # ","## "," # "," # ","###"],["## ","  #"," # ","#  ","###"],["## ","  #"," # ","  #","## "]][n]
            def f(c):
                o=pick(c.face,[STONE[0],p[1],p[2]]); gx=np.floor((c.u-x)*2/1.3+1.5).astype(int); gy=np.floor(2.5-(c.z-h*.55)/1.3).astype(int); ok=(c.face==1)&(gx>=0)&(gx<3)&(gy>=0)&(gy<5); hit=np.array([[q=='#' for q in r] for r in num])[np.clip(gy,0,4),np.clip(gx,0,2)]; o[ok&hit]=C('#FFFFFF'); return o
            return slab(x,v,2.5,7.6,7,h,f)
        sc.add([slab(u,v+1,0,34,15,2.5,flat(C('#FFF6DC'),SUNNY[1],SUNNY[2])),st(1,u-7.6,10,GREY),st(0,u,16,SUNNY),st(2,u+7.6,7,TERRA)],OUTL)
        for s in (-1,1): flagpole(sc,u+s*20,v-3,0,40,CORAL if s<0 else AQUA)
def flagpole(sc,u,v,z,h,p,L=7):
    w=round_([C('#FFFFFF'),STONE[1],STONE[2],STONE[3]]); k=h*.16+4
    def fl(c): x=c.u-u; return np.where((np.abs(c.z-z-h+k/2)<k*.17)[:,None],C('#FFFFFF'),pick(np.where(np.sin(x*1.1)>.0,0,1),[p[1],p[1]*.7+p[2]*.3]))
    sc.add([rod((u,v,z),(u,v,z+h),.45,w),ball(u,v,z+h+.8,.8,round_([*GOLD])),Field(lambda a,b,c:np.maximum(np.maximum(np.abs(b-v-.7*np.sin((a-u)*1.0))-.35,np.maximum(u-a,a-u-L)),np.maximum(c-z-h+.4,z+h-k-c)),((u,v-1.2,z+h-k),(u+L,v+1.2,z+h)),fl)],OUTL)
# --- round the stadium ---------------------------------------------------------------------------------
CUP=["y.yyyyy.y","yyyywyyyy","y.yywyy.y",".yyywyyy.","..yyyyy..","...yyy...","....y....","..yyyyy..","..ooooo.."]
BALLI=["..wwwww..",".wwkkkww.","wwwkkkwww","kwwwkwwwk","kkwwwwwkk","kwwwwwwwk",".wwkwkww.","..kkwkk.."]
RUN=["....ww.","....ww.",".wwww..","w.ww.w.","..www..",".w..w..","w...w.."]
ROPE=["w.....w","ww...ww","wwwwwww","wwwwwww","ww...ww","w.....w"]
def board(sc):
    """The big screen over the far stands; it shows what is being played."""
    u0,u1,v,z0=CU-22,CU+22,CV-64,HIGH+14; g=round_([*GREY]); rows,cols={'football':(BALLI,{'w':'#FFFFFF','k':'#2B2A44'}),'athletics':(RUN,{'w':'#FFE27A'}),'games':(ROPE,{'w':'#FFE27A'}),'ceremony':(CUP,{'y':'#FFD54A','w':'#FFF6C8','o':'#C47A22'})}[SHOW]
    pic=icon(rows,cols,3.,C('#274A9E'),C('#274A9E')); DG=[[7,5,5,5,7],[2,6,2,2,7],[7,1,7,4,7],[7,1,3,1,7]]; zc=z0+20
    def f(c):
        o=pick(c.face,[GREY[0],GREY[3],GREY[3]*.8]); x=c.u-CU; k=c.z-zc; s=(c.face==1)&(np.abs(x)<20)&(np.abs(k)<15); o[s]=C('#274A9E'); m=s&(np.abs(k)<14)&(np.abs(x)<19)&((np.floor((x+k*.5)/4)%2)==0); o[m]=C('#2F58B4')
        p=pic(x,k-.5,c.face==2); m=s&(np.abs(x)<9)&(np.abs(p-C('#274A9E')).sum(1)>1)&(SHOW!='football'); o[m]=p[m]
        if SHOW=='football':
            X,Y=x*2,k-.5; q=np.hypot(X,Y); m=s&(q<11.5); o[m]=C('#FFFFFF'); ink=q<4.1
            for i in range(5): a=math.pi/2+i*math.tau/5; ca,sa=math.cos(a),math.sin(a); ink=ink|(np.hypot(X-11.2*ca,Y-11.2*sa)<3.7)|((np.abs(X*sa-Y*ca)<.55)&(X*ca+Y*sa>0))
            o[m&ink]=C('#2B2A44')
        if SHOW!='ceremony':
            for sx,n,p_ in ((-1,2,CORAL),(1,1,AQUA)):
                m=s&(np.abs(x-sx*14)<4.4)&(np.abs(k)<10.5); o[m]=p_[2]; gx=np.floor((x-sx*14)*2/2.6+1.5).astype(int); gy=np.floor(2.5-k/2.9).astype(int); ok=m&(gx>=0)&(gx<3)&(gy>=0)&(gy<5); hit=(np.array(DG[n])[np.clip(gy,0,4)]>>(2-np.clip(gx,0,2)))&1; o[ok&(hit>0)]=C('#FFFFFF')
        else:
            for sx in (-1,1): m=s&(np.abs(np.abs(x-sx*14)+np.abs(k)/2.45-3.2)<1.0); o[m]=SUNNY[1]
        o[s]+=GL(); return o
    sc.add([box(u0+5,v-1,HIGH-10,u0+9,v+1.5,z0+2,g),box(u1-9,v-1,HIGH-10,u1-5,v+1.5,z0+2,g),box(u0,v-1.5,z0,u1,v+2,z0+40,f),box(u0-1,v-2,z0+40,u1+1,v+2.6,z0+42.5,flat(CORAL[0],CORAL[1],CORAL[2]))],OUTL)
    for s in (-1,1): flagpole(sc,CU+s*20,v,z0+42,20,SUNNY if s>0 else AQUA,6)
MASTS=((-95,37,150,1),(61,-95,150,2)); LAMPS=[]
def mast(sc,u,v,h,face):
    """A light mast: a lattice you can't look through and a panel of lamps."""
    def m_(c): al=np.where(c.face==1,c.u-u,c.v-v); o=pick(c.face,[GREY[0],GREY[0],GREY[1]]); k=c.z%10; m=np.abs(np.abs(al)*3.2-np.abs(k-5))<.9; o[m]=GREY[2]; m=k<1; o[m]=GREY[2]; return o
    def lamp_(c):
        al=np.where(c.face==1,c.u-u,c.v-v); k=c.z-h; o=pick(c.face,[GREY[1],GREY[3],GREY[3]*.85]); x=(al%3.6)-1.8; y=(k%8.5)-4.2; m=(c.face>0)&((x/1.35)**2+(y/3.1)**2<1); o[m]=C('#FFFBE0')+GL(); return o
    sc.add([slab(u,v,0,7,7,5,flat(STONE[0],STONE[1],STONE[2])),frustum(u,v,5,2.4,2.4,1.4,1.4,h-5,m_),box(u-9,v-1.3,h,u+9,v+1.3,h+25.5,lamp_) if face==1 else box(u-1.3,v-9,h,u+1.3,v+9,h+25.5,lamp_)],OUTL); LAMPS.append((u,v,h+12))
def cup(sc,u,v,z,k=1.):
    """A gold cup with two handles."""
    g=round_([*GOLD]); H_=25*k; R=lambda q:k*np.where(q<3,4.,np.where(q<8,1.3+.0*q,np.where(q<22.5,1.3+4.1*np.sin(np.clip((q-8)/12,0,1)*math.pi/2)**.8,6.2)))
    def f(c): o=g(c); q=np.hypot(c.u-u,c.v-v); t=(c.n[:,2]>.8)&(c.z>z+H_); o[t&(q<5.1*k)]=GOLD[3]; m=(np.abs(c.z-z-3*k-15*k)<2.2*k)&~t; o[m]=pick(np.where(light(c.n)[m]>.3,0,1),[CORAL[1],CORAL[2]]); return o
    p=[slab(u,v,z,10*k,10*k,3*k,flat(WOOD[1],WOOD[2],WOOD[3])),lathe(u,v,z+3*k,H_,lambda q:R(q/k),f)]
    for s in (-1,1): w=lambda a,h:(u+s*a*k*.72,v-s*a*k*.72,z+h*k); p+=[rod(w(5,24),w(9.4,23),.8*k,g),rod(w(9.4,23),w(8.6,15),.8*k,g),rod(w(8.6,15),w(4,12),.8*k,g)]
    sc.add(p,'#6E4010')
def gate(sc):
    b=(CU-17,30,0,CU+17,41,36); t=icon(CUP,{'y':'#FFD54A','w':'#FFF6C8','o':'#C47A22'},1.35,C('#2F78C4'),C('#23528E'))
    f=[(1,17,13,0,23,'open',CORAL),(1,4.8,4.4,4,20,'win',AQUA),(1,29.2,4.4,4,20,'win',AQUA),(2,5.5,4,8,22,'win',AQUA)]
    sc.add([box(*b,wall(STONE,b,f,band=CORAL,base=AQUA[1:],brick=False)),box(CU-18,29,36,CU+18,42,39,flat(C('#FFFFFF'),STONE[1],STONE[2])),box(CU-10,41,25.5,CU+10,42.4,34.5,lambda c:np.where((c.face==1)[:,None],pick(np.where(np.abs((c.u-CU)%5-2.5)+np.abs(c.z-30)/2.45<1.3,1,0),[C('#2F78C4'),SUNNY[1]]),C('#23528E')))],OUTL)
    for s in (-1,1): sc.add([lathe(CU+s*17,39,0,46,lambda k:np.where(k>41,4.6,3.8),lambda c:np.where(((c.z>41)|(np.floor((c.z+np.arctan2(c.u-CU-s*17,c.v-39)*4)/6)%2==0))[:,None],skin(c.n,[C('#FFFFFF'),STONE[1],STONE[2],STONE[3]]),skin(c.n,CORAL))),ball(CU+s*17,39,50,2.6,round_([*GOLD]))],OUTL)
    cup(sc,CU,36,39,.95)
def torch(sc):
    u,v=-84,-84; w=lambda c:skin(c.n,STONE); sc.add([lathe(u,v,0,112,lambda k:6.2-k*.025,lambda c:np.where((np.floor(c.z/14)%2==0)[:,None],w(c),skin(c.n,AQUA))),lathe(u,v,112,10,lambda k:3.4+4.4*np.sqrt(k/10),round_([*GOLD]))],OUTL)
FLAME=(-84,-84,120)
# --- the courts, the tent, the stands ------------------------------------------------------------------
def net(sc,r):
    u0,v0,u1,v1=r; cu,cv=(u0+u1)/2,(v0+v1)/2; long_u=(u1-u0)>(v1-v0); a=(v1-v0 if long_u else u1-u0)/2-4
    w=lambda c:np.where((np.floor(c.z/4)%2==0)[:,None],pick(c.face,[CORAL[1],CORAL[1],CORAL[2]]),C('#FFFFFF')*np.where(c.face==2,.86,1)[:,None])
    def n(c):
        al=c.v if long_u else c.u; o=np.tile(C('#FFFFFF'),(len(al),1)); hole=(c.z>10.4)&(c.z<19)&~(((al%1.6)<.5)|((c.z%3.1)<1)); o[hole]=-1; m=c.z>=19; o[m]=SUNNY[1]; return o
    P2=[slab(cu,cv+s*a,0,1.3,1.3,23,w) if long_u else slab(cu+s*a,cv,0,1.3,1.3,23,w) for s in (-1,1)]
    sc.add([sheet((cu-.15,cv-a,9.5,cu+.15,cv+a,21) if long_u else (cu-a,cv-.15,9.5,cu+a,cv+.15,21),n)],OUTL,outline=False); sc.add(P2,OUTL)
def bleacher(sc,u0,u1,v0):
    p=[box(u0,v0+i*2.6,0,u1,v0+2.6+i*2.6,15-5*i,lambda c,i=i:np.where(((c.face==0)&(((c.u-u0)%4.4)<.5))[:,None],WOOD[1],pick(c.face,[WOOD[0]*.5+CREAM*.5,WOOD[0],WOOD[1]]))) for i in range(3)]; sc.add(p,OUTL)
def highchair(sc,u,v):
    w=flat(C('#FFFFFF'),STONE[1],STONE[2]); sc.add([slab(u+a,v+b,0,.8,.8,16,w) for a in (-1.8,1.8) for b in (-1.8,1.8)]+[slab(u,v,15,5.2,5.2,2,flat(CORAL[0],CORAL[1],CORAL[2])),box(u-2.6,v-2.6,17,u+2.6,v-1.8,25,w)],OUTL)
def towel(sc,u,v,p,along=True):
    a,b=(8,3.6) if along else (3.6,8); sc.add([slab(u,v,0,a,b,.8,stripes([p[1],p[1],p[2]],[C('#FFFFFF')]*2+[STONE[2]],1.6,'u' if along else 'v'))],OUTL,outline=False)
TENT=(8,50,44,80)
def bigtent(sc):
    u0,v0,u1,v1=TENT; h=23; cu,cv=(u0+u1)/2,(v0+v1)/2; hu,hv=(u1-u0)/2+2.5,(v1-v0)/2+2.5
    col=lambda c,al,w=3.6:(np.floor((al)/w)%2==0)
    def wl(c):
        al=np.where(c.face==1,c.u-cu+1.8,c.v-cv); o=np.where(col(c,al)[:,None],pick(c.face,[CORAL[1],CORAL[1],CORAL[2]]),pick(c.face,[WC[0],WC[1],WC[2]])); m=c.z<1.8; o[m]=pick(c.face,[AQUA[1],AQUA[2],AQUA[3]])[m]
        x=np.abs(c.u-cu); F=c.face==1; top=19-(x/6.2)**2*5; m=F&(x<6.2)&(c.z<top); o[m]=C('#4A2338') if not LIT else C('#FFC35C'); m2=m&(x<5.6)&(c.z<top-2); o[m2]=C('#35182C') if not LIT else C('#FFDD86'); m=F&(x<6.2)&(c.z<top)&(x>2.2+np.abs(c.z-7)*.28); o[m]=pick(((x*1.6).astype(int))%2,[SUNNY[1],SUNNY[2]])[m]; m=F&(np.abs(c.z-7)<.9)&(x<6.2)&(x>2.0); o[m]=CORAL[2]; m=F&(x<7.2)&(c.z<21-(x/7.2)**2*5)&~((x<6.2)&(c.z<top)); o[m]=SUNNY[1]
        for a in (-13,13): m=F&(np.abs(c.u-cu-a)<2.6)&(np.abs(c.z-12)<4); o[m]=STONE[0]; m=F&(np.abs(c.u-cu-a)<2.0)&(np.abs(c.z-12)<3); o[m]=PANE[1]
        return o
    def rz(u,v):
        q=0
        for p in (-9.,9.): m=np.maximum(np.abs(u-cu-p)/np.where((u-cu-p)*p>0,hu-9,hu+9),np.abs(v-cv)/hv); q=np.maximum(q,np.clip(1-m,0,1)**1.45)
        return h+38*q
    f=lambda u,v,z:np.maximum(np.maximum(z-rz(u,v),h-2.5-z),np.maximum(np.abs(u-cu)-hu,np.abs(v-cv)-hv))
    def rf(c):
        x,y=c.u-cu,c.v-cv; side=np.where(c.n[:,2]>.995,1,np.where(np.abs(c.n[:,1])>np.abs(c.n[:,0]),1,2)); frac=np.where(side==1,x,y); i=np.where(light(c.n)>.62,0,np.where(light(c.n)>.28,1,2)); o=np.where(col(c,np.where(side==1,x+1.8,y))[:,None],pick(i,[CORAL[1]*.8+CORAL[0]*.2,CORAL[1],CORAL[2]]),pick(i,[C('#FFFFFF'),WC[1],WC[2]]))
        m=c.z<h+1.2; al=np.where(c.face==1,c.u,c.v); o[m]=np.where((np.floor(al/2)%2==0)[:,None],SUNNY[1],SUNNY[2] if 0 else C('#FFFFFF'))[m]; return o
    sc.add([box(u0,v0,0,u1,v1,h,wl)],OUTL); sc.add([Field(f,((cu-hu,cv-hv,h-2.5),(cu+hu,cv+hv,h+39)),rf,.3)],OUTL)
    for p,c in ((-9,AQUA),(9,SUNNY)): flagpole(sc,cu+p,cv,h+35,14,c,6)
STALLS=((50,59.5,'orange'),(64.5,74,'melon'),(79,88.5,'pine'))
def fruit(sc,k,u,v,z):
    if k=='orange':
        o=round_(P('#FFD08A','#FFA63A','#F08020','#B85A1A')); sc.add([ball(u,v,z+9,4.,o),rod((u,v,z+18),(u+.6,v,z+22),.5,flat(GREEN[3],GREEN[3],GREEN[4])),ball(u+2,v,z+20.5,1.6,round_([*GREEN[1:]]),1.8),rod((u+1.2,v+2.5,z+14),(u+4,v+4,z+27),.45,lambda c:np.where((np.floor(c.z/2)%2==0)[:,None],CORAL[1],C('#FFFFFF')))],OUTL)
    if k=='melon':                                              # a thick slice that stands on its skin
        f=lambda a,b,c:np.maximum(np.maximum(np.hypot(a-u,(c-z-14)/ZK)-6.6,np.abs(b-v)-1.7),c-z-14)
        def pt(c): q=np.hypot(c.u-u,(c.z-z-14)/ZK); i=np.where(c.n[:,2]>.6,0,np.where(c.n[:,1]>.5,1,2)); o=pick(i,[CORAL[0],CORAL[1],CORAL[2]]); m=q>4.9; o[m]=C('#F2FFE0'); m=q>5.6; o[m]=pick(i,[GREEN[1],GREEN[2],GREEN[3]])[m]; m=(q<4.5)&(((c.u-u+10)%2.4)<.7)&(((c.z-z+.0)%5.5)<2.2); o[m]=C('#3A2230'); return o
        sc.add([Field(f,((u-6.7,v-1.8,z-3),(u+6.7,v+1.8,z+14.2)),pt)],OUTL)
    if k=='pine':
        g=round_(P('#FFE27A','#FFC23A','#E8962A','#A8641A')); 
        def pt(c): o=g(c); a=np.arctan2(c.u-u,c.v-v)*4.5; m=(((a+c.z/2.2)%2.6)<.6)|(((a-c.z/2.2)%2.6)<.6); o[m]*=.82; return o
        sc.add([ball(u,v,z+8,3.6,pt,9)]+[rod((u,v,z+15),(u+a,v+b,z+27-abs(a)*2),.8,round_([*GREEN[1:]]),.15) for a,b in ((0,0),(-2.4,1),(2.4,-1),(-1.2,2),(1.4,2),(3.4,1),(-3.2,-1))],OUTL)
def juice(sc):
    for i,(u0,u1,k) in enumerate(STALLS):
        p=[SUNNY,GREEN[1:],AQUA[1:]][i]; stall(sc,u0,u1,57,66,p,goods(*[('#FFA63A','#FFD54A','#FF7C6B'),('#FF7C6B','#86CE5A','#FFB0C4'),('#FFD54A','#8FE0CC','#FF9A4A')][i]),(4,0,2)[i],peak=9); fruit(sc,k,(u0+u1)/2,61.5,32)
def cabin(sc,v,p):
    """A beach hut to change in."""
    u0,u1=70,80; b=(u0,v,0,u1,v+8.4,20)
    def f(c): al=np.where(c.face==1,c.u,c.v-v); o=np.where((np.floor(al/1.4)%2==0)[:,None],pick(c.face,[p[1],p[1],p[2]]),pick(c.face,[WC[0],WC[1],WC[2]])); x=np.abs(c.v-v-4.2); m=(c.face==2)&(x<2)&(c.z<15); o[m]=p[3]*.5+p[2]*.5; m=(c.face==2)&(x>=2)&(x<2.7)&(c.z<16.5)|(c.face==2)&(x<2.7)&(c.z>=15)&(c.z<16.5); o[m]=C('#FFFFFF'); m=(c.face==2)&(np.abs(c.v-v-5.3)<.4)&(np.abs(c.z-7)<1); o[m]=GOLD[0]; return o
    def r(c): i=np.where(c.n[:,1]>.1,0,1); return np.where((c.face==2)[:,None],np.where((np.floor((c.v-v)/1.4)%2==0)[:,None],p[2],WC[2]),pick(i,[p[1],p[2]]))
    sc.add([box(*b,f),gable(u0-1,v-1.2,20,u1+1.4,v+9.6,11,True,r)],OUTL)
def flowers(sc,u,v,s):
    r=np.random.RandomState(s)
    for i in range(3):
        a,b=u+r.uniform(-2.5,2.5),v+r.uniform(-1.6,1.6); p=[PINK,SUNNY,CORAL,[C('#FFFFFF'),C('#FFFFFF'),STONE[2],STONE[3]]][(i+s)%4]
        sc.add([ball(a,b,2.5,1.9,round_([*GREEN[1:]]),4)]+[ball(a+x,b+y,5.6+z,.75,round_([*p]),1.7) for x,y,z in ((-.9,.6,0),(.8,.8,-.6),(.2,-.6,1.2))],'#1F5A34')
def lantern(sc,u,v): 
    w=flat(C('#FFFFFF'),STONE[1],STONE[2]); sc.add([slab(u,v,0,2.4,2.4,3,flat(AQUA[1],AQUA[2],AQUA[3])),slab(u,v,3,.9,.9,20,w),ball(u,v,26,1.9,lambda c:np.where((light(c.n)>.3)[:,None],C('#FFF6C0'),C('#FFE48A'))+GL())],OUTL)
LANTERNS=((-97,95),(-64,95),(-32,95),(1,95.5),(24,95),(44,95),(68,95),(95.5,92),(95.5,70),(95.5,48),(95.5,24),(95.5,0),(95.5,-29),(95.5,-95))
PARASOLS=((-88,54,0,8),(-91,87,1,7),(72,-85,2,7),(93,-86,0,7),(56,78,1,6.5),(72,80,0,6.5))
def rimflags(sc,front):
    for i in range(24):
        u,v,_,_=at((i+.5)*BAY,DEEP-1); k=float(lift(u,v)); s=u-CU+v-CV
        if (k<.3)==front and k<.34 and not(v>30 and abs(u-CU)<20): flagpole(sc,u,v,float(rim(u,v))+3,15,SECT[(i+i//3)%3],5)
def build(sc,show='football'):
    globals()['SHOW']=show; big.STAGE=6; LAMPS.clear(); land(sc); ground(sc)
    for u,v,q in ((-97,-60,2),(-60,-97.5,1),(30,-97,3)): palm(sc,u,v,q)
    torch(sc); sc.add([Bowl(stands)],OUTL,own=True); roof(sc); board(sc); rimflags(sc,False); props(sc)
    mast(sc,*MASTS[0]); mast(sc,*MASTS[1]); rimflags(sc,True); gate(sc)
    for r in COURTS: net(sc,r)
    bleacher(sc,-84,-44,39.5); highchair(sc,-66,46.8+44.5-41.5); highchair(sc,69.5,-62); bigtent(sc); juice(sc)
    for i,v in enumerate((-16,-5,6,17)): cabin(sc,v,[AQUA[0:],CORAL,SUNNY,BLUE][i])
    for u,v,i,r in PARASOLS: parasol(sc,u,v,SECT[i],r,24)
    for u,v,i,a in ((-84,57,1,1),(-80,86.5,0,1),(-88,88,2,1),(75,-81,0,0),(91,-86.5,1,0)): towel(sc,u,v,SECT[i],a)
    for u,v in ((56,80),(72,82)): table(sc,u,v,AQUA,((-1.6,0,CORAL),(1.4,.6,SUNNY)))
    for q,(u0,v0,u1,v1) in enumerate(BEDS):
        if q not in (1,5): palm(sc,(u0+u1)/2,(v0+v1)/2,q%4)
        for s in (0,1): flowers(sc,u0+2.8 if s==0 else u1-2.8,v0+2.6 if s==0 else v1-2.6,q*2+s)
    for u,v,q in ((-97,-20,0),(64,-97,1)): palm(sc,u,v,q)
    for u,v in LANTERNS: lantern(sc,u,v)
    if not NIGHT: sc.shadows()
NIGHT=False
def picture(sc): return sky_(np.dstack([sc.rgb.clip(0,255),sc.a*255.]).astype('uint8'))
def sky_(a,c=(143,208,240)): b=Image.new('RGBA',(a.shape[1],a.shape[0]),c+(255,)); b.alpha_composite(Image.fromarray(a)); return b.convert('RGB')
if __name__=='__main__':
    import time; t=time.time(); sc=Scene(); build(sc,sys.argv[2] if len(sys.argv)>2 else 'football'); print(time.time()-t); picture(sc).resize((W*2,H*2),0).save(sys.argv[1])
