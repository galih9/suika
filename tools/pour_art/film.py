"""A moving mock-up of the pouring mini-game: python3 film.py OUT. Writes pouring.mp4, pouring.gif and four still screens."""
import subprocess
from pour import *
from sculpt import Cat,pose,CW,CH,HX,HY,TIP,hand
OUT=sys.argv[1]; os.makedirs(OUT,exist_ok=True); Z=4; FPS=20
FT=lambda n:ImageFont.truetype(FONT,n)
SCREEN=Image.open('/mnt/project-files/sliding-drinks/new_table_tablet.png').convert('RGB'); WALL_,BAR_=wall(),bar(); GX,GY,TX,TY=94,172,84,100
FR=[]; STILL={}
def buttons(im):
    for i,x in enumerate((22,109,195,281)):                 # the game's own round buttons
        q=SCREEN.crop((x,19,x+72,92)).resize((80,80),1); m=Image.new('L',(80,80)); ImageDraw.Draw(m).rounded_rectangle((1,1,78,78),24,fill=255)
        if i==2: e=ImageDraw.Draw(q); c='#2C3A5E'; e.rectangle((10,8,68,64),fill='white'); e.line((32,54,32,24),fill=c,width=6); e.line((54,48,54,18),fill=c,width=6); e.polygon([(29,22),(57,14),(57,24),(29,32)],fill=c); e.ellipse((19,46,35,59),fill=c); e.ellipse((41,40,57,53),fill=c)
        im.paste(q,(24+i*92,20),m)
def said(im,t,x,y,size,col): ImageDraw.Draw(im).text((x*Z,y*Z),t,font=FT(int(size)),fill=col,stroke_width=max(3,int(size/10)),stroke_fill='#1C1220',anchor='mm')
def put(S,im,x,y):
    x,y=int(round(x)),int(round(y))
    if -im.width<x<W and -im.height<y<H: S.alpha_composite(im,(max(0,x),max(0,y)),(max(0,-x),max(0,-y)))
from functools import lru_cache
@lru_cache(None)
def still(kind,mood,z=1.): return Cat(kind,pose(mood)).draw(z)               # one drawing per mood; nothing in it moves
hand=lru_cache(None)(hand)                                 # the pointing hand is a picture of its own: it slides to the line
HEART=Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/summer/coco_hearts.png')).convert('RGBA')
def scene(kind,mood,line,level,foam,*,rise=1.,show=0.,gx=0,pull=0.,flow=False,spill=0.,hearts=3,lost=-1,patience=None,t=0,mark=True):
    S=WALL_.copy(); c,over=still(kind,mood); x,y=44-HX,178-HY+round((1-rise)*140); put(S,c,x,y)
    if show>0: put(S,hand(kind),x,GY+line-TIP+(1-show)*100)         # drawn before the bar, so it comes up from behind it
    S.alpha_composite(BAR_,(0,BAR)); a_=np.array(c); a_[~over]=0; rise>.85 and put(S,Image.fromarray(a_),x,y); d=ImageDraw.Draw(S)
    if spill: w=14+spill*22; [d.ellipse((GX+32-w+a,270-spill*2+a/3,GX+32+w-a,276+spill*4-a/3),fill=hx(c)) for a,c in ((0,INK),(1.4,SODA[1]),(6,SODA[2]))]
    put(S,glass(round(level),round(level)-round(level-foam),round(line) if mark else None),GX+gx,GY)
    if flow:
        x=TX+SPOUT[0]; top=int(GY+level-foam); d.rectangle((x-3,TY+71,x+2,top),fill=hx(SODA[1])); d.line((x-3,TY+71,x-3,top),fill=hx(SODA[2])); d.line((x+2,TY+71,x+2,top),fill=hx(SODA[0]))
        for j in range(4): a=((t*5+j*7)%11-5)*1.3; y=top-1-(j*3+t)%5; d.rectangle((x+a-1,y,x+a,y+1),fill=hx('FFFFFF'))
    if spill:
        for s,l in ((-.95,1),(-.45,.55),(.2,.8),(.92,1)):
            n=int(min(spill*1.3,1)*l*90)                    # it runs down along the side of the glass
            for y in range(2,2+n):
                xx=GX+32+s*float(width(8+y)); e=3 if y<n-1 else 1; d.line((xx-e-1,GY+6+y,xx+e+1,GY+6+y),fill=hx('8FB4D0')); d.line((xx-e,GY+6+y,xx+e,GY+6+y),fill=hx(FOAM[1])); d.point((xx-e+1,GY+6+y),fill=hx('FFFFFF'))
        for a in range(-20,21,8): d.ellipse((GX+27+a,GY+1-(a//8+t//3)%2,GX+37+a,GY+10),fill=hx(FOAM[2]))
    S.alpha_composite(tap(round(pull*4)/4),(TX,TY));
    for i in range(3):                                      # the game's own hearts, on the bar; a lost one flickers and goes grey
        on=i<hearts or (i==hearts and 0<=lost<14 and lost%4<2); up=4*math.sin(min(lost,8)/8*math.pi) if i==hearts and lost>=0 else 0
        S.alpha_composite(HEART.crop((0 if on else 17,0,17 if on else 34,16)),(8+i*19,round(276-up)))
    if patience is not None:                                # how long this cat still waits, above its ears
        x,y,w=14,104,60; n=round((w-4)*max(0,patience)); c=('5CC46A','A4E88C') if patience>.6 else ('F0AE2C','FFD978') if patience>.3 else ('E0483E','FF8E78'); d=ImageDraw.Draw(S)
        if patience<.3: x+=(t//2)%2                          # it trembles near the end
        d.rounded_rectangle((x,y,x+w-1,y+9),4,fill=hx('1C1220')); d.rounded_rectangle((x+1,y+1,x+w-2,y+8),3,fill=hx('FFF3D8')); d.rounded_rectangle((x+2,y+2,x+w-3,y+7),2,fill=hx('5A4660'))
        if n>1: d.rounded_rectangle((x+2,y+2,x+1+n,y+7),2,fill=hx(c[0])); d.line((x+3,y+3,x+n,y+3),fill=hx(c[1]))
    return S.convert('RGB').resize((W*Z,H*Z),0)
def pour_step(lv,fo,on):
    """The drink comes in half as foam; foam turns into drink slowly while pouring, quickly afterwards."""
    if on: lv-=.62; fo+=.62
    m=min(fo,.10+(0 if on else 1.1)); return lv-m*.34,fo-m
def after(lv,fo):
    while fo>.05: lv,fo=pour_step(lv,fo,False)
    return lv
def closeup(kind,f):
    """The perfect pour: the cat's face fills the screen for a moment."""
    im=Image.new('RGBA',(W,H),hx('F2B441')+(255,)); d=ImageDraw.Draw(im); cx,cy=90,176
    for i in range(16): a=i*math.pi/8+f*.012; d.polygon([(cx,cy),(cx+320*math.cos(a),cy+320*math.sin(a)),(cx+320*math.cos(a+math.pi/16),cy+320*math.sin(a+math.pi/16))],fill=hx('FFD877'))
    c,_=still(kind,'bliss',1.62); put(im,c,cx-HX*1.62,cy-HY*1.62+max(0,8-f)*9)
    for i,(x,y,s) in enumerate(((22,118,7),(158,104,9),(150,214,6),(18,226,8),(90,76,6))):
        q=s*(.6+.4*math.sin(f*.5+i*2)); d.polygon([(x,y-q),(x+q*.25,y-q*.25),(x+q,y),(x+q*.25,y+q*.25),(x,y+q),(x-q*.25,y+q*.25),(x-q,y),(x-q*.25,y-q*.25)],fill=(255,255,255,255))
    return im.convert('RGB').resize((W*Z,H*Z),0)
def play(n):
    kind,line,want,words,pay,score,hearts,secs,name=PLAYS[n]; E=lambda q:q*q*(3-2*q); st=dict(w=0,score=score,pop=0)
    def add(im,b=True):
        if b: buttons(im); st['pop']=max(0,st['pop']-1); said(im,str(st['score']),158,290,60+st['pop']*3,'#FFE27A' if st['pop'] else '#FFFFFF')
        FR.append(im)
    def wait(): st['w']+=1; return 1-st['w']/(secs*FPS)     # the patience runs from the moment the cat sits until the pour is done
    k=dict(kind=kind,line=line,hearts=hearts); over=want<BRIM; late=want>=FLOOR
    for f in range(12): q=E((f+1)/12); add(scene(**k,mood='bored',level=FLOOR,foam=0,rise=q,show=E(max(0,(f-5)/6)),gx=(1-q)*90,mark=f>8,patience=1 if f>8 else None))
    f=0
    while f<30 or late:
        p=wait(); im=scene(**k,mood='bored' if p>.3 else 'impatient',level=FLOOR,foam=0,show=.97 if (f%(14 if p>.3 else 7)) in(6,) or f%14==5 else 1,patience=p,t=f); add(im); f+=1
        if .15<p<.24: STILL[name+'_wait']=im
        if p<=0: break
    lv,fo,sp,f=FLOOR,0.,0.,0; p=st['w']
    while not late:                                         # hold: the lever comes down and the drink runs
        if not sp: lv,fo=pour_step(lv,fo,f>2)                # once it runs over, the level stays
        top=lv-fo
        if over and (sp or top<=BRIM+.5): sp=min(1,sp+.09)
        near=(FLOOR-top)/max(1,FLOOR-line-5); mood='soaked' if sp>.25 else 'bored' if near<.3 else 'curious' if near<.68 else 'eager'
        im=scene(**k,mood=mood,show=1-E(min(1,sp*2)),level=lv,foam=fo,pull=min(1,(f+1)/3),flow=f>2,spill=sp,t=f,patience=None if sp else wait())
        if f<16: said(im,'Hold to pour',90,304,40,'#FFF3D8')
        add(im); f+=1
        if name+'_eager' not in STILL and top<line+5: STILL[name+'_eager']=im
        if sp>=1 or (not over and after(lv,fo)<=want): break
    for f in range(0 if late else 16 if not over else 6):   # let go: the foam settles, and then it counts
        if not over: lv,fo=pour_step(lv,fo,False)
        add(scene(**k,mood='soaked' if over else 'eager',show=0 if over else 1-E(max(0,(f-11)/4)),level=lv,foam=fo,pull=max(0,1-(f+1)/3),spill=sp,t=f))
    if not over and not late: lv=after(lv,fo)
    if pay==10:
        for f in range(26): im=closeup(kind,f); said(im,words,90,62-4*math.sin(min(f,8)/8*math.pi),92,'#FFFFFF'); said(im,f'+{pay}',90,92,64,'#FFF3A8') if f>5 else None; add(im,False)
        STILL[name+'_end']=FR[-10]
    end='happy' if pay else 'soaked' if over else 'cross'
    if not pay: k['hearts']=hearts-1
    for f in range(34):
        u=min(1,f/6)
        if pay and f==4: st['score']=score+pay; st['pop']=8
        im=scene(**k,mood=end,level=lv,foam=fo if over else 0,spill=sp,t=f,mark=f<20,show=1-E(min(1,f/5)) if late else 0,lost=-1 if pay else f)
        if pay!=10: said(im,words,78,74-4*u,60*(.6+.4*u),'#FFE27A' if pay else '#FF9A92'); said(im,f'+{pay}',78,92-4*u,56,'#FFFFFF') if pay else None
        add(im)
        if f==18 and pay!=10: STILL[name+'_end']=im
    for f in range(12): q=E((f+1)/12); add(scene(**k,mood=end,level=lv,foam=fo if over else 0,rise=1-q,gx=-q*165 if pay else q*90,mark=False,spill=sp*(f<3)))
    return [f.tobytes() for f in FR],{a:b.tobytes() for a,b in STILL.items()}
# customer, the row of the line, the row the drink ends on (0 runs over, 99 nothing is poured), words, points, points and hearts before, seconds of patience, name
PLAYS=[('gus',50,53,'Close enough!',3,0,3,12,'1'),('countess',38,38,'Purrfect!',10,3,3,11,'2'),('pearl',44,0,'Too much!',0,13,3,9,'3'),('captain',34,99,'Too slow!',0,13,2,6,'4')]
def levels(kind='gus'):
    """The same cat and the same hand with a low, a middle and a high line."""
    im=Image.new('RGB',(3*W*Z+40,H*Z),'white')
    for i,l in enumerate((74,50,30)): im.paste(scene(kind,'bored',l,FLOOR,0,show=1.,patience=1),(i*(W*Z+20),0))
    return im
if __name__=='__main__':
    levels().save(OUT+'/hand_levels.png')
    if len(sys.argv)>2: sys.exit()
    from multiprocessing import Pool
    with Pool(4,maxtasksperchild=1) as p: got=p.map(play,range(4),chunksize=1)
    S={}; [S.update(q) for _,q in got]
    p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W*Z}x{H*Z}','-r',str(FPS),'-i','-','-c:v','libx264','-pix_fmt','yuv420p','-crf','17',OUT+'/pouring.mp4'],stdin=subprocess.PIPE)
    for f,_ in got: [p.stdin.write(x) for x in f]
    p.stdin.close(); p.wait()
    subprocess.run(['ffmpeg','-v','error','-y','-i',OUT+'/pouring.mp4','-vf','fps=12,scale=360:-1:flags=area,split[a][b];[a]palettegen=200[p];[b][p]paletteuse=dither=none',OUT+'/pouring.gif'],check=True)
    im=Image.new('RGB',(4*W*Z+60,H*Z),'white')
    for i,q in enumerate(('1_eager','3_end','4_wait','4_end')): im.paste(Image.frombytes('RGB',(W*Z,H*Z),S[q]),(i*(W*Z+20),0))
    im.save(OUT+'/pouring_screens.png'); print([len(f)/FPS for f,_ in got])
