"""The pub's customers: flat 2D stills, one per mood. To keep every still in one piece, a cat is first shaped from soft volumes that melt into each other (skull, cheeks,
muzzle, jaw, lids round real eyeballs, shoulder, arm, toes), posed, and then drawn on the pixel grid in plain
colours with dark outlines, without any lighting. So a smile pushes the cheeks up, the jaw drops with the mouth, and the pointing paw grows out of the shoulder.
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
    lu2=0.,ll2=0.,earl=0.,iris=.76,rim=0.,wide=0.,snout=0.,lips=0,       # the right eye's own lids, the left ear alone, iris size, pale rings, head width, longer nose, mouth: 0 usual 1 goofy 2 flat smile 3 long frown 4 small and blank
    wet=0.,only=0.,gone=0.)                                 # gone: the pointing arm is left out; only: nothing but that hand
CATS={'gus':dict(fur=('5A2028','96402A','CE6A2E','F0923E','FBB862','FFDE9C'),light=('B87860','E8B890','FFE0B8','FFF4DC'),mark=('4E1C26','7E3226','A8482A'),eye=('6E9A2E','B8D84A','E8F48A'),nose='D8606A',w=1.12,h=.96,fluff=2.2,ear=1.,chub=1.12),
 'countess':dict(fur=('100E1C','1E1B32','322E4E','4A466E','686694','9A98C6'),light=('1E1B32','3A3658','565280','7674A2'),mark=('100E1C','1E1B32','322E4E'),eye=('C07A18','F6C234','FFEE96'),nose='7A4A6E',w=.94,h=1.0,fluff=.9,ear=1.18,chub=.86),
 'pearl':dict(fur=('6E5C7E','A693AC','D4C6CE','EFE6E4','FBF6F0','FFFFFF'),light=('A693AC','DCCFD4','F6EFEA','FFFFFF'),mark=('8A4426','CE7434','F6A850'),eye=('3478B8','6EC0EC','C4F0FF'),nose='EC8090',w=1.02,h=.98,fluff=5.,ear=.9,chub=1.04),
 'captain':dict(fur=('20283C','3A4660','5A6884','7E8EA8','A6B4C8','D2DCE6'),light=('7A84A0','B4BECE','E2E6EC','FFFFFF'),mark=('1C2236','303A54','48566E'),eye=('3C8E7C','7CD8B4','D0FFE4'),nose='B8606C',w=.98,h=1.04,fluff=3.,ear=1.02,chub=.92)}
DROP=np.array([[0,0,1,0,0],[0,1,2,1,0],[0,1,2,1,0],[1,2,2,2,1],[1,3,2,2,1],[1,2,2,2,1],[0,1,1,1,0]])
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
        s.who=who; s.q={**POSE,**pose}; s.c={**CATS[who],'w':CATS[who]['w']*(1+s.q['wide'])}; s.R=turn(s.q).astype(F); s.er=10.8; s.E=[(-13.8,-3.,16.6),(13.8,-3.,16.6)]
    def local(s,p):
        q,R,c=s.q,s.R,s.c; x,y,z=(p[0]-q['hx'])/HS,(p[1]-q['hy'])/HS,(p[2]-8)/HS; k=1/math.sqrt(q['sq'])
        return [(R[0,0]*x+R[1,0]*y+R[2,0]*z)/(c['w']*k),(R[0,1]*x+R[1,1]*y+R[2,1]*z)/(c['h']*q['sq']),R[0,2]*x+R[1,2]*y+R[2,2]*z]
    def lids(s,l,i):
        """The two lids of an eye: fur that slides over the ball. Also how far each point is from the edge of a lid."""
        q=s.q; e=s.E[i]; sg=(-1,1)[i]; x,y,z=l[0]-e[0],l[1]-e[1],l[2]-e[2]; r=s.er; b=np.sqrt(x*x+y*y+z*z); up=q['lu']; lo=q['ll']
        if i==0 and q['wink']: up=max(up,.50*q['wink']); lo=max(lo,.52*q['wink'])
        if i==1: up=max(up,q['lu2']); lo=max(lo,q['ll2'])
        s0=up*2.1*r-r*1.08; pu=y-s0-q['tilt']*sg*x-.030*x*x*(1 if up<.8 else .3); pl=(r*1.08-lo*2.1*r)-y-.030*x*x
        return b,np.maximum(b-(r+1.5),pu),np.maximum(b-(r+1.5),pl),pu,pl
    def head(s,l,full=False):
        q=s.q; X=np.abs(l[0]); m=[X,l[1],l[2]]; ch=q['cheek']; j=q['jaw']; g=np.arctan2(l[1],X); fl=s.c['fluff']*(1-.7*q['wet'])
        d=ell(l,(0,-5,-2),(33,25.5,26)); d=mix(d,ell(m,(18,9-ch*4,6),(16+ch*1.5,12.5+ch,16)),9)
        t=np.abs((g*4.6+.15)%1-.42)/.58; d=d-fl*np.clip((g+.25)*1.6,0,1)*np.clip((1.45-g)*3,0,1)*t*np.clip(1-np.abs(l[2]-2)/22,0,1)
        d=mix(d,ell(l,(0,2+q['snout']*3,21+q['snout']*3),(9,12,9+q['snout']*4)),8)                   # the bridge of the nose
        d=mix(d,ell(m,(13,-13.5-q['brow']*4+q['frown']*2.6,16.5),(11,5,7)),9)      # brows are a fold of the forehead
        d=mix(d,ell(l,(0,16+j*9.5,10),(12+5*q['mw']*min(1,.5+j),7.5+j*4,14)),10)        # the chin gets longer as one piece with the cheeks
        d=mix(d,ell(m,(6.6,11-ch*1.4+q['snout']*2,24+q['snout']*5),(8.8+1.4*q['mw'],6.9,8.6)),3.6)          # the two cushions of the muzzle
        for i,sg in enumerate((-1,1)):
            e=max(q['ear'],q['earl']) if i==0 else max(q['ear'],q['ear2']); H=s.c['ear']; base=(sg*20,-17+e*3,-2); tip=(sg*(28+e*17),(-41*H)+e*25,-3-e*8)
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
        cheek=lambda sg:np.array((q['hx'],q['hy'],8))+Lr@np.array((sg*24*s.c['w'],19,38.))*HS; T=T*(1-h)+cheek(1)*h
        el=np.array(((S[0]+T[0])/2-1+5*h,max(S[1],T[1])*.55+min(S[1],T[1])*.45+7-2*h-7*rest,13+3*h)); a=cap(p,S,el,12.5,11.6); a=mix(a,cap(p,el,T,11.6,9.8),6); dr=((1,-.10,.12) if q['point']>.3 else (-1,-.25,.3)) if rest<.5 else (.1,.16,1); dr=dr if h<.5 else (-.45,-1,.1); side=q['point']>.3 and rest<.5 and h<.5; s.toes=[(T,(.1,1) if rest>.5 and h<.5 else dr,(1.6,6.) if side else (-3.2,3.2))]; a=mix(a,s.paw(p,T,dr,q['point'] if h<.5 else 0,1.),4)
        S2=(x-18*c,y+49,2); P=np.array((q['px'],q['py'],q['pz']))*(1-h)+cheek(-1)*h; el=np.array(((S2[0]+P[0])/2-3-4*h,(S2[1]+P[1])/2+3+3*h,14.)); b=cap(p,S2,el,12.5,11.8); b=mix(b,cap(p,el,P,11.8,10),6); s.toes.append((P,(.1,1) if h<.5 else (.45,-1),(-3.2,3.2))); b=mix(b,s.paw(p,P,(.12,.16,1) if h<.5 else (.45,-1,.1),0,1.06),4)
        return a,b
    def parts(s,p):
        l=s.local(p); h=s.head(l); b=s.body(p); a,a2=s.arms(p)
        if s.q['gone']: a=np.full(h.shape,99.,F)
        if s.q['only']: T=(s.q['ax'],s.q['ay'],27.); h=b=a2=np.full(h.shape,99.,F); a=mix(cap(p,(T[0]-9,T[1]+100,27),(T[0]-2,T[1]+4,27),16,9.6),s.paw(p,T,(1,-.10,.12),1.9,1.14),4); s.toes=[(T,(1,-.10,.12),(1.8,6.6)),(T,(1,0),())]
        f=mix(h,b,5); f=mix(f,mix(a,b,5) if False else a,2.6); f=mix(f,a2,2.6)
        E=np.full(h.shape,99.,F)
        for e in s.E: E=np.minimum(E,np.sqrt((l[0]-e[0])**2+(l[1]-e[1])**2+(l[2]-e[2])**2)-s.er)
        q=s.q; j=q['jaw']; X=np.abs(l[0]); N=ell(l,(0,4.6-q['cheek']+q['snout']*2,30.5+q['snout']*6),(4.4,3.,3.4)); T=np.full(h.shape,99.,F); K=T
        if q['only']: E=T; N=T
        return l,h,b,a,a2,f,E,N,T,K
    def dist(s,p): r=s.parts(p); return np.minimum.reduce([r[5],r[6],r[7],r[8],r[9]])
    def draw(s,z=1.):
        """A flat drawing: plain colours, one shade along the lower right edge, dark lines. Returns it and the mask of the arms."""
        H,W=round(CH*z),round(CW*z); yy,xx=np.mgrid[0:H,0:W]; x=((xx+.5)/z-HX).astype(F).ravel(); y=((yy+.5)/z-HY).astype(F).ravel(); t=np.full(x.shape,62,F); live=np.arange(x.size); hit=np.zeros(x.size,bool)
        for _ in range(110):
            d=s.dist([x[live],y[live],t[live]]); h=d<.12; hit[live[h]]=True; t[live]-=np.where(h,0,np.maximum(d*.72,.1)); live=live[~h&(t[live]>-34)]
            if not live.size: break
        I=np.nonzero(hit)[0]; P=[x[I],y[I],t[I]]; l,h,b,a,a2,f,E,N,T,K=s.parts(P); w=np.argmin(np.stack([f,E,N]),0); part=np.argmin(np.stack([h-3.*s.q['snout'],b,a,a2]),0); q=s.q; c=s.c; X=np.abs(l[0]); hd=part==0; q_=q['cheek']; j=q['jaw']
        A=hit.reshape(H,W); grid=lambda v,e: (lambda g:(g.__setitem__(I,v),g.reshape(H,W))[1])(np.full(H*W,e,np.asarray(v).dtype)); pt=grid(part,-1); sh=lambda m,dy,dx:np.roll(m,(dy,dx),(0,1))
        # the shade is a plain strip inside the lower right edge of each part, and under the chin
        n=max(1,round(z)); shade=np.zeros((H,W),bool)
        for k,wd in((0,4),(1,5),(2,3),(3,3)): m=pt==k; m2=m if k!=1 else pt>=1; shade|=m&~sh(m2,-wd*n,-wd*n)&~(sh(pt>k,-wd*n,-wd*n)&(k<1))
        for u in range(1,8): shade|=(pt>=1)&sh(pt==0,u*n,0)
        sd=shade.ravel()[I]; fl=lambda m,base,dark: C.__setitem__(m,np.where(sd[:,None],rgb(dark),rgb(base))[m])
        C=np.where(sd[:,None],rgb(c['fur'][2]),rgb(c['fur'][3])).astype(F); jag=lambda v,k:np.abs((v/k)%1-.5)*2
        an=np.arctan2(l[1]-12,l[0]); lt=hd&((((X-6.4)/11.5)**2+((l[1]-12)/8.2)**2<1+.16*jag(an*9,3.2))|((X<(11+4*q['mw']*j))&(l[1]>12)))&(l[2]>6); ab=np.arctan2(P[1]-q['by']-66,P[0]-q['bx']-1); lt|=(part==1)&(((P[0]-q['bx']-1)/18)**2+((P[1]-q['by']-66)/34)**2<1+.24*jag(ab*20,4)); fl(lt,c['light'][2],c['light'][1])
        if s.who in('gus','captain'):
            st=hd&(l[1]<-10)&(np.abs((l[0]/9+.5)%1-.5)<.24*np.clip((-l[1]-9)/9,0,1))&(X<14); st|=hd&(X>21)&(np.abs(((l[1]+X*.22)/10)%1-.5)<.22*np.clip((X-20)/8,0,1))&(l[1]>-8); dx=np.abs(P[0]-q['bx']); st|=(part==1)&(np.abs(((P[1]-q['by']+dx*.3)/14)%1-.5)<.22*np.clip((dx-17)/12,0,1)); fl(st&~lt,c['mark'][2],c['mark'][1])
            top=q['ay']+16 if q['only'] else 99; ar=(part==2)&(q['only']>0)&(P[1]>top-1)|(part==3)&(q['hold']<.5)&(P[1]>q['by']+40)&(P[1]<62); ax_=P[0]-(q['ax']-5 if q['only'] else -23); fl(ar&(np.abs(((P[1]-top+ax_*.15)/13)%1-.3)<.17*np.clip((ax_+3)/9,0,1)),c['mark'][2],c['mark'][1])
        if s.who=='pearl':
            o=hd&(((l[0]-20)/20)**2+((l[1]+18)/19)**2<1+.2*jag(l[0]+l[1],5)); fl(o&~lt,'F6A850','DC7E38'); o=hd&(((l[0]+27)/13)**2+((l[1]+10)/16)**2<1+.2*jag(l[0]-l[1],5)); fl(o&~lt,'6A5E78','4E445E'); o=(part==1)&(((P[0]+30)/16)**2+((P[1]-80)/20)**2<1+.2*jag(P[0]+P[1],5)); fl(o,'F6A850','DC7E38')
        ii=hd&(X>13)&(l[1]<-20)&(l[2]>-3)&(np.abs(X-(20+(-l[1]-19)*.27))<np.clip((l[1]+41*c['ear'])*.36,0,8))&(q['ear']<.45)&(l[2]<11); fl(ii,'E8949A','C86C7C')
        if q['wet']>.3: wt=P[1]<q['hy']+6+6*np.sin(P[0]*.45)+3*np.sin(P[0]*1.1); C[wt]=C[wt]*.72+rgb('3F9CE8')*.28
        if q['rim']:
            for e in s.E: o=hd&(l[2]>4)&(np.hypot((l[0]-e[0])*.92,l[1]-e[1])<s.er+1.5); fl(o,c['light'][2],c['light'][1])
        ink=rgb(c['fur'][0])*.5+rgb('120A18')*.5; ln=.85 if z<1.3 else .8
        for i in range(2):                                  # eyes: flat white, flat colour, pupil, one shine
            ex=s.E[i]; bd,_,_,pu,pl=s.lids(l,i); near=np.hypot(l[0]-ex[0],l[1]-ex[1])<13; ey=(w==1)&(np.sign(l[0])==(-1,1)[i])
            dv=np.stack([l[0]-ex[0],l[1]-ex[1],l[2]-ex[2]],-1)/s.er; lk=np.array((q['lx']*.62,q['ly']*.62,1.)); lk/=np.linalg.norm(lk); rx=np.array((lk[2],0,-lk[0])); rx/=np.linalg.norm(rx); ry=np.cross(lk,rx); a1,b1=dv@rx,dv@ry
            C[ey]=rgb('FFFAF0'); ir=ey&(np.hypot(a1,b1)<q['iris']); C[ir]=rgb(c['eye'][1]); pp=ey&((a1/(.16+.40*q['pupil']))**2+(b1/max(.60,.16+.40*q['pupil']))**2<1); C[pp]=rgb('140C18'); gl=ey&(np.hypot(a1+.24,b1+.32)<.20); C[gl]=rgb('FFFFFF')
            ed=(w==0)&near&(l[2]>ex[2]-3)&hd&(bd<s.er+3.2)&((np.abs(pu)<1.25)&(pl<2.2)|(np.abs(pl)<.8)&(pu<2.2)); C[ed]=ink
        C[w==2]=rgb(c['nose']); fr=hd&(l[2]>3)&(w==0)
        # the mouth is drawn on a flat sheet in front of the face, so its lines stay smooth when the head turns
        R_=s.R; z0=26.+q['snout']*6; u_=(P[0]-q['hx'])/HS-R_[0,2]*z0; v_=(P[1]-q['hy'])/HS-R_[1,2]*z0; dt=R_[0,0]*R_[1,1]-R_[0,1]*R_[1,0]; k_=1/math.sqrt(q['sq']); l=[(R_[1,1]*u_-R_[0,1]*v_)/dt/(c['w']*k_),(R_[0,0]*v_-R_[1,0]*u_)/dt/(c['h']*q['sq']),l[2]]; X=np.abs(l[0])
        yc=12.6-q_*1.4+3.4*np.sin(np.clip(X/7.6,0,1)*math.pi)-np.clip(X-7.6,0,9)*q['smile']*.95+np.clip(X-7.6,0,9)**2*.02; wd=7.8+5.2*q['mw']
        lp=q['lips']; dn=q['snout']*2
        if lp==1:                                           # goofy: a crooked mouth, the tongue lolls over the lip
            x0,y0=l[0]+1.5,l[1]; w_=12.; top=12.2-.10*x0+2.6*np.sin(np.clip(X/7.6,0,1)*math.pi); lo=13+7.4*np.sqrt(np.clip(1-(x0/w_)**2,0,1))-.10*x0; mo=fr&(np.abs(x0)<w_)&(y0>top)&(y0<lo); C[mo]=rgb('4A1428')
            C[fr&(np.abs(x0)<w_+.4)&(np.abs(y0-lo)<ln)&(y0>top-1)]=ink; tx=l[0]+2.2; tq=lambda g:fr&(y0>top)&((np.abs(tx)<5.2+g)&(y0<17.5)|(np.hypot(tx/(5.2+g),(y0-17.5)/(6.+g))<1)&(y0>=17.5)); C[tq(1.2)]=ink; tg=tq(0); C[tg]=rgb('F28A98'); C[tg&(tx>2.6)]=rgb('D8687C'); C[tg&(np.abs(tx)<.55)&(y0<19)]=rgb('C4526C')
            C[fr&(np.abs(x0)<w_+1.2)&(np.abs(y0-top)<ln)]=ink; C[fr&(X<.8)&(y0>7)&(y0<12.4)]=ink
        elif lp==2:                                         # the polite smile: one long flat line
            ym=14.4-.011*X**2; C[fr&(X<17.5)&(np.abs(l[1]-ym)<ln)]=ink; C[fr&(X<13)&(np.abs(l[1]-ym-1.7)<.8)]=rgb('D88A92') if s.who!='countess' else rgb('7A4A6E'); C[fr&(np.abs(X-17.6-.12*(l[1]-9))<.8)&(l[1]>8.2)&(l[1]<12.4)]=ink; C[fr&(X<.8)&(l[1]>7)&(l[1]<14.2)]=ink
        elif lp==3:                                         # not amused: a long line that sinks at the ends
            ym=12.2+dn*.4+.020*np.clip(X-2,0,30)**2; C[fr&(X<15.5)&(np.abs(l[1]-ym)<ln*1.1)]=ink; C[fr&(X<.8)&(l[1]>7+dn)&(l[1]<12.4+dn*.4)]=ink
        elif lp==4:                                         # blank: hardly a mouth at all
            ym=13.+.045*X**2; C[fr&(X<6.2)&(np.abs(l[1]-ym)<ln)]=ink; C[fr&(X<.8)&(l[1]>7)&(l[1]<13.2)]=ink
        else:
            if j>.05:                                           # an open mouth is painted on the face: the lip line above, a round bowl below
                lo=yc-3.4*np.sin(np.clip(X/7.6,0,1)*math.pi)+2+(5+j*15)*np.sqrt(np.clip(1-(X/wd)**2,0,1)); mo=fr&(X<wd)&(l[1]>yc)&(l[1]<lo); C[mo]=rgb('4A1428')
                ty=lo-3.5-j*3.5+X*X*.05; C[mo&(l[1]>ty)]=rgb('EE7C8C')
                if q['tongue']>.1: L=fr&(((l[0]-2.5)/5.6)**4+((l[1]-(12+j*13))/(5+q['tongue']*7))**4<1)&(l[1]>12+j*9); Lo=fr&(((l[0]-2.5)/6.7)**4+((l[1]-(12+j*13))/(6.1+q['tongue']*7))**4<1)&(l[1]>12+j*9); C[Lo&~L&~(mo&(l[1]<ty))]=ink; C[L]=rgb('EE7C8C'); C[L&(np.abs(l[0]-2.5)<.6)&(l[1]<12+j*13+3)]=rgb('C4526C')
                te=mo&(np.abs(X-7.2)<np.clip(2.2-(l[1]-yc-.6)*.42,0,3)); C[te]=rgb('FFFFFF'); C[fr&(X<wd+.6)&(np.abs(l[1]-lo)<ln)&(l[1]>yc)&~((q['tongue']>.1)&(np.abs(l[0]-2.5)<6))]=ink
            C[fr&(X<wd)&(np.abs(l[1]-yc-.4)<ln)]=ink; C[fr&(X<.8)&(l[1]>7-q_)&(l[1]<13.4-q_)]=ink
        im=np.zeros((H*W,3),F); im[I]=C; im=im.reshape(H,W,3); Z=np.where(hit,t,-60).reshape(H,W); mat=grid(w,-1); fold=np.zeros((H,W),bool)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): fold|=A&sh(A,dy,dx)&(mat==0)&((sh(Z,dy,dx)-Z>3.4)&((sh(pt,dy,dx)!=pt)|(sh(Z,dy,dx)-Z>(99 if q['snout'] else 11)))|(pt==1)&(sh(pt,dy,dx)>=2)&(np.abs(sh(Z,dy,dx)-Z)>.9)|(pt>=1)&(sh(pt,dy,dx)==0)&(sh(Z,dy,dx)-Z>-2))
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): fold|=(pt==0)&(mat==0)&sh(mat==1,dy,dx)          # a line round the eyes
        for k,(c0,dr,gaps) in zip((2,3),s.toes):             # short strokes between the toes
            d2=np.array(dr[:2],float); d2/=np.linalg.norm(d2); n2=np.array((-d2[1],d2[0])); m=pt==k
            for g in gaps:
                e=[u for u in np.arange(0,24,.4) if (lambda v:0<=int(v[1])<H and 0<=int(v[0])<W and m[int(v[1]),int(v[0])])((np.array(c0[:2])+d2*u+n2*g+(HX,HY))*z)]
                for u in np.arange((max(e) if e else 0)-5.5,(max(e) if e else 0)+.3,.4) if e else (): v=(np.array(c0[:2])+d2*u+n2*g*(1+.02*u)+(HX,HY))*z; fold[int(v[1]),int(v[0])]|=m[int(v[1]),int(v[0])]
        im[fold]=ink; o=np.zeros((H,W),bool)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): o|=sh(A,dy,dx)
        o&=~A; o[0]=False; im[o]=ink; A=A|o
        if q['wet']>.3:
            for dx,dy in((-34,-6),(-27,14),(-9,-24),(8,-19),(27,-12),(30,12),(-14,24),(13,27),(-36,34),(32,40),(4,43)):
                y0,x0=int((q['hy']+dy+HY)*z),int((q['hx']+dx+HX)*z); g=max(1,round(z)); im[y0-3*g:y0+4*g,x0-2*g:x0+3*g][DROP.repeat(g,0).repeat(g,1)==1]=ink; A[y0-3*g:y0+4*g,x0-2*g:x0+3*g]|=DROP.repeat(g,0).repeat(g,1)>0; im[y0-3*g:y0+4*g,x0-2*g:x0+3*g][DROP.repeat(g,0).repeat(g,1)==2]=rgb('6EC4F6'); im[y0-3*g:y0+4*g,x0-2*g:x0+3*g][DROP.repeat(g,0).repeat(g,1)==3]=rgb('FFFFFF')
        for sg in(() if q['only'] else (-1,1)):
            for k in range(3):
                L0=np.array((sg*(20 if q['lips']==2 else 12),10.5+k*1.8,27.)); L1=np.array((sg*(33+2*k),6+k*5.5-q_*3+q['frown']*3+q['wet']*7,20.)); p2=[]
                for L_ in(L0,(L0+L1)/2-np.array((0,1.6,0)),L1): v_=s.R@(L_*np.array((c['w'],c['h']*q['sq'],1)))*HS; p2.append((v_[0]+q['hx']+HX,v_[1]+q['hy']+HY))
                for u in np.linspace(0,1,round(70*z)):
                    bx=(1-u)**2*p2[0][0]+2*u*(1-u)*p2[1][0]+u*u*p2[2][0]; by=(1-u)**2*p2[0][1]+2*u*(1-u)*p2[1][1]+u*u*p2[2][1]; i,j_=int(by*z),int(bx*z)
                    if 0<=i<H and 0<=j_<W: im[i,j_]=rgb('FFFFFF') if s.who!='countess' else rgb('B4B2D6'); A[i,j_]=True
        pm=pt>=2; pm|=o&(sh(pm,1,0)|sh(pm,-1,0)|sh(pm,0,1)|sh(pm,0,-1)); return Image.fromarray(np.dstack([np.clip(im,0,255),A*255]).astype('uint8')),pm
# moods: what differs from POSE
MOOD=dict(
 bored=dict(hy=7.,hx=-3.,roll=-.13,yaw=.34,pitch=.10,by=5.,lu=.46,ll=.10,tilt=.05,lx=.9,ly=.15,pupil=.05,brow=-.2,smile=-.55,ear=.10,sq=.97),
 curious=dict(hy=0.,hx=2.,roll=.05,yaw=.46,pitch=.10,lu=.14,lx=.9,ly=.7,pupil=.5,brow=.5,smile=.1,sq=1.),
 eager=dict(hy=-8.,hx=9.,roll=.10,yaw=.40,pitch=.02,bx=4.,by=-5.,lu=0.,lx=.8,ly=.6,pupil=1.,brow=1.2,jaw=.70,mw=.95,tongue=0.,cheek=.5,smile=.9,sq=1.05),
 happy=dict(hy=0.,hx=1.,roll=.16,yaw=.10,pitch=-.14,by=-1.,lu=.02,ll=.0,lu2=.36,ll2=.20,lx=.05,ly=-.12,pupil=1.15,iris=.95,brow=.4,cheek=.5,ear=.95,wide=.04,lips=1,arm=0.,point=0.),
 bliss=dict(hy=3.,hx=0.,roll=-.30,yaw=-.10,pitch=-.06,by=0.,lu=.47,ll=.20,tilt=-.16,lx=.15,ly=.12,pupil=1.1,iris=.95,cheek=1.,smile=.9,mw=.35,earl=.6,wide=.07,sq=.96,arm=0.,point=0.),
 cross=dict(hy=0.,hx=0.,roll=.05,yaw=.03,pitch=-.05,by=0.,lu=.15,ll=.13,lx=0.,ly=-.05,pupil=1.15,iris=.93,cheek=.8,wide=.08,lips=2,sq=.98,arm=0.,point=0.),
 impatient=dict(hy=3.,hx=2.,roll=.10,yaw=.62,pitch=.02,by=3.,lu=.43,ll=.24,tilt=-.12,lx=-.35,ly=.1,pupil=.75,iris=.86,frown=.7,ear=.35,snout=1.,wide=.05,lips=3,sq=.98),
 soaked=dict(hy=2.,yaw=0.,roll=0.,pitch=.02,lu=.17,ll=.15,lx=0.,ly=0.,pupil=1.75,iris=.97,rim=1.,wide=-.07,lips=4,wet=1.,sq=1.02,arm=0.,point=0.))
def pose(mood,**k): return {**POSE,**MOOD[mood],'gone':1.,**k}
TIP=16.                                                    # the row of the hand's picture that belongs on the line
def hand(who): return Cat(who,{**POSE,'only':1.,'ay':TIP-HY+6.2}).draw()[0]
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
