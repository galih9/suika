"""Day and night at the Grand Summer Tournament, with its cats: python3 film.py OUT [still|film [day|night]]. By day the programme in the
stadium changes: football, athletics, then tug of war with trampolines. At night there's the ceremony, with fireworks."""
import arena
from arena import *
from hats import dress
import subprocess
N=('cats','cat_fun','cat_actions','cat_play','summer_dancers','cat_outfits'); S={n:Image.open(big.A+n+'.png').convert('RGBA') for n in N}; WARD={'cats':0,'cat_actions':1,'cat_play':3,'cat_fun':5}
TAU=2*math.pi; BAY4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16.; DIT=np.tile(BAY4,(H//4+1,W//4+1))[:H,:W]; yy,xx=np.mgrid[0:H,0:W]
SHOWS=('football','athletics','games'); PART=6.; DAYT=18.; NIGHTT=12.
MEMO={}
def spr(sh,row,col,flip=False,hat=None,color=0,shades=False,back=False,shirt=False,turn=False):
    k=(sh,row,col,flip,hat,color,shades,back,shirt,turn)
    if k not in MEMO:
        bx=(col*24,row*20,col*24+24,row*20+20); f=S[sh].crop(bx); y=WARD.get(sh,0)*100; away=sh=='cats' and 4<=col<8
        g=dress(f,hat,color,shades and not away,back and not away,S['cat_outfits'].crop((bx[0],bx[1]+y,bx[2],bx[3]+y)) if shirt else None); g=g.transpose(0) if flip else g; g=g.transpose(1) if turn else g; MEMO[k]=np.asarray(g).astype(float)
    return MEMO[k]
def blit(R,a,x,y,S_,bias=.8,light=None):
    a=np.asarray(a,float); h,w=a.shape[:2]; x,y=int(round(x)),int(round(y)); x0,y0,x1,y1=max(x,0),max(y,0),min(x+w,W),min(y+h,H)
    if x1<=x0 or y1<=y0: return
    a=a[y0-y:y1-y,x0-x:x1-x]; sl=(slice(y0,y1),slice(x0,x1)); t=(S_-(np.arange(y0,y1)[:,None]+.5-CY))/2+bias; al=a[...,3:]/255; m=(a[...,3]>10)&(t>R[1][sl]); c=a[...,:3]
    if light is not None: c=c*light[sl]
    R[0][sl]=np.where(m[...,None],R[0][sl]*(1-al)+c*al,R[0][sl]); R[2][sl]|=m&(a[...,3]>200)
class Crowd:
    """Collects what stands on the island, draws it from the back to the front."""
    def __init__(s,R,L): s.R,s.L,s.J=R,L,[]
    def cat(s,sh,row,col,u,v,z=0,dy=0,flip=False,lift=None,**k):
        a=spr(sh,row,col,flip,**k); x,y=scr(u,v,z)
        if dy>1: a=a.copy(); a[a[...,3]<200]=0                          # in the air it leaves its shadow behind
        s.J.append((u+v,lambda:blit(s.R,a,x-(11 if flip else 12),y-23-dy,u+v,.8+dy/2.,s.L)))
        if dy>1: s.J.append((u+v-.01,lambda:blit(s.R,SHADOW,x-8,y-4,u+v,.9)))
    def pic(s,a,x,y,S_,bias=.9,lit=True): s.J.append((S_+.02,lambda:blit(s.R,a,x,y,S_,bias,s.L if lit else None)))
    def draw(s):
        for _,f in sorted(s.J,key=lambda j:j[0]): f()
SHADOW=np.zeros((6,16,4)); SHADOW[...,:3]=C('#2B2A44'); SHADOW[...,3]=[[70 if ((i-7.5)/7.5)**2+((j-2.5)/2.6)**2<1 else 0 for i in range(16)] for j in range(6)]
def art(rows,cols):
    a=np.zeros((len(rows),len(rows[0]),4))
    for y,r in enumerate(rows):
        for x,q in enumerate(r):
            if q in cols: a[y,x]=[*C(cols[q]),255]
    return a
BALL=art([".kkkk.","kwwwwk","kwkwwk","kwwwkg","kwwwgk",".kkkk."],dict(k='#2B2A44',w='#FFFFFF',g='#B9C2D6')); VB=art([".kkkk.","kyywwk","kywwbk","kwwbbk","kwbbyk",".kkkk."],dict(k='#2B2A44',w='#FFFFFF',y='#FFD54A',b='#4A7DE0'))
BAR=art([".kk...................kk.","kccks...............skcck","kcckssssssssssssssssskcck","kddks...............skddk",".kk...................kk."],dict(k='#2B2A44',c='#FF7C6B',d='#AE3446',s='#CDD4DF'))
def face(path,t,e=.06):
    """Where it is, whether it moves and which way it looks."""
    a,b=path(t-e),path(t+e); u,v=path(t)[:2]; du,dv=b[0]-a[0],b[1]-a[1]; return u,v,du,dv,math.hypot(du,dv)/(2*e)
def mover(K,row,path,t,fast=12,dy=0,idle=5,z=0,**k):
    u,v,du,dv,sp=face(path,t)
    if sp<1.2: K.cat('cat_fun',row,(idle,7)[int(t*2.5+row)%2],u,v,z,dy,False,**k)
    else: K.cat('cats',row,(1 if dy>3 else int(t*fast+row)%4)+(4 if du+dv<-.01 else 0),u,v,z,dy,du-dv<0,**k)
# --- the stands --------------------------------------------------------------------------------------------
SEATS=[]
def seats():
    r=np.random.RandomState(12)
    for i in range(ROWS):
        d=2.5+3*i
        for j in range(int(ROUND/6.)):
            s=(j+.5*(i%2))*6.; x=s%arena.BAY; u,v,nu,nv=at(s,d); see=-(nu+nv)
            if x<4.6 or x>arena.BAY-1.5: continue
            if see<-.25 and i%2: continue
            if r.rand()<.12 or (rooff(u,v)>.02 and tread(u,v,d)+29>rim(u,v)+3+rooff(u,v)*(15+(DEEP-d)*.42)): continue
            back=see<-.25; h=r.choice([0,0,1,1,2,None]); SEATS.append(dict(s=s,u=u,v=v,z=float(tread(u,v,d)),flip=bool(nv-nu<0),back=back,row=r.randint(5),hat=h,color=int(r.randint(6)),shades=bool(r.rand()<.65),shirt=bool(r.rand()<.35),ph=r.rand(),i=i))
seats()
def stands_(K,t,T,cheer,night):
    for q in SEATS:
        w=((t/T*(3 if night else 4)-q['s']/ROUND)%1); up=w<.055; jump=up or cheer>q['ph']; hop=(2+int(3*abs(math.sin(t*9+q['ph']*6)))) if jump else 0
        c=(6 if hop>3 else 4) if jump else (5,7)[int(t*1.6+q['ph']*9)%2]
        K.cat('cat_fun',q['row'],c,q['u'],q['v'],q['z'],hop,q['flip'],hat=q['hat'],color=q['color'],shades=q['shades'] and not night,back=q['back'],shirt=q['shirt'])
        if night and q['ph']<.5:                                 # light sticks that sway together
            x,y=scr(q['u'],q['v'],q['z']); k=int(round(2.4*math.sin(TAU*t*.75+q['s']*.06))); col=[*SECT[int(q['ph']*60)%3][0 if int(q['ph']*60)%3 else 1],255]; a=np.zeros((7,9,4)); 
            for e in range(6): j=int(4+k*e/5+(.5 if k>0 else 0)); a[6-e,j:j+2]=col
            a[0:2,4+k:6+k]=[255,255,255,255]; K.pic(a,x+(-10 if q['flip'] else 2),y-21-hop,q['u']+q['v'],1.6,False)
# --- sports --------------------------------------------------------------------------------------------------
RED_,BLU=[(-34,0),(-18,-12),(-16,13),(3,-8),(8,12)],[(34,0),(20,12),(19,-11),(-5,8),(-6,-13)]
PASS=[(0.,0,3,0,0),(.9,0,1,-13,-13),(1.8,0,4,6,15),(2.7,0,3,17,-9),(3.6,0,4,25,9),(4.25,9,0,38,-1),(6.01,9,0,38,-1)]
def ball_at(t):
    for p,q in zip(PASS,PASS[1:]):
        if t<q[0]: k=(t-p[0])/(q[0]-p[0]); hi=(0 if p[1]==9 else (18 if p[0]==1.8 else 8 if p[0]==3.6 else 5)); return p[3]+(q[3]-p[3])*k,p[4]+(q[4]-p[4])*k,hi*4*k*(1-k)
    return 38,-1,0
def football(K,t):
    t=min(t,5.99); a,b,h=ball_at(t)
    for team,home in ((0,RED_),(1,BLU)):
        for i,(ha,hb) in enumerate(home):
            def path(s,i=i,ha=ha,hb=hb,team=team):
                s=min(max(s,0),5.9); x=sum(ball_at(min(max(s+e,0),4.2))[0] for e in (-.4,-.2,0,.2))/4; y=sum(ball_at(min(max(s+e,0),4.2))[1] for e in (-.4,-.2,0,.2))/4
                if i==0: a_,b_=ha,hb+np.clip(y*.3,-4,4)+(6*np.clip((s-3.9)*3,0,1) if team else 0)
                else: a_,b_=ha+.35*x+1.5*math.sin(s*2+i*2+team),hb+.25*(y-hb)*.8+1.5*math.cos(s*1.7+i*3)
                for w,tm,pl,wa,wb in PASS[:5]:
                    if tm==team and pl==i: k=max(0,1-abs(s-w)/.8); k=k*k*(3-2*k); a_,b_=a_+(wa-1.5-a_)*k,b_+(wb-b_)*k
                return CU+a_,CV+b_
            joy=team==0 and t>4.3; dy=6*abs(math.sin((t+i*.13)*7)) if joy else (5*math.sin(math.pi*np.clip((t-4.)/.5,0,1)) if team and i==0 else 0); u,v=path(t)
            if joy: K.cat('cat_fun',(i*2+team)%5,4 if dy<3 else 6,u,v,0,dy,hat=3,color=0,shirt=True)
            else: mover(K,(i*2+team)%5,path,t,hat=3 if i else 1,color=(0 if team==0 else 5) if i else 2,shirt=True,dy=dy)
    x,y=scr(CU+a,CV+b); K.pic(BALL,x-3,y-5-h,CU+CV+a+b,1.+h/2)
    return 1. if t>4.25 else .06
def runners(K,t,T,hurdles,laps=1,n=8):
    for i in range(n):
        l=i%4; path=lambda s,i=i,l=l:at((s/T*laps*.75+i*.021+(i//4)*.5)*ROUND+3*math.sin(TAU*s/T*(1+i%2)+i),-1.4-2.75*l); dy=0
        if hurdles: s=((t/T*laps*.75+i*.021+(i//4)*.5)*ROUND+3*math.sin(TAU*t/T*(1+i%2)+i))%ROUND; q=min(abs(s-h) for h in HURD); dy=10*max(0,1-(q/6.5)**2)
        mover(K,(i*3+1)%5,path,t,15,dy,hat=3,color=(0,1,2,4)[l],shirt=True)
def athletics(K,t):
    runners(K,t,PART,True,1,8); u,v=JUMPER                                   # the hurdles
    for i in range(2):                                                          # the high jump
        q=(t+i*3.)%6; run=min(q/1.5,1); a,b=u-7-16*(1-run),v+14*(1-run)+0
        if q<1.5: path=lambda s,i=i:(u-7-14*(1-min(max((s+i*3)%6,0)/1.5,1)),v+5+16*(1-min(((s+i*3)%6)/1.5,1))); mover(K,2+i*2,path,t,14,hat=3,color=(1,0)[i],shirt=True)
        elif q<2.3: k=(q-1.5)/.8; K.cat('cat_play',2+i*2,6,u-7-.0*k,v+5-10*k,5*k,17*4*k*(1-k)*.9,True,hat=3,color=(1,0)[i],shirt=True)
        elif q<4.6: K.cat('cat_fun',2+i*2,4 if int(q*6)%2 else 6,u-7,v-5,5,3*abs(math.sin(q*9)),hat=3,color=(1,0)[i],shirt=True)
    a0,b0=CU,CV+15                                                              # the long jump
    for i in range(2):
        q=(t+i*3.+1.2)%6
        if q<1.7: path=lambda s,i=i:(a0-32+36*min(((s+i*3.+1.2)%6)/1.7,1),b0); mover(K,1+i*2,path,t,15,hat=3,color=(2,4)[i],shirt=True)
        elif q<2.5: k=(q-1.7)/.8; K.cat('cat_play',1+i*2,6,a0+4+14*k,b0,0,13*4*k*(1-k),hat=3,color=(2,4)[i],shirt=True)
        elif q<5: K.cat('cat_fun',1+i*2,(5,7)[int(q*3)%2],a0+18,b0,0,0,hat=3,color=(2,4)[i],shirt=True)
    u,v=LIFTERS                                                                 # the lifters; the bar rests on the head
    for i,x in enumerate((-5,5)):
        q=(t*1.1+i*1.7)%3; up=np.clip((q-.6)/.35,0,1)*(q<2.3); K.cat('cat_fun',(4,1)[i],4 if up>.5 else 5,u+x,v,2.5,0,hat=3,color=(5,0)[i],shirt=True); X,Y=scr(u+x,v,2.5); K.pic(BAR,X-12,Y-8-8*up,u+x+v+.3,1.4)
    return .12
def games(K,t):
    runners(K,t,PART,False,1,8)
    sway=3.2*math.sin(TAU*t/3)+1.1*math.sin(TAU*t/1.5); b=CV+6
    for sd in (-1,1):
        for i in range(5):
            tug=(math.sin(TAU*t/3)*sd)>0; u=CU+sway+sd*(7+i*4.6); K.cat('cat_play',(i*2+(sd>0))%5,2+int(t*6+i)%2 if tug else 8 if 0 else 2+int(t*9+i)%2,u,b+(-.9 if i%2 else .9),0,0,sd>0,hat=3,color=0 if sd<0 else 5,shirt=True)
    a=np.zeros((66,120,4)); x0,y0=scr(CU+sway,b,6); n=int(2*29)                     # the rope
    for k in range(-n,n+1):
        for e in (0,1): a[30+int(k/2)+e,60+k]=[*(C('#E9C27E') if (k//2)%2 else C('#B07F42')),255] if e==0 else [*C('#6B4526'),255]
    a[30:37,59:62]=[*C('#E4524F'),255]; K.pic(a,x0-60,y0-31,CU+sway+b+.0,2.6)
    for i,(u,v) in enumerate(TRAMP):
        q=(t*1.0+i*.33)%1; h=26*4*q*(1-q); K.cat('cat_fun',(0,2,3)[i],6 if h>9 else 4,u,v,5,h,turn=.35<q<.65 and int(t+i*.33)%2==0,hat=3,color=(1,2,4)[i],shirt=True)
    return .12
def volley(K,r,t,T,rows,cols):
    u0,v0,u1,v1=r; cu,cv=(u0+u1)/2,(v0+v1)/2; lu=(u1-u0)>(v1-v0); P2=[(-15,-4),(-6,5),(8,4),(15,-4)] if lu else [(-4,-14),(4,-6),(4,7),(-4,14)]; beat=.9; n=int(t/beat); k=t/beat-n; now,nxt=n%4,(n+1)%4
    for i,(a,b) in enumerate(P2):
        q=min((t-beat*i)%(4*beat),(beat*i-t)%(4*beat)); path=lambda s,i=i,a=a,b=b:(cu+a+1.6*math.sin(TAU*s/(4*beat)+i),cv+b+1.3*math.cos(TAU*s/(4*beat)+i*2)); u,v=path(t); dy=7*max(0,1-(q/.28)**2)
        look=(a>0) if lu else (b<0); K.cat('cat_fun',rows[i],(4 if q<.34 else (5,7)[int(t*3+i)%2]),u,v,0,dy,bool(look),hat=(0,1,1,0)[i],color=cols[i//2],shades=True)
    A,B=[(cu+P2[i][0]+1.6*math.sin(TAU*n_*beat/(4*beat)+i),cv+P2[i][1]+1.3*math.cos(TAU*n_*beat/(4*beat)+i*2)) for i,n_ in ((now,n),(nxt,n+1))]; u,v=A[0]+(B[0]-A[0])*k,A[1]+(B[1]-A[1])*k; h=21+4*k*(1-k)*(24 if now in(1,3) else 15); x,y=scr(u,v); K.pic(VB,x-3,y-h-3,u+v,h/2+1); K.pic(SHADOW[1:5,4:11],x-3,y-2,u+v,.5)
# sheet, row, columns, place, flipped, hat, its colour
LOOKERS=[('cat_fun',0,(5,7),-80,41,10,0,0,0),('cat_fun',3,(5,4),-74.5,43.4,5,0,1,1),('cat_fun',2,(7,5),-70,41,10,0,2,4),('cat_fun',1,(5,7),-63,43.4,5,0,0,1),('cat_fun',4,(4,6),-57.5,41,10,0,1,0),('cat_fun',0,(7,5),-52,43.4,5,0,2,1),('cat_fun',2,(5,7),-47.5,41,10,0,0,5),
 ('cat_fun',3,(10,11),-83,57.6,.8,0,0,2),('cat_fun',4,(10,11),-88,88.6,.8,1,2,4),('cat_actions',1,(0,1),-63,89,0,1,0,4),('cat_actions',2,(1,0),-73,90,0,0,1,0),('cat_actions',0,(0,1),-40,68,0,1,2,1),
 ('cat_fun',1,(10,11),75.5,-80.4,.8,0,0,0),('cat_fun',0,(10,11),91,-86,.8,1,2,1),('cat_actions',3,(0,1),94,-62,0,1,0,1),('cat_actions',4,(1,0),94,-54,0,1,1,4),('cat_actions',2,(0,1),93.6,-72,0,1,2,0),('cat_actions',0,(1,0),69,-48,0,0,1,1),
 ('cat_fun',2,(5,7),69.5,-62,17,0,1,3),('cat_fun',0,(5,7),-66,49.8,17,0,1,3),
 ('cat_actions',1,(4,0),51.5,82.4,0,0,0,2),('cat_actions',4,(0,4),60,81,0,1,2,4),('cat_actions',2,(0,1),67.6,84,0,0,0,0),('cat_actions',3,(1,0),77,82,0,1,1,1),
 ('cat_actions',0,(0,1),83.5,-11.4,0,1,0,0),('cat_actions',3,(0,1),85,11,0,1,2,2),
 ('cats',0,(10,11),50,70,0,0,0,1),('cats',3,(10,11),68.6,70.5,0,1,2,0),('cats',1,(10,11),84,70.6,0,0,1,2),('cats',4,(0,1),56,71.5,0,1,0,4)]
STROLL=[(0,[(-94,97),(-14,97)],.1,0,0),(3,[(-20,92),(-17,50)],.55,1,1),(2,[(-12,46),(-14,90)],.15,2,4),(4,[(22,92),(60,92),(92,92)],.3,0,1),(1,[(91,88),(91,30)],.7,1,0),(0,[(88,24),(89,-26)],.2,2,1),(3,[(94,-32),(88,16)],.8,0,5),(2,[(30,97),(84,96.5)],.05,1,2),(1,[(-30,46),(-31,92)],.4,0,2),(4,[(48,54),(90,54)],.6,2,0),(0,[(64,20),(64,-24)],.35,1,4),(2,[(-26,90),(-22,52)],.75,0,4)]
def stroll(K,t,T,night):
    for r,p,ph,h,c in STROLL:
        seg=[math.dist(a,b) for a,b in zip(p,p[1:])]; tot=sum(seg); n=max(1,round(T*6.5/(2*tot)))
        def path(s):
            q=((s/T*n+ph)%1)*2*tot; q=2*tot-q if q>tot else q; i=0
            while i<len(seg)-1 and q>seg[i]: q-=seg[i]; i+=1
            k=q/seg[i]; return p[i][0]+(p[i+1][0]-p[i][0])*k,p[i][1]+(p[i+1][1]-p[i][1])*k
        mover(K,r,path,t,7,hat=h,color=c,shades=not night and (r+c)%4>0)
    # the tent: one after the other comes out, looks round and goes in again
    cu=(TENT[0]+TENT[2])/2; v0=TENT[3]
    for i,(r,x,h,c) in enumerate(((1,-9,0,1),(4,10,1,0),(2,-4,2,1),(0,5,0,4),(3,14,1,2))):
        q=(t/T*(2 if T>15 else 1)+i/5.)%1
        def path(s,x=x,i=i):
            q=(s/T*(2 if T>15 else 1)+i/5.)%1; k=np.clip(q/.30,0,1) if q<.5 else np.clip((.80-q)/.30,0,1); return cu+x*k**1.5,v0-4+15*k
        if q<.80: mover(K,r,path,t,7,hat=h,color=c,shades=not night)
def lookers(K,t,night):
    for i,(sh,r,c,u,v,z,fl,h,co) in enumerate(LOOKERS): K.cat(sh,r,c[int(t*(1.4 if sh!='cats' else .8)+i*.37)%2],u,v,z,0,bool(fl),hat=h,color=co,shades=not night and i%5!=4)
def flame(w,h,t,seed,T,pal):
    a=np.zeros((h+6,w*2+7,4)); cx=w+3; ph=seed*2.4; n1,n2=18,26; y,x=np.mgrid[0:h+6,0:w*2+7]; k=(h+5-y)/h; X=x-cx
    top=.84+.13*math.sin(TAU*n1*t/T+ph)+.06*math.sin(TAU*n2*t/T+ph*2); off=(np.sin(k*4.2-TAU*n1*t/T+ph)*.95+np.sin(k*7-TAU*n2*t/T)*.5)*np.clip(k,0,1.2)*w*.34; q=k/top; wd=w*np.sqrt(np.clip(np.where(q<.24,.45+q*2.3,1.),0,1))*np.clip(1-np.clip((q-.2)/.8,0,1)**1.35,0,1)
    d=np.abs(X-off)/np.maximum(wd,.01); on=(d<=1)&(q<=1); heat=(1-d)*.62+(1-q)*.5; a[on,:3]=pick(np.digitize(heat,[.2,.42,.68,.88]),pal)[on]; a[on,3]=255; return a
FIRE=P('#D8402E','#F47A2C','#FFB038','#FFE06A','#FFFBDA')
def torch_fire(K,t,T): u,v,z=FLAME; x,y=scr(u,v,z); K.pic(flame(9,34,t,1,T,FIRE),x-12.5,y-41,u+v,12,False)
# --- the night -------------------------------------------------------------------------------------------------
GOLDM,SILV,BRON=C('#FFD54A'),C('#E6ECF5'),C('#E08A4A')
def flagpic(p,t,i):
    a=np.zeros((26,16,4)); a[2:26,2]=[*C('#FFF6E2'),255]; a[1,2]=[*C('#FFD54A'),255]
    for x in range(3,14):
        o=int(round(1.2*math.sin(x*.7-t*9+i))); a[3+o:11+o,x]=[*(p[1] if math.sin(x*.7-t*9+i)>-.3 else p[2]),255]; a[6+o:8+o,x]=[255,255,255,255]; a[2+o,x]=a[11+o,x]=[*C('#2B2A44'),255]
    return a
def ceremony(K,t,T):
    u,v=PODIUM
    for i,(x,z,r,m) in enumerate(((0,18.5,0,GOLDM),(-7.6,12.5,2,SILV),(7.6,9.5,1,BRON))):
        h=5*abs(math.sin(TAU*t*1.0+i)); K.cat('cat_fun',r,6 if h>2.5 else 4,u+x,v,z,h,hat=3,color=(0,1,5)[i],shirt=True); X,Y=scr(u+x,v,z); a=np.zeros((3,3,4)); a[:]=[*m,255]; a[0,0]=a[0,2]=a[2,0]=a[2,2]=0; K.pic(a,X-2,Y-8-h,u+x+v+.1,2+h/2,False)
    for i in range(18):                                            # the parade of flags on the track
        s=(t/T*.5+i/18)%1
        for half in (0,):
            path=lambda q,i=i:at((q/T*(1/18*6)+i/18)*ROUND,-5.4); mover(K,i%5,path,t,8,hat=1,color=i%6,shirt=True); a,b,du,dv,_=face(path,t); X,Y=scr(a,b); K.pic(flagpic([CORAL,AQUA,SUNNY,BLUE,GREEN[1:],PINK][i%6],t,i),X-4,Y-32,a+b-.3,3)
    for j,(n,r) in enumerate(((16,20),)):                             # the dancers round the podium
        for i in range(n):
            a=TAU*(i/n+t/T*.5); x,y=u+r*1.45*math.cos(a),CV+3+r*.92*math.sin(a); f=int(t*4+i%2)%4; dy=3*abs(math.sin(TAU*t*1.0+(i%2)*1.5)); K.cat('summer_dancers',i%5,f,x,y,0,dy,i%2==0,hat=2,color=(1,4,2)[i%3])
    for s in (-1,1):
        for i in range(4): K.cat('cat_actions',(i*2+s)%5,int(t*1.5+i)%2,CU+s*5.6,CV+4+i*5,0,0,s>0,hat=1,color=3,shirt=True)
def confetti(R,t,T,L):
    r=np.random.RandomState(7)
    for i in range(170):
        a,b,c,d=r.rand(4); f=(t/T*(3+i%2)+c)%1; u=CU+(a-.5)*96+3*math.sin(TAU*f*2+i); v=CV+(b-.5)*66; z=110*(1-f); x,y=scr(u,v,z); x,y=int(x),int(y); 
        if 0<=x<W-2 and 0<=y<H and z/2+1>R[1][y,x]: col=[CORAL[1],AQUA[0],SUNNY[1],C('#FFFFFF'),PINK[1]][i%5]; w=1+(int(t*12+i)%3>0); R[0][y,x:x+w]=col; R[2][y,x:x+w]=True
BURST=[(a,b,c+22,d,e) for a,b,c,d,e in [(.3,300,150,0,64),(1.1,560,92,1,80),(1.9,770,140,2,66),(2.8,420,84,3,74),(3.5,660,170,4,58),(4.3,250,100,2,70),(4.9,520,130,0,84),(5.7,830,96,1,64),(6.4,380,160,4,62),(7.1,620,80,3,86),(7.9,300,120,1,72),(8.5,740,150,0,70),(9.2,500,100,2,92),(9.5,360,76,4,66),(9.8,680,90,3,76),(10.6,210,150,0,56),(10.9,840,160,2,56)]]
FCOL=[(C('#FFF3E0'),C('#FF8A78'),C('#E4524F')),(C('#F0FFFF'),C('#7BE8E4'),C('#2FAEBB')),(C('#FFFDE0'),C('#FFD54A'),C('#F08A2C')),(C('#FFF0FA'),C('#FF8FC0'),C('#B45AE0')),(C('#F6FFE0'),C('#B6F06A'),C('#4FB85A'))]
def fireworks(o,t,T,ok):
    glow=np.zeros(3)
    def dot(x,y,c,k=1.,s=1):
        x,y=int(x),int(y)
        for a,b in ((0,0),(1,0),(0,1),(1,1))[:1 if s<2 else 4]:
            X,Y=x+a,y+b
            if 0<=X<W and 0<=Y<H and ok[Y,X]: o[Y,X]=o[Y,X]*(1-k)+c*k
    for i,(t0,x,y,c,R) in enumerate(BURST):
        q=(t-t0)%T; col=FCOL[c]; r=np.random.RandomState(i)
        if q>T-.7:                                                     # the rocket climbs
            k=1-(T-q)/.7; h=y+170*(1-k)**1.5
            for e in range(9): dot(x+math.sin(e*.8+t*20)*.6,h+e*2,FCOL[2][0 if e<2 else 1 if e<5 else 2],1-e/10,2 if e<2 else 1)
            continue
        if q>1.9: continue
        g=1-math.exp(-3.4*q); fade=np.clip((1.9-q)/1.1,0,1); glow+=col[1]*max(0,1-q/.7)*.11; n=84
        for j in range(n):
            a=TAU*j/n*1. ; ring_=(1.,.72,.42)[j%3] if i%3 else (1. if j%2 else .55); a+=r.rand()*.12; rr=R*ring_*(.92+.16*r.rand())
            for e in range(8):
                qe=q-e*.05
                if qe<0: break
                ge=1-math.exp(-3.4*qe); px,py=x+math.cos(a)*rr*ge,y+math.sin(a)*rr*ge*.96+16*qe*qe
                if r.rand()>fade*1.15: continue
                dot(px,py,col[0] if (e==0 and q<.55) else col[1] if e<4 else col[2],[1,1,.9,.8,.65,.5,.36,.24][e]*min(1,.35+fade),2 if e<(3 if q<1.2 else 1) else 1)
        if q<.16:
            for a in range(-6,7):
                for b in range(-6,7):
                    if abs(a)+abs(b)<7: dot(x+a,y+b,col[0],.9)
    return glow
MOON=np.array([.34,.38,.66]); STARS=[(int(x*W),int(y*H*.5),k) for x,y,k in np.random.RandomState(3).rand(90,3)]
def scenes(shows=SHOWS,night=True):
    D=[]
    for s in shows: sc=Scene(); build(sc,s); D.append(dict(rgb=sc.rgb,t=sc.t,a=sc.a,L=None))
    if not night: return D,None
    arena.NIGHT=True; old=list(PANE); p=Scene(); build(p,'ceremony'); arena.LIT=True; PANE[0],PANE[1]=C('#FFE08A'),C('#FFB24C'); n=Scene(); build(n,'ceremony'); arena.LIT=False; arena.NIGHT=False; PANE[:]=old
    em=np.abs(n.rgb-p.rgb).sum(-1)>.5; u,v,z=n.o[0]+n.t,n.o[1]+n.t,2*n.t; d=ring(u,v); A=np.zeros((H,W)); F=np.where((d<0)&(z<45),1.,np.where((d<DEEP-1.5)&(z<HIGH+1),np.clip(.92-d*.014,0,1),0))*(n.t>-50)*n.a
    F=np.where((np.abs(u-CU)<26)&(z>HIGH+4)&(d<DEEP+2)&(d>0),np.maximum(F,.45),F)
    add=lambda u_,v_,z_,r,k:np.maximum(A,k*np.clip(1-np.hypot(xx-scr(u_,v_,z_)[0],(yy-scr(u_,v_,z_)[1])*1.4)/r,0,1)**.8*(n.a))
    for a,b in LANTERNS: A=add(a,b,8,64,.95)
    for a,b,c,r,k in ((CU,48,0,62,.9),(-76,60,4,56,.55),(-52,80,4,56,.55),(26,90,0,50,1.),(54,72,8,40,.9),(69,72,8,40,.9),(84,72,8,40,.9),(82,-62,6,56,.6),(FLAME[0],FLAME[1],FLAME[2],70,.95),(84,8,8,44,.6),(CU,41,40,40,.75),(26,66,40,44,.45),(54,62,42,34,.9),(69,62,42,34,.9),(84,62,42,34,.9),(CU,36,58,30,.85)): A=add(a,b,c,r,k)
    s2=arc(u,v); out=(d>DEEP-1)&(d<DEEP+6)&(v>CV-25)&(n.t>-50)&(z<30); A=np.where(out,np.maximum(A,.55),A)       # the lit arches colour the ground
    st=lambda G:np.clip(np.floor(G*7+DIT)/7,0,1)[...,None]; f,a=st(F),st(A); L=np.maximum(np.maximum(MOON*(1-np.maximum(f,a)),f*np.array([.96,.95,.97])),MOON*(1-a)*(f<.01)+a*np.array([1.14,.95,.72])); rgb=n.rgb*L; rgb[em]=n.rgb[em]
    beam=np.zeros((H,W))                                                         # the beams of the masts
    for lu,lv,lz in LAMPS[:2]:
        x0,y0=scr(lu,lv,lz); x1,y1=scr(CU,CV,0); dx,dy=x1-x0,y1-y0; Lg=math.hypot(dx,dy); k=((xx-x0)*dx+(yy-y0)*dy)/Lg/Lg; w=np.abs((xx-x0)*dy-(yy-y0)*dx)/Lg; beam=np.maximum(beam,np.where((k>0)&(k<1.05),np.clip(1-w/(10+k*95),0,1)**.6*np.clip(1.12-k,0,1),0))
    return D,dict(rgb=rgb.clip(0,255),t=n.t,a=n.a,L=L*.9+.1,beam=np.floor(beam*4+DIT)/4)
def frame_day(D,t):
    t=t%DAYT; i=int(t/PART); B=D[i] if len(D)>1 else D[0]; i=SHOWS.index(CUR[i] if len(D)>1 else CUR[0]); R=(B['rgb'].copy(),B['t'],B['a'].copy()); K=Crowd(R,None)
    ch=(football,athletics,games)[i](K,t%PART); stands_(K,t,DAYT,ch,False); volley(K,COURTS[0],t,DAYT,(0,2,1,4),(0,5)); volley(K,COURTS[1],t+.4,DAYT,(3,1,2,0),(2,1)); lookers(K,t,False); stroll(K,t,DAYT,False); torch_fire(K,t,DAYT); K.draw()
    return Image.fromarray(np.where(R[2][...,None],R[0],np.array([143,208,240.])).clip(0,255).astype('uint8'))
CUR=list(SHOWS)
def frame_night(B,t):
    T=NIGHTT; R=(B['rgb'].copy(),B['t'],B['a'].copy()); K=Crowd(R,B['L']); ceremony(K,t,T); stands_(K,t,T,.10,True); lookers(K,t,True); stroll(K,t,T,True); torch_fire(K,t,T); K.draw(); confetti(R,t,T,B['L'])
    o=np.where(R[2][...,None],R[0],np.array([27,33,74.])); 
    for x,y,q in STARS:
        if not R[2][y,x]: o[y,x]=np.array([190,205,240.])*(.45+.55*q*(.6+.4*math.sin(TAU*t/T*(2+int(q*3))+q*40)))
    k=(B['beam']*.17)[...,None]; o=o*(1-k)+np.array([255,246,214.])*k; u,v,z=FLAME; x,y=scr(u,v,z+18); g=(np.floor(np.clip(1-np.hypot(xx-x,yy-y)/(46+3*math.sin(TAU*t*3)),0,1)*3+DIT)/3*.30)[...,None]; o=o*(1-g)+np.array([255,170,80.])*g
    gl=fireworks(o,t,T,np.ones((H,W),bool)); m=R[2][...,None]; o=o+gl*np.where(m,.9,.35); return Image.fromarray(o.clip(0,255).astype('uint8'))
CROP=(0,0,W,H-8)
def save(f,p): f=f.crop(CROP); f.resize((f.width*2,f.height*2),0).save(p)
if __name__=='__main__':
    out,mode=sys.argv[1],sys.argv[2]; os.makedirs('/tmp/w/fr',exist_ok=True); D,Nn=scenes()
    for i,(s,t) in enumerate(zip(SHOWS,(4.9,7.95,13.1))): save(frame_day(D,t),f'{out}/day_{i+1}_{s}.png')
    save(frame_night(Nn,9.95),f'{out}/night_ceremony.png')
    if mode=='film':
        w,h=CROP[2]-CROP[0],CROP[3]-CROP[1]
        for n,T,f in (('day',DAYT,lambda t:frame_day(D,t)),('night',NIGHTT,lambda t:frame_night(Nn,t))):
            if len(sys.argv)>3 and n!=sys.argv[3]: continue
            pr=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{w}x{h}','-r','12','-i','-','-vf','scale=iw*2:ih*2:flags=neighbor','-c:v','libx264','-crf','19','-pix_fmt','yuv420p','-movflags','+faststart',f'{out}/summer_tournament_{n}.mp4'],stdin=subprocess.PIPE)
            for i in range(int(T*12)): a=f(i/12).crop(CROP); pr.stdin.write(a.tobytes()); a.save(f'/tmp/w/fr/{n}_{i:03d}.png')
            pr.stdin.close(); pr.wait()
