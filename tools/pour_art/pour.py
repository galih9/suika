"""Pictures of the pouring mini-game of the Midnight Pub: big cats that point, glasses that fill, the dispenser, the pub.
180 x 320 like the other mini-games. Smooth shapes from tools/sip_art/drinks.py, the wall from tools/ghost_art/rooms.py."""
import os,sys,math,functools
REPO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..',''); sys.dont_write_bytecode=True
sys.path[:0]=[REPO+'tools/sip_art',REPO+'tools/ghost_art']
import numpy as np
from PIL import Image,ImageDraw
import drinks as D
import art as G                                            # hats and the bow
import rooms as R
from drinks import rgb,ramp,ell,poly,tube
W,H=180,320
TABLE=234                                                  # the back edge of the counter hides the cats below here
SODA={'blue':(['2358A8','2F7FD6','4FB6F2','9BE8FF'],'B8F0FF','173A78'),'gold':(['D07F18','F2AE2A','FFD04C','FFF0A0'],'FFF3B0','7A4412'),'green':(['3A8A3C','5DB848','90DC5C','D4F8A0'],'E0FBB4','1F5A2C')}
ORDER=('blue','gold','green')
def pic(w,h,line): D.size(w,h); return D.Pic(line)
# --- cats: 100 x 128, the head round (HX, HY); the paw points to the right
HX,HY=46,44
FUR={'orange':(['C2661F','E48632','F6A54E','FFC583'],'4A2413','FFE6CB','2F8A44',True),'black':(['2C2A3A','414052','5A5970','7F7E97'],'16141F','73728A','F2C230',False),
     'white':(['BDB4B4','DCD5D2','F4F0EC','FFFFFF'],'463A40','FFFFFF','3A86D8',False),'grey':(['6A7088','8A90A8','A9B0C6','CED4E4'],'2C3044','E4E8F2','3AA0A0',False)}
@functools.lru_cache(None)
def cat(kind,face='ask',tip=0,wear=None):
    """tip: how far the pointing paw is below (+) or above (-) its middle; None: both paws rest."""
    C,line,belly,eye,stripes=FUR[kind]; p=pic(100,128,line); X,Y=D.XX,D.YY; x0,y0=HX,HY; hap=face=='happy'; sad=face in('sad','wet')
    sh=lambda cx,cy,a=.75,k=.020:ramp(C,a-k*(X-cx)-k*1.1*(Y-cy))
    t=tube([(x0-15,y0+48),(x0-25,y0+44),(x0-29,y0+34),(x0-25,y0+26)],4); p.put(t,sh(x0-22,y0+36,.5))
    b=ell(x0,y0+42,19,25)|((np.abs(X-x0)<19)&(Y>y0+42)); p.edge(b); p.put(b,sh(x0-3,y0+34)); p.on(ell(x0+1,y0+46,11.5,18)|((np.abs(X-x0-1)<11.5)&(Y>y0+46)),belly)
    if tip is not None:                                     # a short, chubby paw, straight out to the line
        a=[(x0+12,y0+30),(x0+20,y0+30+tip*.45),(x0+27,y0+30+tip)]; m=tube(a,5.4); p.edge(m); p.put(m,ramp(C,.8-.05*(Y-(y0+30+tip*.6)))); q=ell(x0+28,y0+30+tip,5.6,5.6); p.put(q,ramp([C[1],belly,belly],.75-.05*(Y-(y0+30+tip))))
        m=tube([(x0+31,y0+30+tip),(x0+34,y0+30+tip)],2.1); p.edge(m); p.put(m,belly)
    rest=(-1,) if tip is not None else (-1,1)
    for s in rest:
        up=hap; a=[(x0+s*14,y0+30),(x0+s*(23 if up else 17),y0+(23 if up else 37))]; m=tube(a,5.2); p.edge(m); p.put(m,sh(x0+s*17,y0+31)); p.put(ell(a[1][0],a[1][1],4.6,4.6),belly)
    ear=5 if sad else 0
    for s in(-1,1):
        e=poly([(x0+s*6,y0-15),(x0+s*(21+ear*.8),y0-27+ear*1.8),(x0+s*25,y0-5)]); p.edge(e); p.put(e,sh(x0,y0-12)); p.on(poly([(x0+s*12,y0-15),(x0+s*(19.4+ear*.8),y0-22+ear*1.8),(x0+s*21.6,y0-9)]),'F59AB0')
    h=ell(x0,y0,26,20.5); p.edge(h); p.put(h,sh(x0-3,y0-2,.76,.014))
    if stripes:
        for q in(-7,0,7): p.on(tube([(x0+q,y0-20),(x0+q*.9,y0-(12 if q else 10))],1.7)&h,C[0])
        for s in(-1,1): p.on(tube([(x0+s*26,y0+1),(x0+s*21,y0+1.6)],1.1)&h,C[0])
    p.on(ell(x0,y0+9,9.5,6.8),belly); I='1E1626'
    for s in(-1,1): p.on(ell(x0+s*17.5,y0+7.5,3.6,2.2),'F7A0B2',.85)
    for s in(-1,1):
        ex=x0+s*11
        if hap: p.on(tube([(ex-3.6,y0+1.8),(ex-1.8,y0-1.4),(ex,y0-2.2),(ex+1.8,y0-1.4),(ex+3.6,y0+1.8)],1.),I)
        elif face=='wet': p.on(tube([(ex+s*3.4,y0-3.6),(ex-s*2.6,y0-.4),(ex+s*3.4,y0+2.6)],1.),I)
        else:
            p.on(ell(ex,y0-.5,4.1,5.4),I); p.on(ell(ex+.2,y0+2.4,2.7,1.9),eye); p.on(ell(ex-1.3,y0-3,1.5,1.6),'FFFFFF')
            if face=='sad':
                p.on(tube([(ex-s*4.5,y0-8.6),(ex+s*3.4,y0-6.6)],.9),line); m=tube([(ex+s*3,y0+5.5),(ex+s*3.4,y0+11)],1.6); p.on(m,'7CC8F6')
            if face=='look': p.on(ell(ex,y0-.5,4.1,5.4),I); p.on(ell(ex+1.6,y0+1.2,1.9,2.3),eye); p.on(ell(ex+1.4,y0-2.6,1.5,1.6),'FFFFFF')
    p.on(poly([(x0-2,y0+4.6),(x0+2,y0+4.6),(x0,y0+6.8)]),'E8687E')
    if hap: m=(ell(x0,y0+8.6,4,4.6)&(Y>y0+8.6)); p.on(m,'8A2A3E'); p.on(m&(Y>y0+11),'F58AA0')
    elif sad: p.on(tube([(x0-3,y0+12),(x0-1.4,y0+10.2),(x0+1.4,y0+10.2),(x0+3,y0+12)],.75),I)
    else: p.on(tube([(x0-3.8,y0+8.6),(x0-2,y0+10.2),(x0,y0+8.2),(x0+2,y0+10.2),(x0+3.8,y0+8.6)],.7),I)
    im=p.done()
    if wear:
        f,at,z={'witch':(G.witch_hat,(-1,-27),2),'pumpkin':(G.pumpkin_cap,(0,-22),2),'bow':(G.bow,(0,22),1.7)}[wear]
        q=big(f); im.alpha_composite(q,(max(0,int(x0+at[0]-q.width/2)),max(0,int(y0+at[1]-q.height/2)+(3 if sad and wear!='bow' else 0))))
    return im
@functools.lru_cache(None)
def big(f):
    """The guests' hats of Ghost Light, drawn afresh at a bigger size instead of blown up pixels."""
    z={G.witch_hat:1.55,G.pumpkin_cap:1.6,G.bow:1.55}[f]; old=D.Pic.done; D.Pic.done=lambda s,scale=1.:old(s,z)
    try: return f()
    finally: D.Pic.done=old
# --- glasses: 64 x 76, the foot's middle at (32, 72); y in glass pixels
SHAPES={'tall':dict(y0=14,ks=[(14,15.5),(40,14.6),(73,12.4)]),'mug':dict(y0=16,ks=[(16,16.5),(40,16.8),(73,16)]),'round':dict(y0=14,ks=[(14,13.5),(26,16.4),(44,18),(60,16.6),(73,12)])}
def brim(shape): return SHAPES[shape]['y0']+2.5
FLOOR=68.
@functools.lru_cache(None)
def glass(shape,col,level):
    """level: the row of the surface; None is an empty glass."""
    D.CX,D.FY=32,72; q=SHAPES[shape]; p=pic(64,76,'3A5474')
    if shape=='mug':
        m=(ell(50,43,10.5,14.5)&~ell(50,43,5.8,9.6))&(D.XX>46); p.put(m,ramp(D.GLASS,.75-.03*(D.XX-50)-.012*(D.YY-43)))
    liq,top,_=SODA[col] if col else (['A6C8E2','C2DDEE','D6EAF6','E6F4FB'],'E6F4FB','')
    empty=level is None or level>=FLOOR-1; lv=FLOOR-1 if empty else level
    if empty: liq,top=['A6C8E2','C2DDEE','D6EAF6','E6F4FB'],'E6F4FB'
    D.glass(p,q['y0'],73,q['ks'],liq,top,lv-q['y0'],wall=1.6,base=2.6,shine=(.14,.60))
    if not empty:
        for i,(a,b) in enumerate(((-5,9),(4,5),(8,16),(-1,20),(-8,27),(5,31),(-3,39),(9,42))):
            y=68-b
            if y>level+7 and y<66: p.on(ell(32+a,y,.95,.95),'FFFFFF',.55)
    D.finish(p); D.CX,D.FY=28,60; return p.done()
# --- the dispenser: 60 x 184; tier i at TIER[i]; its spouts stick out to the left (drawn apart, see tap)
TIER=(24,60,96)
def icon(p,kind,x,y,r):
    if kind=='blue': p.on(ell(x,y,r,r)&~ell(x-r*.5,y-r*.35,r*.86,r*.86),'FFF0A8')
    if kind=='gold': p.on(ell(x,y+r*.25,r*.68,r*.70)|poly([(x,y-r*1.05),(x+r*.58,y+r*.05),(x-r*.58,y+r*.05)]),'FFFBE0'); p.on(ell(x-r*.22,y+r*.4,r*.18,r*.24),'E89A20')
    if kind=='green':
        p.on(ell(x,y,r,r),'F4FFD8'); p.on(ell(x,y,r*.80,r*.80),'6CC24A'); a=np.arctan2(D.YY-y,D.XX-x)
        for t in range(3): p.on(ell(x,y,r*.80,r*.80)&(np.abs(np.sin(a-t*math.pi/3-.3))*np.hypot(D.XX-x,D.YY-y)<r*.11),'F4FFD8')
NAVY=['1E2A56','2C3E74','405698','6076B4']; GOLD=['8A5A1E','C98E2E','F0C04C','FFE99A']; WOOD=['5A3220','824C2C','AA6C40','CF925A']
@functools.lru_cache(None)
def dispenser():
    p=pic(60,184,'1A1430'); X,Y=D.XX,D.YY
    top=ell(30,12,25,10)&(Y<13); p.put(top,ramp(GOLD,.8-.012*(X-10)-.05*(Y-4)))
    b=(X>5)&(X<57)&(Y>12)&(Y<182); p.put(b,ramp(NAVY,.82-.016*(X-5)))
    for y0,y1 in((11,15.5),(116,120.5),(176,182)): m=(X>3)&(X<59)&(Y>y0)&(Y<y1); p.edge(m); p.put(m,ramp(GOLD,.85-.010*(X-3)-.08*(Y-y0)))
    for x in(8.2,53.8): p.on((np.abs(X-x)<.7)&(Y>19)&(Y<113),'E0AE44',.9)
    for i,k in enumerate(ORDER):
        y=TIER[i]+14-7+4; liq,_,ln=SODA[k]
        m=ell(32,y,15.4,14.6); p.edge(m); p.put(m,ramp(GOLD,.62-.030*(X-32)-.035*(Y-y))); m=ell(32,y,12.4,11.7); p.edge(m,ln); p.put(m,ramp(liq,.62-.022*(X-32)-.036*(Y-y)))
        for a,c in((-6,6),(5,7.4),(8,1),(-3,9)): p.on(ell(32+a,y+c,.9,.9),'FFFFFF',.6)
        icon(p,k,32,y,6.4); p.on(ell(26,y-6.6,3,1.5),'FFFFFF',.85)
    m=(X>12)&(X<50)&(Y>127)&(Y<169); p.on(D.grow(m,1),'C98E2E'); p.on(m,ramp(NAVY,.45-.012*(X-12)))
    icon(p,'blue',31,148,12); 
    return p.done()
@functools.lru_cache(None)
def tap(k,down):
    """A brass pipe with a drooping spout, and the diamond shaped handle from kiki's sketch. 60 x 34, spout at (6, 26)."""
    reach={'blue':0,'gold':8,'green':16}[k]; p=pic(64,36,'3A2210'); X,Y=D.XX,D.YY; sx=6+reach
    m=tube([(47,14),(sx+5,14),(sx+1,16),(sx,20),(sx,25)],2.5); p.put(m,ramp(GOLD,.8-.10*(Y-14)*(X>sx+4)-.09*(X-sx)*(X<=sx+4))); m=(np.abs(X-sx)<3.8)&(np.abs(Y-25)<1.5); p.edge(m); p.put(m,ramp(GOLD,.7-.08*(X-sx)))
    liq,_,ln=SODA[k]; cx,cy=40,14+(2.5 if down else 0); a,b=14.5,(9.4 if down else 11); d=np.abs(X-cx)/a+np.abs(Y-cy)/b
    m=d<1; p.edge(m,ln,1.1); p.put(m,ramp(liq,.72-.018*(X-cx)-.045*(Y-cy)-(0 if not down else .12))); p.on((d<1)&(d>.80),ramp(liq,.95-.02*(X-cx)-.09*(Y-cy)))
    icon(p,k,cx,cy,4.6); return p.done()
# --- the pub
def bottle(d,x,y,h,c,w=6):
    c=rgb(c); f=lambda k:tuple(int(v) for v in np.clip(c*k,0,255)); L_=(28,18,24); n=max(4,h//3)
    d.rectangle((x-1,y-h+n,x+w,y),fill=L_); d.rectangle((x+w//2-2,y-h-2,x+w//2+1,y-h+n),fill=L_); d.rectangle((x,y-h+n+1,x+w-1,y-1),fill=f(1)); d.rectangle((x+w//2-1,y-h,x+w//2,y-h+n+1),fill=f(1))
    d.line((x,y-h+n+2,x,y-2),fill=f(1.45)); d.line((x+w-1,y-h+n+1,x+w-1,y-1),fill=f(.66)); d.rectangle((x+w//2-1,y-h-1,x+w//2,y-h),fill=(214,170,96)); m=y-(h-n)//2; d.rectangle((x+1,m-2,x+w-2,m+1),fill=(246,232,200))
@functools.lru_cache(None)
def pub():
    s=R.Room('2F4A60','355469',11); d=s.d
    s.window(38,98,54,104,True,(74,122,10),['6A2432','A83C4C','8A2E40'])
    x0,x1=104,160                                           # shelves of soda bottles and mugs
    s.box(x0-4,92,x1+4,98,R.WOOD,4); s.box(x0-2,98,x1+2,196,R.WOOD,2); d.rectangle((x0+2,100,x1-2,193),fill='#2A1814'); r=__import__('random').Random(5)
    for j,y in enumerate((128,160,192)):
        s.box(x0,y,x1,y+4,R.WOOD,3); x=x0+4
        while x<x1-8:
            if j==1 and x>x0+24: 
                d.rectangle((x-1,y-10,x+7,y-1),fill='#24140F'); d.rectangle((x,y-9,x+6,y-1),fill='#BFDDEE'); d.line((x+1,y-8,x+1,y-2),fill='#FFFFFF'); d.rectangle((x+8,y-8,x+10,y-3),outline='#9CC4DC'); x+=13; continue
            bottle(d,x,y-1,r.choice((17,20,23)),r.choice(('2F7FD6','F2AE2A','5DB848','C8465A','8A5AC8'))); x+=8
    # lamps under the beam
    for x in(98,):
        d.line((x,78,x,92),fill='#24140F',width=2)
    a=np.asarray(s.im).astype(float)[40:360,30:210]; yy,xx=np.mgrid[0:H,0:W]
    k=np.zeros((H,W))
    for lx,ly,rr in((68,66,130),(150,60,120)): k=np.maximum(k,np.clip(1-np.hypot(xx-lx,(yy-ly)*.9)/rr,0,1))
    bay=(xx%2*.5+(yy%2)*.75)%1; k=np.floor(k*9+bay*.7)/9
    a=a*(np.array([.50,.50,.66])+k[...,None]*np.array([.62,.46,.18])); im=Image.fromarray(np.clip(a,0,255).astype('uint8')).convert('RGBA')
    p=pic(26,22,'24140F'); m=poly([(9,3),(17,3),(24,14),(2,14)]); p.put(m,ramp(['1E5A5E','2F7E80','54A8A2','8AD0C4'],.7-.04*(D.XX-10))); m=ell(13,15,6.4,4.6)&(D.YY>13.4); p.put(m,'FFF3B8'); im.alpha_composite(p.done(),(55,46)); return im
@functools.lru_cache(None)
def counter():
    """The bar: a lit wooden top and a midnight blue front with gold lines. 180 x 86, for y = TABLE on."""
    h=H-TABLE; im=Image.new('RGBA',(W,h)); d=ImageDraw.Draw(im); r=__import__('random').Random(3); hx=lambda c:tuple(int(v) for v in rgb(c))+(255,)
    d.rectangle((0,0,W,h),fill=hx('22141A')); d.rectangle((0,1,W,20),fill=hx('B87646'))
    for y,c in((1,'E8B47A'),(2,'D0945C'),(7,'A5673C'),(13,'A5673C'),(19,'D89C62'),(20,'8A5230')): d.line((0,y,W,y),fill=hx(c))
    for _ in range(34): x,y=r.randrange(-10,W),r.choice((4,5,9,10,11,15,16,17)); d.line((x,y,x+r.randrange(6,24),y),fill=hx(r.choice(('C4844F','AC6C40'))))
    d.rectangle((0,22,W,27),fill=hx('F0C04C')); d.line((0,22,W,22),fill=hx('FFE99A')); d.line((0,27,W,27),fill=hx('8A5A1E')); d.line((0,28,W,28),fill=hx('1A1430'))
    d.rectangle((0,29,W,h),fill=hx('2C3E74'))
    for x in range(0,W,6): d.line((x,29,x,h),fill=hx('263666'))
    for x in(4,64,124):
        d.rectangle((x,35,x+52,h-9),fill=hx('1A1430')); d.rectangle((x+1,36,x+51,h-10),fill=hx('C98E2E')); d.rectangle((x+2,37,x+50,h-11),fill=hx('1A1430')); d.rectangle((x+3,38,x+49,h-12),fill=hx('34487F')); d.line((x+3,38,x+49,38),fill=hx('1E2A56')); d.line((x+3,38,x+3,h-12),fill=hx('1E2A56')); d.line((x+3,h-12,x+49,h-12),fill=hx('5068A8'))
    p=pic(30,30,'34487F'); p.put(ell(15,15,13,13),'34487F'); icon(p,'blue',16,15,10); q=p.done()
    for x in(15,75,135): im.alpha_composite(q,(x,43))
    d.rectangle((0,h-6,W,h),fill=hx('C98E2E')); d.line((0,h-6,W,h-6),fill=hx('FFE99A')); d.line((0,h-7,W,h-7),fill=hx('1A1430'))
    # drip tray under the taps
    p=pic(64,16,'2A1A10'); m=ell(32,8,30,6.6); p.put(m,ramp(GOLD,.8-.012*(D.XX-20)-.05*(D.YY-6))); m=ell(32,7.4,26.6,5); p.edge(m); p.put(m,'5A4A52'); 
    for x in range(8,60,4): p.on((np.abs(D.XX-x)<.6)&ell(32,7.4,26.6,5),'8E8492')
    im.alpha_composite(p.done(),(74,3))
    p=pic(30,18,'3A2016'); m=ell(15,8,13,4.6)|((np.abs(D.XX-15)<13*np.sqrt(np.clip(1-((D.YY-8)/8)**2,0,1)))&(D.YY>8)); p.put(m,ramp(['7A3A4A','A84E60','D07484','F0A4AC'],.8-.03*(D.XX-10)-.05*(D.YY-6)))   # a bowl of fish crackers
    for x,y in((8,7),(14,5.6),(20,7),(11,9),(17,9.4)):
        m=ell(x,y,3,1.8)|poly([(x+2,y),(x+5,y-2),(x+5,y+2)]); p.edge(m,'8A4A14'); p.put(m,'FFC458')
    im.alpha_composite(p.done(),(2,1)); return im
@functools.lru_cache(None)
def bubble(k=None,w=62,h=50):
    """What the cat wants: a glass of that drink and its sign. The tail points down."""
    im=Image.new('RGBA',(w,h+9)); p=pic(w,h+9,'2A2440'); b=ell(w/2,h/2,w/2-2,h/2-2)|poly([(w/2-7,h-8),(w/2+5,h-8),(w/2+1,h+6)]); p.put(b,ramp(['D8E0F0','FFFFFF'],1.35-(D.YY)/h)); im=p.done()
    if k:
        p=pic(36,42,'3A5474'); D.CX,D.FY=18,39; D.glass(p,6,40,[(6,11),(40,8.6)],SODA[k][0],SODA[k][1],6,wall=1.2,base=1.8); icon(p,k,18,25,6.2); D.finish(p); D.CX,D.FY=28,60; im.alpha_composite(p.done(),((w-36)//2,3))
    return im
