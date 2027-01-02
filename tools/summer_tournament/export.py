"""Draws the Grand Summer Tournament for the game: python3 tools/summer_tournament/export.py [parts, like 1 or 123nchsf]
  assets/merge/tournament_1..3.png, tournament_1..3_depth.png     (1 2 3) the building phases and the open stadium, with their depth
  assets/merge/tournament_athletics.png, _games.png, and _depth   (3) what is different in there when something else is played
  assets/merge/night/tournament_3.png                             (n) the lit stadium with the ceremony
  assets/merge/tournament_beams.png                               (n) the light of the masts
  assets/merge/tournament_crowd.png, tournament_bays.png          (c) everyone on the stands, in four poses, and the block each one sits in
  assets/merge/tournament_athletes.png, tournament_guests.png     (s) the cats of its own, dressed
  assets/merge/tournament_props.png, tournament_fire.png          (s) flags, balls, the rope and so on, the torch
  assets/merge/tournament_fireworks.png                           (f)
  assets/merge/cat_summer.png                                     (h) what visitors come out in: every sheet of MergeCustomers.WARDROBE
It prints the workers' posts for MergeGrand.BUILDINGS, and places for MergeTournament and MergeNight.
The pictures hold no land, only the 25x25 footprint. (film.py and stages.py draw previews with land and cats.)"""
import sys
import stages,film,arena
from arena import *
from hats import dress
OUT=big.A+'tournament_'; HALF=400; TOP,LEFT=CY-312,CX-HALF; HIGH=CY+200-TOP; REACH=205.        # u + v goes from -REACH to REACH in a depth picture
def plate(sc):
    u,v,_=sc.o; m=(abs(u)<100)&(abs(v)<100); sc.a[m]=True; sc.t[m]=0
arena.land=stages.land=plate
def cut(a): return a[TOP:TOP+HIGH,LEFT:LEFT+2*HALF]
def img(a,name): Image.fromarray(np.asarray(a).clip(0,255).astype('uint8')).save(name,optimize=True)
def depth(sc,n):
    s=(sc.yy+.5-CY)+2*sc.t; img(cut(np.where(sc.a,np.floor((s+REACH)/(2*REACH)*255),0)),f'{OUT}{n}_depth.png')
def save(sc,n):
    ys,xs=np.nonzero(sc.a); print(n,'holds',(ys.min()-TOP,ys.max()-TOP,xs.min()-LEFT,xs.max()-LEFT),'of',(HIGH,2*HALF)); assert ys.min()>=TOP and ys.max()<TOP+HIGH and xs.min()>=LEFT and xs.max()<LEFT+2*HALF
    img(np.dstack([cut(sc.rgb).clip(0,255),cut(sc.a)*255.]),f'{OUT}{n}.png'); depth(sc,n)
def posts(sc,W_):
    out=[]
    for i,(k,u,v,*z) in enumerate(W_):
        z=z[0] if z else stages.hm.top(sc,u,v)
        if 8<=k<12: out.append('[8, %s, %s, %.1f, false, %s]'%(float(u),float(v),z,'true' if abs(v)>70 else 'false')); continue
        k={12:0,13:2}.get(k,k//2*2); out.append('[%d, %s, %s, %.1f, %s]'%(k,round(float(u),1),round(float(v),1),z,'true' if i%2 else 'false'))
    assert len(out)==20; print('\t'+',\n\t'.join(', '.join(out[i:i+4]) for i in range(0,20,4))+',')
def finished():
    a=Scene(); build(a,'football'); save(a,3)
    for n in ('athletics','games'):
        b=Scene(); build(b,n); assert not (a.a^b.a).any(); m=(np.abs(a.rgb-b.rgb).sum(-1)>1); ys,xs=np.nonzero(m); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
        img(np.dstack([b.rgb.clip(0,255),m*255.])[y0:y1,x0:x1],f'{OUT}{n}.png'); print(n,'at',(x0-CX,y0-CY),'size',(x1-x0,y1-y0)); depth(b,n)
def night():
    D,N=film.scenes(('football',)); day=D[0]; L=N['L']; dif=np.zeros((H,W),bool); d=ring(*(film_uv(N['t'])[:2]))
    arena.NIGHT=True; p=Scene(); build(p,'ceremony'); arena.NIGHT=False; dif=(np.abs(p.rgb-day['rgb']).sum(-1)>1)|((d<1)&(N['t']>-50))
    em=np.abs(N['rgb']-(p.rgb*((L-.1)/.9)).clip(0,255)).sum(-1)>1; depth(p,'ceremony')   # what the light doesn't explain shines by itself
    lit=np.clip((L.max(-1)-film.MOON.max()*.9-.1)/(1-film.MOON.max()*.9-.1),0,1); al=np.where(dif|em,1.,np.floor(lit*7+.5)/7)
    img(np.dstack([cut(N['rgb']),cut(al*N['a'])*255.]),big.A+'night/tournament_3.png')
    b=N['beam']*(1.); ys,xs=np.nonzero(b); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1; a=np.zeros((y1-y0,x1-x0,2),'uint8'); a[...,0]=255; a[...,1]=(b[y0:y1,x0:x1]*.24*255); Image.fromarray(a,'LA').save(OUT+'beams.png',optimize=True); print('beams at',(x0-CX,y0-CY))
    at_=lambda u,v,z,r:[int(scr(u,v,z)[0]-LEFT),int(scr(u,v,z)[1]-TOP),r]
    h=[at_(a,b,c,26) for a,b,c in arena.LAMPS[:2]]+[at_(*FLAME[:2],FLAME[2]+14,30)]+[at_(a,b,8,13) for a,b in LANTERNS]+[at_(u,62,24,15) for u in (54,69,84)]+[at_(26,80,10,20),at_(CU,41,20,18)]; print('halos',h)
def film_uv(t): sc=Scene(); return sc.o[0]+t,sc.o[1]+t,2*t
def crowd():
    D,_=film.scenes(('football',),False); S_=D[0]; film.blit                                    # the stands hide what is behind them
    back=[q for q in film.SEATS if at(q['s'],5)[2]+at(q['s'],5)[3]<=.0]; front=[q for q in film.SEATS if q not in back]; bays=np.zeros((H,W)); best=np.full((H,W),1e9)
    for q in film.SEATS:
        x,y=scr(q['u'],q['v'],q['z']); g=np.hypot(film.xx-x,(film.yy-y+9)*.8); m=g<best; best[m]=g[m]; bays[m]=int(q['s']/arena.BAY)%24
    R0=(S_['rgb'],S_['t'],S_['a']); sheets=[]
    for group in (back,front):
        fr=[]
        for f in range(4):
            R=(np.zeros((H,W,3)),S_['t'],np.zeros((H,W),bool)); K=film.Crowd(R,None); real=film.blit
            al=np.zeros((H,W))
            for q in sorted(group,key=lambda q:q['u']+q['v']):
                hop=0 if f<2 else [(0,3),(2,5),(3,1),(5,2)][int(q['ph']*4)][f-2]; c=(6 if hop>3 else 4) if f>1 else (5,7)[(f+int(q['ph']*9))%2]
                a=film.spr('cat_fun',q['row'],c,q['flip'],hat=q['hat'],color=q['color'],shades=q['shades'],back=q['back'],shirt=q['shirt']); x,y=scr(q['u'],q['v'],q['z']); paste(R[0],al,S_['t'],a,x-(11 if q['flip'] else 12),y-23-hop,q['u']+q['v'],.8+hop/2.)
            fr.append(np.dstack([R[0],al*255]))
        ys,xs=np.nonzero(np.max([a[...,3] for a in fr],0)>0); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1; sheets.append((np.concatenate([a[y0:y1,x0:x1] for a in fr]),bays[y0:y1,x0:x1])); print('crowd',len(group),'at',(x0-CX,y0-CY),'size',(x1-x0,y1-y0))
    for n,(a,b) in zip(('back','front'),sheets): img(a,f'{OUT}crowd_{n}.png'); img(b*10,f'{OUT}bays_{n}.png')
    st=[]
    for q in film.SEATS:
        if q['ph']<.42:
            x,y=scr(q['u'],q['v'],q['z']); x+=(-6 if q['flip'] else 6); X,Y=int(x),int(y-17)
            if film.ok_(S_['t'],X,Y,q['u']+q['v']): st.append((X-CX,Y-CY,int(q['ph']*60)%3))
    print('STICKS',len(st)); print(', '.join('%d, %d, %d'%s for s in st))
def paste(rgb,al,t,a,x,y,S_,bias):
    h,w=a.shape[:2]; x,y=int(round(x)),int(round(y)); sl=(slice(y,y+h),slice(x,x+w)); d=(S_-(np.arange(y,y+h)[:,None]+.5-CY))/2+bias; m=(a[...,3]>10)&(d>t[sl]); k=a[...,3]/255*m; o=al[sl]; n=k+o*(1-k)
    rgb[sl]=np.where((n>0)[...,None],(a[...,:3]*k[...,None]+rgb[sl]*(o*(1-k))[...,None])/np.maximum(n,1e-6)[...,None],0); al[sl]=n
film.ok_=lambda t,x,y,S_:(S_-(y+.5-CY))/2+1.6>t[y,x]
WALK=[('cats',i) for i in range(8)]
ATH=WALK+[('cat_fun',4),('cat_fun',5),('cat_fun',6),('cat_fun',7),('cat_play',2),('cat_play',3),('cat_play',6),('cat_actions',0),('cat_actions',1)]
GST=WALK+[('cats',10),('cats',11),('cat_actions',0),('cat_actions',1),('cat_actions',4),('cat_fun',4),('cat_fun',5),('cat_fun',6),('cat_fun',7),('cat_fun',10),('cat_fun',11)]
def sheet_(rows,cols,name):
    im=Image.new('RGBA',(24*len(cols),26*len(rows)))
    for r,(cat,k) in enumerate(rows):
        for c,(sh,col) in enumerate(cols):
            a=film.spr(sh,cat,col,False,**k).copy()
            if col==6 and sh!='cats': a[a[...,3]<200]=0                       # in the air: no shadow at its feet
            im.paste(Image.fromarray(a.astype('uint8')),(c*24,r*26))
    im.save(name,optimize=True); print(name.split('/')[-1],im.size)
def sheets():
    rows=[((i*2)%5,dict(hat=3 if i else 1,color=0 if i else 2,shirt=True)) for i in range(5)]+[((i*2+1)%5,dict(hat=3 if i else 1,color=5 if i else 2,shirt=True)) for i in range(5)]
    rows+=[((i*3+1)%5,dict(hat=3,color=(0,1,2,4)[i%4],shirt=True)) for i in range(8)]+[(i%5,dict(hat=1,color=i,shirt=True)) for i in range(6)]
    sheet_(rows,ATH,OUT+'athletes.png')
    sheet_([(c,dict(hat=h,color=(c+2*h)%6,shades=s)) for s in (True,False) for h in range(3) for c in range(5)],GST,OUT+'guests.png')
    im=Image.new('RGBA',(96,26*5)); [im.paste(Image.fromarray(film.spr('summer_dancers',c,f,False,hat=2,color=(1,4,2)[c%3]).astype('uint8')),(f*24,c*26)) for c in range(5) for f in range(4)]; im.save(OUT+'dancers.png',optimize=True)
    im=np.zeros((156,192,4)); put=lambda a,x,y:im.__setitem__((slice(y,y+a.shape[0]),slice(x,x+a.shape[1])),a)
    for c,p in enumerate([CORAL,AQUA,SUNNY,BLUE,GREEN[1:],PINK]):
        for f in range(4): put(film.flagpic(p,f*math.tau/36,0),f*16,c*26)
    put(film.BALL,64,0); put(film.VB,72,0); put(film.BAR,80,0); put(film.SHADOW,108,0)
    for i,m in enumerate((film.GOLDM,film.SILV,film.BRON)): a=np.zeros((3,3,4)); a[:]=[*m,255]; a[0,0]=a[0,2]=a[2,0]=a[2,2]=0; put(a,128+i*4,0)
    a=np.zeros((66,120,4)); n=58
    for k in range(-n,n+1):
        for e in (0,1): a[30+int(k/2)+e,60+k]=[*(C('#E9C27E') if (k//2)%2 else C('#B07F42')),255] if e==0 else [*C('#6B4526'),255]
    a[30:37,59:62]=[*C('#E4524F'),255]; put(a,64,10); img(im,OUT+'props.png')
    img(np.concatenate([film.flame(9,34,i/12*6,1,6.,film.FIRE)[:,:25] if 0 else film.flame(9,34,i/12/18*6*1.,1,6.,film.FIRE) for i in range(12)],1),OUT+'fire.png')
def fireworks():
    n,s=10,128; rows=[]
    for c in range(5):
        fr=[]
        for f in range(n):
            o=np.zeros((s,s,4)); q=.04+f*.16; r=np.random.RandomState(c); g=lambda q:1-math.exp(-3.4*q); fade=np.clip((1.75-q)/1.,0,1)
            def dot(x,y,col,k,w=1):
                for a,b in ((0,0),(1,0),(0,1),(1,1))[:1 if w<2 else 4]:
                    X,Y=int(x)+a,int(y)+b
                    if 0<=X<s and 0<=Y<s and k*255>o[Y,X,3]: o[Y,X]=[*col,k*255]
            for j in range(64):
                a=math.tau*j/64; ring_=(1.,.72,.42)[j%3] if c%3 else (1. if j%2 else .55); a+=r.rand()*.12; R=57*ring_*(.92+.16*r.rand()); gone=r.rand()>fade*1.25
                if gone: continue
                for e in range(7):
                    qe=q-e*.05
                    if qe<0: break
                    col=film.FCOL[c]; dot(64+math.cos(a)*R*g(qe),60+math.sin(a)*R*g(qe)*.96+11*qe*qe,col[0] if e==0 and q<.55 else col[1] if e<4 else col[2],[1,1,.9,.8,.65,.5,.36][e]*min(1,.35+fade),2 if e<(3 if q<1.2 else 1) else 1)
            if f==0:
                for a in range(-6,7):
                    for b in range(-6,7):
                        if abs(a)+abs(b)<7: dot(64+a,60+b,film.FCOL[c][0],.9)
            fr.append(o)
        rows.append(np.concatenate(fr,1))
    img(np.concatenate(rows),OUT+'fireworks.png')
def visitors():
    N=('cats','cat_actions','cat_meals','cat_play','cat_orchard','cat_fun'); im=Image.new('RGBA',(336,130*18))
    for h,col in ((0,0),(1,1),(2,4)):
        for j,n in enumerate(N):
            s=Image.open(big.A+n+'.png').convert('RGBA'); assert s.size==(336,100)
            for r in range(5):
                for c in range(14): im.paste(dress(s.crop((c*24,r*20,c*24+24,r*20+20)),h,col,not(n=='cats' and (4<=c<8 or c in(10,11))),n=='cats' and (4<=c<8 or c in (10,11))),(c*24,((h*6+j)*5+r)*26))
    im.save(big.A+'cat_summer.png',optimize=True)
if __name__=='__main__':
    for n in (sys.argv[1] if len(sys.argv)>1 else '123ncshf'):
        if n in '12': sc,w=stages.stage(int(n)); save(sc,n); posts(sc,w)
        else: {'3':finished,'n':night,'c':crowd,'s':sheets,'f':fireworks,'h':visitors}[n]()
