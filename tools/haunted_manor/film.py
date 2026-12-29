"""Day and night pictures of the Haunted Cat Manor: python3 film.py OUT [still|film]."""
import manor
from manor import *
import subprocess
W,H=iso.W,iso.H; CX,CY=iso.CX,iso.CY
S={n:Image.open(big.A+n+'.png').convert('RGBA') for n in ('cats','cat_fun','cat_actions','cat_play','cat_meals','cat_band')}
T=8.
def blit(R,spr,x,y,S_,bias=.8,k=1.,light=None):
    a=np.asarray(spr).astype(float); h,w=a.shape[:2]; x,y=int(round(x)),int(round(y))
    if x<0 or y<0 or x+w>W or y+h>H: return
    t=(S_-(np.arange(y,y+h)[:,None]+.5-CY))/2+bias; sl=(slice(y,y+h),slice(x,x+w)); al=a[...,3:]/255*k; m=(a[...,3]>10)&(t>R[1][sl]); c=a[...,:3]
    if light is not None: c=c*light[sl]
    R[0][sl]=np.where(m[...,None],R[0][sl]*(1-al)+c*al,R[0][sl])
def frame_of(sh,row,col,flip): f=S[sh].crop((col*24,row*20,col*24+24,row*20+20)); return f.transpose(0) if flip else f
def cat(R,sh,row,col,u,v,z=0,flip=False,L=None): x,y=scr(u,v,z); blit(R,frame_of(sh,row,col,flip),x-(11 if flip else 12),y-17,u+v,light=L)
def ghost(row,col,flip,ph):
    """The cat itself, pale and clear, whose feet end in a wisp."""
    a=np.asarray(frame_of('cat_fun',row,col,flip)).astype(float); solid=a[...,3]>200; g=np.zeros((28,28,4)); lum=a[...,:3].mean(-1)
    q=np.clip(lum/255,0,1)[...,None]; c=np.where(lum[...,None]<62,C('#4F6E9E'),C('#8FB4D8')*(1-q)+C('#EAF6FF')*q); eye=a[...,2]>a[...,0]+45; c[eye]=C('#26325A'); ys=np.nonzero(solid.any(1))[0]; foot=ys.max()
    for y in range(20):
        if y>foot-3: continue
        g[y+2,2:26,:3]=c[y]; g[y+2,2:26,3]=solid[y]*240
    src=foot-3; xs=np.nonzero(solid[src])[0]; x0,x1=xs.min(),xs.max(); mid,wd=(x0+x1)/2,(x1-x0)/2
    for j in range(9):
        k=j/9; w=wd*(1-k*.85); m=mid+math.sin(ph+j*.75)*1.7*k*1.4
        for x in range(24):
            if abs(x-m)<=w: e=abs(x-m)>w-1; g[src+j+2,x+2]=[*(C('#6A8CB8') if e else C('#C9E0F2')),(200)*(1-k*.75)]
    return Image.fromarray(g.astype('uint8'))
def walk(R,row,path,t,ph,n,L):
    seg=[math.dist(a,b) for a,b in zip(path,path[1:])]; tot=sum(seg); q=((t/T*n+ph)%1)*2*tot; back=q>tot; q=2*tot-q if back else q; i=0
    while i<len(seg)-1 and q>seg[i]: q-=seg[i]; i+=1
    a,b=path[i],path[i+1]; k=min(q/seg[i],1); du,dv=b[0]-a[0],b[1]-a[1]; u,v=a[0]+du*k,a[1]+dv*k
    if back: du,dv=-du,-dv
    return u+v,lambda:cat(R,'cats',row,int(t*7+row)%4+(4 if du+dv<0 else 0),u,v,0,du-dv<0,L)
WALKS=[(0,[(-66,75.5),(-38,75.5)],.1),(1,[(12,76),(40,76)],.6),(3,[(-8,74),(-8,48)],.3),(4,[(76,60),(76,32)],.2),(2,[(76,8),(76,-18)],.7),(1,[(16,24),(44,24)],.4),(0,[(76,-40),(76,-66)],.0)]
DAYSIT=[('cat_actions',2,(0,1),4,13,0,1),('cat_actions',4,(0,1),-24,44,0,0),('cat_fun',0,(10,11),-42,30,0,0),('cat_play',3,(0,1),-36,24,0,0),('cat_actions',1,(1,0),38,52,0,0),('cat_fun',4,(10,11),14,14,0,1),('cat_actions',3,(0,1),75,-22+8,0,1),('cat_meals',1,(0,1),-52,61,0,0),('cat_meals',4,(1,0),-39,61,0,1)]
NIGHTSIT=[('cat_meals',1,(0,1),-55,61,0,0),('cat_meals',4,(1,0),-38,51.5,0,1),('cat_actions',2,(0,1),4,13,0,1),('cat_actions',3,(0,1),75,-14,0,1)]
DANCE=[(0,-37,45,0),(4,-45,42,.5),(3,-22,26,.8)]
GHOSTS=[ # who, the middle of its round, how wide, how high, turn
 (2,-49,29,3,3,8,0.),(2,-38,33,3,3,11,.35),(2,-30,23,3,3,8,.6),(2,-8,33,16,15,13,.15),(2,-8,27,16,16,16,.65),(2,33,52,14,6,9,.4),(2,46,52,8,8,11,.9),(2,-70,10,5,14,26,.2),(2,38,20,9,5,14,.7),(2,-8,-24,17,15,118,.1),(2,18,-20,14,5,104,.55)]
def bat(k):
    a=np.zeros((6,13,4)); rows=(["#...........#","##...#.#...##","####.###.####",".###########.","....#####....","......#......"],["....... ..... ".replace(' ','.')[:13],".....#.#.....","..#########..",".###########.","##..#####..##","#.....#.....#"])[k]
    for y,r in enumerate(rows):
        for x,c in enumerate(r):
            if c=='#': a[y,x]=(24,20,36,255)
    return Image.fromarray(a.astype('uint8'))
def lights():
    out=[(*scr(u,v,27),13,1.) for u,v in LAMPS]+[(*scr(u,v,2),46,.75) for u,v in LAMPS]
    out+=[(x,y,14,.8) for x,y,_ in BULBS]+[(*scr(-46,33,0),92,.72),(*scr(-46,33,0),50,.35)]
    out+=[(*scr(-8,2,12),44,.9),(*scr(-8,14,0),40,.5),(*scr(-63,49,6),32,.8),(*scr(72,-17,8),32,.8),(*scr(-42,1,8),46,.5),(*scr(37,5,8),40,.5),(*scr(52,-20,8),30,.4)]
    out+=[(*scr(u,v,3),17,.8) for u,v in ((-18,1.5),(3,2),(-20,64),(3.5,64.5),(-45,56))]; return out
MOON=np.array([.40,.44,.68]); BAY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16.
def scenes():
    manor.DAY=True; d=Scene(); build(d); raw=None
    manor.DAY=False; n=Scene(); build(n); bulbs=list(BULBS); yy,xx=np.mgrid[0:H,0:W]
    # what shines: whatever is painted another way at night (the day scene without shadows is the measure)
    manor.DAY=True; sh=Scene.shadows; Scene.shadows=lambda s:None; p=Scene(); build(p); Scene.shadows=sh; em=np.abs(n.rgb-p.rgb).sum(-1)>12
    manor.DAY=False
    dark=em&(n.rgb[...,2]>n.rgb[...,0])                      # unlit panes are not lights
    G=np.zeros((H,W)); 
    for x,y,r,k in lights(): G=np.maximum(G,k*np.clip(1-np.hypot(xx-x,(yy-y)*1.45)/r,0,1)**.8)
    st=np.floor(G*6+np.tile(BAY,(H//4+1,W//4+1))[:H,:W])/6; st=np.clip(st,0,1)[...,None]
    Lm=MOON*(1-st)+np.array([1.12,.95,.70])*st; dk=np.where((d.dark&~d.line)[...,None],1,1)
    rgb=n.rgb*Lm*dk; rgb[em&~dark]=n.rgb[em&~dark]; rgb[dark]=n.rgb[dark]*.95
    return dict(rgb=d.rgb,t=d.t,a=d.a),dict(rgb=rgb.clip(0,255),t=n.t,a=n.a,L=Lm)
def fog(R,t):
    yy,xx=np.mgrid[0:H,0:W]; a=(xx+.5-CX)/2; b=yy+.5-CY; z=4.; u,v=(b+z+a)/2,(b+z-a)/2; tt=2.; ph=t/T*2*math.pi
    n=smooth(u/8+1.2*math.cos(ph),v/11+1.2*math.sin(ph),3)*.6+smooth(u/4-.6*math.sin(ph),v/5+.6*math.cos(ph),5)*.4
    e=np.maximum(1-((u-40)/30)**4-((v-50)/19)**4,1-((u-61)/9)**2-((v+53)/17)**2); k=np.clip((n-.40)*3.2,0,1)*np.clip(e*2.5,0,1)
    q=np.floor(k*3+np.tile(BAY,(H//4+1,W//4+1))[:H,:W])/3*.42; q=np.where(R[1]<tt,q,0)[...,None]; R[0][:]=R[0]*(1-q)+np.array([150,172,200.])*q
def frame(B,t,night):
    R=(B['rgb'].copy(),B['t']); L=B.get('L'); J=[]
    if night: fog(R,t)
    for w in WALKS[:7]: J.append(walk(R,*w[:2],t,w[2],1,L))
    for i,(sh,r,c,u,v,z,fl) in enumerate(NIGHTSIT if night else DAYSIT): J.append((u+v,lambda a=(sh,r,c[int(t*1.5+i*.37)%2],u,v,z,bool(fl)):cat(R,*a,L)))
    if night:
        for r,u,v,ph in DANCE: J.append((u+v,lambda r=r,u=u,v=v,ph=ph:cat(R,'cat_fun',r,4+int(t*4+ph*4)%4,u,v,0,int(t*1+ph*2)%2==1,L)))
        for col,row,u,v in ((2,3,-47,14),(0,0,-39,14)):
            f=S['cat_band'].crop(((col+int(t*4)%2)*52,row*48,(col+int(t*4)%2)*52+52,row*48+48)); x,y=scr(u,v); J.append((u+v,lambda f=f,x=x,y=y,s=u+v:blit(R,f,x-26,y-40,s,light=L)))
        for i,(r,u,v,ru,rv,z,ph) in enumerate(GHOSTS):
            a=(t/T+ph)*2*math.pi; U,V=u+ru*math.cos(a),v+rv*math.sin(a); du,dv=-ru*math.sin(a),rv*math.cos(a); zz=z+2.5*math.sin(a*3+i); g=ghost(r,(3,4,5,7)[int(t*2+i)%4],du-dv<0,t/T*2*math.pi*4+i); x,y=scr(U,V,zz)
            def put(g=g,x=x,y=y,s=U+V,zz=zz):
                yy,xx=np.mgrid[0:H,0:W]; k=np.clip(1-np.hypot(xx-x,yy-y+9)/19,0,1); k=np.floor(k*3+np.tile(BAY,(H//4+1,W//4+1))[:H,:W])/3*.11; R[0][:]=R[0]*(1-k[...,None])+np.array([150,205,255.])*k[...,None]*(B['a'][...,None]|(zz>60))
                blit(R,g,x-14,y-21,s+zz-0,.8,.92)
            J.append((u+v if z>60 else U+V,put))
    for _,f in sorted(J,key=lambda j:j[0]): f()
    a=np.dstack([R[0].clip(0,255),B['a']*255.]); sky=np.array([33,40,82.]) if night else np.array([143,208,240.])
    o=np.where(B['a'][...,None],a[...,:3],0); 
    if not night: o=np.where(B['a'][...,None],a[...,:3],sky)
    else:
        extra=np.abs(R[0]-B['rgb']).sum(-1)>0; o=np.where(B['a'][...,None],a[...,:3],np.where(extra[...,None],sky*.9+R[0]*.9,sky))
    im=Image.fromarray(o.clip(0,255).astype('uint8')).convert('RGBA')
    if night:
        for i,(cx,cy,rx,ry,ph) in enumerate(((330,75,70,22,0),(395,62,95,18,.4),(520,120,60,20,.7))): 
            a=(t/T+ph)*2*math.pi; im.alpha_composite(bat(int(t*5+i)%2),(int(cx+rx*math.cos(a)),int(cy+ry*math.sin(a))))
    return im.convert('RGB')
if __name__=='__main__':
    out=sys.argv[1]; D,N=scenes(); Y0=20
    for n,B,ng in (('day',D,0),('night',N,1)):
        f=frame(B,2.6,ng).crop((0,Y0,W,H)); f.resize((f.width*2,f.height*2),0).save(f'{out}/haunted_manor_{n}.png')
        if sys.argv[2]=='film':
            os.makedirs('/tmp/w/fr',exist_ok=True); h=H-Y0
            for i in range(80): frame(B,i/10,ng).crop((0,Y0,W,H)).save(f'/tmp/w/fr/{n}{i:03d}.png')
            subprocess.run(['ffmpeg','-y','-loglevel','error','-framerate','10','-i',f'/tmp/w/fr/{n}%03d.png','-vf','scale=iw*2:ih*2:flags=neighbor','-c:v','libx264','-crf','17','-pix_fmt','yuv420p','-movflags','+faststart',f'{out}/haunted_manor_{n}.mp4'],check=True)
            subprocess.run(['ffmpeg','-y','-loglevel','error','-framerate','10','-i',f'/tmp/w/fr/{n}%03d.png','-vf','split[a][b];[a]palettegen=max_colors=200:stats_mode=full[p];[b][p]paletteuse=dither=none:diff_mode=rectangle',f'{out}/haunted_manor_{n}.gif'],check=True)
