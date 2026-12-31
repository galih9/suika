"""The pub's customers as one connected body. A cat is sculpted from soft volumes that melt into each other (skull, cheeks,
muzzle, jaw, lids round real eyeballs, shoulder, arm, toes), posed, and then drawn on the pixel grid in a few flat tones with
tufted fur. So a smile pushes the cheeks up, the jaw drops with the mouth, and the pointing paw grows out of the shoulder.
Everything is a number in POSE, so moods blend into each other. x to the right, y down, z towards us; 1 unit = 1 pixel."""
import math
import numpy as np
from PIL import Image
CW,CH,HX,HY=148,176,62,74                                  # one picture, and where the head rests in it
rgb=lambda s:np.array([int(s[i:i+2],16) for i in(0,2,4)],np.float32)
POSE=dict(hx=0.,hy=0.,yaw=.30,pitch=.04,roll=0.,sq=1.,       # the head: place, turns, squash
    bx=0.,by=0.,                                            # the chest
    lu=.0,ll=.0,wink=0.,tilt=0.,lx=.5,ly=.1,pupil=.25,       # upper and lower lid 0..1, the left eye alone, lid slant, where it looks, pupil 0 slit .. 1 round
    brow=0.,frown=0.,cheek=0.,jaw=0.,mw=1.,smile=0.,tongue=0.,ear=0.,ear2=0.,puff=0.,
    arm=1.,ax=33.,ay=40.,point=1.,                          # the right arm: how far out, where its paw is
    px=-25.,py=73.,pz=30.,hold=0.,                          # the left paw; hold 1: both paws on the cheeks
    wet=0.)
CATS={'gus':dict(fur=('5A2028','96402A','CE6A2E','F0923E','FBB862','FFDE9C'),light=('B87860','E8B890','FFE0B8','FFF4DC'),mark=('4E1C26','7E3226','A8482A'),eye=('6E9A2E','B8D84A','E8F48A'),nose='D8606A',w=1.12,h=.96,fluff=2.2,ear=1.,chub=1.12),
 'countess':dict(fur=('100E1C','1E1B32','322E4E','4A466E','686694','9A98C6'),light=('1E1B32','3A3658','565280','7674A2'),mark=('100E1C','1E1B32','322E4E'),eye=('C07A18','F6C234','FFEE96'),nose='7A4A6E',w=.94,h=1.0,fluff=.9,ear=1.18,chub=.86),
 'pearl':dict(fur=('6E5C7E','A693AC','D4C6CE','EFE6E4','FBF6F0','FFFFFF'),light=('A693AC','DCCFD4','F6EFEA','FFFFFF'),mark=('8A4426','CE7434','F6A850'),eye=('3478B8','6EC0EC','C4F0FF'),nose='EC8090',w=1.02,h=.98,fluff=5.,ear=.9,chub=1.04),
 'captain':dict(fur=('20283C','3A4660','5A6884','7E8EA8','A6B4C8','D2DCE6'),light=('7A84A0','B4BECE','E2E6EC','FFFFFF'),mark=('1C2236','303A54','48566E'),eye=('3C8E7C','7CD8B4','D0FFE4'),nose='B8606C',w=.98,h=1.04,fluff=3.,ear=1.02,chub=.92)}
F=np.float32; HS=1.1                                       # HS: how big the head is next to the body
def ell(p,c,r):
    x,y,z=p[0]-c[0],p[1]-c[1],p[2]-c[2]; a,b,d=x/r[0],y/r[1],z/r[2]; k=np.sqrt(a*a+b*b+d*d)+1e-5; a,b,d=a/r[0],b/r[1],d/r[2]; return k*(k-1)/(np.sqrt(a*a+b*b+d*d)+1e-6)
def cap(p,a,b,ra,rb):
    d=[b[i]-a[i] for i in range(3)]; q=[p[i]-a[i] for i in range(3)]; t=np.clip((q[0]*d[0]+q[1]*d[1]+q[2]*d[2])/(d[0]**2+d[1]**2+d[2]**2+1e-6),0,1); return np.sqrt((q[0]-t*d[0])**2+(q[1]-t*d[1])**2+(q[2]-t*d[2])**2)-(ra+(rb-ra)*t)
def mix(a,b,k): h=np.clip(k-np.abs(a-b),0,None)/k; return np.minimum(a,b)-h*h*k*.25
def cut(a,b,k): return -mix(-a,b,k)                          # a without b
def turn(q):
    cy,sy,cp,sp,cr,sr=math.cos(q['yaw']),math.sin(q['yaw']),math.cos(q['pitch']),math.sin(q['pitch']),math.cos(q['roll']),math.sin(q['roll'])
    return np.array([[cr,-sr,0],[sr,cr,0],[0,0,1]])@np.array([[1,0,0],[0,cp,sp],[0,-sp,cp]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])
class Cat:
    def __init__(s,who,pose):
        s.c=CATS[who]; s.who=who; s.q={**POSE,**pose}; s.R=turn(s.q).astype(F); s.er=10.8; s.E=[(-13.8,-3.,16.6),(13.8,-3.,16.6)]
    def local(s,p):
        q,R,c=s.q,s.R,s.c; x,y,z=(p[0]-q['hx'])/HS,(p[1]-q['hy'])/HS,(p[2]-8)/HS; k=1/math.sqrt(q['sq'])
        return [(R[0,0]*x+R[1,0]*y+R[2,0]*z)/(c['w']*k),(R[0,1]*x+R[1,1]*y+R[2,1]*z)/(c['h']*q['sq']),R[0,2]*x+R[1,2]*y+R[2,2]*z]
    def lids(s,l,i):
        """The two lids of an eye: fur that slides over the ball. Also how far each point is from the edge of a lid."""
        q=s.q; e=s.E[i]; sg=(-1,1)[i]; x,y,z=l[0]-e[0],l[1]-e[1],l[2]-e[2]; r=s.er; b=np.sqrt(x*x+y*y+z*z); up=q['lu']; lo=q['ll']
        if i==0 and q['wink']: up=max(up,.50*q['wink']); lo=max(lo,.52*q['wink'])
        s0=up*2.1*r-r*1.08; pu=y-s0-q['tilt']*sg*x-.030*x*x*(1 if up<.8 else .3); pl=(r*1.08-lo*2.1*r)-y-.030*x*x
        return b,np.maximum(b-(r+1.5),pu),np.maximum(b-(r+1.5),pl),pu,pl
    def head(s,l,full=False):
        q=s.q; X=np.abs(l[0]); m=[X,l[1],l[2]]; ch=q['cheek']; j=q['jaw']; g=np.arctan2(l[1],X); fl=s.c['fluff']*(1-.7*q['wet'])
        d=ell(l,(0,-5,-2),(33,25.5,26)); d=mix(d,ell(m,(18,9-ch*4,6),(16+ch*1.5,12.5+ch,16)),9)
        t=np.abs((g*4.6+.15)%1-.42)/.58; d=d-fl*np.clip((g+.25)*1.6,0,1)*np.clip((1.45-g)*3,0,1)*t*np.clip(1-np.abs(l[2]-2)/22,0,1)
        d=mix(d,ell(l,(0,2,21),(9,12,9)),8)                   # the bridge of the nose
        d=mix(d,ell(m,(13,-13.5-q['brow']*4+q['frown']*2.6,16.5),(11,5,7)),9)      # brows are a fold of the forehead
        d=mix(d,ell(l,(0,18.5+j*11,14-j*2),(10.5+2*q['mw'],6.4,11)),5.5)          # the jaw goes down with the mouth
        d=mix(d,ell(m,(6.6,11-ch*1.4,24),(8.8+1.4*q['mw'],6.9,8.6)),3.6)          # the two cushions of the muzzle
        if j>.02: d=cut(d,s.gap(l),1.4)
        for i,sg in enumerate((-1,1)):
            e=q['ear'] if i==0 else max(q['ear'],q['ear2']); H=s.c['ear']; base=(sg*20,-17+e*3,-2); tip=(sg*(28+e*17),(-41*H)+e*25,-3-e*8)
            f=[l[0],l[1],(l[2]+2)*1.7-2]; a=cap(f,base,tip,13.5,1.6); a=np.maximum(a,-cap([l[0],l[1],l[2]],(base[0]+sg*.5,base[1]+3,9.5),(tip[0]*.97,tip[1]*.93,5),9.2,.8)); d=mix(d,a,6)
        for i in range(2):
            b,u,w,_,_=s.lids(l,i); d=mix(d,b-(s.er+.6),4) if False else cut(d,b-(s.er+.4),2.); d=mix(d,u,2.4); d=mix(d,w,2.4)
        return d
    def gap(s,l):
        q=s.q; j=q['jaw']; X=np.abs(l[0]); return ell([l[0],l[1]+q['smile']*np.clip(X-5,0,20)**2*.035,l[2]],(0,15.4+j*6.2,29),((6+4.6*q['mw'])*min(1,.55+j),1.2+j*8.4,20))
    def paw(s,p,c,dr,point,r=1.):
        """A paw at c whose toes look along dr; they are part of the same lump. point: one toe reaches out, the rest curl."""
        dr=np.array(dr,float); dr/=np.linalg.norm(dr); up=np.array([0,-1,0.]) if point>0 or abs(dr[2])>.6 else np.array([0,0,1.]); side=np.cross(dr,up); 
        if np.linalg.norm(side)<.3: side=np.array([1.,0,0])
        side/=np.linalg.norm(side); up=np.cross(side,dr); c=np.array(c,float); at=lambda a,b,e:tuple(c+dr*a*r+up*b*r+side*e*r)
        d=ell(p,c,(10.4*r,10*r,10.6*r))
        if point>0:                                         # seen from the side: toes one under the other
            d=mix(d,cap(p,at(4,3.6,0),at(9+4.4*point,4.2,0),5.6*r,5.*r),3.)
            for a,b,e in((9.4-point*1.4,-3.2,3.4),(7.2-point*1.6,-7.6,3.)): d=mix(d,ell(p,at(a,b,e*1.0),(4.9*r,4.2*r,5*r)),1.)
        else:
            for k in(-1.5,-.5,.5,1.5): d=mix(d,ell(p,at(8.4-abs(k)*1.7,-1.4,k*5.6),(4.4*r,5.*r,3.6*r)),.8)
        return d
    def body(s,p):
        q=s.q; c=s.c['chub']; x,y=q['bx'],q['by']; hx,hy=q['hx'],q['hy']
        d=ell(p,(x-1,y+52,-10),(25*c,30,20)); d=mix(d,ell(p,(x*.4-2,y*.5+102,-8),(42*c,48,28)),20); d=mix(d,cap(p,(hx,hy+8,-4),(x,y+44,-8),23,21*c),14)
        for sg in(-1,1): d=mix(d,ell(p,(x+sg*18*c,y+46,-5),(13,14,13)),11)
        return d-s.c['fluff']*.35*np.abs((p[1]*.13+np.abs(p[0]-x)*.05)%1-.5)
    def arms(s,p):
        q=s.q; c=s.c['chub']; x,y=q['bx'],q['by']; S=(x+17*c,y+49,2); h=q['hold']
        T=np.array((q['ax'],q['ay'],27.)); T=np.array((S[0]+7,74.,30.))*(1-q['arm'])+T*q['arm']; rest=(1-q['arm'])*(1-h); Lr=s.R; 
        cheek=lambda sg:np.array((q['hx'],q['hy'],8))+Lr@np.array((sg*25*s.c['w'],20,27.))*HS; T=T*(1-h)+cheek(1)*h
        el=np.array(((S[0]+T[0])/2-1+5*h,max(S[1],T[1])*.55+min(S[1],T[1])*.45+7-2*h-7*rest,13+3*h)); a=cap(p,S,el,12.5,11.6); a=mix(a,cap(p,el,T,11.6,9.8),6); u=T-el; a=mix(a,s.paw(p,T,(((1,-.10,.12) if q['point']>.3 else (-1,-.25,.3)) if rest<.5 else (.1,.16,1)) if h<.5 else (-.45,-1,.1),q['point'] if h<.5 else 0,1.),4)
        S2=(x-18*c,y+49,2); P=np.array((q['px'],q['py'],q['pz']))*(1-h)+cheek(-1)*h; el=np.array(((S2[0]+P[0])/2-3-4*h,(S2[1]+P[1])/2+3+3*h,14.)); b=cap(p,S2,el,12.5,11.8); b=mix(b,cap(p,el,P,11.8,10),6); b=mix(b,s.paw(p,P,(.12,.16,1) if h<.5 else (.45,-1,.1),0,1.06),4)
        return a,b
    def parts(s,p):
        l=s.local(p); h=s.head(l); b=s.body(p); b=cut(b,s.gap(l),1.4) if s.q['jaw']>.02 else b; a,a2=s.arms(p); f=mix(h,b,5); f=mix(f,mix(a,b,5) if False else a,2.6); f=mix(f,a2,2.6)
        E=np.full(h.shape,99.,F)
        for e in s.E: E=np.minimum(E,np.sqrt((l[0]-e[0])**2+(l[1]-e[1])**2+(l[2]-e[2])**2)-s.er)
        q=s.q; j=q['jaw']; X=np.abs(l[0]); N=ell(l,(0,4.6-q['cheek'],30.5),(4.4,3.,3.4)); T=np.full(h.shape,99.,F); K=T
        if j>.05: out=q['tongue']; T=mix(ell(l,(0,18+j*11,17),((4.6+3*q['mw']),1.5+j*3.4,11)),ell(l,(out*1.5,17+j*11+out*5,29),((3.5+2.4*q['mw'])*max(out,.01)+.1,3+out*5,2.6)),3) if out>.1 else ell(l,(0,18+j*11,17),((4.6+3*q['mw']),1.5+j*3.4,11)); K=cap([X,l[1],l[2]],(5.6*q['mw']+1.2,13.4,28),(5.4*q['mw']+1.4,13.4+3.4+j*2.4,27.4),2.,.4); K=np.minimum(K,cap([X,l[1],l[2]],(4.8*q['mw'],17.6+j*10.6,24),(4.9*q['mw'],15.4+j*10,24.6),1.5,.4))
        return l,h,b,a,a2,f,E,N,T,K
    def dist(s,p): r=s.parts(p); return np.minimum.reduce([r[5],r[6],r[7],r[8],r[9]])
    def draw(s,z=1.):
        """Returns the picture and the mask of the left paw, which lies on the bar."""
        H,W=round(CH*z),round(CW*z); yy,xx=np.mgrid[0:H,0:W]; x=((xx+.5)/z-HX).astype(F).ravel(); y=((yy+.5)/z-HY).astype(F).ravel(); t=np.full(x.shape,62,F); live=np.arange(x.size); hit=np.zeros(x.size,bool)
        for _ in range(46):
            d=s.dist([x[live],y[live],t[live]]); h=d<.12; hit[live[h]]=True; t[live]-=np.where(h,0,np.maximum(d*.72,.1)); live=live[~h&(t[live]>-34)]
            if not live.size: break
        I=np.nonzero(hit)[0]; P=[x[I],y[I],t[I]]; r=s.parts(P); l,h,b,a,a2,f,E,N,T,K=r; w=np.argmin(np.stack([f,E,N,T,K]),0); e=.6; g=[]
        for k in range(3): u=list(P); v=list(P); u[k]=P[k]+e; v[k]=P[k]-e; g.append(s.dist(u)-s.dist(v))
        n=np.stack(g,-1); n/=np.linalg.norm(n,axis=-1,keepdims=True)+1e-6; ao=np.clip(s.dist([P[k]+n[:,k]*5 for k in range(3)])/5,0,1); LI=np.array((-.50,-.62,.60)); lam=n@LI
        part=np.argmin(np.stack([h,b,a,a2]),0); q=s.q; c=s.c; v=.47+.40*lam+.30*(ao-.75)
        # tufts: the borders between the tones break up along the fur
        gx=np.where(part==0,l[0],P[0]-q['bx']); gy=np.where(part==0,l[1],P[1]-q['by']-30); an=np.arctan2(gy,gx); rr=np.hypot(gx,gy); tuft=np.abs((an*rr/5.4+np.floor(rr/6.)*.5)%1-.5)*2; calm=np.where(part==0,np.clip((np.hypot(l[0],l[1]-4)-13)/10,.0,1),np.where(part==1,1,.55)); v=v+.13*(tuft-.5)*((rr/6)%1+.35)*calm
        pal=lambda v,cs:np.stack([rgb(k) for k in cs])[np.clip(np.floor(v*len(cs)),0,len(cs)-1).astype(int)]
        C=pal(v,c['fur']); X=np.abs(l[0]); hd=part==0; q_=q['cheek']
        lt=hd&((((X-6.8)/11.5)**2+((l[1]-12)/8.6)**2<1+.22*(tuft-.5))|((X<11)&(l[1]>12)))&(l[2]>8)|(part==1)&(((P[0]-q['bx']-1)/19)**2+((P[1]-q['by']-66)/34)**2<1+.5*(tuft-.5))|(part>=2)&(np.where(part==2,s.paw(P,s.tip,(1,0,0),0,1.) if False else 99,99)<1); C[lt]=pal(v+.06,c['light'])[lt]
        if s.who in('gus','captain'):                       # stripes run round the skull, the arms and the flanks
            st=hd&(l[1]<-9)&(np.abs((l[0]/8.6+.5)%1-.5)<.23*np.clip((-l[1]-9)/9,0,1)+.05*(tuft-.5))&(X<14)
            st|=hd&(X>20+2*np.sin(l[1]))&(np.abs(((l[1]+X*.22)/9.5)%1-.5)<.21*np.clip((X-19)/9,0,1))&(l[1]>-10)
            st|=(part==1)&(np.abs(P[0]-q['bx'])>17)&(np.abs(((P[1]-q['by']+np.abs(P[0]-q['bx'])*.3)/13)%1-.5)<.20*np.clip((np.abs(P[0]-q['bx'])-16)/12,0,1)); 
            dx=P[0]-q['bx']; st|=(part==2)&(np.abs((dx/9.5)%1-.5)<.16)&(P[1]>99) if q['hold']<.5 else np.zeros_like(st)
            C[st&~lt]=pal(v,c['mark'])[st&~lt]
        if s.who=='pearl':
            o=hd&(((l[0]-20)/20)**2+((l[1]+18)/19)**2<1+.4*(tuft-.5)); C[o]=pal(v,('6E2E22','A8502A','DC7E38','F6A850','FFCB80'))[o]; o=hd&(((l[0]+27)/13)**2+((l[1]+10)/16)**2<1+.4*(tuft-.5)); C[o]=pal(v,('241F2E','3A3346','5A5066','7E748A'))[o]; o=(part==1)&(((P[0]+30)/16)**2+((P[1]-80)/20)**2<1+.4*(tuft-.5)); C[o]=pal(v,('6E2E22','A8502A','DC7E38','F6A850'))[o]
        ii=hd&(X>13)&(l[1]<-20)&(l[2]>-3)&(np.abs(X-(20+(-l[1]-19)*.27*1))<np.clip((l[1]+41*c['ear'])*.36,0,8))&(q['ear']<.45)&(l[2]<11); C[ii]=pal(v+.12,('5E2438','9A4054','CC6A74','EE9A98'))[ii]
        ink=rgb(c['fur'][0])*.45+rgb('120A18')*.55
        cr=(part>=2)&(w==0)&(s.dist([P[k]+n[:,k]*2.4 for k in range(3)])<1.55); C[cr]=pal(v*0+.02,c['fur'][:4])[cr]*.8+ink*.2
        for i in range(2):                                  # the eye itself; the lids shade it
            ex=s.E[i]; bd,_,_,pu,pl=s.lids(l,i); near=np.hypot(l[0]-ex[0],l[1]-ex[1])<13; ey=(w==1)&(np.sign(l[0])==(-1,1)[i])
            dv=np.stack([l[0]-ex[0],l[1]-ex[1],l[2]-ex[2]],-1)/s.er; lk=np.array((q['lx']*.62,q['ly']*.62,1.)); lk/=np.linalg.norm(lk); rx=np.array((lk[2],0,-lk[0])); rx/=np.linalg.norm(rx); ry=np.cross(lk,rx); a1,a2_=dv@rx,dv@ry; rd=np.hypot(a1,a2_)
            C[ey]=np.where((dv[:,1]<-.35)[:,None],rgb('C8BCC8'),rgb('FFFAF0'))[ey]; ir=ey&(rd<.80); C[ir]=pal(np.clip(.5+a2_*.62,0,.99),c['eye'])[ir]; C[ey&(rd<.86)&(rd>=.76)]=rgb(c['eye'][0])*.5
            pw=.13+.45*q['pupil']; ph=.60+.02*q['pupil']; pp=ey&((a1/pw)**2+(a2_/ph)**2<1); C[pp]=rgb('140C18'); gl=ey&(np.hypot(a1+.26,a2_+.34)<.17+.07*q['pupil']); C[gl]=rgb('FFFFFF'); gl=ey&(np.hypot(a1-.30,a2_-.34)<.10*q['pupil']+.02); C[gl]=rgb('FFFFFF')
            fz=l[2]>ex[2]-3; ed=(w==0)&near&fz&hd&(bd<s.er+3.2)&((np.abs(pu)<1.25)&(pl<2.2)|(np.abs(pl)<.8)&(pu<2.2)); C[ed]=ink
        nz=w==2; C[nz]=(rgb(c['nose'])*np.clip(.72+.45*lam,.5,1.25)[:,None])[nz]; tg=w==3; C[tg]=pal(v,('8A2E4A','C84E68','F07E8C','FFAAA8'))[tg]; C[w==4]=np.where((lam>.1)[:,None],rgb('FFFFFF'),rgb('D8D0DC'))[w==4]
        if q['jaw']>.02: g_=s.gap(l); mo=(w==0)&(part<2)&(g_<.7)&(l[2]<30); C[mo]=np.where((l[1]>16+q['jaw']*8)[:,None],rgb('5E1830'),rgb('30101E'))[mo]
        front=hd&(l[2]>12)&(w==0); yc=12.6-q_*1.4+3.4*np.sin(np.clip(X/7.6,0,1)*math.pi)-np.clip(X-7.6,0,9)*q['smile']*.95+np.clip(X-7.6,0,9)**2*.02; wd=7.8+5.2*q['mw']
        C[front&(X<wd)&(np.abs(l[1]-yc-.6)<.85)&(q['jaw']<.35)]=ink; C[front&(X<.8)&(l[1]>7-q_)&(l[1]<13.4-q_)]=ink
        for a_,b_ in((8.6,10),(11.4,12.4),(8.8,13.4)): C[front&(np.hypot(X-a_,l[1]-b_+q_*1.4)<.8)]=rgb(c['fur'][1])
        if q['wet']>.3: wt=P[1]<q['hy']+6+6*np.sin(P[0]*.45)+3*np.sin(P[0]*1.1); C[wt]=C[wt]*(1-.36*q['wet'])+rgb('3F9CE8')*.36*q['wet']
        # on the grid: folds where one part passes in front of another, then the outline
        im=np.zeros((H*W,3),F); im[I]=C; A=hit.reshape(H,W); im=im.reshape(H,W,3); Z=np.where(hit,t,-60).reshape(H,W); fold=np.zeros((H,W),bool); mat=np.full(H*W,-1); mat[I]=w; mat=mat.reshape(H,W)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): Zn=np.roll(Z,(dy,dx),(0,1)); An=np.roll(A,(dy,dx),(0,1)); fold|=A&An&(Zn-Z>4.6)&(mat==0)
        im[fold]=im[fold]*.30+ink*.7; o=np.zeros((H,W),bool); nb=np.zeros((H,W,3),F); k=np.zeros((H,W),F)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): m=np.roll(A,(dy,dx),(0,1)); o|=m; nb+=np.roll(im,(dy,dx),(0,1))*m[...,None]; k+=m
        o&=~A; o[0]=False; im[o]=(nb/np.maximum(k,1)[...,None])[o]*.22+ink*.6; A=A|o
        # whiskers grow out of the muzzle and hang with the mood
        for sg in(-1,1):
            for j in range(3):
                L0=np.array((sg*11,10.5+j*1.8,27.)); L1=np.array((sg*(34+2*j),6+j*5.5-q['cheek']*3+q['frown']*3+q['wet']*7,20.)); pt=[]
                for L_ in(L0,(L0+L1)/2-np.array((0,1.6,0)),L1): v_=s.R@(L_*np.array((c['w'],c['h']*q['sq'],1)))*HS; pt.append((v_[0]+q['hx']+HX,v_[1]+q['hy']+HY))
                for u in np.linspace(0,1,60):
                    bx=(1-u)**2*pt[0][0]+2*u*(1-u)*pt[1][0]+u*u*pt[2][0]; by=(1-u)**2*pt[0][1]+2*u*(1-u)*pt[1][1]+u*u*pt[2][1]; i,j_=int(by*z),int(bx*z)
                    if 0<=i<H and 0<=j_<W: im[i,j_]=rgb('F4ECEC') if s.who!='countess' else rgb('A8A6CC'); A[i,j_]=True
        pm=np.zeros(H*W,bool); pm[I]=part>=2; pm=pm.reshape(H,W); pm|=o&(np.roll(pm,1,0)|np.roll(pm,-1,0)|np.roll(pm,1,1)|np.roll(pm,-1,1))
        return Image.fromarray(np.dstack([np.clip(im,0,255),A*255]).astype('uint8')),pm
# moods: what differs from POSE
MOOD=dict(
 bored=dict(hy=7.,hx=-3.,roll=-.13,yaw=.34,pitch=.10,by=5.,lu=.46,ll=.10,tilt=.05,lx=.9,ly=.15,pupil=.05,brow=-.2,smile=-.55,ear=.10,sq=.97),
 curious=dict(hy=0.,hx=2.,roll=.05,yaw=.46,pitch=.10,lu=.14,lx=.9,ly=.7,pupil=.5,brow=.5,smile=.1,sq=1.),
 eager=dict(hy=-8.,hx=9.,roll=.10,yaw=.56,pitch=.06,bx=4.,by=-5.,lu=0.,lx=.8,ly=.6,pupil=1.,brow=1.2,jaw=.62,mw=.75,tongue=.7,cheek=.3,smile=.4,sq=1.05),
 happy=dict(hy=-3.,hx=1.,roll=-.12,yaw=.16,pitch=-.16,by=-2.,lu=.40,ll=.60,brow=.7,cheek=1.,jaw=.85,mw=1.25,smile=1.,tongue=0.,sq=1.,arm=1.,ax=4.,ay=52.,point=0.),
 bliss=dict(by=-9.,hy=2.,yaw=.04,roll=.10,pitch=-.04,lu=.54,ll=.50,brow=.5,cheek=1.1,smile=1.,mw=.9,hold=1.,sq=.96,ear=.12,point=0.),
 cross=dict(hy=7.,hx=-4.,roll=.07,yaw=.44,pitch=.20,by=4.,lu=.40,ll=.16,tilt=-.45,lx=.7,ly=.2,pupil=.1,frown=1.,smile=-1.1,mw=.9,ear=.8,cheek=.35,sq=.93,arm=0.,point=0.),
 soaked=dict(hy=4.,yaw=.26,roll=-.05,lu=.54,ll=.48,tilt=.14,frown=.9,smile=-1.2,jaw=.0,cheek=.7,ear=1.,wet=1.,sq=.90,arm=.0,point=0.))
def pose(mood,**k): return {**POSE,**MOOD[mood],**k}
def blend(a,b,t): return {k:a[k]+(b[k]-a[k])*t for k in a}
if __name__=='__main__':
    import sys
    from multiprocessing import Pool
    J=[(w,m) for w in CATS for m in MOOD]
    def f(j): return Cat(j[0],pose(j[1])).draw()[0]
    only=sys.argv[2:] or list(CATS); J=[j for j in J if j[0] in only]
    with Pool(4) as p: R=p.map(f,J)
    n=len(MOOD); S=Image.new('RGBA',(CW*n,CH*len(only)),(68,41,58,255))
    for i,im in enumerate(R): S.alpha_composite(im.crop((0,0,CW,CH-20)),(i%n*CW,i//n*CH))
    S.convert('RGB').resize((S.width*2,S.height*2),0).save(sys.argv[1]+'/moods.png')
