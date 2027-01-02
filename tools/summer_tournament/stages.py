"""The two building phases of the Grand Summer Tournament (the third is the open one): python3 stages.py OUT [12]
Everything is closed and solid: bare blocks with boards over the openings. Seats, glass, the roof, the lamps and the
striped cloth only come when it is finished."""
import arena
from arena import *
sys.path.insert(0,os.path.join(HERE,'..','haunted_manor'))
import manor
iso.W,iso.H,iso.CX,iso.CY=SIZE
import phases as hm
iso.W,iso.H,iso.CX,iso.CY=SIZE
from phases import tent,bricks,logs,planks,heap,barrow,scaffold,ladder,crane,stakes,desk,crate
sys.path.insert(0,HERE); sys.modules.pop('film',None)
import film
film.S['cat_workers']=hm.S['cat_workers']
RAWS=P('#F0E7DA','#D9CCBE','#B5A69F','#8F8184','#6F6470'); EARTH=P('#D9AE74','#C2935B','#A27646','#7D5836'); NEW=P('#E9BE84','#CD9A5C','#A07040')
TC=[P('#FF7C6B','#E4524F','#AE3446'),P('#4FC3C8','#2FAEBB','#1F7F99'),P('#FFD54A','#F4AC2C','#C47A22')]
def boards(c,al,k,o,m): o[m]=(pick(np.where(c.face[m]==2,1,0),NEW)); q=m&((k%3)<.7); o[q]*=.84
def block_(b,feats=()):
    """A closed box of bare blocks; doors and hatches are boarded up, the top is a floor of planks."""
    u0,v0,z0,u1,v1,z1=b
    def f(c):
        al=np.where(c.face==1,c.u-u0,v1-c.v); k=c.z-z0; row=np.floor(k/4); o=pick(np.where(c.face==0,0,np.where(c.face==1,1,2)),RAWS); m=(c.face>0)&((k%4<.8)|(((al+2.5*(row%2))%5)<.5)); o[m]*=.88
        for face,mid,w,lo,hi in feats: m=(c.face==face)&(np.abs(al-mid)<w/2)&(k>=lo)&(k<hi); boards(c,al,k,o,m); q=m&(np.abs(al-mid)>w/2-.7); o[q]=NEW[2]
        t=c.face==0; d=np.where((((c.u+c.v*0)%2.2)<.4)[:,None],NEW[2],NEW[0]); o[t]=d[t]; return o
    return box(*b,f)
GROW=.62
def raw_top(u,v,d): return np.where(d>DEEP-2,4+(tread(u,v,d)-4)*GROW,np.maximum(4,tread(u,v,d)*GROW))
def raw(c):
    d=ring(c.u,c.v); s=arc(c.u,c.v); up=c.n[:,2]>.8; out=(d>DEEP-1.2)&~up; o=np.where(up[:,None],RAWS[0],skin(c.n,[RAWS[1],RAWS[1],RAWS[2],RAWS[3]])); x=s%arena.BAY
    row=np.floor(c.z/4); m=~up&((c.z%4<.8)|(((s+2.5*(row%2))%5)<.5)); o[m]*=.89; m=up&((s%5)<.45); o[m]*=.90
    k=np.floor(s/arena.BAY).astype(int); m=up&(k%5==2)&(d>2)&(d<DEEP-3); w=np.where(((s%2.2)<.4)[:,None],NEW[2],NEW[0]); o[m]=w[m]                       # boards over the steps that are still wet
    bay=arena.BAY/2; a=np.abs(s%bay-bay/2); h=raw_top(c.u,c.v,np.full(len(d),DEEP))
    for lo in (5.8,24.): top=lo+11-(a/2.7)**2*3.4; m=out&(h-2>lo+11)&(a<2.9)&(c.z>lo)&(c.z<top); o[m]=np.where((light(c.n)>.3)[:,None],NEW[0],NEW[1])[m]; q=m&((c.z-lo)%3<.7); o[q]*=.84
    return o
def footing(c):
    d=ring(c.u,c.v); up=c.n[:,2]>.8; s=arc(c.u,c.v); o=np.where(up[:,None],RAWS[0],skin(c.n,[RAWS[1],RAWS[2],RAWS[2],RAWS[3]])); m=(s%4.5)<.5; o[m]*=.86; return o
def earth(sc,n):
    u,v,_=sc.o; m=(abs(u)<100)&(abs(v)<100)&(sc.t==0); U,V=u[m],v[m]; g=sc.rgb[m]; d=ring(U,V); e=np.maximum(abs(U),abs(V)); w=3*(smooth(U/5,V/5,8)-.5)
    q=smooth(U/7,V/7,1)*.6+smooth(U/2.6,V/2.6,2)*.4; E_=pick(np.digitize(q,[.34,.60]),[EARTH[1]*.6+EARTH[0]*.4,EARTH[0],EARTH[0]*.6+SANDP[2]*.4]); p=noise(U*1.2,V*1.2,3); E_[p>.975]=RAWS[0]; E_[p<.02]=EARTH[2]
    if n==1: k=e<97+w; g[k]=E_[k]; k=(d<DEEP+3)&(d>-60); g[k]=(E_*.90)[k]; k=(d<DEEP+4)&(d>DEEP+2.4); g[k]=EARTH[2]
    else:
        k=(e<98.6)&~((smooth(U/9,V/9,30)>.55)&(d>DEEP+1)); g[k]=E_[k]
        k=d<0; g[k]=(E_*.95)[k]; k=(d<-11.2)&(U-CU<6); st=np.floor((U-CU+60)/8)%2==0; g[k]=np.where(st[:,None],GRASSF[0],GRASSF[1])[k]; k=(d<0)&(d>-11.3)&(V>CV); g[k]=TRK[1]
    for r in COURTS:
        if n==2: sandy(U,V,r,g,False)
        else:
            a=np.minimum(np.minimum(U-r[0],r[2]-U),np.minimum(V-r[1],r[3]-V)); k=(a>1+w*.3); g[k]=(EARTH[1]*.7+EARTH[2]*.3); k=(a>1+w*.3)&(a<3+w*.3)&((U-r[0]<8)|(V-r[1]<8)); g[k]=EARTH[2]
    sc.rgb[m]=g
def rolls(sc,u,v,n=3):
    """Turf, rolled up."""
    for i in range(n):
        g=round_([GRASSF[0],GRASSF[1],GRASSF[2],GRASSF[3]])
        def f(c): o=g(c); m=c.n[:,0]>.8; o[m]=EARTH[1]; q=np.hypot(c.v-v-i*5,(c.z-4.4)/ZK); o[m&((q%.9)<.35)]=GRASSF[2]; return o
        sc.add([Field(lambda a,b,c,i=i:np.maximum(np.hypot(b-v-i*5,(c-4.4)/ZK)-1.8,np.abs(a-u)-5),((u-5,v+i*5-2,0),(u+5,v+i*5+2,9)),f)],OUTL)
def sandheap(sc,u,v,r): heap(sc,u,v,r,SANDP)
def stage(n):
    arena.NIGHT=False; big.STAGE=6; sc=Scene(); land(sc); ground(sc); earth(sc,n)
    if n==1:
        low=lambda u,v,d:np.where((d<1.8)|(d>DEEP-4)|((arc(u,v)%arena.BAY<1.6)),5.,-1.); b=Bowl(footing,low); sc.add([b],OUTL)
        for q in COURTS: stakes(sc,q,12)
        stakes(sc,(4,48,46,84),11)
        for u,v,r in ((CU-20,CV-6,5),(CU+26,CV+6,4.6),(CU+4,CV-16,4),(-88,-88,5),(78,-94,4.6)): heap(sc,u,v,r,EARTH)
        sandheap(sc,-34,86,5.4); sandheap(sc,-48,66,4.4); sandheap(sc,84,-26,5.2)
        for u,v,ex,ey,h,p in ((-8,58,14,16,24,0),(78,30,14,15,24,1),(78,54,13,14,22,2),(60,84,14,14,23,0)): tent(sc,u,v,ex,ey,h,TC[p])
        for a in ((-22,88),(-12,88),(14,66),(24,66),(84,4),(84,-10),(CU-8,CV+14)): bricks(sc,*a,pal=RAWS)
        logs(sc,26,92); logs(sc,CU+14,CV+14); logs(sc,80,78); planks(sc,42,90); planks(sc,34,56); desk(sc,48,64); barrow(sc,CU+10,CV-2); barrow(sc,2,76); crate(sc,92,40); crate(sc,92,47); crate(sc,-22,62); crane(sc,CU-34,CV-4,0,42,2); crane(sc,CU+44,CV+4,0,42,1)
        W_=[(4,CU-14,CV),(5,CU+20,CV+2),(4,CU+8,CV-22),(12,42,68),(13,54,68),(0,CU-52,CV+30),(3,CU+20,CV+56),(1,CU+66,CV-4),(8,CU-6,CV+4),(9,CU+30,CV-10),(5,-60,70),(4,-80,80),(5,80,-60),(8,30,80),(9,90,64),(0,18,58),(5,82,-76),(8,-10,76),(2,CU,CV-58),(4,-90,56)]
    else:
        sc.add([slab(-84,-84,0,13,13,5,flat(*RAWS[:3])),lathe(-84,-84,5,62,lambda k:6.2-k*.02,lambda c:np.where((c.n[:,2]>.8)[:,None],NEW[0],skin(c.n,[RAWS[0],RAWS[1],RAWS[2],RAWS[3]])*np.where((c.z%5<.8)[:,None],.88,1)))],OUTL)
        sc.add([Bowl(raw,raw_top)],OUTL); rt=lambda u,v:float(raw_top(u,v,DEEP-1))
        for s_ in (2.55*QL,3.3*QL): u,v,_,_=at(s_,DEEP-3); crane(sc,u,v,rt(u,v)-2,34,1 if s_>3*QL else 2)
        rolls(sc,CU+14,CV-10,4); rolls(sc,CU+28,CV-6,3); scaffold(sc,CU-20,CV-36,34,2,14,6); scaffold(sc,CU-49,CV-6,34,2,6,14); crane(sc,CU+34,CV+12,0,36,1)
        g=(CU-17,30,0,CU+17,41,30); sc.add([block_(g,((1,17,13,0,22),(1,4.8,4.4,4,20),(1,29.2,4.4,4,20)))],OUTL); scaffold(sc,CU+10,46,26,2,12,5)
        for s in (-1,1): sc.add([lathe(CU+s*17,39,0,22 if s>0 else 32,lambda k:3.8+0*k,lambda c:np.where((c.n[:,2]>.8)[:,None],NEW[0],skin(c.n,RAWS)*np.where((c.z%4<.8)[:,None],.88,1)))],OUTL)
        for (u,v,h,f) in MASTS: sc.add([slab(u,v,0,7,7,5,flat(*RAWS[:3])),frustum(u,v,5,2.4,2.4,1.8,1.8,80,flat(GREY[0],GREY[0],GREY[1]))],OUTL)
        scaffold(sc,-95,45,40,2,8,6); ladder(sc,66,-95,50,2)
        # the tent: its floor of planks lies there, with the folded cloth and its poles
        u0,v0,u1,v1=TENT; sc.add([box(u0,v0,0,u1,v1,3,lambda c:np.where((c.face==0)[:,None],np.where(((c.u%3)<.45)[:,None],NEW[1],NEW[0]),pick(c.face,NEW)))],OUTL)
        st=stripes([CORAL[0],CORAL[1],CORAL[2]],[C('#FFFFFF'),WC[1],WC[2]],2.4,'u'); sc.add([box(14,54,3,30,64,8,st),box(16,55,8,28,63,12,st)],OUTL); w=round_([C('#FFFFFF'),STONE[1],STONE[2],STONE[3]]); sc.add([rod((12,70+i*2,4.5),(40,70+i*2,4.5),.7,w) for i in range(3)],OUTL)
        for i,(a,b,_) in enumerate(STALLS): sc.add([block_((a,57,0,b,66,22 if i<2 else 13),((1,(b-a)/2,6,8,18 if i<2 else 11),))],OUTL)
        for i,v in enumerate((-16,-5,6,17)): h=(20,20,14,9)[i]; sc.add([block_((70,v,0,80,v+8.4,h),((2,4.2,4,0,min(15,h-2)),))],OUTL)
        for r in COURTS: sandheap(sc,(r[0]+r[2])/2+ (10 if r[2]<0 else 0),(r[1]+r[3])/2+(0 if r[2]<0 else 10),5)
        u,v=(-95+-37)/2,70; sc.add([slab(u,v-18,0,1.3,1.3,23,flat(C('#FFFFFF'),STONE[1],STONE[2]))],OUTL)
        for a in ((-26,90),(-16,90),(2,92),(64,80),(90,62),(90,-16)): bricks(sc,*a,pal=RAWS)
        logs(sc,24,92); logs(sc,82,82); planks(sc,46,90); planks(sc,-28,56); desk(sc,54,78); barrow(sc,-6,70); crate(sc,92,30); crate(sc,92,38); crate(sc,70,76); tent(sc,62,50,12,12,20,TC[1])
        u,v,_,_=at(2.2*QL,10); a,b,_,_=at(3.55*QL,12); c,d_,_,_=at(2.9*QL,15)
        W_=[(6,u,v),(0,a,b),(2,c,d_),(0,CU-20,CV-36,34),(1,CU-49,CV-6,34),(3,CU+10,46,26),(4,CU-4,CV+6),(5,CU+6,CV-12),(8,CU-18,CV+12),(9,CU+20,CV+14),(12,48,80),(13,60,80),(4,-60,62),(5,-76,80),(5,80,-50),(0,25,67,3),(8,10,88),(9,90,74),(2,82,70),(3,84,-2)]
    sc.shadows(); return sc,W_
def crew(sc,W_):
    R=(sc.rgb.copy(),sc.t,sc.a.copy())
    for i,(k,u,v,*z) in sorted(enumerate(W_),key=lambda q:q[1][1]+q[1][2]):
        x,y=scr(u,v,z[0] if z else hm.top(sc,u,v)); film.blit(R,film.spr('cat_workers',i%5,k,i%2==1),x-12,y-23,u+v)
    return Image.fromarray(np.where(R[2][...,None],R[0],np.array([143,208,240.])).clip(0,255).astype('uint8'))
if __name__=='__main__':
    for n in map(int,sys.argv[2] if len(sys.argv)>2 else '12'): film.save(crew(*stage(n)),f'{sys.argv[1]}/phase_{n}.png')
