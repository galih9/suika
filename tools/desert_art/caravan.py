# The art of Cat Caravan, the Desert Cat Empire's Snake. Run: python3 tools/desert_art/caravan.py
# Writes assets/desert/caravan_*.png:
#   field   240x400, x 30 to 210 is the middle 180 of the screen: sky, pyramids and the walled yard (8x12 squares of 20)
#   gate    64x66 a frame, 17 frames in one row: the door from closed to open; its foot is the last row
#   ruins   40x44 a frame: column, blocks, cactus, pots, fallen cat head (two squares wide); foot in the middle of row 41
#   finds   18x18 a frame: gold cat, ruby, jar, scarab, crown, sack; below them the small ones the camels carry
#   camels  34x36 a frame, foot at (17, 33): four steps and a sad one, to the side, down and up; a row for each rug
#   rider   20x22 a frame, the cat sits at (10, 20): side, down, up; below each other calm, happy, dizzy
#   menu    140x56, its square middle has to work alone
import os,sys,math,random,functools
import numpy as np
from PIL import Image,ImageDraw
REPO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','')
sys.path.insert(0,REPO+'tools/sip_art')
import drinks as D
from drinks import Pic,rgb,ramp,ell,poly,tube
W,H=180,390;CS=20;NX,NY=8,12;X0,Y0=10,102
L=lambda n:Image.open(REPO+'assets/'+n+'.png').convert('RGBA')
def pic(w,h,line='3A1F16'):D.size(w,h);return Pic(line)
flat=lambda v:v*np.ones(D.XX.shape)
ST=['A5764A','CFA162','EDCB8E','FBE6B8','FFF6DC']
TEAL=['177579','1FA39C','3CCFBE','8FF0DC'];GOLD=['A8641A','E89B25','FFCB3D','FFE98A','FFF8D0'];RED=['96293A','CF3F42','F2604F','FF9B86']
CAM=['B8773A','E0A254','F5CB86','FDE6B4','FFF4D8']
RUGS=[['8E1F3A','D8304C','FF6A7C'],['176E74','22A59B','5CDCCB'],['4B2C8C','7B50C8','B08CF0'],['1F4C9E','3A7BE0','86B4FF'],['B0501A','F2803A','FFB47A'],['A82C74','E8559E','FF9CCB']]
def treasure(k,s=1.):
    """six things to find, 18x18, foot at y=17"""
    p=pic(18,18,'5A2A10');X,Y=D.XX,D.YY
    if k==0:                                                   # a sitting gold cat
        g=lambda:ramp(GOLD,.95-.045*(X-4)-.035*(Y-3))
        p.put(tube([(12.5,15),(15.4,13.5),(14.8,10.5)],1.),g());m=ell(9,12.8,4.6,4.4)&(Y<16.8);p.put(m,g())
        for a in(-1,1):p.put(poly([(9+a*4.6,1.2),(9+a*4.9,6),(9+a*.8,3.6)]),g())
        m=ell(9,6.6,4.9,3.9);p.edge(m,'A8641A',.6);p.put(m,g());p.on((abs(Y-11)<.9)&ell(9,11,4.2,3),'22A59B')
        for x in(7,11):p.on(ell(x,6.6,.75,1.1),'3A2230')
        p.on(ell(9,8.3,.7,.5),'C8503C')
    if k==1:                                                   # a ruby
        q=[(4.6,4),(13.4,4),(16.6,8),(9,16.6),(1.4,8)];p.put(poly(q),'E0305A')
        for f,c in(([(4.6,4),(6.4,8),(1.4,8)],'FF86A0'),([(4.6,4),(13.4,4),(11.6,8),(6.4,8)],'FFC2D0'),([(13.4,4),(16.6,8),(11.6,8)],'F4557C'),([(1.4,8),(6.4,8),(9,16.6)],'F4557C'),([(11.6,8),(16.6,8),(9,16.6)],'A8184A')):p.put(poly(f),c)
        p.on(ell(6.6,5.6,1.2,.6),'FFFFFF')
    if k==2:                                                   # a painted jar
        for a in(-1,1):p.put(tube([(9+a*2,4.5),(9+a*5,5.2),(9+a*4.2,8.4)],.8),'B4552C')
        m=ell(9,10.6,5.2,5)|((abs(X-9)<2.6)&(Y>2.4)&(Y<8))|((abs(X-9)<2.6)&(Y>13)&(Y<16.8));p.put(m,ramp(['8E3A20','C8643A','EE9460','FFC49A'],.85-.085*(X-5)));p.on((abs(Y-10)<1.7),ramp(TEAL,.9-.07*(X-4)));p.on((abs(Y-10)<.6)&((X*.5)%1<.5),'FFF3D0');p.on((abs(Y-3)<.8),'FFD8AE')
    if k==3:                                                   # a scarab
        for a in(-1,1):
            for y in(7,11,14):p.put(tube([(9+a*4,y),(9+a*7,y-1.6 if y<9 else y+1)],.7),'E89B25')
        p.ball(9,5.4,3.6,GOLD,ry=2.8,shine=False);m=ell(9,11,5.2,5.4);p.edge(m);p.put(m,ramp(TEAL,.95-.06*(X-4)-.05*(Y-6)));p.on((abs(X-9)<.5)&(Y>8),'0F5A60');p.on((abs(Y-7.6)<.6)&m,'FFCB3D');p.on(ell(6.4,9.6,1,1.4),'E8FFFA')
    if k==4:                                                   # a crown
        m=poly([(2.4,5),(5.8,9),(9,2.6),(12.2,9),(15.6,5),(14.4,15.6),(3.6,15.6)]);p.put(m,ramp(GOLD,.95-.05*(X-3)));p.on((Y>12.2)&(Y<14.6),ramp(GOLD,.35+0*X))
        for x,c in((5.8,'E0305A'),(9,'22A59B'),(12.2,'E0305A')):p.on(ell(x,13.3,1,1),c)
        for x,y in((2.6,4.6),(9,2.6),(15.4,4.6)):p.put(ell(x,y,1.3,1.3),'FF6A8A')
    if k==5:                                                   # a sack of coins
        for x,y in((4,14.6),(14,14.8),(12,15.6)):p.put(ell(x,y,2.4,1.7),'FFCB3D');p.on(ell(x-.4,y-.4,1.2,.7),'FFF3A6')
        m=ell(9,11.4,5.4,5.2);p.edge(m);p.put(m,ramp(['7A4422','B47440','DDA468','F6CC98'],.9-.07*(X-4)));p.put(poly([(6,3),(12,3),(10.8,7),(7.2,7)]),'DDA468');p.put(tube([(6.6,6.6),(11.4,6.6)],.8),'D8304C');p.on(ell(9,11.6,2.2,2.2),'FFCB3D');p.on(ell(9,11.6,1,1.2),'E89B25')
    return p.done(s)
treasure=functools.lru_cache(None)(treasure)
LEG=(0,1.7,0,-1.7)
@functools.lru_cache(None)
def camel(view,f,rug,sad=0):
    """34x36, foot at (17,33). view r side, d towards us, u away. Its load goes on at LOAD[view]"""
    p=pic(34,36,'4A2716');X,Y=D.XX,D.YY;R=RUGS[rug%6];g=lambda o=0.:ramp(CAM,.86-.022*(X-12)-.022*(Y-12)+o);sw=LEG[f%4]
    def rugon(m):
        p.edge(m,None,.6);p.put(m,ramp(R,.8-.05*(Y-12)));p.on(m&(abs(Y-19.3)<.7),'FFE08A');p.on(m&(Y>21.2)&((X*.5)%1<.5),'FFE08A')
    if view=='r':
        for x,s in((12.5,-sw),(20.5,sw)):p.put(tube([(x,24),(x+s,32)],1.35),CAM[0]);
        p.put(tube([(9.8,20),(7.6,22),(7.8,25)],.6),CAM[1]);p.on(ell(7.8,25.4,1.1,1.3),'7A4422')
        for x,s in((10.8,sw),(19,-sw)):
            m=tube([(x,23),(x+s,31.6)],1.6);p.edge(m,None,.5);p.put(m,g(.05));p.on(m&(Y>31),'7A4422')
        m=ell(15,21.6,7,4.4)|ell(14.6,16.8,4.6,5);p.put(m,g())
        m=tube([(20,21.4),(23.4,18.6),(24,12.6)],2.2);p.put(m,g());m=ell(25,11.4,3.5,3.1)|ell(28,12.8,2.7,2.2);p.edge(m&(X<24),None,.3);p.put(m,g(.10))
        p.on(ell(28.8,13,1.9,1.7),'FFE6B8',.7);p.put(poly([(21.8,6.6),(24.6,8.6),(22.6,10.2)]),CAM[1]);p.on(ell(23.6,8.2,1.6,.9),'9C6230',.7)
        rugon(poly([(10.4,13),(18.8,13),(20.2,23.4),(9,23.4)])&(ell(15,21.6,7,4.6)|ell(14.6,16.8,4.6,5)))
        p.on(tube([(21.6,15.4),(25.8,16)],.8),R[1]);p.on(ell(24.6,16.9,1,1),'FFCB3D')
        im=p.done();d=ImageDraw.Draw(im);ink=(46,22,30,255)
        if sad:d.line((24,11,26,11),fill=ink)
        else:d.rectangle((25,10,25,11),fill=ink);d.point((26,10),fill=(255,255,255,255));d.point((25,9),fill=ink)
        d.point((30,12),fill=ink);d.point((28,14),fill=(156,98,48,255));im.putpixel((26,13),(255,150,130,255));return im
    if view=='d':
        for a in(-1,1):
            y=abs(sw)*(1 if sw*a>0 else 0);m=tube([(17+a*3.4,23),(17+a*3.4,31.8-y)],1.7);p.put(m,g(-.05));p.on(m&(Y>31-y),'7A4422')
        p.put(ell(17,16.6,5,5),g(-.1));m=ell(17,21,6.2,5.2);p.put(m,g());rugon(m&(abs(X-17)>3.4)|ell(17,16.6,5,5)&(Y<18))
        m=tube([(17,22),(17,14)],2.4);p.edge(m,None,.6);p.put(m,g(.05));p.on((abs(Y-20.4)<.8)&m,R[1]);p.on(ell(17,21.6,1.1,1.1),'FFCB3D')
        for a in(-1,1):p.put(tube([(17+a*3,10.6),(17+a*5.4,9.4)],1.),CAM[1])
        m=ell(17,12.2,3.9,3.9)|ell(17,15.4,3.3,2.7);p.edge(m,None,.6);p.put(m,g(.12));p.on(ell(17,15.8,2.7,2),'FFE6B8',.8);p.on(ell(17,9.2,2.2,1),'9C6230',.7)
        im=p.done();d=ImageDraw.Draw(im);ink=(46,22,30,255)
        for x in(14,19):
            if sad:d.line((x,12,x+1,12),fill=ink)
            else:d.rectangle((x,11,x,12),fill=ink);d.rectangle((x+1,11,x+1,12),fill=ink);d.point((x,11),fill=(255,255,255,255))
        d.point([(15,15),(18,15),(16,17),(17,17)],fill=(122,68,34,255));return im
    p.put(tube([(17,18),(17,11)],2.),g(-.1));p.put(ell(17,10,3.6,3.3),g())   # away: the head beyond the hump
    for a in(-1,1):p.put(tube([(17+a*2.8,8.4),(17+a*5.2,7.2)],1.),CAM[1])
    for a in(-1,1):
        y=abs(sw)*(1 if sw*a>0 else 0);m=tube([(17+a*3.4,23),(17+a*3.4,31.8-y)],1.7);p.put(m,g(-.1));p.on(m&(Y>31-y),'7A4422')
    m=ell(17,21.6,6.3,5.4)|ell(17,16.6,5,5);p.edge(m,None,.6);p.put(m,g());rugon(m&(Y<23)&((Y<17.6)|(abs(X-17)>2.4)))
    p.put(tube([(17,20),(17.4+sw*.4,25.4)],.7),CAM[0]);p.on(ell(17.4+sw*.4,26,1.1,1.4),'7A4422');return p.done()
LOAD=dict(r=(15,14),d=(17,9),u=(17,14))
FUR=['B4581A','E07A26','F89A40','FFBE72'];CR='FFF0DC'
FUR=['B4581A','E07A26','F89A40','FFBE72'];CR='FFF0DC'
@functools.lru_cache(None)
def rider(view,mood=0):
    """the small cat on the front camel: 20x22, it sits at (10,20). mood 1 happy, 2 dizzy"""
    p=pic(20,22,'3A1C14');X,Y=D.XX,D.YY;g=lambda o=0.:ramp(FUR,.95-.03*(X-5)-.03*(Y-6)+o);r=view=='r';b=view=='u';hx=10.4 if r else 10
    if r:p.put(tube([(7,18.4),(3.8,18),(3.2,15)],1.),g(-.1))
    if not r and not b:p.put(tube([(12.6,18.6),(15.6,17.6),(15.8,15)],1.),g(-.1))
    m=ell(10,17,3.6,3.6)&(Y<20.4);p.put(m,g(-.05))
    if not b:p.on(ell(12 if r else 10,17.6,1.6,2.2),CR)
    for a in(-1,1):p.put(poly([(hx+a*5.2,4.4),(hx+a*5.2,10),(hx+a*1.6,8)]),g());p.on(poly([(hx+a*4.7,6.2),(hx+a*4.7,8.8),(hx+a*3.2,8)]),FUR[2] if b else 'FF9FA8')
    m=ell(hx,11,5.2,4.1);p.edge(m,None,.4);p.put(m,g())
    if not b:p.on(ell(hx+(3 if r else 0),12.9,2.3,1.5),CR)
    else:
        for q in(-1.6,1.6):p.on((abs(X-hx-q)<.5)&(Y<11)&(Y>8)&m,'B4581A')
    p.put(tube([(7.4,15.2),(10,15.9),(12.8,15.2)],.85),'E04848')
    if r:p.put(poly([(7.6,14.8),(3.8,14.6),(4.4,16.8),(7.8,16.2)]),'CF3F42')
    if b:p.put(tube([(10,18.6),(12.6,19),(14.4,16.4)],1.),g(-.1))
    m=poly([(hx-1.5,3.6),(hx+1.5,3.6),(hx+2,7.4),(hx-2,7.4)]);p.edge(m,None,.4);p.put(m,ramp(RED,.8-.12*(X-hx+2)));p.put(tube([(hx,3.4),(hx+1.7,4.4),(hx+1.7,6)],.4),'FFCB3D')
    im=p.done();d=ImageDraw.Draw(im);ink=(46,22,30,255)
    if b:return im
    ex=(10,13) if r else (7,12)
    for x in ex:
        if mood==1:d.point([(x-1,11),(x,10),(x+1,11)],fill=ink)
        elif mood==2:d.line((x-1,10,x+1,10),fill=ink);d.line((x,9,x,11),fill=ink)
        else:d.rectangle((x,10,x,11),fill=ink)
    n=14 if r else 10;d.point((n,12),fill=(240,110,120,255));d.point((n-1,13) if r else (n-1,13),fill=ink)
    if not r:d.point((n,13),fill=ink)
    return im
# ------------------------------------------------------------------ ruins; the foot of each is the bottom middle of its cells
@functools.lru_cache(None)
def ruin(k):
    X=Y=None;p=pic(40,44,'5E3A20');X,Y=D.XX,D.YY;s=lambda o=0.:ramp(ST,.9-.045*(X-12)+o)
    if k=='column':
        p.put((abs(X-20)<8)&(Y>36)&(Y<42),s());p.on((Y>39.4),'CFA162',.7);m=(abs(X-20)<5.8)&(Y<37)&(Y>14+2.2*np.sin(X*.75+1)+.7*np.sin(X*2.1));p.edge(m);p.put(m,s());p.on(m&(((X-14.2)/2.3)%1<.24),'CFA162',.8);p.on(m&(abs(Y-31)<1.6),ramp(TEAL,.9-.07*(X-14)));p.on(m&(abs(Y-34)<.8),'F2604F');p.on(tube([(17,18),(18.6,22),(17.4,26)],.4),'A5764A')
    if k=='blocks':
        for x0,x1,y0,y1 in((11.5,28.6,30,42),(14,25,20,30)):
            m=(X>x0)&(X<x1)&(Y>y0)&(Y<y1);p.edge(m);p.put(m,s(-.12));p.on(m&(Y<y0+3.4),'FFF6DC');p.on(m&(Y>y1-1),'CFA162')
        p.on((abs(X-20)<.4)&(Y>33.4),'A5764A');p.on((abs(Y-25.8)<1.2)&(X>14)&(X<25)&((X*.5)%1<.5),'3CCFBE');p.on(tube([(24,33.5),(25.6,36),(24.6,39)],.4),'A5764A')
    if k=='cactus':
        G=['1F6A34','38A044','62C64C','B4EE74'];g=lambda x,w:ramp(G,.85-.7*(X-x+w)/(2*w))
        p.put(ell(20,40.4,8,2),'D3A860')
        for x,y,a in((13,26,-1),(27.4,22,1)):p.put(tube([(20,y+8),(x,y+7),(x,y)],2.3),g(x,2.6))
        m=tube([(20,39),(20,15)],4.2);p.edge(m,None,.6);p.put(m,g(20,4.4))
        for x in(18,22):p.on((abs(X-x)<.45)&((Y*.28)%1<.5)&m,'E8FFC0')
        p.ball(20,10.6,2.4,['C82A70','FF6FA8','FFB8D4'],shine=False);p.on(ell(20,10.6,.8,.8),'FFE27A')
    if k=='pots':
        p.ball(20.6,33.6,7.2,['8E3A20','C8643A','EE9460','FFC49A'],ry=7.6,shine=False);m=(abs(X-20.6)<4)&(Y>22)&(Y<28);p.edge(m);p.put(m,ramp(['8E3A20','C8643A','EE9460','FFC49A'],.9-.09*(X-16)));p.on((Y<24)&m,'FFD8AE');p.on(ell(20.6,33.6,7.2,7.6)&(abs(Y-33)<1.8),'3CCFBE');p.on(ell(20.6,33.6,7.2,7.6)&(abs(Y-33)<.6),'FFF3D0')
        p.ball(14,37.6,4.2,['A5764A','EDCB8E','FFF6DC'],shine=False);p.on(ell(14,34.2,2,.9),'7A4422')
    if k=='head':                                             # an old stone cat's head, two cells wide
        for a in(-1,1):
            if a<0:p.put(poly([(20-16,12),(20-15,26),(20-4,19)]),s());p.on(poly([(6.4,15.6),(7,23),(12,20)]),'D9A48A')
            else:p.put(poly([(34,17),(36,26),(25,19),(29,18.4)]),s())
        m=ell(20,29,17,12.6)&(Y<41.6);p.edge(m);p.put(m,ramp(ST,1.02-.02*(X-6)-.028*(Y-16)))
        for q in(-4,0,4):p.on((abs(X-20-q)<.8)&(Y<22.5-abs(q)*.2)&(Y>17.5),'CFA162')
        for x in(12,28):p.on(tube([(x-3.4,28.4),(x,30.2),(x+3.4,28.4)],.7),'6E4526')
        p.on(poly([(18,32),(22,32),(20,34.2)]),'D9705E');p.on(tube([(16.4,36),(18.4,37),(20,35),(21.6,37),(23.6,36)],.45),'6E4526')
        for a in(-1,1):
            for y in(33,35.6):p.on(tube([(20+a*9,y),(20+a*14,y-.8+(y-33)*.7)],.35),'A5764A')
        p.on(tube([(27,17.6),(25.4,21),(27.4,24),(26,26)],.45),'A5764A')
    im=p.done();d=ImageDraw.Draw(im)
    if k!='cactus':                                           # sand blown against the foot
        a=np.array(im);r=random.Random(k)
        for x in range(40):
            for y in range(39+int(1.4*math.sin(x*.8)+.5),44):
                if a[y,x,3]:a[y,x]=(233,198,126,255) if y<42 else (211,168,96,255)
        im=Image.fromarray(a)
    return im
GX=100;WT=Y0-12                                                 # the gate's middle, the top of the back wall
def gate(op):
    """the city gate in the back wall: thick towers, a roof and a door that slides up. 64x58, foot at y=57"""
    p=pic(64,58,'5E3A20');X,Y=D.XX,D.YY;s=lambda o=0.:ramp(ST,.95-.012*X+o)
    m=(abs(X-32)<17)&(Y>14)&(Y<57);p.put(m,s(-.1));row=np.floor(Y/5);p.on(m&((Y%5<.5)|((X+3.5*(row%2))%7<.5)),'CFA162',.7)
    for a in(-1,1):
        x=32+a*19;m=(abs(X-x)<7.6-(57-Y)*.03)&(Y>10)&(Y<57);p.edge(m);p.put(m,s());p.on(m&((Y%6<.5)|((X+3*(np.floor(Y/6)%2))%6<.5)),'EDCB8E',.8);p.on(m&(abs(Y-17)<1.8)&((X*.4)%1<.5),'1FA39C');p.on(m&(abs(Y-17)<1.8)&((X*.4)%1>=.5),'FFCB3D');p.on(m&(abs(Y-20.4)<.8),'F2604F');p.on(m&(Y>53.4),'CF3F42')
        for x_,y_ in((-2.6,31.6),(0,30.4),(2.6,31.6)):p.on(ell(x+x_,y_,.9,1.2),'177579')
        p.on(ell(x,35,2.5,2),'177579');m=(abs(X-x)<9)&(Y>8)&(Y<11.6);p.edge(m);p.put(m,'FFF6DC');p.on(m&(Y>10.4),'EDCB8E')
    m=(abs(X-32)<12)&(Y>19)&(Y<25);p.edge(m);p.put(m,ramp(TEAL,.7-.02*X+.3));p.on(ell(32,22,2.4,2.4),'FFCB3D')
    for q in range(1,4):p.on(tube([(32-3-q*2,22),(32-2-q*2,21.4)],.6)|tube([(32+3+q*2,22),(32+2+q*2,21.4)],.6),'FFE98A')
    m=(abs(X-32)<10)&(Y>27)|ell(32,28,10,4);m&=Y<57;p.edge(m,'5E3A20',.9);p.on(m,'3A2230');p.on(m&(Y>50),ramp(['54323C','8A5A48','D3A860'],(Y-50)/7))
    y1=57-op*32;d=m&(Y<y1);p.on(d,ramp(['8E5630','B9773F','D9A066'],.8-.03*(X-22)));p.on(d&((X-22)%4<.6),'6E4022');p.on(d&(abs((y1-Y)%12-6)<1),'E89B25');p.on(d&(Y>y1-1.2),'5E3A20')
    im=p.done()
    for a in(-1,1):im.alpha_composite(treasure(0),(32+a*19-9,-7+0) if 0 else (32+a*19-9,0-0))if 0 else None
    return im
gate=functools.lru_cache(None)(gate)
FW,FH,OX=240,400,30
def field():
    """everything that stands still, but the gate"""
    yy,xx=np.mgrid[0:FH,0:FW];im=Image.fromarray(ramp(['FFE9B8','C8ECF4','86D2F4','5CB8EE'],1-yy/84).astype(np.uint8)).convert('RGBA')
    s=pic(FW,100,'CFEAF6')
    for x,y,r in((20,52,6),(30,48,9),(42,51,7),(146,46,7),(157,43,9),(168,47,6)):s.put(ell(x+OX,y,r,r*.6),ramp(['DDF2FA','FFFFFF'],.9-.08*(D.YY-y+4)))
    im.alpha_composite(s.done())
    p=pic(FW,100,'8A5A34');X,Y=D.XX,D.YY
    for cx,top,half in((48+OX,46,58),(146+OX,58,40)):
        m=poly([(cx,top),(cx-half,96),(cx+half,96)]);l=X<cx+(Y-top)*.22;c=np.where(l[...,None],ramp(['EDB45A','F7C267','FFDD94'],.9-.01*(Y-top)),ramp(['985A2C','BF7B38','D38E44'],.8+0*X));c=np.where(((Y-top)%4<.8)[...,None],c*.86,c);cap=Y<top+9;c=np.where((cap&l)[...,None],rgb('FFE46A'),c);c=np.where((cap&~l)[...,None],rgb('F2AE2E'),c);p.edge(m);p.put(m,c)
    im.alpha_composite(p.done())
    p=pic(FW,100,'B98A48');X,Y=D.XX,D.YY
    p.put(Y>84+2.5*np.cos(X*math.tau/120)+1.2*np.cos(X*math.tau/40),ramp(['E3B878','F4D898','FBE7B4'],.9-.05*(Y-82)));im.alpha_composite(p.done())
    # the floor: soft squares in the yard, wind lines and pebbles everywhere
    a=np.array(im);cx=(xx-OX-X0)//CS;cyy=(yy-Y0)//CS;ck=(cx+cyy)%2==0;yard=(xx>=OX)&(xx<OX+W)&(yy<Y0+NY*CS+4)
    v=.55+np.where(yard,np.where(ck,.17,-.05),.09)+.05*np.sin(yy*.07+1.3*np.cos((xx-120)*math.tau/120));g=yy>=WT+10
    a[g,:3]=ramp(['DDB36C','EBC882','F6DD9F','FFEDC0'],v)[g];im=Image.fromarray(a);d=ImageDraw.Draw(im);r=random.Random(4)
    for i in range(66):
        x,y=r.randrange(3,228),r.randrange(Y0+4,FH-6);w=r.randrange(4,8);d.arc((x,y,x+w,y+4),190,350,fill=(214,172,104,255))
    for i in range(110):d.point((r.randrange(FW),r.randrange(Y0,FH)),fill=r.choice(((205,160,92,255),(255,246,214,255))))
    pal=L('merge/decor_palm');im.alpha_composite(pal,(OX-6,36));im.alpha_composite(pal.transpose(0),(OX+152,34))
    def wall(w,h,top,seed):
        p=pic(w,h,'5E3A20');X,Y=D.XX,D.YY;p.put(flat(1)>0,ramp(ST,.62+0*X));p.on(Y<top,'FFF6DC');p.on(abs(Y-top)<.4,'CFA162')
        row=np.floor((Y-top)/5);p.on((Y>top)&(((Y-top)%5<.5)|((X+5*(row%2)+seed)%10<.6)),'A5764A',.8);p.on((Y<top)&((X+seed)%10<.6),'EDCB8E');i=p.done();dd=ImageDraw.Draw(i);dd.rectangle((0,0,w-1,h-1),outline=(94,58,32,255));return i
    sh=Image.new('RGBA',im.size);ds=ImageDraw.Draw(sh);ds.rectangle((OX+8,WT+13,OX+W-9,WT+15),fill=(120,74,40,70));ds.rectangle((OX,Y0+NY*CS+15,OX+W,Y0+NY*CS+17),fill=(120,74,40,70));im.alpha_composite(sh)
    im.alpha_composite(wall(W,16,5,0),(OX,WT-3))
    side=pic(9,NY*CS+4,'5E3A20');X,Y=D.XX,D.YY;side.put(X>-1,'FFF1CC');side.on((Y%12)<.7,'CFA162');side.on(X>7.2,'EDCB8E');side=side.done();ds=ImageDraw.Draw(side);ds.line((8,0,8,300),fill=(94,58,32,255));ds.line((0,0,0,300),fill=(94,58,32,255))
    im.alpha_composite(side,(OX,Y0-1));im.alpha_composite(side.transpose(0),(OX+W-9,Y0-1))
    im.alpha_composite(wall(W,14,5,4),(OX,Y0+NY*CS+1));return im
def sheet(cols,rows,w,h,draw):
    im=Image.new('RGBA',(cols*w,rows*h))
    for r in range(rows):
        for c in range(cols):
            i=draw(c,r)
            if i:im.alpha_composite(i,(c*w+(w-i.width)//2,r*h+h-i.height))
    return im
def gates():
    im=Image.new('RGBA',(17*64,66))
    for f in range(17):
        im.alpha_composite(gate(f/16),(f*64,8))
        for x in(0,1):im.alpha_composite(treasure(0,.85),(f*64+5+x*38,2))
    return im
def camel_frame(c,r):
    v='rdu'[c//5];return camel(v,0,r,1) if c%5==4 else camel(v,c%5,r)
def menu(fi):
    im=Image.new('RGBA',(140,56));im.paste(fi.crop((50,46,190,102)),(0,0));im.paste(fi.crop((50,122,190,150)),(0,32))
    P=lambda i,x,y:im.alpha_composite(i,(max(0,x),max(0,y)),(max(0,-x),max(0,-y)))
    P(ruin('cactus'),-6,5);P(treasure(1),112,28)
    for n,(k,rug) in enumerate(((3,4),(4,5),(0,1),(None,0))):
        x=20+n*20;P(camel('r',n%4,rug),x-17+6,20)
        if k is None:P(rider('r',1),x-17+6+5,20+14-18)
        else:i=treasure(k,.72);P(i,x-17+6+15-i.width//2,20+14-i.height+1)
    return im
if __name__=='__main__':
    out=REPO+'assets/desert/caravan_';fi=field();fi.save(out+'field.png');gates().save(out+'gate.png')
    sheet(5,1,40,44,lambda c,r:ruin(('column','blocks','cactus','pots','head')[c])).save(out+'ruins.png')
    sheet(6,2,18,18,lambda c,r:treasure(c,.72 if r else 1.)).save(out+'finds.png')
    sheet(15,6,34,36,camel_frame).save(out+'camels.png');sheet(3,3,20,22,lambda c,r:rider('rdu'[c],r)).save(out+'rider.png');menu(fi).save(out+'menu.png')
