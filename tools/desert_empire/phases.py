"""The five building phases of the Desert Cat Empire: python phases.py OUT"""
from film import *
import big,film,sys
S['cat_workers']=Image.open(A+'cat_workers.png').convert('RGBA')
EARTH=P('#F0D095','#DDB26C','#B98A4C','#8E6434')
def wedge(u0,v0,u1,v1,za,zb,along_u,paint=None):
    """A solid ramp of earth with a boarded track on it."""
    a,b=(u0,u1) if along_u else (v0,v1); g=(zb-za)/(b-a); n=(-g,0,1) if along_u else (0,-g,1)
    def f(c):
        o=pick(c.face,[EARTH[0],EARTH[1],EARTH[2]]); t=c.n[:,2]>.5; m=~t&(noise(c.u*.8+c.v*.8,c.z/2,4)>.90); o[m]*=.88; m=~t&((c.z%9)<.8); o[m]*=.9
        x=(c.v-(v0+v1)/2) if along_u else (c.u-(u0+u1)/2); y=c.u if along_u else c.v; hw=((v1-v0) if along_u else (u1-u0))/2
        o[t]=EARTH[0]; m=t&(np.abs(x)<hw-1.6); w=np.where(((y%2.2)<.5)[:,None],BOARD[2],BOARD[0]); o[m]=w[m]; return o
    return Solid([(n,za-g*a),((1,0,0),u1),((-1,0,0),-u0),((0,1,0),v1),((0,-1,0),-v0),((0,0,-1),0)],((u0,v0,0),(u1,v1,max(za,zb))),paint or f)
def tent(sc,u,v,ex,ey,h,pal,along_u=False):
    """A closed tent; its flap is tied shut on the front."""
    def f(c):
        i=np.where((c.n[:,1]>c.n[:,0]),1,2); o=pick(i,[WC[0],WC[1],WC[2]]); al=c.v if not along_u else c.u; k=((al-(v if not along_u else u))/2.6+.5)%2<1; end=(c.n[:,1]>.9) if not along_u else (c.n[:,0]>.9)
        o[k&~end]=pick(i,[pal[1],pal[1],pal[2]])[k&~end]; d=np.abs((c.u-u) if not along_u else (c.v-v)); m=end&(d<.35); o[m]=WOOD[2]; m=end&(d<2.4*(1-c.z/h))&(d>=.35); o[m]=pick(i,[WC[1],WC[2],WC[3]])[m]; m=c.z<1.6; o[m]=pick(i,[pal[1],pal[1],pal[2]])[m]; return o
    sc.add([gable(u-ex/2,v-ey/2,0,u+ex/2,v+ey/2,h,along_u,f)],WL)
def stack(sc,u,v,n,s=0,b=(5,4,5)):
    """Cut stones, piled up."""
    p=[]; r=np.random.RandomState(s); ex,ey,h=b; pal=[LIME,GOLDST][s%2]
    for k in range(n):
        w=n-k
        for i in range(w):
            for j in range(2): x,y=u+(i-(w-1)/2)*(ex+.4),v+(j-.5)*(ey+.4); q=r.uniform(.94,1.03); p.append(slab(x,y,k*h,ex,ey,h,flat(np.minimum(pal[0]*q,255),pal[2]*q,pal[3]*q)))
    sc.add(p,'#6B3A1C')
def sledge(sc,u,v,along_u=True,pal=LIME):
    w=flat(WOOD[0],WOOD[1],WOOD[2]); a,b=(9,5) if along_u else (5,9); c,d=(6.5,4.4) if along_u else (4.4,6.5)
    sc.add([rod(((u-5+i*3.2,v-3.6,1.6) if along_u else (u-3.6,v-5+i*3.2,1.6)),((u-5+i*3.2,v+3.6,1.6) if along_u else (u+3.6,v-5+i*3.2,1.6)),.75,round_([WOOD[0],WOOD[0],WOOD[1],WOOD[2]])) for i in range(4)]+[slab(u,v,3,a,b,1.6,w),slab(u,v,4.6,c,d,8,flat(pal[0],pal[2],pal[3]))],WL)
def logs(sc,u,v,l=10,n=4):
    rp=round_([WOOD[0],WOOD[0],WOOD[1],WOOD[2]]); p=[]
    for k in range(3):
        for i in range(n-k):
            y,z=v+(i-(n-k-1)/2)*2.3,2.4+k*4.6
            def f(c,y=y,z=z): o=rp(c); e=c.n[:,0]>.85; o[e]=C('#F2CD97'); o[e&(np.abs(np.hypot(c.v-y,(c.z-z)/ZK)-.55)<.18)]=WOOD[1]; return o
            p.append(Field(lambda a,b,c,y=y,z=z:np.maximum(np.hypot(b-y,(c-z)/ZK)-1.1,np.abs(a-u)-l/2),((u-l/2,y-1.2,z-2.8),(u+l/2,y+1.2,z+2.8)),f))
    sc.add(p,WL)
def crane(sc,u,v,z=0,h=46,way=1,load=True):
    """Two legs, a long arm along v (way 1) or u (way 2), a rope and a stone on it."""
    w=round_([WOOD[0],WOOD[0],WOOD[1],WOOD[2]]); r=lambda a,b,q=.75:rod((u+a[0],v+a[1],z+a[2]),(u+b[0],v+b[1],z+b[2]),q,w); T=(lambda a,b:(a,b)) if way==1 else (lambda a,b:(b,a))
    e=(*T(0,15),h+4); p=[r((*T(-5,0),0),(0,0,h)),r((*T(5,0),0),(0,0,h)),r((*T(0,-9),0),(0,0,h)),r((*T(0,-8),h-10),e),r((*T(-3.2,0),h*.36),(*T(3.2,0),h*.36),.5)]
    rope=lambda c:np.tile(C('#8A6A48'),(len(c.u),1)); p.append(rod((u+e[0],v+e[1],z+e[2]),(u+e[0],v+e[1],z+h-20),.3,rope))
    if load=='gold': p.append(frustum(u+e[0],v+e[1],z+h-31,3.6,3.6,.05,.05,14,lambda c:pick(np.where(c.face==1,1,2),GOLD)))
    elif load: p.append(slab(u+e[0],v+e[1],z+h-29,5,4.4,8,flat(LIME[0],LIME[2],LIME[3])))
    sc.add(p,WL)
def tower(sc,u,v,h,n=3,s=9):
    """A scaffold: posts, floors of planks and a ladder."""
    w=flat(WOOD[0],WOOD[1],WOOD[2]); pl=lambda c:np.where((((c.u%2)<.4)&(c.face==0))[:,None],BOARD[2],pick(c.face,[BOARD[0],BOARD[1],BOARD[2]])); p=[slab(u+a*s/2,v+b*s/2,0,1.1,1.1,h+6,w) for a in (-1,1) for b in (-1,1)]
    for i in range(1,n+1): p.append(slab(u,v,h*i/n-1.6,s+2.4,s+2.4,1.8,pl))
    rr=round_([WOOD[0],WOOD[0],WOOD[1],WOOD[2]])
    for i in range(n): a,b=h*i/n,h*(i+1)/n; p.append(rod((u-s/2,v+s/2,a),(u+s/2,v+s/2,b),.4,rr) if i%2 else rod((u+s/2,v+s/2,a),(u-s/2,v+s/2,b),.4,rr)); p.append(rod((u+s/2,v+s/2,a),(u+s/2,v-s/2,b),.4,rr))
    sc.add(p,WL)
def ladder(sc,u,v,h,face):
    w=round_([WOOD[0],WOOD[0],WOOD[1],WOOD[2]]); d=5; p=[]
    for s in (-1.3,1.3): p.append(rod((u+s,v+d,0),(u+s,v,h),.38,w) if face==1 else rod((u+d,v+s,0),(u,v+s,h),.38,w))
    for i in range(1,int(h/4)): k=i*4/h; p.append(rod((u-1.3,v+d*(1-k),i*4),(u+1.3,v+d*(1-k),i*4),.25,w) if face==1 else rod((u+d*(1-k),v-1.3,i*4),(u+d*(1-k),v+1.3,i*4),.25,w))
    sc.add(p,WL)
def stakes(sc,q,step=12):
    """Pegs with little flags and a rope round a plot."""
    u0,v0,u1,v1=q; pts=[(x,y) for x,y in ((u0,v0),(u1,v0),(u1,v1),(u0,v1))]; ring=[]
    for a,b in zip(pts,pts[1:]+pts[:1]):
        n=max(1,round(math.dist(a,b)/step)); ring+=[(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n) for i in range(n)]
    for i,(x,y) in enumerate(ring):
        a,b=ring[i-1],(x,y); n=int(max(abs(2*(a[0]-a[1]-x+y)),abs(a[0]+a[1]-x-y)))
        for j in range(n+1):
            k=j/n; X,Y=scr(a[0]+(x-a[0])*k,a[1]+(y-a[1])*k,6-6*k*(1-k)); X,Y=int(X),int(Y)
            if sc.t[Y,X]<3.2: sc.rgb[Y,X]=C('#B0482E') if j%4<2 else C('#FFF6E4'); sc.t[Y,X]=3
    sc.add([slab(x,y,0,.9,.9,8,flat(WOOD[0],WOOD[1],WOOD[2])) for x,y in ring],WL)
def plan_table(sc,u,v):
    def top(c): o=pick(c.face,[C('#BFE3F5'),WOOD[1],WOOD[2]]); m=(c.face==0)&((np.abs(np.abs(c.u-u)+np.abs(c.v-v)-1.6)<.35)|(np.abs(c.u-u)>3.2)|(np.abs(c.v-v)>2.2)); o[m]=C('#FFFFFF'); return o
    sc.add([slab(u+a,v+b,0,.9,.9,7,flat(WOOD[0],WOOD[1],WOOD[2])) for a in (-3,3) for b in (-2,2)]+[slab(u,v,7,7.6,5.6,1.6,top)],WL)
def rough_cat(sc,z):
    """The great cat while it is still only stacked blocks: body, thighs, legs, a head with two corners for ears."""
    f=lambda s:(lambda c:courses(c,LIME,z,9,8.,s)[0]); p=[]
    for a in ((4,-24,0,30,30,34),(6,-20,34,28,24,10),(-4,-20,0,38,6,26),(1,30,0,13,56,18),(21,30,0,33,56,18),(4,30,0,30,42,44),(3,26,44,31,48,36),(3,34,80,11,42,12),(23,34,80,31,42,12)):
        u0,v0,z0,u1,v1,h=a; p.append(box(u0,v0,z+z0,u1,v1,z+z0+h,f(int(u0*7+v0))))
    sc.add(p,'#5E3A20')
def ruins(sc):
    temple(sc); ruin_wall(sc); fallen_head(sc,52,41); obelisk(sc,50,-20,broken=True); drum(sc,54,-9,2.6,9,'u'); block(sc,61,31,5,4,6,0,1); block(sc,59,-3.5,3,3,5,0,5)
    for u,v,h,s in ((-92,-30,22,1),(-92,-20,34,2),(-92,-10,12,3),(-22,-92,14,4),(-12,-92,30,5)): column(sc,u,v,h,seed=s)
    for u,v,k in ((-6,-93,1),(-93,8,1)): palm(sc,u,v,k)
    for u,v in ((-36,-94),(-95,-45)): shade(sc,u+1,v-1,10,4); sprite(sc,'decor_cactus',u,v)
PY=((-53,-53,43,166,6.4,146,103,1),(-70,31,27,100,5.6,86,999,2),(31,-70,27,100,5.6,86,999,3))
def pyramids(sc,ups):
    for p,u in zip(PY,ups): pyramid(sc,*p,upto=u)
def phase(n):
    big.STAGE=n; sc=Scene(); desert(sc); paint_ground(sc,oasis_ground); W_=[]
    if n<=5: ruins(sc)
    if n==1:
        for q in ((-96,-96,-10,-10),(-97,4,-43,58),(4,-97,58,-43),(-6,-28,42,68)): stakes(sc,q)
        for u,v,ex,ey,h,p in ((-60,78,14,16,24,RED),(-38,79,13,14,22,TEAL),(66,66,15,16,25,PURP),(77,-30,14,16,24,BLUE),(77,4,13,14,22,GOLD)): tent(sc,u,v,ex,ey,h,p)
        stack(sc,12,82,3,0); stack(sc,82,40,3,1); stack(sc,-78,-2,2,1); stack(sc,72,-62,3,0); logs(sc,34,80); logs(sc,82,-54,10,3); logs(sc,-86,78,9,3)
        plan_table(sc,18,30); crate(sc,-48,84,5,6,[GOLD[1],GOLD[2]]); crate(sc,-22,82,5,6,[RED[1],GREEN[1]]); crate(sc,52,78,5,6); pot(sc,54,70,.9,TERRA); pot(sc,58,82,.8,BLUE); crate(sc,68,-14,5,7); crate(sc,72,18,5,6,[GOLD[1],GOLD[2]]); sledge(sc,-20,-3,True); sledge(sc,-2,-60,False,GOLDST); sledge(sc,50,4+60,True)
        for u,v in ((-30,-30),(-60,-60),(-34,-70),(-76,24),(-58,40),(30,-60),(20,-80),(4,10),(30,-8)): sc.add([Field(lambda a,b,c,u=u,v=v:np.hypot(a-u,b-v)-4.6*(1-c/8.)+.5*np.sin(a*2+b),((u-6,v-6,0),(u+6,v+6,8)),round_([SAND[0],SAND[1],SAND[2],SAND[3],SAND[4]]))],'#8A6030')
        W_=[(5,-30,-24),(4,-52,-56),(5,-30,-64),(4,-70,30),(5,-54,46),(4,24,-58),(5,14,-76),(4,10,12),(5,26,0),(12,12,33),(13,24,26),(8,-14,2),(9,-4,-44),(0,-4,76),(1,60,52),(8,46,72),(10,-50,92),(3,88,28),(8,88,-8),(9,20,92)]
    if n==2:
        pyramids(sc,(25,16,16)); big.STAGE=2; p=lambda c:courses(c,LIME,0,3.5,8.,41)[0]; sc.add([box(-6,-28,0,42,68,7,p)],'#6B3A1C')
        sc.add([box(a,b,7,c,d,7+h,(lambda s:lambda c_:courses(c_,LIME,7,9,8.,s)[0])(i)) for i,(a,b,c,d,h) in enumerate(((4,-24,30,14,18),(2,18,14,34,9),(20,20,30,30,9)))],'#5E3A20')
        sc.add([wedge(-60,-10,-46,16,24,0,False)],'#7A4E2A'); sc.add([wedge(-75,56,-65,76,15,0,False)],'#7A4E2A'); sc.add([wedge(56,-75,76,-65,15,0,True)],'#7A4E2A')
        crane(sc,33,42,7,48,1); crane(sc,-30,-30,25.6,40,2); 
        for a in ((-56,80,3,1),(-16,80,3,0),(12,86,2,1),(74,44,3,0),(80,-50,3,1),(-88,-3,2,1),(90,-20,2,0)): stack(sc,*a)
        tent(sc,-36,79,13,14,22,TEAL); tent(sc,-84,78,14,15,24,RED); tent(sc,68,70,15,16,25,PURP); tent(sc,77,8,14,15,24,BLUE); logs(sc,38,82); logs(sc,82,-84,10,3); plan_table(sc,52,68)
        sledge(sc,-2,-60,False,GOLDST); sledge(sc,-30,-1,True); sledge(sc,82,-26,True); crate(sc,64,24,5,6,[GOLD[1],GOLD[2]]); pot(sc,54,82,.9,TERRA)
        W_=[(0,-20,-44),(1,-44,-22),(8,-53,6),(9,-53,-5),(0,-58,46),(3,-70,68),(1,-84,50),(8,68,-70),(0,46,-52),(2,20,-54),(0,10,30),(1,24,40),(2,34,0),(3,12,-10),(8,-10,44),(9,-34,60),(12,50,74),(8,30,92),(0,66,46),(10,90,-2)]
    if n==3:
        pyramids(sc,(85,50,50)); p=lambda c:courses(c,LIME,0,3.5,8.,41)[0]; sc.add([box(-6,-28,0,42,68,7,p)],'#6B3A1C'); rough_cat(sc,7)
        sc.add([wedge(-60,-24,-46,18,47,0,False)],'#7A4E2A'); sc.add([wedge(-76,44,-64,86,50,0,False)],'#7A4E2A'); sc.add([wedge(44,-76,86,-64,50,0,True)],'#7A4E2A')
        crane(sc,-46,-38,89.6,34,2); crane(sc,-64,28,50.4,28,1); tower(sc,42.6,36,84,4)
        for a in ((-46,82,3,1),(-20,80,3,0),(14,84,2,0),(74,44,3,0),(76,-44,3,1),(80,-92,2,1),(90,14,2,0)): stack(sc,*a)
        tent(sc,68,70,15,16,25,PURP); tent(sc,75,8,14,15,24,BLUE); logs(sc,40,82); logs(sc,-92,82,9,3); plan_table(sc,52,68); sledge(sc,-2,-60,False,GOLDST); sledge(sc,-32,-1,True); sledge(sc,82,-22,True); crate(sc,64,24,5,6,[GOLD[1],GOLD[2]]); pot(sc,54,82,.9,TERRA)
        W_=[(0,-38,-40,0,90),(1,-60,-34),(8,-53,8),(9,-53,-6),(0,-62,40),(8,-70,74),(9,-70,58),(8,76,-70),(9,58,-70),(0,40,-60),(2,16,38),(0,42.6,36),(3,42.6,33,42),(1,7,52),(2,27,52),(8,-10.5,36),(1,20,8),(12,50,74),(8,20,92),(10,90,-6)]
    if n in (4,5):
        for p in PY: pyramid(sc,*p[:5],166-6.4*3-.1 if p[3]>150 and n==4 else p[5],999 if n==4 else p[6],p[7],upto=(146 if p[3]>150 else 86) if n==4 else None) if n==4 else None
        if n==5:
            pyramid(sc,*PY[0],tip=False); crane(sc,-53,-55,146,34,2,'gold'); pyramid(sc,*PY[1]); pyramid(sc,*PY[2])
            portal(sc,-53,-8,15,34,8); portal(sc,-70,60,12,28,6,False); portal(sc,31,-41,12,28,6,False); edging(sc)
        plinth(sc,-6,-28,42,68,7); great_cat(sc,17,-19,7,k=1.08)
        restaurant(sc); gate(sc); tea_house(sc); hotel(sc); carpet_shop(sc); gem_shop(sc)
        if n==4:
            sc.add([wedge(-60,-24,-46,18,47,0,False)],'#7A4E2A'); crane(sc,-53,-53,147,26,2); tower(sc,43,42,86,4); tower(sc,42,-14,56,3)
            ladder(sc,-84,83,24,1); ladder(sc,83,36,21,2); ladder(sc,86,-44,50,2); ladder(sc,51,84,19,1); ladder(sc,83,10,22,2)
            for a in ((-58,78,3,1),(-34,80,3,0),(-16,82,2,1),(18,84,2,0),(72,-18,3,0),(90,54,2,1)): stack(sc,*a)
            logs(sc,72,66); sledge(sc,-32,-1,True); sledge(sc,88,-66,False,GOLDST); plan_table(sc,20,74); crate(sc,-46,84,5,6,[GOLD[1],GOLD[2]]); tent(sc,72,82,12,12,20,PURP)
            W_=[(0,-47,-45),(8,-53,6),(9,-53,-8),(0,43,42),(3,43,42,0,44),(2,42,-14),(6,14,62),(7,24,64),(8,-10.5,30),(0,-78,72),(1,-68,86),(0,74,-70),(3,90,-52),(1,74,-40),(0,76,38),(3,90,24),(0,48,78),(12,20,80),(8,-20,92),(10,60,92)]
        else:
            pool(sc); obelisk(sc,-15,62); obelisk(sc,51,58); tower(sc,42.8,46,86,4); tower(sc,90,-44,66,3,7); tower(sc,88.5,36,30,1,7); tower(sc,-79,89,30,1,7)
            for u,v,q in ((57,67,3),(86.5,72,1),(-96,58,3)): palm(sc,u,v,q)
            for i,(u,v) in enumerate(((80,74),(78,58),(62,58))): tuft(sc,u,v,i)
            stack(sc,-36,80,3,1); stack(sc,18,86,2,0); logs(sc,-18,80,8,3); sledge(sc,90,6,False); crate(sc,-50,88,5,6,[TEAL[1],TEAL[0]]); crate(sc,-44,88,5,6,[RED[1],RED[0]]); crate(sc,68,50,5,6,[GOLD[1],GOLD[0]]); pot(sc,62,90,.9,TERRA); pot(sc,66,91,.8,BLUE)
            for u,v in ((-2,97.5),(-46,97.5),(97.5,22),(97.5,-72),(-92,97.5)): lamp(sc,u,v)
            W_=[(6,42.8,46),(7,42.8,46,0,44),(6,14,72),(7,24,72),(0,-11,20),(8,-20,-4),(9,-4,-60),(6,90,-44),(7,90,-44,0,22.6),(0,88.5,36),(6,-79,89),(7,-66,88),(8,-30,92),(2,2,90),(3,38,90),(8,74,90),(0,74,-14),(10,90,16),(1,56,52),(7,90,-20)]
    sc.shadows(); return sc,W_
def top(sc,u,v,lim=160):
    """The highest floor over (u, v) that can be stood on."""
    for z in np.arange(lim,0,-.5):
        x,y=scr(u,v,z)
        if abs(sc.t[int(y),int(x)]*2-z)<1.3: return z
    return 0
def crew(sc,W_,t=0):
    R=(sc.rgb.copy(),sc.t); J=[]
    for i,w in enumerate(W_):
        k,u,v=w[:3]; fl=i%2==1
        if 8<=k<12:                               # carriers go to and fro with their planks
            q=((t/2.4+i*.37)%1)*4; q=q-1 if q<2 else 3-q; way=((t/2.4+i*.37)%1)<.5; ax=(u>56 and v<-56) or v>84; u,v=(u+4.2*q,v) if ax else (u,v+4.2*q); fl=((1 if way else -1)*(1 if ax else -1))<0
        z=w[4] if len(w)>4 else top(sc,u,v,w[3] if len(w)>3 else 160); c=8+(int(t*6.7)+i)%4 if 8<=k<12 else k
        if k in(0,2,4,6): c=k+(int(t*3)+i)%2
        elif k<8: c=k-1+(int(t*3)+i)%2
        J.append((u+v,lambda a=(('cat_workers',i%5,c,u,v,z),fl):cat(R,*a[0],flip=a[1])))
    for _,f in sorted(J,key=lambda j:j[0]): f()
    return Image.fromarray(np.dstack([R[0].clip(0,255),sc.a*255.]).astype('uint8'))
if __name__=='__main__':
    for n in map(int,sys.argv[2]):
        sc,w=phase(n)
        for i in range(24):
            f=sky(crew(sc,w,i/10)).crop((0,120,W,H)); f.save(f'/tmp/w/ph/{n}_{i:02d}.png')
            if i==0: f.resize((f.width*2,f.height*2),0).save(f'{sys.argv[1]}/phase_{n}.png')
