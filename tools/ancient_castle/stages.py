"""The two building phases of the Ancient Castle (the third is the finished one): python3 stages.py OUT
Every part is closed and solid: bare blocks with boards over the openings and a floor of planks on top. Trim, glass, moss,
banners, slates, flames and the portal's light only come when the castle is finished."""
import castle
from castle import *
import film
sys.path.insert(0,os.path.join(HERE,'..','haunted_manor'))
import phases as hm
from phases import tent,bricks,logs,planks,heap,barrow,scaffold,ladder,crane,stakes,desk,crate,slate_pile
film.S['cat_workers']=hm.S['cat_workers']
RAWS=P('#D0CBC2','#B9B3AB','#A19BA0','#87828C','#6C6876'); EARTH=P('#8A7A68','#786A5C','#665A52','#4F4644'); NEW=manor.NEW
class Up:
    """Draws things made for the ground dz higher."""
    def __init__(s,sc,dz): s.sc,s.dz=sc,dz
    def add(s,prims,*a,**k):
        r=[]
        for p in prims:
            (u0,v0,z0),(u1,v1,z1)=p.box; bx=((u0,v0,z0+s.dz),(u1,v1,z1+s.dz))
            def pt(c,p=p):
                d=Ctx(); d.__dict__.update(c.__dict__); d.z=c.z-s.dz; d.box=p.box; return p.paint(d)
            r.append(Solid([(n,d+n[2]*s.dz) for n,d in p.pl],bx,pt) if isinstance(p,Solid) else Field(lambda a_,b,c,p=p:p.f(a_,b,c-s.dz),bx,pt,p.step))
        s.sc.add(r,*a,**k)
def deck(c): return np.where(((c.u%2.2)<.4)[:,None],NEW[2]*1.02,np.where((noise(c.u/2.2,c.v/9,3)>.5)[:,None],NEW[0],NEW[0]*.94))
def mass(b,top,feats=()):
    """A square part, built up to top."""
    f=[q for q in feats if q[5] in('arch','slit','magic','door','gate') and q[4]<top-b[2]-2]; w=manor.bare_(b,f,'x')
    def pt(c): o=w(c); m=c.face==0; o[m]=deck(c)[m]; return o
    return box(*b[:5],top,pt)
def tow(u,v,z0,top,r,slits=()):
    """A round part, built up to top."""
    def f(c):
        an=np.arctan2(c.u-u,c.v-v); al=an*r; k=c.z-z0; i=tone5(c); row=np.floor(k/4); o=pick(i,RAWS); q=noise(np.floor((al+2.5*(row%2))/5),row,int(u)); o[q<.2]*=.94; m=(k%4<.8)|(((al+2.5*(row%2))%5)<.5); o[m]*=.87
        for a,z,_ in slits:
            d=(an-math.radians(a))*r; m=(np.abs(d)<1.3)&(k>=z)&(k<z+11); o[m]=NEW[1 if a>45 else 0]; q=m&((k-z)%3<.7); o[q]*=.78
        t=c.n[:,2]>.8; o[t]=deck(c)[t]; return o
    return lathe(u,v,z0,top-z0,lambda k:np.where(k<4,r+.9,r),f)
def earth(sc,n):
    u,v,_=sc.o; m=(abs(u)<80)&(abs(v)<80)&(sc.t==0); U,V=u[m],v[m]; g=sc.rgb[m]
    k=(U>N0+3)&(U<N1)&(V>N0+3)&(V<N1) if n==1 else (U>M0)&(U<M1)&(V>M0)&(V<M1)
    q=smooth(U/7,V/7,1)*.6+smooth(U/2.6,V/2.6,2)*.4; e=pick(np.digitize(q,[.32,.55,.72]),[EARTH[2],EARTH[1],EARTH[0],MOSS[2]*.5+EARTH[1]*.5]); p=noise(U*1.2,V*1.2,3); e[p>.975]=STONE[1]; e[p<.02]=EARTH[3]; g[k]=e[k]
    if n==1:                                                        # the moat is being dug from the front corner
        a=np.maximum(U,V); w=.9*(smooth(U/3,V/3,9)-.5); t=(a>M1+1+w)&(a<N1-1+w)&(np.minimum(U,V)>-6+6*smooth(U/3,V/3,4)); g[t]=pick(np.digitize(noise(U,V,6),[.3,.8]),[EARTH[3]*.86,EARTH[3],EARTH[2]*.9])[t]; f=t&(a>N1-3.4+w); g[f]=EARTH[3]*.66; r=(a>M1-.2+w)&(a<=M1+1+w)&(np.minimum(U,V)>-6); g[r]=EARTH[0]
    sc.rgb[m]=g
def footing(sc,rects,h=2.4):
    st=lambda c:np.where((c.face==0)[:,None],pick(np.digitize(noise(np.floor(c.u/3),np.floor(c.v/3),5),[.3,.8]),[RAWS[1],RAWS[0],RAWS[0]])*np.where((((c.u%3)<.4)|((c.v%3)<.4))[:,None],.86,1),pick(side3(c),[RAWS[0],RAWS[1],RAWS[3]]))
    sc.add([box(a,b,0,c_,d,h,st) for a,b,c_,d in rects],OUTL)
def old(sc,u,v,h,r=2.6,lean=0):
    """What's left of an older castle: a round pillar, broken off, with moss."""
    f=lambda a,b,c:np.maximum(np.hypot(a-u-lean*c/40,b-v)-np.where(c<3,r+1,r),c-h+2.4*np.sin(a*1.7+b)); pt=lambda c:np.where((smooth(c.u/2+c.v/2,c.z/5,int(u)+50)>.6)[:,None],pick(np.clip(tone5(c),0,3),MOSS),pick(tone5(c),STONE)*np.where(((c.z%9)<.9)[:,None],.8,1))
    sc.add([Field(f,((u-r-3,v-r-3,0),(u+r+3,v+r+3,h+3)),pt)],OUTL)
def oldwall(sc,u0,v0,u1,v1,h,seed):
    """A solid stump of an old wall, broken off in steps."""
    r=np.random.RandomState(seed); al=u1-u0>v1-v0; L=(u1-u0) if al else (v1-v0); n=max(2,int(L/4)); p=[]; w=wall((u0,v0,0,u1,v1,99),seed=seed,ivy=(1 if al else 2,L*.5,L*.4,h*.8))
    for i in range(n):
        q=h*(.35+.65*r.rand()); a,b=L*i/n,L*(i+1)/n; p.append(box(u0+a,v0,0,u0+b,v1,q,w) if al else box(u0,v0+a,0,u1,v0+b,q,w))
    sc.add(p,OUTL)
def stage(n):
    castle.DAY=True; sc=Scene(); FLAMES.clear(); land(sc); ground(sc,True); earth(sc,n); T=7; g=GATE; u_,v_,_,_=PORTAL
    if n==1:
        for i,q in enumerate(((-64,-64,-34,-59,40),(-64,-59,-59,-30,34),(-20,-64,4,-59,26),(30,-64,50,-59,18),(-64,-10,-59,8,14))): oldwall(sc,*q,i+3)
        # the lines of the keep and of the walls are laid in stone
        footing(sc,[(-58,-52,-54,-10),(-54,-56,36,-52),(32,-52,36,-10),(-54,-14,-22,-10),(2,-14,32,-10),(-22,-14,-18,-2),(-2,-14,2,-2)]); footing(sc,[(-58,M1-T,-26,M1-1),(10,M1-T,M1-1,M1-1),(M1-T,-52,M1-1,M1-T)])
        for u,v,h,l in ((-40,-36,34,2),(-10,-40,46,-1),(20,-34,24,0),(14,-46,15,0),(-28,-24,10,1)): old(sc,u,v,h,2.8,l)
        portal(Up(sc,-castle.YZ),False,21)                           # the old ring is half dug out
        for u,v,r in ((-6,-30,4.6),(-46,-22,4.2),(44,62.5-3,4.4),(63.5-4,18,4.6),(10,-22,4)): heap(sc,u,v,r,EARTH)
        for u,v,ex,ey,h,p in ((-48,24,14,16,25,RED),(-30,18,13,14,22,ROOF[1:]),(-48,43,12,13,21,ROOF[1:]),(36,38,12,13,21,RED)): tent(sc,u,v,ex,ey,h,p)
        for a in ((-28,40),(-18,40),(-36,38),(46,-4),(46,-14),(8,36)): bricks(sc,*a,pal=RAWS)
        logs(sc,-20,28); logs(sc,-2,49); planks(sc,-4,34); planks(sc,18,44); desk(sc,-8,14); barrow(sc,4,24); crate(sc,-22,16); crate(sc,-26,19); crate(sc,24,36); crane(sc,-36,-4,0,38,1)
        W_=[(4,-2,-26),(5,-42,-18),(4,48,66),(5,65,40),(4,64,6),(5,26,65.5),(12,-9,20),(13,2,14),(0,-44,-52),(1,12,-54),(0,34,-26),(1,-24,-12),(3,20,-12),(2,22,17),(5,24,-20),(8,-30,75),(9,36,75),(8,75,-20)]
    else:
        # the curtain wall stands but has no battlements; its towers are at different heights
        h=castle.YZ; sl=lambda ms:[(1,m,1.6,9,18,'slit',0) for m in ms]
        sc.add([mass((M0,M0,0,M1,M0+T,28),26),mass((M0,M0,0,M0+T,M1,28),22)],OUTL); sc.add([tow(M0+5,M0+5,0,64,10)],OUTL)
        sc.add([box(M0+T,M0+T,0,M1-T,M1-T,h,lambda c:np.where((c.face==0)[:,None],np.where((smooth(c.u/8,c.v/8,30)>.56)[:,None]&(c.v>2)[:,None],tiles(c,YARD,4.5,3),pick(np.digitize(smooth(c.u/4,c.v/4,2)*.6+noise(c.u,c.v,3)*.4,[.34,.6]),[EARTH[2],EARTH[1],EARTH[0]])),RAWS[2]))],OUTL,outline=False)
        K=[(1,m,4.4,18,30,'arch',0) for m in (14,26,66,78)]+[(2,m,4.4,lo,lo+12,'arch',0) for m in (12,22,32) for lo in (6,24)]; k=[mass((-58,-58,h,36,-10,62),62,K)]
        k+=[mass((-46,-54,62,22,-24,106),106,[(1,m,4.2,14,27,'arch',0) for m in (9,18,50,59)]+[(1,34,13,8,31,'arch',0)]+[(2,m,4.2,14,27,'arch',0) for m in (8,17)]),mass((-28,-50,106,4,-30,172),130,[(1,10,4.2,8,20,'arch',0),(1,22,4.2,8,20,'arch',0),(2,10,4.2,8,20,'arch',0)])]; sc.add(k,OUTL)
        sc.add([tow(36,-56,h,122,8.5,((20,60,1),(70,40,0)))],OUTL); sc.add([tow(22,-24,62,92,5.6,((5,12,1),))],OUTL); sc.add([tow(-46,-24,62,116,5.6,((0,24,0),))],OUTL)
        sc.add([tow(-58,-10,0,84,9,((-20,40,0),(15,58,1)))],OUTL); sc.add([tow(36,-10,h,70,8.5,((5,36,1),(65,18,0)))],OUTL)
        sc.add([mass((-22,-12,h,2,-2,74),50,[(1,12,9,3,23,'door',0)])],OUTL)
        y=Up(sc,h); scaffold(y,-38,-4.5,44,2,16,7); scaffold(y,16,-4.5,44,2,14,7); crane(sc,-14,-42,130,36,1); crane(sc,12,-40,106,32,2); crane(sc,29,-34,62,34,1)
        z2=Up(sc,62); bricks(z2,-34,-16,pal=RAWS); bricks(z2,-22,-16,pal=RAWS); planks(z2,2,-17); scaffold(z2,-9,-19.5,34,2,14,5) ; z3=Up(sc,106); bricks(z3,-36,-44,pal=RAWS); planks(z3,-20,-27)
        # the armoury is a closed box of boards, the ring of the portal waits for its upper stones
        b=(-56,4,h,-38,20,h+21); w=manor.bare_(b,[(1,5,5,0,15,'door',0),(1,13,5,7,16,'arch',1),(2,8,5,7,16,'arch',1)],'timber'); sc.add([box(*b,lambda c:np.where((c.face==0)[:,None],deck(c),w(c)))],OUTL)
        portal(sc,False,h+26); bricks(y,14,28,5,4,7,RAWS); crate(y,38,24); 
        for a in ((-30,10),(-27,23),(6,29)): bricks(y,*a,pal=RAWS)
        logs(y,-46,30); planks(y,-9,13); desk(y,-12,24); barrow(y,-18,30); slate_pile(y,-32,30); slate_pile(y,46,0); crate(y,-34,18)
        # the front: wall, towers and gatehouse
        sc.add([tow(M0+5,M1-5,0,46,10,((-25,18,0),(20,30,1)))],OUTL); sc.add([tow(M1-5,M0+5,0,50,10,((70,16,0),(20,34,1)))],OUTL)
        sc.add([mass((M0,M1-T,0,M1,M1,28),24,sl((22,34,82,94,106))),mass((M1-T,M0,0,M1,M1,28),24,[(2,m,1.6,9,18,'slit',0) for m in (20,33,46,59,72,85,98)])],OUTL); sc.add([tow(M1-5,M1-5,0,32,11,((-20,12,0),(45,14,0),(110,12,0)))],OUTL)
        sc.add([mass((g-9,M1-9,0,g+9,M1+2,42),36,[(1,9,11,2,28,'door',0)])],OUTL)
        for s,t in ((-1,42),(1,30)): sc.add([tow(g+s*14,M1-1,0,t,7,((0,14,1),))],OUTL)
        bd=lambda c:np.where((((c.v%2.6)<.5)&(c.face==0))[:,None],NEW[2],pick(c.face,NEW)); sc.add([box(g-6,M1+2,1,g+6,N1+3,3,bd)],OUTL)
        scaffold(sc,26,63.5,20,1,16,6); scaffold(sc,63.5,8,20,1,6,18); ladder(sc,-40,M1,24,1); ladder(sc,M1,-34,24,2); crane(sc,53,53,32,30,1)
        for a in ((-58,75),(-46,75),(34,75.3),(75,40)): bricks(sc,*a,5,4,7,RAWS)
        logs(sc,14,75); logs(sc,58,75,9,3); planks(sc,-26,75.5); crate(sc,75,26); crate(sc,75,-48)
        W_=[(2,-38,-4.5,h+44),(1,16,-4.5,h+44),(0,-38,-34),(1,10,-28),(3,-22,-36,131),(0,-9,-19.5,96),(2,30,-22),(1,-52,-18),(0,-61,53),(2,26,63.5,20),(1,63.5,8,20),(0,54.5,30),(3,54.5,-22),(1,24,54.5),(12,-12,30,h),(5,-20,18,h),(4,4,30,h),(2,12.5,20,h),(1,-47,12),(0,g,55),(8,-6,77),(9,46,76.5),(8,76,2),(4,75,-30)]
    sc.shadows(); return sc,W_
def crew(sc,W_):
    R=(sc.rgb.copy(),sc.t,sc.a.copy())
    for i,(k,u,v,*z) in sorted(enumerate(W_),key=lambda q:q[1][1]+q[1][2]): 
        x,y=scr(u,v,z[0] if z else hm.top(sc,u,v)); film.blit(R,film.frame_of('cat_workers',i%5,k,i%2==1,None),x-12,y-23,u+v)
    return Image.fromarray(np.where(R[2][...,None],R[0],np.array([143,208,240.])).clip(0,255).astype('uint8'))
if __name__=='__main__':
    for n in map(int,sys.argv[2] if len(sys.argv)>2 else '12'):
        f=crew(*stage(n)).crop((0,14,W,H-8)); f.resize((f.width*2,f.height*2),0).save(f'{sys.argv[1]}/phase_{n}.png')
