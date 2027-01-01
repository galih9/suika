"""Day and night pictures of the Ancient Castle with its flames, the portal and the guards: python3 film.py OUT [still|film]."""
import castle
from castle import *
from helmets import wear
import subprocess
S={n:Image.open(big.A+n+'.png').convert('RGBA') for n in ('cats','cat_fun','cat_actions','cat_play')}
T=8.; TAU=2*math.pi; BAY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16.; DIT=np.tile(BAY,(H//4+1,W//4+1))[:H,:W]; yy,xx=np.mgrid[0:H,0:W]
def blit(R,spr,x,y,S_,bias=.8,light=None):
    a=np.asarray(spr).astype(float); h,w=a.shape[:2]; x,y=int(round(x)),int(round(y)); x0,y0,x1,y1=max(x,0),max(y,0),min(x+w,W),min(y+h,H)
    if x1<=x0 or y1<=y0: return
    a=a[y0-y:y1-y,x0-x:x1-x]; sl=(slice(y0,y1),slice(x0,x1)); t=(S_-(np.arange(y0,y1)[:,None]+.5-CY))/2+bias; al=a[...,3:]/255; m=(a[...,3]>10)&(t>R[1][sl]); c=a[...,:3]
    if light is not None: c=c*light[sl]
    R[0][sl]=np.where(m[...,None],R[0][sl]*(1-al)+c*al,R[0][sl]); R[2][sl]|=m&(a[...,3]>200)
MEMO={}
def frame_of(sh,row,col,flip,hat):
    k=(sh,row,col,flip,hat)
    if k not in MEMO:
        f=S[sh].crop((col*24,row*20,col*24+24,row*20+20))
        if hat is None: g=Image.new('RGBA',(24,26)); g.paste(f,(0,6)); f=g
        else: f=wear(f,hat,sh=='cats' and 4<=col<8)
        MEMO[k]=f.transpose(0) if flip else f
    return MEMO[k]
def cat(R,sh,row,col,u,v,z=0,flip=False,hat=None,L=None): x,y=scr(u,v,z); blit(R,frame_of(sh,row,col,flip,hat),x-(11 if flip else 12),y-23,u+v,light=L)
def walk(R,row,hat,z,path,ph,t,L):
    """There and back once, with a short stop to look round at each end."""
    seg=[math.dist(a,b) for a,b in zip(path,path[1:])]; tot=sum(seg); q=(t/T+ph)%1; back=q>=.5; q=(q%.5)*2; stop=q>.86; q=min(q/.86,1)*tot; q=tot-q if back else q; i=0
    while i<len(seg)-1 and q>seg[i]: q-=seg[i]; i+=1
    a,b=path[i],path[i+1]; k=min(q/seg[i],1); du,dv=b[0]-a[0],b[1]-a[1]; u,v=a[0]+du*k,a[1]+dv*k
    if back: du,dv=-du,-dv
    if stop: return u+v,lambda:cat(R,'cat_actions',row,int(t*2)%2,u,v,z,du-dv<0,hat,L)
    return u+v,lambda:cat(R,'cats',row,int(t*8)%4+(4 if du+dv<0 else 0),u,v,z,du-dv<0,hat,L)
# row of the cat, its helmet, how high it walks, its round, where in the round it starts
GUARDS=[(0,0,0,[(-58,76),(-30,76)],.1),(3,1,0,[(12,76),(50,76)],.55),(4,2,0,[(76,52),(76,20)],.3),(1,0,0,[(76,-8),(76,-46)],.7),
 (2,0,28,[(10,53.4),(40,53.4)],.2),(4,1,28,[(53.4,38),(53.4,4)],.65),(1,2,28,[(53.4,-14),(53.4,-46)],.15),(3,0,28,[(-50,53.4),(-32,53.4)],.8),
 (0,1,62,[(-45,-15.5),(-26,-15.5)],.4),(2,2,62,[(29,-20),(29,-44)],.0),(3,0,106,[(-38,-27.5),(14,-27.5)],.35),(0,2,106,[(13,-30),(13,-50)],.8),(4,0,172,[(-24,-33),(0,-33)],.6),
 (1,1,YZ,[(-19,36),(-19,16)],.25),(3,2,YZ,[(-10,12),(-2,30)],.5)]
# sheet, row, frames, place, flipped, helmet: sentries that sit at the bridge, the door and the portal
POSTS=[('cat_actions',2,(0,1),-19,73,0,0,0),('cat_actions',1,(1,0),3.5,73,0,1,0),('cat_actions',4,(0,1),-19.5,8.5,YZ,0,1),('cat_actions',0,(1,0),12.5,20,YZ,0,0),('cat_actions',2,(0,1),-10,-6,74,0,1),('cat_fun',0,(8,9),-45.5,29,YZ,0,2)]
def flame(w,h,t,seed,cyc=None):
    """A tongue of blue fire in hard pixel tones; it comes round again after T seconds."""
    a=np.zeros((h+6,w*2+7,4)); cx=w+3; ph=seed*2.4; n1,n2,n3=cyc or (10+seed%3,14+seed%2,5)
    y,x=np.mgrid[0:h+6,0:w*2+7]; k=(h+5-y)/h; X=x-cx
    top=.84+.13*math.sin(TAU*n1*t/T+ph)+.06*math.sin(TAU*n2*t/T+ph*2); off=(np.sin(k*4.2-TAU*n1*t/T+ph)*.95+np.sin(k*7-TAU*n2*t/T)*.5)*np.clip(k,0,1.2)*w*.34
    q=k/top; wd=w*np.sqrt(np.clip(np.where(q<.24,.45+q*2.3,1.),0,1))*np.clip(1-np.clip((q-.2)/.8,0,1)**1.35,0,1)
    d=np.abs(X-off)/np.maximum(wd,.01); on=(d<=1)&(q<=1)
    heat=(1-d)*.62+(1-q)*.5; pal=[CY_[4],CY_[3],CY_[2],CY_[1],CY_[0]]; a[on,:3]=pick(np.digitize(heat,[.2,.42,.68,.88]),pal)[on]; a[on,3]=255
    for j in range(2 if w>3 else 1):                               # sparks
        f=(t/T*n3+j*.5+seed*.37)%1; sx=int(cx+math.sin(f*5+seed+j)*w*.6); sy=int((h+5)*(1-.45-f*.55))
        if 0<=sy<h+6 and f<.9: a[sy,sx]=[*CY_[1 if f<.5 else 2],255]
    return Image.fromarray(a.astype('uint8'))
def discmap(sc):
    u0,v0,z0,r=PORTAL; zc=z0+r*ZK*.94; a=(xx+.5-CX)/2; v=v0+.5; u=a+v; z=u+v-(yy+.5-CY); m=(np.abs(sc.rgb-CY_[3]).sum(-1)<2)|False
    X,Y=(u-u0)/r,(z-zc)/ZK/r; rr=np.hypot(X,Y); t=sc.t; return m&(rr<1.05)&(np.abs(t-z/2)<1.2)&(z>=z0-1),X,Y,rr
def swirl(X,Y,r,t,cyc=(4,3)):
    an=np.arctan2(Y,X); a=an*3+5.2*np.log(r+.16)-TAU*cyc[0]*t/T; b=an*2+3.4*np.log(r+.2)-TAU*cyc[1]*t/T+1
    q=.5+.5*np.sin(a); q2=.5+.5*np.sin(b); h=q**2.2*.52+q2**3*.26+np.clip(.50-r,0,1)*1.25+np.clip(r-.86,0,1)*1.9-.04
    pal=[C('#12307E'),CY_[4],CY_[3],CY_[2],CY_[1],CY_[0]]; return pick(np.digitize(h+(DIT-.5)*.07,[.14,.30,.50,.74,.98]),pal)
def motes(R,t):
    """Small lights that drift out of the portal and up past the keep."""
    u,v,z,r=PORTAL; rs=np.random.RandomState(5)
    for i in range(16):
        p,a,b,c=rs.rand(4); f=(t/T*(1+i%2)+p)%1; U=u+(a-.5)*2*r*.8+math.sin(f*6+i)*2; V=v+2+b*6*f; Z=z+6+c*18+f*40; x,y=scr(U,V,Z); x,y=int(x),int(y); s=math.sin(f*math.pi)
        if s<.25 or not(0<=x<W-1 and 0<=y<H-1): continue
        if Z/2+V-v+2>R[1][y,x]:
            R[0][y,x]=CY_[0 if s>.7 else 1]; R[2][y,x]=True
            if s>.8 and i%3==0: R[0][y,x+1]=R[0][y+1,x]=R[0][y,x-1]=R[0][y-1,x]=CY_[2]; R[2][y-1:y+2,x]=True; R[2][y,x-1:x+2]=True
MOON=np.array([.36,.41,.66])
def pools(fl):
    """How much of the fires' light, and of the warm light of the windows, reaches each place."""
    B=np.zeros((H,W)); A=np.zeros((H,W)); add=lambda G,u,v,z,r,k:np.maximum(G,k*np.clip(1-np.hypot(xx-scr(u,v,z)[0],(yy-scr(u,v,z)[1])*1.35)/r,0,1)**.8)
    for u,v,z,s in fl: B=add(B,u,v,z+6*s,22+22*s,.95); B=add(B,u,v,max(z-16*s,0),46+18*s,.6)
    u,v,z,r=PORTAL; B=add(B,u,v+6,z+12,54,1.); B=add(B,u-2,v+9,YZ,64,.6); B=add(B,-10,0,YZ+38,34,.5); B=add(B,-12,-22,84,46,.6)
    for u,v,z,r_,k in ((-44,-8,38,26,.55),(36,-30,34,40,.5),(-38,-22,84,26,.5),(5,-22,84,28,.5),(24,-35,84,26,.5),(-18,-28,128,24,.5),(6,-40,128,24,.5),(-46,22,YZ+8,30,.6),(-34,13,YZ+6,26,.5),(-12,-32,190,20,.4)): A=add(A,u,v,z,r_,k)
    return B,A
def scenes():
    castle.DAY=True; d=Scene(); build(d); fl=list(FLAMES); castle.DAY=False; n=Scene(); build(n); castle.DAY=True; sh=Scene.shadows; Scene.shadows=lambda s:None; p=Scene(); build(p); Scene.shadows=sh
    em=np.abs(n.rgb-p.rgb).sum(-1)>12; dark=em&(n.rgb[...,2]>n.rgb[...,0]); magic=np.zeros((H,W),bool)
    for c in CY_[1:]: magic|=np.abs(n.rgb-c).sum(-1)<1.5
    water=(n.t==0); magic&=~water
    B,A=pools(fl)
    st=lambda G:np.clip(np.floor(G*6+DIT)/6,0,1)[...,None]; sb,sa=st(B),st(A)
    L=MOON*(1-np.maximum(sb,sa))+np.maximum(np.array([.66,1.0,1.26])*sb,np.array([1.14,.94,.68])*sa)
    rgb=n.rgb*L; lit=em&~dark; rgb[lit]=n.rgb[lit]; rgb[dark]=n.rgb[dark]*.95; rgb[magic]=n.rgb[magic]
    return [dict(rgb=q.rgb if g is None else g.clip(0,255),t=q.t,a=q.a,L=l,magic=magic,disc=discmap(q),fl=fl) for q,g,l in ((d,None,None),(n,rgb,L))]
STARS=[(int(x*W),int(y*H*.62),k) for x,y,k in np.random.RandomState(3).rand(70,3)]
def frame(B,t,night):
    R=(B['rgb'].copy(),B['t'],B['a'].copy()); L=B['L'] if B['L'] is None else B['L']*.65+np.array([.26,.28,.35])
    puls=.80+.20*math.sin(TAU*2*t/T); m=B['magic']; R[0][m]=(R[0][m]*puls+CY_[3]*(1-puls))
    m,X,Y,r=B['disc']; R[0][m]=swirl(X,Y,r,t)[m]
    J=[]
    for g in GUARDS: J.append(walk(R,*g,t,L))
    for i,(sh,row,c,u,v,z,fl,hat) in enumerate(POSTS): J.append((u+v,lambda a=(sh,row,c[int(t*(1.5 if sh!='cat_fun' else 3)+i*.37)%2],u,v,z,bool(fl),hat):cat(R,*a,L)))
    for i,(u,v,z,s) in enumerate(B['fl']):
        w,h=max(int(round(3.6*s)),2),int(round(15*s)); f=flame(w,h,t,i); x,y=scr(u,v,z); J.append((u+v,lambda f=f,x=x,y=y,s_=u+v,w=w,h=h:blit(R,f,x-w-3.5,y-h-5,s_,1.4)))
    for _,f in sorted(J,key=lambda j:j[0]): f()
    motes(R,t)
    # a soft ring of light round each flame, in two dithered steps
    G=np.zeros((H,W))
    for i,(u,v,z,s) in enumerate(B['fl']):
        x,y=scr(u,v,z+7*s); q=(15 if night else 11)*s*(1+.07*math.sin(TAU*9*t/T+i)); y0,y1,x0,x1=[max(int(e),0) for e in (y-q-1,y+q+2,x-q-1,x+q+2)]; G[y0:y1,x0:x1]=np.maximum(G[y0:y1,x0:x1],np.clip(1-np.hypot(xx[y0:y1,x0:x1]-x,yy[y0:y1,x0:x1]-y)/q,0,1)*(R[1][y0:y1,x0:x1]<(z/2+14)))
    k=(np.floor(G*3+DIT)/3*(.34 if night else .16))[...,None]
    sky=np.array([27,33,74.]) if night else np.array([143,208,240.]); o=np.where(R[2][...,None],R[0].clip(0,255),sky)
    if night:
        for x,y,q in STARS:
            if not R[2][y,x]: o[y,x]=np.array([190,205,240.])*(.45+.55*q*(.6+.4*math.sin(TAU*t/T*(1+int(q*3))+q*40)))
    o=o*(1-k)+np.array([110,215,255.])*k
    return Image.fromarray(o.clip(0,255).astype('uint8'))
if __name__=='__main__':
    out=sys.argv[1]; D,N=scenes(); box_=(0,14,W,H-8)
    for n,B,ng in (('day',D,0),('night',N,1)):
        f=frame(B,2.6,ng).crop(box_); f.resize((f.width*2,f.height*2),0).save(f'{out}/ancient_castle_{n}.png')
        if sys.argv[2]=='film':
            os.makedirs('/tmp/w/fr',exist_ok=True)
            for i in range(80): frame(B,i/10,ng).crop(box_).save(f'/tmp/w/fr/{n}{i:03d}.png')
            q=['ffmpeg','-y','-loglevel','error','-framerate','10','-i',f'/tmp/w/fr/{n}%03d.png','-vf']
            subprocess.run(q+['scale=iw*2:ih*2:flags=neighbor','-c:v','libx264','-crf','17','-pix_fmt','yuv420p','-movflags','+faststart',f'{out}/ancient_castle_{n}.mp4'],check=True)
            subprocess.run(q+['split[a][b];[a]palettegen=max_colors=220:stats_mode=full[p];[b][p]paletteuse=dither=none:diff_mode=rectangle',f'{out}/ancient_castle_{n}.gif'],check=True)
