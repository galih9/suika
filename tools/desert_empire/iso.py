"""A tiny isometric pixel renderer: solid shapes with a depth picture, flat palettes, dark outlines and cast
shadows. A point (u, v, z) lands on the pixel x = CX + 2(u - v), y = CY + u + v - z. One tile is 8 x 8 units.
Faces: 0 top, 1 the lit side that looks to the lower left (+v), 2 the dark side that looks to the lower right (+u)."""
import numpy as np
W,H,CX,CY=1072,730,536,440
SUN=np.array([-0.30,0.46,1.62])            # towards the sun, in u, v, z
ZK=2.45                                    # one unit along u or v is as long as 2.45 of z
def C(h):
    h=h.lstrip('#'); return np.array([int(h[i:i+2],16) for i in (0,2,4)],float)
def P(*a): return [C(x) for x in a]
def scr(u,v,z=0): return CX+2*(u-v),CY+u+v-z
def noise(a,b,s=0):
    a=np.floor(a).astype(np.int64);b=np.floor(b).astype(np.int64)
    n=(a*374761393+b*668265263+s*982451653)&0x7fffffff
    n=((n^(n>>13))*1274126177)&0x7fffffff
    return ((n^(n>>16))&0xffff)/65536.
def smooth(a,b,s=0):
    fa,fb=a-np.floor(a),b-np.floor(b); fa=fa*fa*(3-2*fa); fb=fb*fb*(3-2*fb)
    return (noise(a,b,s)*(1-fa)+noise(a+1,b,s)*fa)*(1-fb)+(noise(a,b+1,s)*(1-fa)+noise(a+1,b+1,s)*fa)*fb

class Solid:
    """A convex solid: planes n.p <= d. paint(c) gives the colours; c has u, v, z, face, plane."""
    cast=True
    def __init__(s,planes,box,paint):
        s.pl=[(np.array(n,float),float(d)) for n,d in planes]; s.box=box; s.paint=paint
    def hit(s,o,d):
        hi=np.full(o[0].shape,1e9); lo=np.full(o[0].shape,-1e9); who=np.zeros(o[0].shape,int)
        for i,(n,k) in enumerate(s.pl):
            a=n@d; b=k-(n[0]*o[0]+n[1]*o[1]+n[2]*o[2])
            if a>1e-9:
                t=b/a; m=t<hi; hi=np.where(m,t,hi); who=np.where(m,i,who)
            elif a<-1e-9: lo=np.maximum(lo,b/a)
            else: hi=np.where(b<0,-1e9,hi)
        return hi,lo,who
    def normals(s,p,who):
        n=np.array([q[0]/np.linalg.norm(q[0]*[1,1,ZK]) for q in s.pl]); return n[who]*[1,1,ZK]
class Field:
    """Any shape: f(u, v, z) is negative inside."""
    cast=True
    def __init__(s,f,box,paint,step=0.25): s.f=f; s.box=box; s.paint=paint; s.step=step
    def hit(s,o,d):
        (u0,v0,z0),(u1,v1,z1)=s.box; lo=np.full(o[0].shape,-1e9); hi=np.full(o[0].shape,1e9)
        for i,(a,b) in enumerate(((u0,u1),(v0,v1),(z0,z1))):
            p,q=(a-o[i])/d[i],(b-o[i])/d[i]; lo=np.maximum(lo,np.minimum(p,q)); hi=np.minimum(hi,np.maximum(p,q))
        out=np.full(o[0].shape,-1e9); live=hi>lo; t=hi.copy(); st=s.step/max(abs(d[2])/2,.5)
        for _ in range(4000):
            if not live.any(): break
            I=np.nonzero(live); x=[o[k][I]+t[I]*d[k] for k in range(3)]; g=s.f(*x)<=0
            out[tuple(k[g] for k in I)]=t[I][g]; t[I]-=st; live[I]=(~g)&(t[I]>lo[I])
        I=np.nonzero(out>-1e8)
        if len(I[0]):
            a=out[I]; b=a+st
            for _ in range(7):
                m=(a+b)/2; g=s.f(*[o[k][I]+m*d[k] for k in range(3)])<=0; a=np.where(g,m,a); b=np.where(g,b,m)
            out[I]=a
        return out,out-.01,np.zeros(out.shape,int)
    def normals(s,p,who):
        e=.35; f=s.f; g=np.stack([f(p[0]+e,p[1],p[2])-f(p[0]-e,p[1],p[2]),f(p[0],p[1]+e,p[2])-f(p[0],p[1]-e,p[2]),(f(p[0],p[1],p[2]+e*ZK)-f(p[0],p[1],p[2]-e*ZK))],-1)
        return g/np.maximum(np.linalg.norm(g,axis=-1,keepdims=True),1e-9)

class Ctx: pass
class Scene:
    def __init__(s):
        s.rgb=np.zeros((H,W,3)); s.a=np.zeros((H,W),bool); s.t=np.full((H,W),-1e9); s.casters=[]; s.lit=np.ones((H,W)); s.line=np.zeros((H,W),bool); s.id=np.zeros((H,W),int); s.n=0
        yy,xx=np.mgrid[0:H,0:W]; s.xx,s.yy=xx,yy; a=(xx+.5-CX)/2; b=yy+.5-CY; s.o=((b+a)/2,(b-a)/2,np.zeros((H,W)))
        s.noshade=np.zeros((H,W),bool); s.sun=np.ones((H,W))
    def add(s,prims,line='#5A3418',outline=True,cast=True,own=True):
        """Draws solids as one thing with one dark line round it."""
        if not prims: return
        bx=[]
        for p in prims:
            (u0,v0,z0),(u1,v1,z1)=p.box
            bx.append((CX+2*(u0-v1),CY+u0+v0-z1,CX+2*(u1-v0),CY+u1+v1-z0))
        bx=np.array(bx); X0=max(int(bx[:,0].min())-3,0);Y0=max(int(bx[:,1].min())-3,0);X1=min(int(bx[:,2].max())+4,W);Y1=min(int(bx[:,3].max())+4,H)
        if X1<=X0 or Y1<=Y0: return
        sh=(Y1-Y0,X1-X0); T=np.full(sh,-1e9); col=np.zeros(sh+(3,)); fid=np.zeros(sh,int); nrm=np.zeros(sh+(3,))
        d=np.array([1.,1.,2.])
        for i,p in enumerate(prims):
            x0=max(int(bx[i,0])-2,X0);y0=max(int(bx[i,1])-2,Y0);x1=min(int(bx[i,2])+3,X1);y1=min(int(bx[i,3])+3,Y1)
            if x1<=x0 or y1<=y0: continue
            sl=(slice(y0,y1),slice(x0,x1)); lo_=(slice(y0-Y0,y1-Y0),slice(x0-X0,x1-X0))
            o=[q[sl] for q in s.o]; hi,lo,who=p.hit(o,d); m=(hi>lo)&(hi>T[lo_]+1e-6)&(hi<1e8)
            if not m.any(): continue
            c=Ctx(); t=hi[m]; c.u,c.v,c.z=o[0][m]+t,o[1][m]+t,2*t; c.plane=who[m]; c.n=p.normals((c.u,c.v,c.z),c.plane)
            c.face=np.where(c.n[:,2]>.8,0,np.where(c.n[:,1]>=c.n[:,0],1,2)); c.box=p.box
            r=p.paint(c); r=np.asarray(r,float)
            keep=r[:,0]>=0                                   # a paint may leave holes with -1
            M=np.zeros(m.shape,bool); M[m]=keep; T[lo_][M]=t[keep]; col[lo_][M]=r[keep]; fid[lo_][M]=(i*16+c.plane+1)[keep]; nrm[lo_][M]=c.n[keep]
        solid=T>-1e8
        # creases inside the thing: a dark line where something stands in front, a light one on an edge
        for (dy,dx) in ((0,1),(1,0),(0,-1)):
            Tn=np.roll(T,(-dy,-dx),(0,1)); F=np.roll(fid,(-dy,-dx),(0,1)); near=solid&(Tn>-1e8)
            g=near&(Tn-T>2.2)&(F//16!=fid//16); col[g]=col[g]*.80+C(line)*.08
        L=C(line)
        if outline:
            best=np.full(sh,-1e9)
            for dy,dx in ((0,1),(0,-1),(1,0),(-1,0)): best=np.maximum(best,np.roll(T,(dy,dx),(0,1)))
            o=(~solid)&(best>-1e8); T=np.where(o,best-.4,T); col[o]=L; edge=o
        else: edge=np.zeros(sh,bool)
        sl=(slice(Y0,Y1),slice(X0,X1)); m=(T>s.t[sl]-(.05 if not outline else .0))&(T>-1e8); s.n+=1
        s.t[sl][m]=T[m]; s.rgb[sl][m]=col[m]; s.a[sl][m]=True; s.line[sl][m]=edge[m]; s.id[sl][m]=s.n; s.noshade[sl][m]=False; s.sun[sl][m]=light(nrm)[m]
        if cast: s.casters+=[(p,s.n,own) for p in prims if p.cast]
    def flat(s,img,x,y,t):
        """A drawn picture whose foot is at depth t (u + v of its foot is the row it stands on)."""
        a=np.asarray(img).astype(float); x,y=int(x),int(y); h,w=a.shape[:2]
        x0,y0,x1,y1=max(x,0),max(y,0),min(x+w,W),min(y+h,H); a=a[y0-y:y1-y,x0-x:x1-x]; sl=(slice(y0,y1),slice(x0,x1))
        m=(a[...,3]>128)&(np.broadcast_to(t,(h,w))[y0-y:y1-y,x0-x:x1-x]>s.t[sl]); s.rgb[sl][m]=a[...,:3][m]; s.a[sl][m]=True; s.t[sl][m]=np.broadcast_to(t,(h,w))[y0-y:y1-y,x0-x:x1-x][m]; s.line[sl][m]=False; s.noshade[sl][m]=True
    def shadows(s):
        """Casts every solid's shadow on everything that is drawn."""
        dark=np.zeros((H,W),bool); pu,pv,pz=s.o[0]+s.t,s.o[1]+s.t,2*s.t
        for p,i,own in s.casters:
            (u0,v0,z0),(u1,v1,z1)=p.box; k=z1/SUN[2]
            us=[u0,u1,u0-SUN[0]*k,u1-SUN[0]*k]; vs=[v0,v1,v0-SUN[1]*k,v1-SUN[1]*k]
            X0=max(int(CX+2*(min(us)-max(vs)))-2,0);X1=min(int(CX+2*(max(us)-min(vs)))+3,W);Y0=max(int(CY+min(us)+min(vs)-z1)-2,0);Y1=min(int(CY+max(us)+max(vs))+3,H)
            sl=(slice(Y0,Y1),slice(X0,X1)); ok=s.a[sl]&~dark[sl]&~s.noshade[sl]
            if not own: ok&=s.id[sl]!=i
            I=np.nonzero(ok)
            if not len(I[0]): continue
            o=[q[sl][I]+e for q,e in zip((pu,pv,pz),(-.15,.23,.9))]
            hi,lo,_=p.hit(o,SUN); m=(hi>np.maximum(lo,0)+.35)&(hi>.5)
            if isinstance(p,Field): m=hi>1.4
            dark[sl][tuple(q[m] for q in I)]=True
        s.dark=dark
        k=dark&~s.line&(s.sun>.12); s.rgb[k]=s.rgb[k]*np.array([.80,.72,.80])

# --- shapes ---------------------------------------------------------------------------------------
def box(u0,v0,z0,u1,v1,z1,paint):
    return Solid([((1,0,0),u1),((0,1,0),v1),((0,0,1),z1),((-1,0,0),-u0),((0,-1,0),-v0),((0,0,-1),-z0)],((u0,v0,z0),(u1,v1,z1)),paint)
def slab(u,v,z,ex,ey,h,paint): return box(u-ex/2,v-ey/2,z,u+ex/2,v+ey/2,z+h,paint)
def frustum(u,v,z,ax,ay,bx,by,h,paint):
    """Half sizes ax, ay at the foot and bx, by at the top."""
    p=[]
    for sx in (1,-1): p.append(((sx*h,0,ax-bx),sx*u*h+ax*h+(ax-bx)*z))
    for sy in (1,-1): p.append(((0,sy*h,ay-by),sy*v*h+ay*h+(ay-by)*z))
    p+=[((0,0,1),z+h),((0,0,-1),-z)]
    m,n=max(ax,bx),max(ay,by); return Solid(p,((u-m,v-n,z),(u+m,v+n,z+h)),paint)
def gable(u0,v0,z,u1,v1,rise,along_u,paint):
    """A pitched roof whose ridge runs along u or v."""
    if along_u:
        m=(v0+v1)/2;h=(v1-v0)/2; p=[((0,rise,h),m*rise+h*rise+h*z),((0,-rise,h),-m*rise+h*rise+h*z),((1,0,0),u1),((-1,0,0),-u0)]
    else:
        m=(u0+u1)/2;h=(u1-u0)/2; p=[((rise,0,h),m*rise+h*rise+h*z),((-rise,0,h),-m*rise+h*rise+h*z),((0,1,0),v1),((0,-1,0),-v0)]
    return Solid(p+[((0,0,-1),-z)],((u0,v0,z),(u1,v1,z+rise)),paint)
def slope(u0,v0,u1,v1,za,zb,thick,along_u,paint):
    """A board that slopes from height za at its low coordinate to zb at the high one, along u or v."""
    a,b=(u0,u1) if along_u else (v0,v1); g=(zb-za)/(b-a); n=(-g,0,1) if along_u else (0,-g,1); k=za-g*a
    m=(g,0,-1) if along_u else (0,g,-1)
    return Solid([(n,k),(m,-(k-thick)),((1,0,0),u1),((-1,0,0),-u0),((0,1,0),v1),((0,-1,0),-v0)],((u0,v0,min(za,zb)-thick),(u1,v1,max(za,zb))),paint)
def lathe(u,v,z,h,r,paint,flat=1.):
    """Round about a standing axis; r(k) is the radius k pixels up."""
    ks=np.linspace(0,h,60); R=float(np.max(r(ks)))
    f=lambda a,b,c:np.where((c>=z)&(c<=z+h),np.hypot(a-u,(b-v)*flat)-r(np.clip(c-z,0,h)),9.)
    return Field(f,((u-R-.3,v-R/flat-.3,z),(u+R+.3,v+R/flat+.3,z+h)),paint)
def ball(u,v,z,r,paint,rz=None):
    rz=rz or r*ZK
    return Field(lambda a,b,c:np.sqrt(((a-u)**2+(b-v)**2)/r**2+((c-z)/rz)**2)-1,((u-r,v-r,z-rz),(u+r,v+r,z+rz)),paint)
def rod(a,b,r,paint,r2=None):
    """A round rod from a to b (points in u, v, z)."""
    a=np.array(a,float);b=np.array(b,float); K=np.array([1,1,1/ZK]); A,B=a*K,b*K; D=B-A; L=max(D@D,1e-9); r2=r if r2 is None else r2
    def f(u,v,z):
        x,y,w=u-A[0],v-A[1],z/ZK-A[2]; k=np.clip((x*D[0]+y*D[1]+w*D[2])/L,0,1)
        return np.sqrt((x-k*D[0])**2+(y-k*D[1])**2+(w-k*D[2])**2)-(r+(r2-r)*k)
    m=max(r,r2); return Field(f,(tuple(np.minimum(a,b)-[m,m,m*ZK]),tuple(np.maximum(a,b)+[m,m,m*ZK])),paint)

# --- paints ---------------------------------------------------------------------------------------
def pick(i,pal): return np.array(pal)[np.clip(i,0,len(pal)-1)]
def light(n):
    l=np.array([-.36,.60,.71]); return n@(l/np.linalg.norm(l))
def flat(top,left=None,right=None):
    pal=[C(top) if isinstance(top,str) else top,C(left) if isinstance(left,str) else left,C(right) if isinstance(right,str) else right]
    return lambda c:pick(c.face,pal)
def round_(pal,cuts=(.86,.55,.18,-.2)):
    """pal from light to dark, by the light on the skin."""
    pal=[C(p) if isinstance(p,str) else p for p in pal]
    return lambda c:pick(sum((light(c.n)<k).astype(int) for k in cuts),pal)
