"""A moving mock-up of the pouring mini-game: python3 film.py OUT. Writes pouring.mp4, pouring.gif and four still screens."""
import sys,subprocess
from pour import *
from PIL import ImageFont
OUT=sys.argv[1]; os.makedirs(OUT,exist_ok=True); Z=4; FPS=20
FT=lambda n:ImageFont.truetype(REPO+'assets/fonts/Fredoka-Bold.ttf',n)
BG,COUNTER,DISP=pub(),counter(),dispenser(); DX,DY=124,62; GX,GY=74,172                    # the dispenser, and the glass
SPOUT={k:(90+6+r,DY+TIER[i]-3+27) for i,(k,r) in enumerate(zip(ORDER,(0,8,16)))}
HEARTS=Image.open(REPO+'assets/summer/coco_hearts.png').convert('RGBA'); SCREEN=Image.open('/mnt/project-files/sliding-drinks/new_table_tablet.png').convert('RGB')
def hud(im,score,served,hearts):
    d=ImageDraw.Draw(im)
    for i,x in enumerate((22,109,195,281)):                 # the game's own round buttons
        q=SCREEN.crop((x,19,x+72,92)).resize((80,80),1); m=Image.new('L',(80,80)); ImageDraw.Draw(m).rounded_rectangle((1,1,78,78),24,fill=255); X=24+i*92
        if i==2: e=ImageDraw.Draw(q); e.rectangle((10,8,68,64),fill='white'); e.line((32,54,32,24),fill='#2C3A5E',width=6); e.line((54,48,54,18),fill='#2C3A5E',width=6); e.polygon([(29,22),(57,14),(57,24),(29,32)],fill='#2C3A5E'); e.ellipse((19,46,35,59),fill='#2C3A5E'); e.ellipse((41,40,57,53),fill='#2C3A5E')
        im.paste(q,(X,20),m)
    d.text((696,60),str(score),font=FT(64),fill='white',stroke_width=5,stroke_fill='#24305A',anchor='rm')
    d.rounded_rectangle((24,120,470,172),20,fill='#241440',outline='white',width=4)
    w=int(436*served/8)
    if w>30: d.rounded_rectangle((29,125,29+w,167),16,fill='#7FB8F0')
    d.text((247,146),f'Night 1   {served}/8',font=FT(28),fill='white',stroke_width=3,stroke_fill='#24305A',anchor='mm')
    d.rounded_rectangle((484,118,698,174),28,fill='white',outline='#C6D2EC',width=4)
    n=HEARTS.width//2 if HEARTS.width>=2*HEARTS.height else HEARTS.width
    for i in range(3): h=HEARTS.crop((0 if i<hearts else n,0,(0 if i<hearts else n)+n,HEARTS.height)); f=max(1,46//n); h=h.resize((h.width*f,h.height*f),0); im.paste(h,(528+i*64-h.width//2,146-h.height//2),h)
def said(im,t,x,y,size,col): ImageDraw.Draw(im).text((x*Z,y*Z),t,font=FT(int(size)),fill=col,stroke_width=max(3,int(size/11)),stroke_fill='#24305A',anchor='mm')
def finger(im,x,y,down):
    o=Image.new('RGBA',im.size); d=ImageDraw.Draw(o); r=30 if down else 38; x,y=x*Z,y*Z
    if down: d.ellipse((x-50,y-50,x+50,y+50),outline=(255,255,255,170),width=6)
    d.ellipse((x-r,y-r,x+r,y+r),fill=(255,255,255,150),outline=(36,48,90,220),width=5); im.paste(Image.alpha_composite(im.convert('RGBA'),o).convert('RGB'))
def scene(kind,wear,want,shape,target,*,face='ask',dx=0,paw=True,cup=None,cdx=0,cdy=0,col=None,level=None,held=None,bub=True,spill=0,t=0,line=True,drops=()):
    """target and level: rows in the glass's picture."""
    S=BG.copy(); ty=GY+target; body=round(max(-9,min(17,(ty-206)*.65))) if paw else 0
    c=cat(kind,face,ty-206-body if paw else None,wear); y=206+body-HY-30; S.alpha_composite(c,(max(0,55-HX+dx),y),(max(0,-(55-HX+dx)),0)) if 55-HX+dx>-100 else None
    if bub: S.alpha_composite(bubble(want),(14,y-40+(1 if t%20<10 else 0)))
    S.alpha_composite(COUNTER,(0,TABLE)); S.alpha_composite(DISP,(DX,DY))
    d=ImageDraw.Draw(S)
    if spill:                                               # what runs over ends on the counter
        l=SODA[col][0]; w=int(8+spill*26); d.ellipse((GX+32-w,243-spill*3,GX+32+w,248+spill*4),fill='#'+SODA[col][2]); d.ellipse((GX+33-w,244-spill*3,GX+31+w,247+spill*4),fill='#'+l[2]); d.ellipse((GX+36-w,244-spill*2,GX+24+w*.4,245+spill),fill='#'+l[3])
    if held:                                                # the stream, from the spout down to the drink
        x,y0=SPOUT[held]; x=int(x); l=SODA[held][0]; bot=int(GY+min(level if level else FLOOR-1,FLOOR-2))
        d.rectangle((x-3,y0,x+2,bot),fill='#'+SODA[held][2]); d.rectangle((x-2,y0,x+1,bot),fill='#'+l[2]); d.line((x-2,y0,x-2,bot),fill='#'+l[3])
    if cup:
        g=glass(cup,col,None if level is None else round(level*2)/2); S.alpha_composite(g,(max(0,GX+cdx),GY+cdy),(max(0,-(GX+cdx)),0)) if GX+cdx>-60 else None
        if held:                                            # seen through the glass
            y1=int(GY+brim(cup)-2); q=ImageDraw.Draw(S); q.rectangle((x-2,y1,x+1,bot+1),fill='#'+l[2]); q.line((x-2,y1,x-2,bot+1),fill='#'+l[3])
            for j in range(3): a=(t*3+j*5)%9-4; q.rectangle((x+a*1.4-1,bot-1-(j+t)%3,x+a*1.4,bot-(j+t)%3),fill='white')
        if spill:
            sh=SHAPES[cup]; l=SODA[col][0]; w=D.spline(sh['ks'])
            for j,s in enumerate((-.92,.22,.95)):
                yb=int(GY+sh['y0']+3+min(1,spill*(1.5,1.9,1.7)[j])*(55,32,55)[j]); xx=GX+32+s*(float(w(np.array(40.)))-1); d.rounded_rectangle((xx-3.5,GY+sh['y0']+1,xx+3.5,yb),3,fill='#'+SODA[col][2]); d.rounded_rectangle((xx-2.5,GY+sh['y0']+1,xx+2.5,yb-1),2,fill='#'+l[2]); d.line((xx-2,GY+sh['y0']+2,xx-2,yb-3),fill='#'+l[3])
    for i,k in enumerate(ORDER): S.alpha_composite(tap(k,k==held),(90,DY+TIER[i]-3))
    if line and cup:                                        # the line the cat asks for, as in kiki's sketch
        d=ImageDraw.Draw(S); y=int(ty); 
        for x in range(GX+13,GX+51,6): d.rectangle((x-1,y-1,x+4,y+1),fill='#24305A')
        for x in range(GX+13,GX+51,6): d.line((x,y,x+3,y),fill='white')
    for (x,y,c) in drops: d.rectangle((x-1,y-1,x+1,y+1),fill='#24305A'); d.point([(x,y),(x-1,y),(x+1,y),(x,y-1),(x,y+1)],fill=c)
    return S.convert('RGB').resize((W*Z,H*Z),0)
FR=[]; STILL={}
def add(im,score,served,hearts,after=None): 
    hud(im,score,served,hearts)
    if after: after(im)
    FR.append(im)
HAND={k:(DX-124+90+40,DY+TIER[i]-3+15) for i,k in enumerate(ORDER)}
def round_play(kind,wear,want,shape,target,pour,stop,result,st,name):
    """pour: which tap the player holds, stop: the row where they let go (above the brim: it runs over)."""
    score,served,hearts=st; k=dict(kind=kind,wear=wear,want=want,shape=shape,target=target)
    for f in range(12):                                     # walks in with the glass on its head
        q=(f/11)**.8; dx=round(-92*(1-q)); add(walk(kind,wear,shape,dx,f),score,served,hearts)
    for f in range(6): q=(f+1)/6; add(walk(kind,wear,shape,0,0,q),score,served,hearts)
    x,y=HAND[pour]
    for f in range(18):
        q=min(1,max(0,(f-6)/10)); e=q*q*(3-2*q); im=scene(**k,face='ask' if f<9 else 'look',cup=shape,t=f); add(im,score,served,hearts,(lambda i,e=e:finger(i,150+(x-150)*e,262+(y-262)*e,False)) if f>5 else None)
        if f==4: STILL[name+'_asks']=FR[-1]
    lv=FLOOR-1; over=brim(shape); f=0; sp=0
    while True:
        lv=max(lv-1.05,over); wrong=pour!=want
        if lv<=over: sp=min(1,sp+.12)
        im=scene(**k,face='sad' if wrong and f>12 else 'wet' if sp else 'look',cup=shape,col=pour,level=lv,held=pour,t=f,spill=sp); add(im,score,served,hearts,lambda i:finger(i,x,y+2,True)); f+=1
        if name+'_pour' not in STILL and lv<(FLOOR+target)/2: STILL[name+'_pour']=FR[-1]
        if (stop>=over and lv<=stop) or sp>=.95 or (wrong and f>=stop): break
    good=result[1]>0; r=np.random.default_rng(4); ds=[(r.uniform(-1,1),r.uniform(-1.3,-.4),('#FFE27A','#FFFFFF','#9BE8FF','#FF9DBB')[i%4]) for i in range(16)]
    if good: score+=result[1]; served+=1
    else: hearts-=1
    for f in range(30):
        up=min(1,f/8); dr=[(int(GX+32+a*f*2.4),int(GY+20+b*f*3+f*f*.12),c) for a,b,c in ds] if good and f<20 else ()
        im=scene(**k,face='happy' if good else 'wet' if sp else 'sad',paw=False if f>3 else True,bub=not good,cup=shape,col=pour,level=lv,spill=sp,t=f,line=f<22,drops=dr)
        def t_(i): 
            said(i,result[0],92,64-up*4,74*(.6+.4*up),'#FFE27A' if good else '#FF9A9A')
            said(i,f'+{result[1]}' if good else result[2],92,84-up*4,(52 if good else 40),'#FFFFFF')
        add(im,score,served,hearts,t_)
        if f==12: STILL[name+'_end']=FR[-1]
    for f in range(8):                                      # leaves again, with the drink if it was right
        add(walk(kind,wear,shape,round(-100*((f+1)/8)**1.5),f,0,pour if good else None,lv if good else None,face='happy' if good else 'sad',cup=good),score,served,hearts)
    return score,served,hearts
def walk(kind,wear,shape,dx,f,put=0,col=None,level=None,face='happy',cup=True):
    """The cat behind the counter with the glass on its head; put 0..1: it hops down under the taps."""
    S=BG.copy(); hop=2 if f%4<2 and dx else 0; y=206-HY-30-hop+4; cx=55-HX+dx
    c=cat(kind,face,None,wear); S.alpha_composite(c,(max(0,cx),y),(max(0,-cx),0)) if cx>-100 else None
    S.alpha_composite(COUNTER,(0,TABLE)); S.alpha_composite(DISP,(DX,DY))
    for i,k in enumerate(ORDER): S.alpha_composite(tap(k,False),(90,DY+TIER[i]-3))
    if cup:
        g=glass(shape,col,level); a=(55+dx-32,y+HY-(48 if wear in('witch',) else 32 if wear=='pumpkin' else 20)-73); b=(GX,GY); q=put; X=round(a[0]+(b[0]-a[0])*q); Y=round(a[1]+(b[1]-a[1])*q-math.sin(math.pi*q)*14)
        if X>-64: S.alpha_composite(g,(max(0,X),max(0,Y)),(max(0,-X),max(0,-Y)))
    return S.convert('RGB').resize((W*Z,H*Z),0)
PLAYS=[('orange','bow','blue','tall',36,'blue',36.4,('Purrfect!',10),(24,2,3),'1_right'),('black','witch','gold','round',48,'gold',43,('Good!',6),(34,3,3),'2_good'),
    ('white','pumpkin','green','mug',26,'green',0,('Too much!',0,'It ran over'),(40,4,3),'3_over'),('grey','bow','blue','tall',42,'gold',20,('Wrong drink!',0,'The cat wanted blue'),(40,4,2),'4_wrong')]
def play(i): round_play(*PLAYS[i]); return [f.tobytes() for f in FR],STILL
if __name__=='__main__':
    from multiprocessing import Pool
    with Pool(4,maxtasksperchild=1) as p: got=p.map(play,range(4),chunksize=1)
    for f,q in got: FR+=[Image.frombytes('RGB',(W*Z,H*Z),x) for x in f]; STILL.update(q)
    p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W*Z}x{H*Z}','-r',str(FPS),'-i','-','-c:v','libx264','-pix_fmt','yuv420p','-crf','17',OUT+'/pouring.mp4'],stdin=subprocess.PIPE)
    for f in FR: p.stdin.write(f.tobytes())
    p.stdin.close(); p.wait()
    subprocess.run(['ffmpeg','-v','error','-y','-i',OUT+'/pouring.mp4','-vf','fps=12,scale=360:-1:flags=area,split[a][b];[a]palettegen=200[p];[b][p]paletteuse=dither=none',OUT+'/pouring.gif'],check=True)
    n=('1_right_pour','2_good_end','3_over_end','4_wrong_end'); S=Image.new('RGB',(4*W*Z+60,H*Z),'white')
    for i,q in enumerate(n): S.paste(STILL[q],(i*(W*Z+20),0))
    S.save(OUT+'/pouring_screens.png'); print(len(FR)/FPS,'s')
