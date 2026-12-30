"""The five building phases of the Haunted Cat Manor: python3 phases.py OUT [stages, like 1 or 12345] draws previews.
Every stage is closed and solid: walls end in a floor of boards, roofs without slates are boarded over."""
import manor
from manor import *
WL='#4A3020'
S={'cat_workers':Image.open(big.A+'cat_workers.png').convert('RGBA')}
RED,TEAL_,PURP_=P('#D0604A','#B0482E','#7E3022'),P('#5E9A94','#447A76','#2E5654'),P('#7A7F96','#5C6078','#424458')
W0=P('#C49A6A','#A67C50','#7E5A3A'); BRD=P('#CBA273','#B0875A','#86623F')
wood=lambda:flat(*W0)
wr=lambda:round_([W0[0],W0[0],W0[1],W0[2]])
def boards(ridge_u,z0,seed=0,pal=None):
    """A roof before its slates: long planks nailed over the beams."""
    def f(c):
        s=side(c); row=np.floor((c.z-z0)/3); o=pick(np.where(s==0,0,2),BRD); q=noise(row,c.u*0+seed,5); m=q>.6; o[m]*=.94; m=((c.z-z0)%3)<.7; o[m]*=.84
        al=np.where(s==0,c.u,c.v); m=((al+row*3)%9)<.35; o[m]*=.86; return o
    return f
def tent(sc,u,v,ex,ey,h,pal):
    """A closed tent; its flap is tied shut on the front."""
    def f(c):
        i=np.where(c.n[:,1]>c.n[:,0],1,2); o=pick(i,TRIM); k=((c.v-v)/2.6+.5)%2<1; end=c.n[:,1]>.9; o[k&~end]=pick(i,[pal[0],pal[1],pal[2]])[k&~end]
        d=np.abs(c.u-u); m=end&(d<.35); o[m]=W0[2]; m=end&(d<2.4*(1-c.z/h))&(d>=.35); o[m]=pick(i,TRIM)[m]*.9; m=c.z<1.6; o[m]=pick(i,pal)[m]; return o
    sc.add([gable(u-ex/2,v-ey/2,0,u+ex/2,v+ey/2,h,False,f)],WL)
def bricks(sc,u,v,ex=6,ey=5,h=9,pal=BRICK):
    """Bricks on a pallet."""
    def f(c):
        o=pick(c.face,pal); al=np.where(c.face==1,c.u,c.v); r=np.floor(c.z/2); m=(c.face>0)&(((c.z%2)<.6)|((al+1.2*(r%2))%2.4<.4)); o[m]*=.80; m=(c.face==0)&(((c.u%2.4)<.4)|((c.v%1.4)<.35)); o[m]*=.84; return o
    sc.add([slab(u,v,0,ex+1,ey+1,1.6,wood()),slab(u,v,1.6,ex,ey,h,f)],WL)
def slate_pile(sc,u,v): sc.add([slab(u,v,0,7,5,1.6,wood())]+[slab(u+dx,v,1.6+i*1.8,5.4,3.8,1.8,flat(*SLATE[i%2:i%2+3])) for i,dx in enumerate((0,.3,-.2,.1))],OUTL)
def logs(sc,u,v,l=10,n=4):
    rp=wr(); p=[]
    for k in range(3):
        for i in range(n-k):
            y,z=v+(i-(n-k-1)/2)*2.3,2.4+k*4.6
            def f(c,y=y,z=z): o=rp(c); e=c.n[:,0]>.85; o[e]=C('#E6C08C'); o[e&(np.abs(np.hypot(c.v-y,(c.z-z)/ZK)-.55)<.18)]=W0[1]; return o
            p.append(Field(lambda a,b,c,y=y,z=z:np.maximum(np.hypot(b-y,(c-z)/ZK)-1.1,np.abs(a-u)-l/2),((u-l/2,y-1.2,z-2.8),(u+l/2,y+1.2,z+2.8)),f))
    sc.add(p,WL)
def planks(sc,u,v,l=11): sc.add([slab(u+dx,v,i*1.5,l,4.6,1.5,flat(BRD[i%2],BRD[1],BRD[2])) for i,dx in enumerate((0,.6,-.4))],WL)
def heap(sc,u,v,r=5.,pal=P('#8C785E','#756350','#5C4C3E','#463A32')):
    sc.add([Field(lambda a,b,c:np.hypot(a-u,b-v)-r*(1-c/9.)+.5*np.sin(a*2+b),((u-r-1.4,v-r-1.4,0),(u+r+1.4,v+r+1.4,9)),round_(pal))],OUTL)
def barrow(sc,u,v):
    sc.add([rod((u-3,v,1.6),(u-3,v+.7,1.6),1,round_([IRON[0],IRON[1],IRON[2],IRON[2]])),box(u-3,v-1.6,3,u+2,v+1.6,7,flat(C('#6E5B48'),TEAL_[1],TEAL_[2])),rod((u+2,v+1.3,5),(u+6,v+1.3,6),.35,wr()),rod((u+2,v-1.3,5),(u+6,v-1.3,6),.35,wr())],OUTL)
def scaffold(sc,u,v,h,n=3,sx=9,sy=9):
    """Posts, floors of planks and rails across."""
    w=wood(); pl=lambda c:np.where((((c.u%2)<.4)&(c.face==0))[:,None],BRD[2],pick(c.face,BRD)); p=[slab(u+a*sx/2,v+b*sy/2,0,1.1,1.1,h+6,w) for a in (-1,1) for b in (-1,1)]; r=wr()
    for i in range(1,n+1): p.append(slab(u,v,h*i/n-1.6,sx+2,sy+2,1.8,pl))
    for i in range(n):
        a,b=h*i/n,h*(i+1)/n; s=1 if i%2 else -1
        p.append(rod((u-s*sx/2,v+sy/2,a),(u+s*sx/2,v+sy/2,b),.4,r)); p.append(rod((u+sx/2,v+s*sy/2,a),(u+sx/2,v-s*sy/2,b),.4,r))
    sc.add(p,WL)
def ladder(sc,u,v,h,face):
    w=wr(); d=5; p=[]
    for s in (-1.3,1.3): p.append(rod((u+s,v+d,0),(u+s,v,h),.38,w) if face==1 else rod((u+d,v+s,0),(u,v+s,h),.38,w))
    for i in range(1,int(h/4)): k=i*4/h; p.append(rod((u-1.3,v+d*(1-k),i*4),(u+1.3,v+d*(1-k),i*4),.25,w) if face==1 else rod((u+d*(1-k),v-1.3,i*4),(u+d*(1-k),v+1.3,i*4),.25,w))
    sc.add(p,WL)
def crane(sc,u,v,z=0,h=40,way=1):
    """Two legs, a long arm along v (way 1) or u (way 2), a rope and a load of bricks."""
    w=wr(); r=lambda a,b,q=.75:rod((u+a[0],v+a[1],z+a[2]),(u+b[0],v+b[1],z+b[2]),q,w); T=(lambda a,b:(a,b)) if way==1 else (lambda a,b:(b,a))
    e=(*T(0,13),h+4); p=[r((*T(-4,0),0),(0,0,h)),r((*T(4,0),0),(0,0,h)),r((*T(0,-7),0),(0,0,h)),r((*T(0,-7),h-9),e),r((*T(-2.6,0),h*.36),(*T(2.6,0),h*.36),.5)]
    rope=lambda c:np.tile(C('#6A5440'),(len(c.u),1)); p+=[rod((u+e[0],v+e[1],z+e[2]),(u+e[0],v+e[1],z+h-15),.3,rope),slab(u+e[0],v+e[1],z+h-22,4.4,3.6,7,flat(BRICK[0],BRICK[1],BRICK[2]))]
    sc.add(p,WL)
def stakes(sc,q,step=11):
    """Pegs with a rope round a plot."""
    u0,v0,u1,v1=q; pts=((u0,v0),(u1,v0),(u1,v1),(u0,v1)); ring=[]
    for a,b in zip(pts,pts[1:]+pts[:1]):
        n=max(1,round(math.dist(a,b)/step)); ring+=[(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n) for i in range(n)]
    for i,(x,y) in enumerate(ring):
        a,b=ring[i-1],(x,y); n=int(max(abs(2*(a[0]-a[1]-x+y)),abs(a[0]+a[1]-x-y)))
        for j in range(n+1):
            k=j/n; X,Y=scr(a[0]+(x-a[0])*k,a[1]+(y-a[1])*k,6-6*k*(1-k)); X,Y=int(X),int(Y)
            if sc.t[Y,X]<3.2: sc.rgb[Y,X]=RED[1] if j%4<2 else TRIM[0]; sc.t[Y,X]=3; sc.a[Y,X]=True
    sc.add([slab(x,y,0,.9,.9,8,wood()) for x,y in ring],WL)
def desk(sc,u,v):
    def top_(c): o=pick(c.face,[C('#BFD9E8'),W0[1],W0[2]]); m=(c.face==0)&((np.abs(np.abs(c.u-u)+np.abs(c.v-v)-1.6)<.35)|(np.abs(c.u-u)>3.2)|(np.abs(c.v-v)>2.2)); o[m]=C('#FFFFFF'); return o
    sc.add([slab(u+a,v+b,0,.9,.9,7,wood()) for a in (-3,3) for b in (-2,2)]+[slab(u,v,7,7.6,5.6,1.6,top_)],WL)
def crate(sc,u,v,s=5,h=6):
    def f(c): o=pick(c.face,BRD); al=np.where(c.face==1,c.u-u,c.v-v); m=(c.face>0)&((np.abs(al)>s/2-.7)|(c.z<1)|(c.z>h-1.2)); o[m]*=.82; return o
    sc.add([slab(u,v,0,s,s,h,f)],WL)
def ruin(sc,u0,v0,u1,v1,h,seed):
    """A solid stump of the old house's wall, broken off unevenly, with ivy."""
    n=max(1,int(max(u1-u0,v1-v0)/3)); r=np.random.RandomState(seed); p=[]
    for i in range(n):
        q=h*(.45+.55*r.rand()); a,b=(u0+(u1-u0)*i/n,u0+(u1-u0)*(i+1)/n) if u1-u0>v1-v0 else (u0,u1); c_,d=(v0,v1) if u1-u0>v1-v0 else (v0+(v1-v0)*i/n,v0+(v1-v0)*(i+1)/n); bb=(a,c_,0,b,d,q)
        w=wall_((u0,v0,0,u1,v1,99),(),BRICK,'brick',base=True,quoin=False,ivy=(1 if u1-u0>v1-v0 else 2,max(u1-u0,v1-v0)*.7,max(u1-u0,v1-v0)*.45,h*.9)); p.append(box(*bb,w))
    sc.add(p,OUTL)
def blockhouse(sc,b,h,feats,ch=None):
    """A cottage without its roof: whole walls under a floor of boards."""
    sc.add([box(b[0],b[1],0,b[2],b[3],h,decked(wall_((b[0],b[1],0,b[2],b[3],24),feats,PLAST,'timber')))],OUTL)
SWEET,COSTUME=(-72,28,-54,46),(56,-26,68.5,-7)
SF=[(1,14,4.4,0,16,'door',0),(2,9,4,8,18,'shut',False)]; CF=[(2,15.5,4.4,0,16,'door',0),(1,4.5,4,8,18,'shut',False)]
def phase(n):
    manor.DAY=True; sc=Scene(); BULBS.clear(); land(sc); ground(sc); W_=[]; plain=manor.slates; G,E=4,52
    for u,v,k in YEWS[:5]: plant(sc,yew_pic(k,50 if k%2 else 42),u,v,9,4)
    for u,v,k,l in TREES[:4]: plant(sc,tree_pic(k,OAK if l else None),u,v)
    if n==1:
        st=lambda c:big.courses(c,STONE,0,3,6.,3)[0]
        sc.add([box(-62,-56,0,-36,0,1.6,st),box(-37,-50,0,21,-14,1.6,st),box(20,-56,0,46,-2,1.6,st)],OUTL)
        for i,q in enumerate(((-62,-56,-36,-53,38),(-62,-53,-59,-30,30),(-30,-50,-6,-47,26),(20,-56,46,-53,34),(43,-53,46,-34,22),(-62,-8,-59,0,13),(-59,-3,-46,0,9),(20,-5,32,-2,11),(43,-14,46,-2,14))): ruin(sc,*q,i)
        stakes(sc,(-66,-60,50,6))
        for u,v in ((-20,-30),(-44,-24),(30,-28),(6,-20)): heap(sc,u,v,4.4)
        for u,v,ex,ey,h,p in ((-62,40,14,16,24,RED),(-40,34,13,14,22,TEAL_),(62,-16,14,15,24,PURP_),(-24,60,12,13,20,RED)): tent(sc,u,v,ex,ey,h,p)
        for a in ((-44,60),(-54,60),(14,56),(62,14)): bricks(sc,*a)
        logs(sc,-66,62); logs(sc,58,28); planks(sc,16,36); planks(sc,-6,64); desk(sc,-8,24); barrow(sc,8,14); crate(sc,24,14); crate(sc,29,17); crate(sc,-30,18); slate_pile(sc,60,40)
        for i,(u,v,k,s,t) in enumerate(((26,40,0,1,1.6),(38,38,1,1,0),(34,54,0,1,-1.8),(46,52,2,1,0))): stone(sc,u,v,k,s,t)
        W_=[(4,-26,-22),(5,-38,-14),(4,12,-14),(5,36,-12),(4,-52,14),(5,-14,12),(12,-8,29),(13,2,24),(0,-34,-44),(1,26,-44),(8,-30,74),(9,40,74)]
    if n==2:
        manor.house_(sc,upto=20,tower=0,shut=True,porch=False)
        for u,v,z in ((-49,8,9),(33,7,9)): pass
        blockhouse(sc,SWEET,7,()); blockhouse(sc,COSTUME,7,())
        scaffold(sc,-49,6.5,20,1,14,5); scaffold(sc,52.5,-28,20,1,5,16); ladder(sc,-26,-12.5,20,1); crane(sc,-22,-34,20,40,1); crane(sc,36,-24,20,38,1)
        for a in ((-40,24),(-30,22),(-44,58),(12,54),(24,16)): bricks(sc,*a)
        tent(sc,-28,58,14,15,24,RED); tent(sc,60,22,14,15,24,TEAL_); logs(sc,-62,60); logs(sc,40,18); planks(sc,14,40); planks(sc,-24,38); desk(sc,-8,24); barrow(sc,12,14); crate(sc,2,58); crate(sc,34,60); heap(sc,-8,44,4); slate_pile(sc,60,42)
        W_=[(0,-52,-30),(1,-42,-10),(0,-6,-30),(1,12,-24),(0,28,-10),(3,34,-46),(2,-49,6.5,20),(1,52.5,-28,20),(12,-8,29),(5,-60,20),(8,-24,74),(9,46,74)]
    if n==3:
        manor.house_(sc,upto=E,tower=0,shut=True,porch=False)
        blockhouse(sc,SWEET,24,SF); blockhouse(sc,COSTUME,24,CF)
        scaffold(sc,-49,6.5,42,2,16,5); scaffold(sc,-8,-2,42,2,14,5); scaffold(sc,52.5,-34,42,2,5,18); ladder(sc,33,3,50,1); ladder(sc,-60,46.5,24,1); crane(sc,-26,-34,E,36,1); crane(sc,36,-30,E,34,2)
        for a in ((-36,24),(-46,58),(12,54),(22,18)): bricks(sc,*a)
        tent(sc,-28,58,14,15,24,RED); logs(sc,-62,62); logs(sc,58,22); logs(sc,38,58); planks(sc,14,40); planks(sc,-24,36); desk(sc,-8,28); barrow(sc,8,18); crate(sc,2,58); slate_pile(sc,60,42); slate_pile(sc,50,42); slate_pile(sc,40,42)
        W_=[(0,-50,-34),(3,-40,-10),(0,-6,-40),(1,14,-24),(0,28,-12),(3,34,-46),(2,-49,6.5,42),(1,-8,-2,42),(2,52.5,-34,42),(0,-62,36),(8,-24,74),(9,46,74)]
    if n==4:
        manor.slates=boards; manor.house_(sc,tower=E+44,shut=True,porch=False)
        cottage(sc,*SWEET,24,22,True,SF,seed=11); cottage(sc,*COSTUME,24,22,False,CF,seed=12); manor.slates=plain
        scaffold(sc,-49,6.5,56,3,16,5); scaffold(sc,52.5,-34,56,3,5,18); scaffold(sc,-8,-2,42,2,14,5); ladder(sc,33,3,52,1); crane(sc,-8,-34,E+44,30,2)
        for v in (43,56): crypt(sc,56,43) if v==43 else None
        for a in ((-40,58),(12,56)): bricks(sc,*a)
        for a in ((-36,22),(-44,28),(-28,28),(20,18),(28,20),(36,18)): slate_pile(sc,*a)
        logs(sc,-60,60); logs(sc,28,54); planks(sc,14,40); planks(sc,-24,42); desk(sc,-8,27); barrow(sc,6,20); crate(sc,2,58); crate(sc,-3,61); heap(sc,42,52,4)
        W_=[(2,-49,6.5,56),(1,-26,12),(0,-8,-2,42),(3,52.5,-38,56),(2,52.5,-30,37),(1,-12,-29,E+44),(12,-8,33),(5,40,58),(6,-50,38),(7,26,32),(8,-24,74),(9,46,74)]
    if n==5:
        manor.house_(sc); cottage(sc,*SWEET,24,22,True,SF,seed=11,ch=(-66,33,34,56)); cottage(sc,*COSTUME,24,22,False,CF,seed=12)
        fence(sc); hedge_(sc,-63,5,-36,8); hedge_(sc,51,-62,54,-34)
        fount(sc,-8,27); graveyard(sc)
        scaffold(sc,36,5,56,3,14,5); scaffold(sc,-68,51,30,2,6,5); ladder(sc,-24,-11,50,1); ladder(sc,71,-15,24,2)
        slate_pile(sc,20,16); slate_pile(sc,-34,20); bricks(sc,-36,56); planks(sc,-30,48); logs(sc,-52,58); barrow(sc,8,14); crate(sc,-24,34); crate(sc,-28,37); crate(sc,-44,18); crate(sc,58,20)
        for u,v,k in YEWS[5:8]: plant(sc,yew_pic(k,34 if k<8 else 44,8 if k<8 else 10),u,v,8,4)
        W_=[(7,36,5,56),(6,38,5,18),(0,33,5,37.3),(6,-68,51,30),(4,-52,14),(5,24,28),(12,48,22),(1,-12,8),(6,-30,38),(7,74,-4),(8,-34,74),(9,28,74)]
    if n>1:
        for u,v,k,l in TREES[4:]:
            if (u,v) in ((-70,62),(62,60)) and n in(2,3): continue
            plant(sc,tree_pic(k,OAK if l else None),u,v)
    else:
        for u,v,k,l in TREES[6:]: plant(sc,tree_pic(k,OAK if l else None),u,v)
    if n==5:
        for u,v in LAMPS: post(sc,u,v)
    sc.shadows(); return sc,W_
def top(sc,u,v,lim=200):
    """The highest floor over (u, v) that can be stood on."""
    for z in np.arange(lim,0,-.5):
        x,y=scr(u,v,z)
        if 0<=int(y)<iso.H and abs(sc.t[int(y),int(x)]*2-z)<1.3: return z
    return 0
def standing(sc,W_): return [(k,u,v,r[0] if r else top(sc,u,v)) for k,u,v,*r in W_]
def crew(sc,W_):
    im=Image.fromarray(np.dstack([sc.rgb.clip(0,255),sc.a*255.]).astype('uint8')); R=(sc.rgb.copy(),sc.t)
    import film
    film.S['cat_workers']=S['cat_workers']
    for i,(k,u,v,z) in sorted(enumerate(standing(sc,W_)),key=lambda q:q[1][1]+q[1][2]): film.cat(R,'cat_workers',i%5,k,u,v,z,i%2==1)
    return Image.fromarray(np.where(sc.a[...,None],R[0],np.array([143,208,240.])).clip(0,255).astype('uint8'))
if __name__=='__main__':
    for n in map(int,sys.argv[2] if len(sys.argv)>2 else '12345'):
        sc,w=phase(n); f=crew(sc,w); f.resize((f.width*2,f.height*2),0).save(f'{sys.argv[1]}/phase_{n}.png'); print(n,standing(sc,w))
