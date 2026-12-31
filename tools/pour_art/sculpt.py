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
    lu2=0.,ll2=0.,earl=0.,iris=.76,rim=0.,wide=0.,snout=0.,lips=0,es=1.,ex=1.,ey=0.,ns=0.,neck=0.,jowl=0.,eh=1.,ehl=1.,shaka=0.,chad=0.,nd=0.,eol=0.,eor=0.,         # nd: nose and mouth sit lower; eol, eor: how far the left and right ear lean out
          # the right eye's own lids, the left ear alone, iris size, pale rings, head width, longer nose, mouth: 0 usual 1 goofy 2 flat smile 3 long frown 4 small and blank
    wet=0.,only=0.,gone=0.)                                 # gone: the pointing arm is left out; only: nothing but that hand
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
CALL=[(78,700),(83,687),(95,682),(110,683),(125,690),(139,704),(151,720),(160,710),(168,697),(182,685),(202,677),(222,675),(235,682),(241,699),(255,703),(265,714),(265,729),(279,734),(287,754),(303,745),(320,739),(332,744),(334,756),(325,769),(306,781),(285,795),(262,808),(240,826),(217,840),(203,858),(198,885),(198,930),(198,1010),(103,1010),(103,930),(102,885),(100,850),(103,828),(118,813),(131,800),(132,780),(127,762),(116,745),(100,726),(85,715)]
FOLDS=[((204,718),(222,714),(241,699)),((233,743),(247,740),(266,729)),((252,775),(268,769),(288,754))]
def call_me(im,A,z,at,k=4.9):
    """The yellow 'call me' hand, drawn as one outline: thumb and little finger out, three short curled fingers with a fold under each."""
    from PIL import ImageDraw
    H,W=A.shape; n=len(CALL); P=[]; q=4
    for i in range(n):                                      # a soft curve through the points
        p0,p1,p2,p3=(np.array(CALL[(i+j)%n],float) for j in(-1,0,1,2))
        for u in(0,.25,.5,.75): P.append(.5*(2*p1+(p2-p0)*u+(2*p0-5*p1+4*p2-p3)*u*u+(3*p1-p0-3*p2+p3)*u**3))
    at_=lambda v:(((v[0]-78)/k+at[0])*z,((v[1]-672)/k+at[1])*z); g=Image.new('L',(W*q,H*q)); ImageDraw.Draw(g).polygon([tuple(c*q for c in at_(v)) for v in P],fill=255); m=np.asarray(g.resize((W,H),Image.BOX))>127
    sh=lambda M,dy,dx:np.roll(M,(dy,dx),(0,1)); o=(sh(m,1,0)|sh(m,-1,0)|sh(m,0,1)|sh(m,0,-1))&~m; o[0]=False; e=max(1,round(z)); A[m|o]=True; im[o]=rgb('5E2E10'); im[m]=rgb('FFCB45'); im[m&~sh(m,-3*e,-2*e)]=rgb('F0A52C'); im[m&~sh(m,2*e,1*e)&sh(m,-4*e,-4*e)]=rgb('FFE288')
    g=Image.new('L',(W,H)); d=ImageDraw.Draw(g)
    for f in FOLDS: d.line([at_(v) for v in f],fill=255,width=e)
    fo=np.asarray(g)>127; up=sh(fo,-e,0)&m&~fo; im[up]=rgb('F0A52C'); im[fo&(m|o)]=rgb('9A5412')
class Cat:
    def __init__(s,who,pose):
        s.who=who; s.q={**POSE,**pose}; s.c={**CATS[who],'w':CATS[who]['w']*(1+s.q['wide'])}; s.R=turn(s.q).astype(F); q=s.q; s.er=10.8*q['es']; s.E=[(sg*13.8*q['ex'],-3.+q['ey'],16.6+10.8*(1-q['es'])*.9) for sg in(-1,1)]     # es, ex, ey: eye size, spacing, height; ns: a painted nose of that size; neck, jowl: thicker; eh, ehl: ear length
    def local(s,p):
        q,R,c=s.q,s.R,s.c; x,y,z=(p[0]-q['hx'])/HS,(p[1]-q['hy'])/HS,(p[2]-8)/HS; k=1/math.sqrt(q['sq'])
        return [(R[0,0]*x+R[1,0]*y+R[2,0]*z)/(c['w']*k),(R[0,1]*x+R[1,1]*y+R[2,1]*z)/(c['h']*q['sq']),R[0,2]*x+R[1,2]*y+R[2,2]*z]
    def lids(s,l,i):
        """The two lids of an eye: fur that slides over the ball. Also how far each point is from the edge of a lid."""
        q=s.q; e=s.E[i]; sg=(-1,1)[i]; x,y,z=l[0]-e[0],l[1]-e[1],l[2]-e[2]; r=s.er; b=np.sqrt(x*x+y*y+z*z); up=q['lu']; lo=q['ll']
        if i==0 and q['wink']: up=max(up,.50*q['wink']); lo=max(lo,.52*q['wink'])
        if i==1: up=max(up,q['lu2']); lo=max(lo,q['ll2'])
        s0=up*2.1*r-r*1.08; pu=y-s0-q['tilt']*sg*x-.030*x*x*(.1 if q['lips']==8 else 1 if up<.8 else .3); pl=(r*1.08-lo*2.1*r)-y-.030*x*x
        return b,np.maximum(b-(r+1.5),pu),np.maximum(b-(r+1.5),pl),pu,pl
    def head(s,l,full=False):
        q=s.q; X=np.abs(l[0]); m=[X,l[1],l[2]]; ch=q['cheek']; j=q['jaw']; g=np.arctan2(l[1],X); fl=s.c['fluff']*(1-.7*q['wet'])
        d=ell(l,(0,-5,-2),(33,25.5,26)); d=mix(d,ell(m,(18,9-ch*4+q['jowl']*4,6),(16+ch*1.5+q['jowl']*3,12.5+ch+q['jowl']*3,16)),9)
        t=np.abs((g*4.6+.15)%1-.42)/.58; d=d-fl*np.clip((g+.25)*1.6,0,1)*np.clip((1.45-g)*3,0,1)*t*np.clip(1-np.abs(l[2]-2)/22,0,1)
        if q['chad']: d=mix(d,ell(m,(17,20,2),(15,17,17)),8); d=mix(d,ell(l,(0,35,10),(16.5,13,13)),6)      # the heroic jaw
        d=mix(d,ell(l,(0,2+q['snout']*3,21+q['snout']*3),(9,12,9+q['snout']*4)),8)                   # the bridge of the nose
        d=mix(d,ell(m,(13,-13.5-q['brow']*4+q['frown']*2.6,16.5),(11,5,7)),9)      # brows are a fold of the forehead
        d=mix(d,ell(l,(0,16+j*9.5,10),(12+5*q['mw']*min(1,.5+j),7.5+j*4,14)),10)        # the chin gets longer as one piece with the cheeks
        d=mix(d,ell(m,(6.6,11-ch*1.4+q['snout']*2,24+q['snout']*5),(8.8+1.4*q['mw'],6.9,8.6)),3.6)          # the two cushions of the muzzle
        if q['ehl']<.35 or q['lips']==7: d=mix(d,ell(l,(0,-9,-2),(28+4*(q['lips']==7),26,24)),6)      # a round skull where the ears are out of sight
        for i,sg in enumerate((-1,1)):
            if (q['ehl'],q['eh'])[i]<.35: continue
            e=max(q['ear'],q['earl']) if i==0 else max(q['ear'],q['ear2']); H=s.c['ear']*(q['ehl'] if i==0 else q['eh']); base=(sg*20,-17+e*3,-2); eo=(q['eol'],q['eor'])[i]; tip=(sg*(28+e*17+eo),(-41*H)+e*25,-3-e*8)
            f=[l[0],l[1],(l[2]+2)*1.7-2]; a=cap(f,base,tip,13.5-5.*(q['lips']==7),1.6); a=np.maximum(a,-cap([l[0],l[1],l[2]],(base[0]+sg*.5,base[1]+3,9.5),(tip[0]*.97,tip[1]*.93,5),9.2,.8)); d=mix(d,a,6)
        if q['shaka']:                                      # the tufts that stick out of the goofy one
            for a_,b_,w_ in(((25,-13),(43,-19),4),((27,-7),(52,-9),5),((26,0),(45,3),4),((25,6),(41,11),4),((13,-25),(16,-38),3.5),((18,-23),(25,-35),3.5),((8,-27),(8,-34),3)): d=mix(d,cap(l,(*a_,2),(*b_,2),w_,.3),3)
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
        d=ell(p,(x-1,y+52,-10),(25*c,30,20)); d=mix(d,ell(p,(x*.4-2,y*.5+102,-8),(42*c,48,28)),20); d=mix(d,cap(p,(hx,hy+8,-4),(x,y+44,-8),23+q['neck']*6,21*c+q['neck']*5),14)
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
        a2=np.full(h.shape,99.,F)                           # no cat shows its left paw (kiki)
        if s.q['only']: T=(s.q['ax'],s.q['ay'],27.); h=b=a2=np.full(h.shape,99.,F); a=mix(cap(p,(T[0]-9,T[1]+100,27),(T[0]-2,T[1]+4,27),16,9.6),s.paw(p,T,(1,-.10,.12),1.9,1.14),4); s.toes=[(T,(1,-.10,.12),(1.8,6.6)),(T,(1,0),())]
        f=mix(h,b,5); f=mix(f,mix(a,b,5) if False else a,2.6); f=mix(f,a2,2.6)
        E=np.full(h.shape,99.,F)
        for e in s.E: E=np.minimum(E,np.sqrt((l[0]-e[0])**2+(l[1]-e[1])**2+(l[2]-e[2])**2)-s.er)
        q=s.q; j=q['jaw']; X=np.abs(l[0]); N=ell(l,(0,4.6-q['cheek']+q['snout']*2,30.5+q['snout']*6),(4.4,3.,3.4)); T=np.full(h.shape,99.,F); K=T
        if q['only']: E=T; N=T
        if q['ns']: N=T
        return l,h,b,a,a2,f,E,N,T,K
    def dist(s,p): r=s.parts(p); return np.minimum.reduce([r[5],r[6],r[7],r[8],r[9]])
    def draw(s,z=1.):
        """A flat drawing: plain colours, one shade along the lower right edge, dark lines. Returns it and the mask of the arms."""
        H,W=round(CH*z),round(CW*z); yy,xx=np.mgrid[0:H,0:W]; x=((xx+.5)/z-HX).astype(F).ravel(); y=((yy+.5)/z-HY).astype(F).ravel(); t=np.full(x.shape,62,F); live=np.arange(x.size); hit=np.zeros(x.size,bool)
        for _ in range(110):
            d=s.dist([x[live],y[live],t[live]]); h=d<.12; hit[live[h]]=True; t[live]-=np.where(h,0,np.maximum(d*.72,.1)); live=live[~h&(t[live]>-34)]
            if not live.size: break
        I=np.nonzero(hit)[0]; P=[x[I],y[I],t[I]]; l,h,b,a,a2,f,E,N,T,K=s.parts(P); w=np.argmin(np.stack([f,E,N]),0); part=np.argmin(np.stack([h-3.*s.q['snout']-9.*s.q['chad']-.7*s.q['nd']*(s.q['chad']==0),b,a,a2]),0); q=s.q; c=s.c; X=np.abs(l[0]); hd=part==0; q_=q['cheek']; j=q['jaw']
        A=hit.reshape(H,W); grid=lambda v,e: (lambda g:(g.__setitem__(I,v),g.reshape(H,W))[1])(np.full(H*W,e,np.asarray(v).dtype)); pt=grid(part,-1); sh=lambda m,dy,dx:np.roll(m,(dy,dx),(0,1))
        # the shade is a plain strip inside the lower right edge of each part, and under the chin
        n=max(1,round(z)); shade=np.zeros((H,W),bool)
        for k,wd in((0,4),(1,5),(2,3),(3,3)): m=pt==k; m2=m if k!=1 else pt>=1; shade|=m&~sh(m2,-wd*n,-wd*n)&~(sh(pt>k,-wd*n,-wd*n)&(k<1))
        for u in range(1,1 if q['shaka'] else 8): shade|=(pt>=1)&sh(pt==0,u*n,0)
        sd=shade.ravel()[I]; fl=lambda m,base,dark: C.__setitem__(m,np.where(sd[:,None],rgb(dark),rgb(base))[m])
        C=np.where(sd[:,None],rgb(c['fur'][2]),rgb(c['fur'][3])).astype(F); jag=lambda v,k:np.abs((v/k)%1-.5)*2
        an=np.arctan2(l[1]-12,l[0]); lt=hd&((((X-6.4)/11.5)**2+((l[1]-12-q['nd'])/(8.2+q['nd']*.35))**2<1+.16*jag(an*9,3.2))|((X<(11+4*q['mw']*j))&(l[1]>12+q['nd'])))&(l[2]>6); lt=lt&(q['chad']<.5); ab=np.arctan2(P[1]-q['by']-66,P[0]-q['bx']-1); lt|=(part==1)&(((P[0]-q['bx']-1)/18)**2+((P[1]-q['by']-66)/34)**2<1+.24*jag(ab*20,4)); fl(lt,c['light'][2],c['light'][1])
        if s.who in('gus','captain'):
            st=hd&(l[1]<-10)&(np.abs((l[0]/9+.5)%1-.5)<.24*np.clip((-l[1]-9)/9,0,1))&(X<14); st|=hd&(X>21)&(np.abs(((l[1]+X*.22)/10)%1-.5)<.22*np.clip((X-20)/8,0,1))&(l[1]>-8); dx=np.abs(P[0]-q['bx']); st|=(part==1)&(np.abs(((P[1]-q['by']+dx*.3)/14)%1-.5)<.22*np.clip((dx-17)/12,0,1)); fl(st&~lt,c['mark'][2],c['mark'][1])
            top=q['ay']+16 if q['only'] else 99; ar=(part==2)&(q['only']>0)&(P[1]>top-1)|(part==3)&(q['hold']<.5)&(P[1]>q['by']+40)&(P[1]<62); ax_=P[0]-(q['ax']-5 if q['only'] else -23); fl(ar&(np.abs(((P[1]-top+ax_*.15)/13)%1-.3)<.17*np.clip((ax_+3)/9,0,1)),c['mark'][2],c['mark'][1])
        if s.who=='pearl':
            o=hd&(((l[0]-20)/20)**2+((l[1]+18)/19)**2<1+.2*jag(l[0]+l[1],5)); fl(o&~lt,'F6A850','DC7E38'); o=hd&(((l[0]+27)/13)**2+((l[1]+10)/16)**2<1+.2*jag(l[0]-l[1],5)); fl(o&~lt,'6A5E78','4E445E'); o=(part==1)&(((P[0]+30)/16)**2+((P[1]-80)/20)**2<1+.2*jag(P[0]+P[1],5)); fl(o,'F6A850','DC7E38')
        ii=hd&(X>13)&(l[1]<-20)&(l[2]>-3)&(np.abs(X-(20+(-l[1]-19)*.27))<np.clip((l[1]+41*c['ear'])*.36,0,8))&(q['ear']<.45)&(l[2]<11)&(q['eol']+q['eor']==0)&((q['ehl'] if s.q['ehl']<.6 else 1.)*(l[0]<0)+(q['eh'] if q['eh']<.6 else 1.)*(l[0]>=0)>.6); fl(ii,'E8949A','C86C7C')
        if q['eol']+q['eor']:                               # the inside of ears that lean out
            for i,sg in enumerate((-1,1)):
                e=max(q['ear'],q['earl']) if i==0 else max(q['ear'],q['ear2']); H_=c['ear']*(q['ehl'] if i==0 else q['eh']); B=np.array((sg*21.,-17+e*3)); D_=np.array((sg*(28+e*17+(q['eol'],q['eor'])[i]),-41*H_+e*25))-B; Lg=np.hypot(*D_); D_/=Lg; u_=(l[0]-B[0])*D_[0]+(l[1]-B[1])*D_[1]; p_=np.abs(-(l[0]-B[0])*D_[1]+(l[1]-B[1])*D_[0]); fl(hd&(l[2]<13)&(u_>.24*Lg)&(u_<.93*Lg)&(p_<(8.2-3.6*(q['lips']==7))*(1-u_/Lg)*1.05),'E8949A','C86C7C')
        if q['wet']>.3 and not q['rim']: wt=P[1]<q['hy']+6+6*np.sin(P[0]*.45)+3*np.sin(P[0]*1.1); C[wt]=C[wt]*.72+rgb('3F9CE8')*.28
        if q['lips']==7: fl(hd&(X<1.8+.075*np.clip(l[1]+17,0,26)**1.45)&(l[1]<16)&(l[2]>4)&(l[1]>-24),c['light'][2],c['light'][1])
        if q['rim']:
            for e in s.E: o=hd&(l[2]>4)&(np.hypot((l[0]-e[0])*.92,l[1]-e[1])<s.er+1.5); fl(o,c['light'][2],c['light'][1])
        ink=rgb(c['fur'][0])*.5+rgb('120A18')*.5; ln=.85 if z<1.3 else .8
        for i in range(2):                                  # eyes: flat white, flat colour, pupil, one shine
            ex=s.E[i]; bd,_,_,pu,pl=s.lids(l,i); near=np.hypot(l[0]-ex[0],l[1]-ex[1])<13; ey=(w==1)&(np.sign(l[0])==(-1,1)[i])
            dv=np.stack([l[0]-ex[0],l[1]-ex[1],l[2]-ex[2]],-1)/s.er; lk=np.array((q['lx']*.62,q['ly']*.62,1.)); lk/=np.linalg.norm(lk); rx=np.array((lk[2],0,-lk[0])); rx/=np.linalg.norm(rx); ry=np.cross(lk,rx); a1,b1=dv@rx,dv@ry
            C[ey]=rgb('FFFAF0'); ir=ey&(np.hypot(a1,b1)<q['iris']); C[ir]=rgb(c['eye'][1]); pp=ey&((a1/(.16+.40*q['pupil']))**2+(b1/max(.60,.16+.40*q['pupil']))**2<1); C[pp]=rgb('140C18'); gl=ey&(np.hypot(a1+.24,b1+.32)<.20); C[gl]=rgb('FFFFFF')
            if q['lips']==7: C[ir&~pp]=rgb('5A3A2C'); C[ey&~ir]=rgb('5A3A2C')
            if q['lips']==4:                                # empty eyes: no shine, only a dull grey reflection, and a tired fold below
                C[gl]=rgb('140C18'); C[ey&(np.hypot(a1,b1)<.98)&(np.hypot(a1,b1)>.70)]=rgb(c['eye'][0])*.45+rgb('201820')*.55; C[ey&(np.abs(a1)<.34)&(np.abs(b1+.30)<.085)]=rgb('6E6878'); fo=(w==0)&hd&(l[2]>3)&(np.sign(l[0])==(-1,1)[i])&(np.abs(np.hypot((l[0]-ex[0])*.92,l[1]-ex[1])-s.er-3.2)<.55)&(l[1]>ex[1]+5.5); C[fo]=rgb(c['fur'][2])
            ed=(w==0)&near&(l[2]>ex[2]-3)&hd&(bd<s.er+3.2)&((np.abs(pu)<1.25)&(pl<2.2)|(np.abs(pl)<.8)&(pu<2.2)); C[ed]=ink
        C[w==2]=rgb(c['nose']); fr=hd&(l[2]>3)&(w==0)
        # the mouth is drawn on a flat sheet in front of the face, so its lines stay smooth when the head turns
        R_=s.R; z0=26.+q['snout']*6; u_=(P[0]-q['hx'])/HS-R_[0,2]*z0; v_=(P[1]-q['hy'])/HS-R_[1,2]*z0; dt=R_[0,0]*R_[1,1]-R_[0,1]*R_[1,0]; k_=1/math.sqrt(q['sq']); l=[(R_[1,1]*u_-R_[0,1]*v_)/dt/(c['w']*k_),(R_[0,0]*v_-R_[1,0]*u_)/dt/(c['h']*q['sq']),l[2]]; X=np.abs(l[0])
        yc=12.6-q_*1.4+3.4*np.sin(np.clip(X/7.6,0,1)*math.pi)-np.clip(X-7.6,0,9)*q['smile']*.95+np.clip(X-7.6,0,9)**2*.02; wd=7.8+5.2*q['mw']
        lp=q['lips']; dn=q['snout']*2; dk=lambda m:C.__setitem__(m,(C*.80+ink*.20)[m]); n_=q['ns']; ny=3.6+dn*.6+q['nd']
        if lp==3: C[fr&(np.abs(l[0])<3.2+np.clip(l[1]+10,0,12)*.17)&(l[1]>-11)&(l[1]<ny)]=rgb(c['fur'][2])                                       # the long bridge of the nose
        if lp==3: C[fr&(l[0]<-7)&(l[0]>-21)&(np.abs(l[1]-(5.2-.018*(l[0]+13)**2*-1))<.6)]=rgb(c['fur'][1])                      # a fold under the eye
        if lp==4: C[fr&(np.abs(X-(3.4+.028*np.clip(-l[1]+3,0,30)**2))<.75)&(l[1]>-11)&(l[1]<3)]=rgb(c['fur'][1])                # two lines from the nose to the brows
        if n_:                                              # a broad nose with nostrils
            hw=5.6*n_*(1-np.clip((l[1]-ny)/(5.2*n_),0,1)**1.4)*np.where(l[1]<ny,np.sqrt(np.clip(1-((l[1]-ny)/(2.2*n_))**2,0,1)),1); no=fr&(X<hw)&(l[1]<ny+5.0*n_); nl=fr&(X<hw+1.1)&(l[1]>ny-2.4*n_-.6)&(l[1]<ny+5.0*n_+1)&~no
            C[nl]=(C*.55+ink*.45)[nl]; C[no]=rgb(c['nose']); C[no&(l[1]<ny-.6*n_)&(X<3*n_)]=rgb(c['nose'])*.6+rgb('FFFFFF')*.4; C[no&(np.hypot((X-3.1*n_)/1.5,(l[1]-ny-.9*n_)/.95)<1.*n_)]=ink
        pb=ny+5.0*n_ if n_ else 7.
        if lp==1:                                           # goofy: puffy lips, a crooked gap that climbs to the right, the tongue in it
            x0=l[0]; yl=l[1]+.16*x0; top=pb+1.6+3.4*np.sin(np.clip(X/8.4,0,1)*math.pi)+np.clip(X-8.4,0,9)*.1; lo=top+np.where(x0<4,8.2*np.sqrt(np.clip(1-((x0+2.5)/8.5)**2,0,1)),3.6*np.sqrt(np.clip(1-((x0-7.5)/6.5)**2,0,1))); mo=fr&(x0>-10.5)&(x0<14)&(yl>top)&(yl<lo); C[mo]=rgb('2A0E1A')
            C[fr&(x0>-10.8)&(x0<14.2)&(np.abs(yl-lo)<ln)&(yl>top-.6)]=ink; tx=x0+3.2; tq=lambda g:fr&(yl>top)&((np.abs(tx)<4.6+g)&(yl<pb+9)|(np.hypot(tx/(4.6+g),(yl-pb-9)/(4.4+g))<1)&(yl>=pb+9)); C[tq(1.1)]=ink; tg=tq(0); C[tg]=rgb('E8808E'); C[tg&(tx>1.8)]=rgb('C65C72'); C[tg&(np.abs(tx+.6)<.55)&(yl<pb+10)]=rgb('B84A62')
            C[fr&(x0>-12)&(x0<15.)&(np.abs(yl-top)<ln)]=ink; C[fr&(X<.8)&(l[1]>pb-.5)&(yl<pb+2)]=ink
        elif lp==2:                                         # the polite smile: one long flat line right under the nose
            ym=pb+2.6-.0075*X**2; un=fr&(X<16-.9*(l[1]-ym))&(l[1]>ym)&(l[1]<ym+6.); C[un]=(C*.86+rgb('B08088')*.14)[un]; C[fr&(X<19)&(np.abs(l[1]-ym)<ln)]=rgb('8A4A5C')*.6+ink*.4; C[fr&(X<14)&(np.abs(l[1]-ym-1.6)<.75)]=rgb('E0A0A4') if s.who!='countess' else rgb('8A5A80'); C[fr&(np.abs(X-19.4+.25*(l[1]-ym))<.75)&(np.abs(l[1]-ym+1.2)<2.6)]=ink; C[fr&(X<.8)&(l[1]>pb-.5)&(l[1]<ym)]=ink
        elif lp==3:                                         # not amused: a long line that sinks at the ends
            ym=pb+1.8+.016*np.clip(X-2,0,30)**2; C[fr&(X<17)&(np.abs(l[1]-ym)<ln*1.1)]=ink; C[fr&(X<.8)&(l[1]>pb-.5)&(l[1]<ym)]=ink
        elif lp==4:                                         # blank: a short flat line
            ym=pb+2.8+.022*X**2; C[fr&(X<8.5)&(np.abs(l[1]-ym)<ln)]=ink; C[fr&(X<.8)&(l[1]>pb-.5)&(l[1]<ym)]=ink
        elif lp==6:                                         # the heroic one: full lips, hollow cheeks, a square chin
            fm=hd&(w==0); y_=l[1]; ym=pb+7.6+.9*np.sin(np.clip(X/3.4,0,1)*math.pi)-.010*X**2; g=fr&(X<4.6-.10*np.abs(y_-2))&(y_>-8)&(y_<ny-2); C[g]=(C*.62+rgb(c['nose'])*.38)[g]
            C[fm&(X<8.6)&(y_<=ym)&(y_>ym-3.0*(1-(X/8.6)**2)-.2)]=rgb('D87880'); C[fm&(X<8.4)&(y_>ym)&(y_<ym+4.4*np.sqrt(np.clip(1-(X/8.4)**2,0,1)))]=rgb('F2A2A4'); C[fm&(X<9.6)&(np.abs(y_-ym)<ln*.8)]=ink; C[fr&(X<.8)&(y_>pb-.5)&(y_<ym-2.8)]=ink
            cx=np.interp(y_,(9,13,18,25,31,36),(30,24.5,20.5,20,18.6,17.3)); g=fm&(X>cx)&(X<cx+4.4)&(y_>11)&(y_<33); C[g]=(C*.78+ink*.22)[g]; C[fm&(np.abs(X-cx)<1.)&(y_>9)&(y_<36)]=ink
            un=np.interp(X,(0,8,13,16,17.5,40),(47.5,47,44.5,40,34,28)); g=fm&(y_>un)&(y_>25)&(X>9.*0); C[g]=(C*.74+ink*.26)[g]; g=fm&(X<18)&(y_>32)&((np.abs(y_-un)<.9)|(np.abs(X-np.interp(y_,(32,36,40,44.5),(17.6,17.2,16,13)))<.8)&(y_<44.5)); C[g]=ink; g=fm&(X>4)&(X<14)&(np.abs(y_-un+2.6)<.8); C[g]=(C*.86+ink*.14)[g]
            g=fm&(X<.7)&(y_>pb+19)&(y_<pb+24); C[g]=(C*.55+ink*.45)[g]; g=fm&(X<6.5-.5*(y_-ym-6))&(np.abs(y_-ym-7.)<.9); C[g]=(C*.78+ink*.22)[g]
            for e_ in s.E: g=fm&(np.abs(l[1]-(e_[1]-4.9)+.24*(X-14))<1.05)&(np.abs(l[0]-e_[0])<8.4); C[g]=rgb(c['light'][1])                               # pale lids
        elif lp==7:                                         # excuse me?: a heavy brow, a big nose and a small open mouth
            y_=l[1]; top=pb+2.6+.62*X; lo=pb+12.4-.055*X**2; mo=fr&(X<9)&(y_>top)&(y_<lo); C[mo]=rgb('4A1A26'); C[mo&(y_>lo-4.8+.02*X**2)]=rgb('E8909A'); C[fr&(X<9.4)&(np.abs(y_-top)<ln*1.2)]=ink; g=fr&(X<9)&(np.abs(y_-lo)<ln*.8)&(y_>top); C[g]=ink; C[fr&(X<.8)&(y_>pb-.5)&(y_<pb+2.8)]=ink
            hh=hd&(w==0)&(l[2]>0)
            for a_,b_,w_ in(((4.5,-13.),(8.5,-24),1.5),((9.,-14),(13.5,-22.5),1.2)): g=hh&(cap([X,y_,y_*0],(*a_,0),(*b_,0),w_,.6)<0); C[g]=rgb(c['mark'][2] if s.who!='pearl' else 'A89CB4')          # a worried forehead
            for e_ in s.E: g=hh&(np.abs(y_-(e_[1]-6.6)+.05*(X-9)-.012*np.clip(X-15,0,20)**2)<1.3)&(X>7)&(X<25); C[g]=(C*.52+ink*.48)[g]; g=hh&(np.abs(y_-(e_[1]+6.6)+.030*(X-15)**2)<.7)&(X>8)&(X<23); C[g]=(C*.70+ink*.30)[g]
        elif lp==8:                                         # looking away: puffy lips, a small mouth that turns down
            y_=l[1]; ym=pb+3.0+np.where(l[0]<0,.036*X**2,.03*X); lx_=np.where(l[0]<0,8.6,5.2); mz=fr&(np.abs(np.hypot((X-6.6)/9.4,(y_-pb+.4)/6.6)-1)<.075)&(X>7)&(y_>pb-4.); C[mz]=(C*.72+ink*.28)[mz]; C[fr&(X<lx_)&(np.abs(y_-ym)<ln)]=ink; C[fr&(X<.8)&(y_>pb-.5)&(y_<ym)]=ink; g=fr&(X<4.5)&(np.abs(y_-pb-8.4+.05*X**2)<.6); C[g]=(C*.6+ink*.4)[g]
        elif lp==5:                                         # smug: a tiny curl
            ym=pb+1.6+1.9*np.sin(np.clip(X/4.6,0,1.)*math.pi)-np.clip(X-4.6,0,5)*.8; C[fr&(X<6.8)&(np.abs(l[1]-ym)<ln)]=ink; C[fr&(X<.8)&(l[1]>pb-.5)&(l[1]<pb+2)]=ink
        else:
            if j>.05:                                           # an open mouth is painted on the face: the lip line above, a round bowl below
                lo=yc-3.4*np.sin(np.clip(X/7.6,0,1)*math.pi)+2+(5+j*15)*np.sqrt(np.clip(1-(X/wd)**2,0,1)); mo=fr&(X<wd)&(l[1]>yc)&(l[1]<lo); C[mo]=rgb('4A1428')
                ty=lo-3.5-j*3.5+X*X*.05; C[mo&(l[1]>ty)]=rgb('EE7C8C')
                if q['tongue']>.1: L=fr&(((l[0]-2.5)/5.6)**4+((l[1]-(12+j*13))/(5+q['tongue']*7))**4<1)&(l[1]>12+j*9); Lo=fr&(((l[0]-2.5)/6.7)**4+((l[1]-(12+j*13))/(6.1+q['tongue']*7))**4<1)&(l[1]>12+j*9); C[Lo&~L&~(mo&(l[1]<ty))]=ink; C[L]=rgb('EE7C8C'); C[L&(np.abs(l[0]-2.5)<.6)&(l[1]<12+j*13+3)]=rgb('C4526C')
                te=mo&(np.abs(X-7.2)<np.clip(2.2-(l[1]-yc-.6)*.42,0,3)); C[te]=rgb('FFFFFF'); C[fr&(X<wd+.6)&(np.abs(l[1]-lo)<ln)&(l[1]>yc)&~((q['tongue']>.1)&(np.abs(l[0]-2.5)<6))]=ink
            C[fr&(X<wd)&(np.abs(l[1]-yc-.4)<ln)]=ink; C[fr&(X<.8)&(l[1]>7-q_)&(l[1]<13.4-q_)]=ink
        im=np.zeros((H*W,3),F); im[I]=C; im=im.reshape(H,W,3); Z=np.where(hit,t,-60).reshape(H,W); mat=grid(w,-1); fold=np.zeros((H,W),bool)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): fold|=A&sh(A,dy,dx)&(mat==0)&((sh(Z,dy,dx)-Z>3.4)&((sh(pt,dy,dx)!=pt)|(sh(Z,dy,dx)-Z>(99 if q['snout'] else 11)))|(pt==1)&(sh(pt,dy,dx)>=2)&(np.abs(sh(Z,dy,dx)-Z)>.9)|(pt>=1)&(sh(pt,dy,dx)==0)&(sh(Z,dy,dx)-Z>-2)&(q['shaka']<.5))
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): fold|=(pt==0)&(mat==0)&sh(mat==1,dy,dx)          # a line round the eyes
        for k,(c0,dr,gaps) in zip((2,3),s.toes):             # short strokes between the toes
            d2=np.array(dr[:2],float); d2/=np.linalg.norm(d2); n2=np.array((-d2[1],d2[0])); m=pt==k
            for g in gaps:
                e=[u for u in np.arange(0,24,.4) if (lambda v:0<=int(v[1])<H and 0<=int(v[0])<W and m[int(v[1]),int(v[0])])((np.array(c0[:2])+d2*u+n2*g+(HX,HY))*z)]
                for u in np.arange((max(e) if e else 0)-5.5,(max(e) if e else 0)+.3,.4) if e else (): v=(np.array(c0[:2])+d2*u+n2*g*(1+.02*u)+(HX,HY))*z; fold[int(v[1]),int(v[0])]|=m[int(v[1]),int(v[0])]
        im[fold]=ink; o=np.zeros((H,W),bool)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): o|=sh(A,dy,dx)
        o&=~A; o[0]=False; im[o]=ink; A=A|o
        for sg in(() if q['only'] else (-1,1)):
            for k in range(3):
                L0=np.array((sg*(20 if q['lips']==2 else 23 if q['chad'] else 12),10.5+k*1.8+q['nd'],27.)); L1=np.array((sg*(33+2*k),6+k*5.5+q['nd']-q_*3+q['frown']*3+q['wet']*7,20.)); p2=[]
                for L_ in(L0,(L0+L1)/2-np.array((0,1.6,0)),L1): v_=s.R@(L_*np.array((c['w'],c['h']*q['sq'],1)))*HS; p2.append((v_[0]+q['hx']+HX,v_[1]+q['hy']+HY))
                for u in np.linspace(0,1,round(70*z)):
                    bx=(1-u)**2*p2[0][0]+2*u*(1-u)*p2[1][0]+u*u*p2[2][0]; by=(1-u)**2*p2[0][1]+2*u*(1-u)*p2[1][1]+u*u*p2[2][1]; i,j_=int(by*z),int(bx*z)
                    if 0<=i<H and 0<=j_<W: im[i,j_]=rgb('FFFFFF') if s.who!='countess' else rgb('B4B2D6'); A[i,j_]=True
        if q['shaka']: call_me(im,A,z,(-43+HX,33+HY))
        pm=pt>=2; pm|=o&(sh(pm,1,0)|sh(pm,-1,0)|sh(pm,0,1)|sh(pm,0,-1)); return Image.fromarray(np.dstack([np.clip(im,0,255),A*255]).astype('uint8')),pm
# moods: what differs from POSE
MOOD=dict(
 bored=dict(hy=7.,hx=-3.,roll=-.13,yaw=.34,pitch=.10,by=5.,lu=.46,ll=.10,tilt=.05,lx=.9,ly=.15,pupil=.05,brow=-.2,smile=-.55,ear=.10,sq=.97),
 curious=dict(hy=0.,hx=2.,roll=.05,yaw=.46,pitch=.10,lu=.14,lx=.9,ly=.7,pupil=.5,brow=.5,smile=.1,sq=1.),
 eager=dict(hy=-8.,hx=9.,roll=.10,yaw=.40,pitch=.02,bx=4.,by=-5.,lu=0.,lx=.8,ly=.6,pupil=1.,brow=1.2,jaw=.70,mw=.95,tongue=0.,cheek=.5,smile=.9,sq=1.05),
 happy=dict(hy=1.,hx=1.,roll=.10,yaw=.06,pitch=-.16,by=-1.,lu=.02,ll=.02,lu2=.34,ll2=.22,lx=.05,ly=-.08,pupil=1.75,iris=.96,es=.78,ex=1.16,ey=-3.,ns=1.15,rim=1.,brow=.2,cheek=.2,jowl=.8,neck=1.6,eh=.3,ehl=.3,ear=0.,wide=.02,sq=1.1,lips=1,shaka=1.,arm=0.,point=0.),
 bliss=dict(hy=-9.,hx=0.,roll=0.,yaw=0.,pitch=0.,by=0.,lu=0.42,ll=.22,tilt=-0.16,lx=0.,ly=.02,pupil=.10,iris=1.02,es=0.64,ex=1.03,ey=-1.,ns=1.1,nd=6.5,neck=2.6,chad=1.,lips=6,eh=1.05,ehl=1.05,eol=8.,eor=8.,arm=0.,point=0.),
 cross=dict(sq=1.06,hy=-3.,hx=0.,roll=.02,yaw=0.,pitch=0.,by=0.,lu=0.42,ll=.24,tilt=-0.04,lx=0.,ly=.05,pupil=1.9,iris=1.,es=.78,ex=1.10,ey=-2.,ns=1.6,nd=6.,jaw=.45,cheek=0.,jowl=0.7,neck=1.4,wide=0.08,lips=7,eh=0.92,ehl=0.92,eol=11.0,eor=11.0,arm=0.,point=0.),
 impatient=dict(hy=0.,hx=-2.,roll=-.17,yaw=.40,pitch=-.06,by=0.,lu=.42,ll=.16,tilt=-0.42,lx=-0.22,ly=0.,pupil=.42,iris=1.02,es=.84,ex=1.06,ey=-1.5,ns=1.25,nd=3.0,neck=2.,lips=8,ehl=0.8,eh=0.92,eol=15.0,eor=15.0,sq=.98),
 soaked=dict(cheek=0.0,hy=1.,yaw=0.,roll=0.,pitch=.02,tilt=.05,lu=.27,ll=.17,lx=0.,ly=0.,pupil=1.5,iris=.97,es=.72,ex=1.10,ey=-2.0,ns=1.1,rim=1.,jowl=-0.2,neck=1.2,wide=-0.07,lips=4,wet=0.0,sq=1.02,arm=0.,point=0.))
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
