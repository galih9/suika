"""A moving mock-up of the pouring mini-game: python3 film.py OUT. Writes pouring.mp4, pouring.gif and four still screens."""
import subprocess
from pour import *
from sculpt import Cat,pose,blend,CW,CH,HX,HY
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
class Act:
    """Moves the customer: every part of the pose is pulled towards the mood like a spring, so it swings a little past it and settles."""
    def __init__(s,kind,line): s.kind=kind; s.ay=GY+line-178+4.; s.p=pose('bored',ay=s.ay); s.v={k:0. for k in s.p}; s.n=0
    def step(s,mood,q=0.,level=None,t=0):
        g=dict(mood if isinstance(mood,dict) else pose(mood)); n=s.n; s.n+=1; still=g['lu']>.3 and mood=='bored'
        if g['point']>0 and g['arm']>0: g['ay']=s.ay+(2.5 if mood=='bored' and n%22 in(0,1,2,7,8,9) else 0)-1.5*q*math.sin(t*1.5)       # it taps: up to here!
        g['by']+=1.1*math.sin(n*.21); g['hy']+=1.4*math.sin(n*.21-.7); g['sq']+=.012*math.sin(n*.21)                                    # breathing
        if level is not None: g['ly']=(GY+level-178-g['hy'])/42; g['lx']=.95                                                             # the eyes stay on the drink
        if mood=='bored' and n%60>38: g['lx']=.05; g['ly']=.05; g['yaw']-=.22; g['lu']-=.08                                             # a look at the player
        if q: g['roll']+=.05*q*math.sin(t*1.1); g['by']+=2.2*q*math.sin(t*1.5); g['hy']+=2.6*q*math.sin(t*1.5-.8); g['tongue']+=.15*q*math.sin(t*1.5)
        if mood=='happy': g['jaw']+=.22*math.sin(t*1.25); g['hy']+=2.4*math.sin(t*1.25); g['by']+=1.4*math.sin(t*1.25-.5); g['roll']+=.03*math.sin(t*.6)
        if mood=='soaked' and t>5: g['roll']+=.13*math.sin(t*1.9)*max(0,1-abs(t-12)/8)
        for k in s.p: s.v[k]=s.v[k]*.52+(g[k]-s.p[k])*.26; s.p[k]+=s.v[k]
        o=dict(s.p); o['wink']=0.
        if mood=='bored' and n%47 in(30,31,32): o['lu']=max(o['lu'],.55 if n%47==31 else .5); o['ll']=max(o['ll'],.47 if n%47==31 else .2)
        if n%53 in(12,13,17,18) and o['ear']<.3: o['ear2']=.42                                                                         # one ear twitches
        for k,a,b in (('lu',0,.56),('ll',0,.62),('jaw',0,1.15),('tongue',0,1),('pupil',0,1),('arm',0,1),('hold',0,1),('ear',0,1),('wet',0,1),('cheek',0,1.25)): o[k]=min(b,max(a,o[k]))
        if o['jaw']<.06: o['jaw']=0.
        if o['point']<.3: o['point']=0.
        return o
def scene(act,p,line,level,foam,*,rise=1.,gx=0,pull=0.,flow=False,spill=0.,coins=0,left=60,t=0,mark=True,fly=()):
    S=WALL_.copy(); c,over=Cat(act.kind,p).draw(); x,y=44-HX,178-HY+round((1-rise)*140); put(S,c,x,y)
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
    S.alpha_composite(tap(round(pull*4)/4),(TX,TY)); S.alpha_composite(jar(coins),(0,250)); S.alpha_composite(watch(left),(137,254))
    for x,y in fly: d=ImageDraw.Draw(S); d.ellipse((x-6,y-6,x+6,y+6),fill=hx('8A5420')); d.ellipse((x-5,y-5,x+4,y+4),fill=hx('FFD25A')); d.ellipse((x-2.5,y-2.5,x+1.5,y+1.5),fill=hx('F2B030'))
    return S.convert('RGB').resize((W*Z,H*Z),0)
def pour_step(lv,fo,on):
    """The drink comes in half as foam; foam turns into drink slowly while pouring, quickly afterwards."""
    if on: lv-=.62; fo+=.62
    m=min(fo,.10+(0 if on else 1.1)); return lv-m*.34,fo-m
def after(lv,fo):
    while fo>.05: lv,fo=pour_step(lv,fo,False)
    return lv
def closeup(kind,f,act):
    """The perfect pour: the cat's face fills the screen for a moment."""
    im=Image.new('RGBA',(W,H),hx('F2B441')+(255,)); d=ImageDraw.Draw(im); cx,cy=90,176
    for i in range(16): a=i*math.pi/8+f*.012; d.polygon([(cx,cy),(cx+320*math.cos(a),cy+320*math.sin(a)),(cx+320*math.cos(a+math.pi/16),cy+320*math.sin(a+math.pi/16))],fill=hx('FFD877'))
    g=pose('bliss'); g['roll']=.13*math.sin(f*.42); g['hy']+=2*math.sin(f*.84); g['cheek']+=.15*math.sin(f*.84); g['sq']+=.03*math.sin(f*.84); g['bx']=2*math.sin(f*.42-.5); c,_=Cat(kind,g).draw(1.62); put(im,c,cx-HX*1.62,cy-HY*1.62+max(0,8-f)*9)
    for i,(x,y,s) in enumerate(((22,118,7),(158,104,9),(150,214,6),(18,226,8),(90,76,6))):
        q=s*(.6+.4*math.sin(f*.5+i*2)); d.polygon([(x,y-q),(x+q*.25,y-q*.25),(x+q,y),(x+q*.25,y+q*.25),(x,y+q),(x-q*.25,y+q*.25),(x-q,y),(x-q*.25,y-q*.25)],fill=(255,255,255,255))
    return im.convert('RGB').resize((W*Z,H*Z),0)
def play(n):
    kind,line,want,words,pay,coins,left,name=PLAYS[n]; act=Act(kind,line); clock=lambda:max(0,left-len(FR)//FPS); E=lambda q:q*q*(3-2*q)
    def add(im,b=True): buttons(im) if b else None; FR.append(im)
    k=dict(act=act,line=line,coins=coins)
    for f in range(12): q=E((f+1)/12); add(scene(**k,p=act.step('bored'),level=FLOOR,foam=0,rise=q,gx=(1-q)*90,mark=f>8,left=clock()))
    for f in range(30): add(scene(**k,p=act.step('bored'),level=FLOOR,foam=0,left=clock()))
    over=want<BRIM; lv,fo,sp,f=FLOOR,0.,0.,0
    while True:                                             # hold: the lever comes down and the drink runs
        if not sp: lv,fo=pour_step(lv,fo,f>2)                # once it runs over, the level stays
        top=lv-fo
        if over and (sp or top<=BRIM+.5): sp=min(1,sp+.09)
        near=min(1,max(0,(FLOOR-top)/max(1,FLOOR-line-5))); q=max(0,near*2-1); mood='soaked' if sp>.25 else blend(pose('bored'),pose('curious'),min(1,near*2.6)) if q==0 else blend(pose('curious'),pose('eager'),E(q))
        im=scene(**k,p=act.step(mood,q if sp<=.25 else 0,top if sp<=.25 else None,f if sp<=.25 else 0),level=lv,foam=fo,pull=min(1,(f+1)/3),flow=f>2,spill=sp,t=f,left=clock())
        if f<16: said(im,'Hold to pour',90,304,40,'#FFF3D8')
        add(im); f+=1
        if name+'_eager' not in STILL and top<line+5: STILL[name+'_eager']=im
        if sp>=1 or (not over and after(lv,fo)<=want): break
    for f in range(16):                                     # let go: the foam settles, and then it counts
        if not over: lv,fo=pour_step(lv,fo,False)
        add(scene(**k,p=act.step('soaked' if over else 'eager',0,None if over else lv-fo,f),level=lv,foam=fo,pull=max(0,1-(f+1)/3),spill=sp,t=f,left=clock()))
    if not over: lv=after(lv,fo)
    if pay==10:
        for f in range(26): im=closeup(kind,f,act); said(im,words,90,62-4*math.sin(min(f,8)/8*math.pi),92,'#FFFFFF'); said(im,f'+{pay}',90,92,64,'#FFF3A8') if f>5 else None; add(im,False); 
        STILL[name+'_end']=FR[-10]
    end={10:'happy',3:'happy',0:'soaked' if over else 'cross'}[pay]
    for f in range(34):
        u=min(1,f/6); fly=[(118+(20-118)*q,150+(262-150)*q-46*math.sin(math.pi*q)) for q in [(f-8-3*j)/10 for j in range(3)] if 0<q<1] if pay else ()
        k['coins']=coins+(pay if pay and f>18 else 0); im=scene(**k,p=act.step(end,0,None,f+16*over),level=lv,foam=fo if over else 0,spill=sp,t=f,left=clock(),mark=f<20,fly=fly)
        if pay!=10: said(im,words,78,74-4*u,60*(.6+.4*u),'#FFE27A' if pay else '#FF9A92'); said(im,f'+{pay}',78,92-4*u,56,'#FFFFFF') if pay else None
        add(im)
        if f==12 and pay!=10: STILL[name+'_end']=im
    for f in range(12): q=E((f+1)/12); add(scene(**k,p=act.step({**pose(end),'yaw':.5 if pay else -.7},0,None,f),level=lv,foam=fo if over else 0,rise=1-q,gx=-q*165 if pay else q*90,mark=False,spill=sp*(f<3),left=clock()))
    return [f.tobytes() for f in FR],{a:b.tobytes() for a,b in STILL.items()}
# customer, the row of the line, the row the drink ends on, words, coins, coins and seconds before, name
PLAYS=[('gus',50,53,'Close enough!',3,6,52,'1'),('countess',38,38,'Purrfect!',10,9,44,'2'),('pearl',44,0,'Too much!',0,19,34,'3'),('captain',34,52,'Too little!',0,19,25,'4')]
if __name__=='__main__':
    from multiprocessing import Pool
    with Pool(4,maxtasksperchild=1) as p: got=p.map(play,range(4),chunksize=1)
    S={}; [S.update(q) for _,q in got]
    p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W*Z}x{H*Z}','-r',str(FPS),'-i','-','-c:v','libx264','-pix_fmt','yuv420p','-crf','17',OUT+'/pouring.mp4'],stdin=subprocess.PIPE)
    for f,_ in got: [p.stdin.write(x) for x in f]
    p.stdin.close(); p.wait()
    subprocess.run(['ffmpeg','-v','error','-y','-i',OUT+'/pouring.mp4','-vf','fps=12,scale=360:-1:flags=area,split[a][b];[a]palettegen=200[p];[b][p]paletteuse=dither=none',OUT+'/pouring.gif'],check=True)
    im=Image.new('RGB',(4*W*Z+60,H*Z),'white')
    for i,q in enumerate(('1_eager','2_end','3_end','4_end')): im.paste(Image.frombytes('RGB',(W*Z,H*Z),S[q]),(i*(W*Z+20),0))
    im.save(OUT+'/pouring_screens.png'); print([len(f)/FPS for f,_ in got])
