"""Puts the cats on the Desert Cat Empire: python film.py OUT [still|film]."""
from town import *
import sys,pickle,subprocess
S={n:Image.open(A+n+'.png').convert('RGBA') for n in ('cats','cat_fun','cat_actions','cat_play','cat_meals')}
T=16.
def blit(rgb,tb,spr,x,y,S_,bias=.8):
    a=np.asarray(spr).astype(float); h,w=a.shape[:2]; x,y=int(round(x)),int(round(y))
    if x<0 or y<0 or x+w>W or y+h>H: return
    t=(S_-(np.arange(y,y+h)[:,None]+.5-CY))/2+bias; sl=(slice(y,y+h),slice(x,x+w)); al=a[...,3:]/255; m=(a[...,3]>10)&(t>tb[sl]); rgb[sl]=np.where(m[...,None],rgb[sl]*(1-al)+a[...,:3]*al,rgb[sl])
def cat(R,sh,row,col,u,v,z=0,flip=False,dy=0):
    f=S[sh].crop((col*24,row*20,col*24+24,row*20+20)); f=f.transpose(0) if flip else f; x,y=scr(u,v,z); blit(R[0],R[1],f,x-(11 if flip else 12),y-17-dy,u+v)
def walk(R,row,path,t,ph,z=0,n=None):
    seg=[math.dist(a,b) for a,b in zip(path,path[1:])]; tot=sum(seg); n=n or max(1,round(T*7.5/(2*tot))); q=((t/T*n+ph)%1)*2*tot; back=q>tot; q=2*tot-q if back else q; i=0
    while i<len(seg)-1 and q>seg[i]: q-=seg[i]; i+=1
    a,b=path[i],path[i+1]; k=min(q/seg[i],1); du,dv=b[0]-a[0],b[1]-a[1]; u,v=a[0]+du*k,a[1]+dv*k
    if back: du,dv=-du,-dv
    cat(R,'cats',row,int(t*7+row)%4+(4 if du+dv<0 else 0),u,v,z,flip=du-dv<0)
WALKS=[ # who, the way, where in the round
 (0,[(-94,-4),(-30,-4)],.1),(2,[(-60,-4),(-14,-4),(-11,8)],.6),(4,[(-11,6),(-11,58)],.3),(3,[(-11,62),(-45,60.5)],.0),(1,[(-4,-92),(-4,-36)],.45),(0,[(-3,-40),(2,-33.5),(45,-33.5)],.2),(2,[(47,-30),(47,28)],.75),(4,[(47,58),(46.6,8)],.1),(3,[(60,-34),(38,-33.4),(8,-33.6)],.7),
 (1,[(-90,91),(-32,91)],.2),(4,[(-26,89),(12,90),(30,92)],.65),(0,[(40,91),(92,91)],.35),(2,[(91,86),(91,34)],.1),(3,[(92,26),(91,-24)],.5),(1,[(91,-30),(92,-88)],.8),(4,[(20,94),(20,79)],.3),(2,[(-60,94),(-8,94)],.9),(0,[(94,40),(94,-14)],.0),(3,[(60,94),(8,94)],.55),(1,[(-54,60),(-30,60.4)],.5),(0,[(61,28),(61.5,-6)],.4)]
SIT=[ # sheet, who, columns, where, flip
 ('cat_actions',3,(0,1),17,72.4,0,0),('cat_actions',0,(1,0),11,74.5,0,0),('cat_actions',2,(0,1),24,75,0,1),           # looking up at the great cat
 ('cat_meals',1,(0,1),-68.4,73.6,2,0),('cat_meals',2,(1,0),-60.4,75.6,2,1),('cat_meals',0,(0,1),-57.6,77.4,2,0),('cat_meals',4,(1,2),-49,79.6,2,1),
 ('cat_play',0,(0,1),17,-6,-1,0),('cat_play',4,(0,1),-30,-14.4,9,0),('cat_play',2,(1,0),-46,55.6,6,1),('cat_play',3,(0,1),46,-45.8,6,0),
 ('cat_fun',0,(10,11),81,-10.5,5,0),('cat_fun',2,(10,11),81,-24.5,5,0),('cat_actions',4,(0,1),61,58,0,0),('cat_actions',1,(0,1),75,82.6,0,1),
 ('cat_actions',4,(0,1),-80,88,0,1),('cat_actions',2,(0,1),-37,88.4,0,1),('cat_actions',3,(1,0),-22,87.6,0,1),('cat_actions',1,(0,1),51,88.4,0,1),('cat_actions',0,(0,1),88.2,36,0,1),('cat_actions',2,(0,1),71,-72,50,0),('cat_actions',1,(1,0),-28,26,5.2,0),('cat_actions',3,(0,1),88,56,0,0)]
def napz(sc_t,u,v):   # stand on whatever is there: the highest surface over (u, v)
    best=0
    for z in np.arange(150,0,-.5):
        x,y=scr(u,v,z); 
        if abs(sc_t[int(y),int(x)]*2-z)<1.2: return z
    return 0
def frame(base,t):
    R=(base['rgb'].copy(),base['t']); J=[]
    for r,p,ph in WALKS: walk(R,r,p,t,ph) if False else J.append((0,lambda r=r,p=p,ph=ph:walk(R,r,p,t,ph)))
    for i,(sh,r,c,u,v,z,fl) in enumerate(SIT):
        z=NAP if z==-1 else z; J.append((u+v,lambda a=(sh,r,c[int(t*1.5+i*.37)%2],u,v,z,bool(fl)):cat(R,*a)))
    # a swimmer in each water
    for i,(cu,cv,ru,rv,row,z) in enumerate(((73,-18,4.5,3.5,4,2),(70,69,7,7.5,3,0))):
        a=t/T*2*math.pi+i; u,v=cu+ru*math.cos(a),cv+rv*math.sin(a); du,dv=-math.sin(a)*ru,math.cos(a)*rv; f=S['cats'].crop(((int(t*5)%4)*24,row*20,(int(t*5)%4)*24+24,row*20+20)); f=np.asarray(f).copy(); f[12:]=0; f=Image.fromarray(f); f=f.transpose(0) if du-dv<0 else f
        def sw(u=u,v=v,z=z,f=f):
            x,y=scr(u,v,z); x,y=round(x),round(y); b=np.zeros((14,34,4),np.uint8); k=int(t*3)%2
            for j in range(14):
                for q in range(34):
                    d=math.hypot((q+.5-17)/(12+k),(j+.5-7)/(4.6+k*.6))
                    if .86<d<1.02 and (q*3+j+k*4)%11>3: b[j,q]=(235,252,255,255)
            blit(*R,Image.fromarray(b),x-17,y-7,u+v,1.2); blit(*R,f,x-12,y-12,u+v,1.4)
        J.append((u+v,sw))
    for _,f in sorted(J,key=lambda j:j[0]): f()
    a=np.dstack([R[0].clip(0,255),(base['a']|A2)*255.]).astype('uint8'); A2[:]=False; return Image.fromarray(a)
yy0,xx0=np.mgrid[0:H,0:W]; A2=np.zeros((H,W),bool)
def sky(im,c=(143,208,240)): b=Image.new('RGBA',im.size,c+(255,)); b.alpha_composite(im); return b.convert('RGB')
if __name__=='__main__':
    out=sys.argv[1]; sc=Scene(); build(sc); base={'rgb':sc.rgb,'a':sc.a,'t':sc.t}; NAP=napz(sc.t,17,-6)
    f=sky(frame(base,2.6)); f.save('/tmp/w/t.png'); f=f.crop((0,120,W,H)); f.resize((f.width*2,f.height*2),0).save(out+'/desert_cat_empire.png')
    if sys.argv[2]=='film':
        import os; os.makedirs('/tmp/w/fr',exist_ok=True); w,h=W,H-120; h-=h%2
        pr=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{w}x{h}','-r','10','-i','-','-vf','scale=iw*2:ih*2:flags=neighbor','-c:v','libx264','-crf','17','-pix_fmt','yuv420p','-movflags','+faststart',out+'/desert_cat_empire.mp4'],stdin=subprocess.PIPE)
        for i in range(160): f=sky(frame(base,i/10)).crop((0,120,w,120+h)); pr.stdin.write(f.tobytes()); f.save(f'/tmp/w/fr/{i:03d}.png')
        pr.stdin.close(); pr.wait()
