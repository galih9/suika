# Art of Treasure Dig, the Desert Cat Empire's digging mini-game. make_sheets.py puts it together. Uses tools/sip_art/drinks.py:
# smooth shapes lit from the upper left, reduced to the pixel grid with a tinted outline.
import sys,math,random,functools,os
import numpy as np
from PIL import Image,ImageDraw
REPO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','')
sys.path.insert(0,REPO+'tools/sip_art')
import drinks as D
from drinks import rgb,ramp,ell,poly,tube
W,H=240,400                           # the field; the game's own 180 px are its middle
OX=30
C=23;NX,NY=7,8;BX,BY=10,137          # the dig: squares of 23 px, 7 x 8
L=lambda n:Image.open(REPO+'assets/'+n+'.png').convert('RGBA')
def pic(w,h,line='4A2516'):D.size(w,h);return D.Pic(line)
GOLD=['A85E12','E0951E','FFC93A','FFE67C','FFF9CE'];TEAL=['0F6A70','1F9C9C','45CFC4','A8F4E6'];LAP=['1E3A8C','2F5FCC','5A92F2','B4D4FF']
SAND=['C98E45','E0AC5E','F0C87E','FADD9E','FFEFC4'];STONE=['A87840','CFA264','E8C58A','F8E0B0','FFF3D2']
WO=['8E5229','B87A42','D79C5E','F0C48A']
# --- behind the dig
def scenery():
    yy,xx=np.mgrid[0:H,0:W];im=Image.fromarray(ramp(['FFF1CE','D4F0EA','9ADDF0','6CC4EE'],1-yy/112).astype(np.uint8)).convert('RGBA')
    p=pic(W,130,'F4E6C0')
    for x,y,r in((24,55,6),(34,50,9),(46,53,7),(142,48,6),(153,44,8),(164,48,6)):p.put(ell(x+OX,y,r,r*.6),ramp(['E6F4F0','FFFFFF'],.95-.08*(D.YY-y+r*.6)))
    im.alpha_composite(p.done())
    p=pic(W,150,'E2B878');X,Y=D.XX,D.YY
    m=Y>101+3*np.sin(X*.05+1);p.put(m,ramp(['E8BF82','F6D79C','FFE9BE'],.8-.03*(Y-101)));im.alpha_composite(p.done())
    p=pic(W,150,'8A5420');X,Y=D.XX,D.YY
    for cx,top,hw,by in((33+OX,58,36,104),(149+OX,66,30,104),(92+OX,41,52,106)):                  # pyramids: light left, dark right
        m=poly([(cx,top),(cx+hw,by),(cx-hw,by)]);p.edge(m)
        rid=cx+(Y-top)*.16;lt=X<rid
        c=np.where(lt[...,None],rgb('F8D794'),rgb('D39A54'));row=np.floor((Y-top)/4.2)
        p.put(m,c);p.on(m&((Y-top)%4.2<.7),'B87C3A',.55)
        p.on(m&((Y-top)%4.2>.7)&((Y-top)%4.2<1.5)&lt,'FFECC0',.8)
        p.on(m&(np.abs((X+row*4.7)%9.4)<.6),'B87C3A',.4)
        q=m&(Y<top+(by-top)*.2);p.on(q,np.where(lt[...,None],rgb('FFDC5A'),rgb('F0A026')));p.on(q&(np.abs(X-rid+1)<.6),'FFF9CE')
    im.alpha_composite(p.done())
    # the Great Cat, looking over the dig
    p=pic(W,150,'8A5A2C');X,Y=D.XX,D.YY;cx=140+OX;S=STONE
    m=ell(cx,107,21,15);p.edge(m);p.put(m,ramp(S,.62-.02*(X-cx)-.02*(Y-100)))
    for s in(-1,1):
        m=poly([(cx+s*4,80),(cx+s*12.5,67),(cx+s*15,84)]);p.edge(m);p.put(m,ramp(S,.7-.015*(X-cx)));p.on(poly([(cx+s*7.5,79),(cx+s*11.8,71.5),(cx+s*13,81)]),'EE9C84')
    m=ell(cx,88,16,12.4);p.edge(m);p.put(m,ramp(S,.86-.02*(X-cx+6)-.028*(Y-82)))
    for x in(-3.6,0,3.6):p.on(tube([(cx+x,77),(cx+x*.9,81.5)],.7),'CFA264')
    for s in(-1,1):
        p.on(ell(cx+s*7,88,3.9,4.1),'6E431C');p.on(ell(cx+s*7,88,3.1,3.4),ramp(TEAL,.95-.12*(Y-85)));p.on(ell(cx+s*7,88.2,1.,2.7),'14323C');p.on(ell(cx+s*7-1.1,86.6,.8,.8),'FFFFFF')
        p.on(tube([(cx+s*10.5,93),(cx+s*15,92.4)],.35),'A87840')
    p.on(poly([(cx-1.8,91.6),(cx+1.8,91.6),(cx,93.6)]),'E07A6A');p.on(tube([(cx-3,95.6),(cx-1.4,96.2),(cx,94.8),(cx+1.4,96.2),(cx+3,95.6)],.4),'8A5A2C')
    m=(np.abs(Y-101.4-.018*(X-cx)**2*-1)<1.9)&(np.abs(X-cx)<13);p.edge(m);p.put(m,ramp(TEAL,.7-.02*(X-cx)));m=ell(cx,104.6,2.7,2.7);p.edge(m);p.put(m,ramp(GOLD,.8-.12*(X-cx)))
    for s in(-1,1):
        m=ell(cx+s*10,117,6.4,5)|((np.abs(X-cx-s*10)<5.4)&(Y>108)&(Y<117));p.edge(m);p.put(m,ramp(S,.86-.03*(X-cx-s*10)-.02*(Y-110)))
        for x in(-2,2):p.on(tube([(cx+s*10+x,117.4),(cx+s*10+x,121)],.4),'A87840')
    im.alpha_composite(p.done())
    q=L('merge/decor_palm');im.alpha_composite(q,(-7+OX,58));q=q.transpose(Image.FLIP_LEFT_RIGHT);im.alpha_composite(q,(160+OX,64))
    # sand in front, all the way down
    p=pic(W,H,'D9A860');X,Y=D.XX,D.YY;top=117+2.2*np.sin(X*.06+.4);m=Y>top
    p.put(m,ramp(SAND,.80-.0011*(Y-117)+.055*np.sin(X*.05+Y*.16+1.5*np.sin(X*.03))-.0*(Y)));p.on(m&(Y<top+1.3),'FFF6D8')
    r=random.Random(5)
    for i in range(95):x,y=r.uniform(0,W),r.uniform(122,399);p.on(ell(x,y,.9,.55),r.choice(['D09A50','FFF6D8']))
    im.alpha_composite(p.done())
    return im
def frame():
    """the wooden edge round the dig, and the ground inside"""
    p=pic(W,H);X,Y=D.XX,D.YY;x0,y0,x1,y1=BX-5,BY-6,BX+C*NX+5,BY+C*NY+6
    m=(X>x0)&(X<x1)&(Y>y0)&(Y<y1);p.put(m,ramp(WO,.66+.07*np.sin(X*.5+2*np.sin(Y*.1))*(Y<BY)+.07*np.sin(Y*.5+2*np.sin(X*.1))));p.on(m&((Y<y0+1)|(X<x0+1)),WO[3])
    p.on((X>BX-1.2)&(X<BX+C*NX+1.2)&(Y>BY-1.2)&(Y<BY+C*NY+1.2),'4A2516')
    for x in(x0+2.5,x1-2.5):
        for y in(y0+3,y1-3):q=ell(x,y,1.5,1.5);p.on(q,'5A3018');p.on(ell(x-.4,y-.4,.7,.7),'F0C48A')
    im=p.done();sh=Image.new('RGBA',(W,H));ImageDraw.Draw(sh).rectangle((x0,y1,x1,y1+2),fill=(150,96,40,110));sh.alpha_composite(im)
    p=pic(C*NX,C*NY);X,Y=D.XX,D.YY;ch=(np.floor(X/C)+np.floor(Y/C))%2
    p.put(X>-1,ramp(['8C5A32','A06C3E','B27C4A','C08C58'],.5+.17*ch))
    r=random.Random(2)
    for i in range(150):x,y=r.uniform(0,C*NX),r.uniform(0,C*NY);p.on(ell(x,y,.8,.5),r.choice(['7E4F2A','CC9A64']))
    sh.alpha_composite(p.done(),(BX,BY));return sh
@functools.lru_cache(None)
def tile(v,shut=True):
    """one square of loose sand, 23 x 23 seen from above, and 5 px of its front"""
    p=pic(C,C+5,'9A6428');X,Y=D.XX,D.YY
    def rr(a,b,c,d,r):return np.hypot(np.maximum(np.maximum(a+r-X,X-(c-r)),0),np.maximum(np.maximum(b+r-Y,Y-(d-r)),0))<=r
    p.put(rr(1,1,C-1,C+4,4),ramp(['A86E30','C98E45'],.9-.18*(Y-C+2)));t=rr(1,1,C-1,C-.4,4)
    w=.60-.011*(Y-3)-.006*(X-3)+.07*np.sin(X*.22+Y*.62+v*1.7+.8*np.sin(X*.3+v));p.put(t,ramp(SAND,w+.08))
    p.on(t&~rr(2.1,2.3,C-.9,C,4),'FFF6D8');p.on(t&(Y>C-1.6),'E0AC5E')
    r=random.Random(v+3)
    for i in range(3):x,y=r.uniform(5,18),r.uniform(5,18);p.on(ell(x,y,.9,.6),r.choice(['CF9A50','FFF9E0']))
    return p.done()
# --- treasures: name, size in squares, points
KINDS={'mask':('Golden Cat Mask',(2,2),50),'vase':('Painted Vase',(1,2),20),'collar':('Royal Collar',(2,1),20),'ruby':('Ruby',(1,1),10),'scarab':('Lucky Scarab',(1,1),10)}
@functools.lru_cache(None)
def treasure(k,sc=1.):
    w,h=[n*C for n in KINDS[k][1]];p=pic(w,h,{'mask':'6E3A0C','vase':'5E2412','collar':'5A3410','ruby':'6A0E2C','scarab':'4A3208'}[k]);X,Y=D.XX,D.YY
    if k=='mask':
        cx=23
        m=poly([(7,17),(11,8),(35,8),(39,17),(42.5,38),(33,42),(13,42),(3.5,38)]);st=np.floor((Y-.14*np.abs(X-cx))/3.1)%2
        p.put(m,np.where(st[...,None]>0,ramp(GOLD,.72-.012*(X-cx)),ramp(LAP,.5-.012*(X-cx))))
        for s in(-1,1):
            e=poly([(cx+s*4.5,11),(cx+s*13,2.5),(cx+s*15.5,16)]);p.edge(e);p.put(e,ramp(GOLD,.75-.015*(X-cx)));p.on(poly([(cx+s*8.5,11),(cx+s*12.2,6),(cx+s*13.4,14)]),'2F5FCC')
        f=ell(cx,22,13.4,12.4);p.edge(f);p.put(f,ramp(GOLD,.80-.022*(X-cx+5)-.026*(Y-16)))
        b=f&(Y<14.4);p.on(b,ramp(LAP,.62-.02*(X-cx)));p.on(f&(np.abs(Y-14.6)<.6),'8A4E10')
        g=ell(cx,11.4,2.4,2.6);p.edge(g);p.put(g,ramp(['A8142E','E8384E','FF9CA0'],.8-.2*(X-cx)))
        for s in(-1,1):
            p.on(ell(cx+s*6,21.6,4.4,3.6),'2A1A3A');p.on(tube([(cx+s*9.5,21.4),(cx+s*13,20)],.8),'2A1A3A');p.on(ell(cx+s*6,21.6,3.2,2.7),ramp(TEAL,.95-.16*(Y-19)));p.on(ell(cx+s*6,21.8,1.,2.4),'14323C');p.on(ell(cx+s*6-1.2,20.6,.9,.8),'FFFFFF')
            for y in(27.4,29.6):p.on(tube([(cx+s*7,y),(cx+s*11.5,y-.6)],.4),'B8741A')
        p.on(poly([(cx-2,26),(cx+2,26),(cx,28.2)]),'D8506A');p.on(tube([(cx-3.4,30.6),(cx-1.6,31.2),(cx,29.4),(cx+1.6,31.2),(cx+3.4,30.6)],.5),'8A4E10')
        m=poly([(cx-10,35.4),(cx+10,35.4),(cx+8,40.6),(cx-8,40.6)]);p.edge(m);p.put(m,ramp(TEAL,.7-.02*(X-cx)))
        for x in(-6,0,6):p.on(ell(cx+x,38,1.6,1.6),'FFC93A')
        p.on(ell(cx-7,17,2.4,1.1),'FFFFFF',.85)
    if k=='vase':
        cx=11.5;w_=D.spline([(6,5),(9,3.6),(13,4.2),(21,8.6),(28,8.2),(37,4.4),(41,4.6)]);T=['A8401E','DA6A34','F49A5C','FFCB98']
        for s in(-1,1):m=tube([(cx+s*4,9.5),(cx+s*8.6,11),(cx+s*8,16.6)],1.1);p.edge(m);p.put(m,T[1])
        m=(np.abs(X-cx)<w_(Y))&(Y>5)&(Y<41);v=.72-.42*(X-cx)/9-.004*(Y-20);p.edge(m);p.put(m,ramp(T,v))
        for a,b,c in((15.6,18.2,TEAL),(30.6,33.2,TEAL),(5,7.4,GOLD),(38.6,41,GOLD)):p.on(m&(Y>a)&(Y<b),ramp(c,v))
        for y in(15.2,18.6,30.2,33.6):p.on(m&(np.abs(Y-y)<.45),'FFF1D0')
        p.on(ell(cx,26.2,2.6,2.1),'FFF1D0')                                    # a paw print
        for x,y in((-3.6,23.4),(-1.3,21.8),(1.3,21.8),(3.6,23.4)):p.on(ell(cx+x,y,1.05,1.2),'FFF1D0')
        p.on(ell(cx-5,22,.9,3)&m,'FFFFFF',.7)
    if k=='collar':
        cx,cy=23,-1.5;r=np.hypot((X-cx)/1.12,Y-cy);a=np.arctan2(Y-cy,(X-cx)/1.12)
        m=(r<18.6)&(r>8.6)&(Y>3.4);p.put(m,ramp(GOLD,.78-.012*(X-cx)))
        for r0,r1,c in((9.6,11.6,LAP),(12.6,14.6,['A8142E','E8384E','FF9CA0']),(15.4,17.8,TEAL)):
            q=m&(r>r0)&(r<r1);p.on(q,ramp(c,.72-.02*(X-cx)));p.on(q&(np.abs((a*r1/2.4)%1-.5)<.13),'FFE67C')
        for s in(-1,1):m=ell(cx+s*15.4,5,3.6,3.2);p.edge(m);p.put(m,ramp(GOLD,.8-.12*(X-cx-s*15.4)))
        m=ell(cx,17.4,3.3,3.3);p.edge(m);p.put(m,ramp(TEAL,.8-.14*(X-cx)));p.on(ell(cx-1.1,16.2,.9,.8),'FFFFFF')
    if k=='ruby':
        c=11.5;f=[([(3,9),(7,4.5),(8.5,10)],'FF8C9C'),([(7,4.5),(16,4.5),(14.5,10),(8.5,10)],'FFC2CA'),([(16,4.5),(20,9),(14.5,10)],'F4506C'),([(3,9),(8.5,10),(11.5,20)],'E8304E'),([(8.5,10),(14.5,10),(11.5,20)],'FF6A80'),([(14.5,10),(20,9),(11.5,20)],'B0183A')]
        for q,col in f:p.put(poly(q),col)
        p.on(tube([(8.5,10),(14.5,10)],.35),'FFE0E4');p.on(ell(8.6,7,1.2,.9),'FFFFFF')
    if k=='scarab':
        cx=11.5
        for s in(-1,1):
            for y,y2 in((9.6,7.4),(13,13.4),(16,18.6)):p.put(tube([(cx+s*5,y),(cx+s*8.6,y2)],.95),GOLD[1])
        m=ell(cx,6.4,4.4,3);p.put(m,ramp(GOLD,.8-.1*(X-cx)));m=ell(cx,13.4,6.6,7);p.edge(m);p.put(m,ramp(TEAL,.80-.07*(X-cx+2)-.05*(Y-10)))
        p.on(m&(np.abs(X-cx)<.6)&(Y>10),'0A4A52');b=m&(Y<10.4);p.on(b,ramp(GOLD,.85-.07*(X-cx)));p.on(m&(np.abs(Y-10.4)<.5),'7A4A0C')
        for s in(-1,1):p.on(ell(cx+s*2.2,5.6,.9,1.),'2A1A20')
        p.on(ell(cx-3,12.8,1,1.8),'FFFFFF',.8)
    return p.done(sc)
def ghost(k,sc):
    """still buried: only its shape, in the tray"""
    a=np.array(treasure(k,sc));m=a[...,3]>0;a[m,:3]=rgb('A9713C');n=np.pad(m,1);o=m&~(n[:-2,1:-1]&n[2:,1:-1]&n[1:-1,:-2]&n[1:-1,2:]);a[o,:3]=rgb('7E4C24');return Image.fromarray(a)
@functools.lru_cache(None)
def scorpion(f=0,happy=False):
    """a small friendly one, seen from the front; f moves its claws and tail"""
    p=pic(27,29,'2E1850');X,Y=D.XX,D.YY;cx=13.5;V=['4A2A8A','7046C0','9C70E8','CDB0FF'];s0=(0,1)[f]
    for s in(-1,1):
        for x,y in((7.4,24.6),(9,21.4)):p.put(tube([(cx+s*4,20.6),(cx+s*x,y-1.6),(cx+s*(x+1),y+1)],.85),V[1])
    for (x,y),r in zip([(cx+2.4,15),(cx+4.6,11.4),(cx+4.2,7.4),(cx+1.2-s0*.6,4.8)],(2.8,2.7,2.5,2.3)):m=ell(x,y,r,r);p.edge(m);p.put(m,ramp(V,.75-.13*(X-x)-.13*(Y-y)))
    m=poly([(cx+.4-s0,2.8),(cx+.8-s0,7),(cx-5-s0,8.2)]);p.edge(m);p.put(m,ramp(['E07A1E','FFC23A','FFF0A0'],.8-.14*(Y-3)))
    for s in(-1,1):
        y=13.4-(s0 if s<0 else 1-s0)*1.4;p.put(tube([(cx+s*5,19),(cx+s*9,17.4),(cx+s*9.4,y+2)],1.),V[1])
        m=ell(cx+s*9.4,y,3.1,3.3)&~poly([(cx+s*9.4-1.3,y-4),(cx+s*9.4+1.3,y-4),(cx+s*9.4,y)]);p.edge(m);p.put(m,ramp(V,.8-.12*(X-cx-s*9.4)-.1*(Y-y)))
    m=ell(cx,20,7.2,5.8);p.edge(m);p.put(m,ramp(V,.82-.045*(X-cx+3)-.06*(Y-17)))
    for s in(-1,1):
        if happy:p.on(tube([(cx+s*3-1.5,20),(cx+s*3,18.4),(cx+s*3+1.5,20)],.55),'22103C')
        else:
            p.on(ell(cx+s*2.9,19,2.1,2.5),'FFFFFF');p.on(ell(cx+s*2.6,19.4,1.2,1.7),'22103C');p.on(ell(cx+s*2.6-.5,18.6,.6,.6),'FFFFFF')
        p.on(ell(cx+s*5.2,22,1.2,.8),'FF8CB4')
    p.on(tube([(cx-1.3,22.4),(cx,23.1),(cx+1.3,22.4)],.5),'22103C');return p.done()
@functools.lru_cache(None)
def flag(f=0):
    p=pic(21,25,'5A1722');X,Y=D.XX,D.YY
    m=ell(7,22,4.6,1.8);p.put(m,ramp(SAND,.6));m=(np.abs(X-7)<1.1)&(Y>2)&(Y<22);p.put(m,ramp(WO,.8-.3*(X-6)))
    z=lambda x:1.1*math.sin(x*.5+f*1.6);q=[(8+i,2.6+z(i)*(i/11)+i*.14) for i in range(12)]+[(8+i,13+z(i)*(i/11)-i*.14) for i in range(11,-1,-1)];m=poly(q);p.edge(m);p.put(m,ramp(['B8203A','EE4058','FF8890'],.8-.04*(X-8)-.03*(Y-3)))
    p.on(ell(13,9.4,1.9,1.5),'FFF4E0')
    for x,y in((10.8,7.2),(13,6.2),(15.2,7.2)):p.on(ell(x,y,.8,.9),'FFF4E0')
    p.on(ell(7,2,1.5,1.5),'FFC93A');return p.done()
@functools.lru_cache(None)
def shovel(sc=1.):
    """standing, blade down; the tip is at (9,33)"""
    p=pic(18,35,'3A2A30');X,Y=D.XX,D.YY
    m=(np.abs(X-9)<1.5)&(Y>5)&(Y<21);p.put(m,ramp(WO,.75-.25*(X-9)));m=(tube([(5,3.4),(13,3.4)],1.8));p.edge(m);p.put(m,ramp(['B8203A','EE4058','FF8890'],.8-.2*(Y-2)))
    m=poly([(3.6,19.5),(14.4,19.5),(14.4,26),(12.5,30.4),(9,33),(5.5,30.4),(3.6,26)]);p.edge(m);p.put(m,ramp(['6E88A4','A4BCD0','D8E8F2','FFFFFF'],.75-.07*(X-6)));p.on(tube([(9,20.5),(9,27)],.55),'6E88A4');return p.done(sc)
# --- the cats of the dig
def dress(s,fr,who):
    low={0:0,1:0,2:-1,3:5}[fr];a=np.array(s)
    if fr!=3:a[17:39+low,33:46]=0;a[14:26,34:]=0
    else:a[30:48,33:46]=0
    s=Image.fromarray(a);p=pic(48,56,'5E3A18');X,Y=D.XX,D.YY;cx=23;y=22+low
    if who==0:                                                      # explorer's helmet and red scarf
        R=['B89258','DCBC82','F4DEAE','FFF6DC']
        m=ell(cx,y+4.8,13.8,3.3);p.put(m,ramp(R,.72-.02*(X-cx)-.09*(Y-y-4)))
        m=ell(cx,y+1.6,10,9.2)&(Y<y+4.2);p.edge(m);p.put(m,ramp(R,.86-.035*(X-cx+4)-.03*(Y-y+3)));p.on(m&(np.abs(X-cx)<.5),R[1])
        p.on(m&(Y>y+1.3)&(Y<y+4.2),ramp(TEAL,.6-.03*(X-cx)));q=ell(cx,y-7.4,1.8,1.3);p.edge(q);p.put(q,R[3]);q=ell(cx,y+2.6,1.9,1.7);p.edge(q);p.put(q,'FFC93A')
    if who==1:                                                      # fez
        m=poly([(cx-5.4,y+2),(cx-4,y-7),(cx+4,y-7),(cx+5.4,y+2)]);p.put(m,ramp(['A8242A','E5423C','FF7A66'],.75-.09*(X-cx)));p.on(m&(Y>y),'A8242A');q=ell(cx,y-7,4,1.2);p.put(q,'FF7A66')
        q=tube([(cx,y-7.2),(cx+6,y-5.4),(cx+6.6,y-1)],.7);p.put(q,'FFC93A')
    if who==2:                                                      # pharaoh's cloth
        m=((ell(cx,y+7,12.6,12.4)&(Y<y+2.6))|poly([(cx-12.4,y+4),(cx-9.6,y+2),(cx-10.4,y+17),(cx-15.4,y+18)])|poly([(cx+12.4,y+4),(cx+9.6,y+2),(cx+10.4,y+17),(cx+15.4,y+18)]));st=np.floor((Y-.10*np.abs(X-cx))/2.4)%2
        p.put(m,np.where(st[...,None]>0,ramp(GOLD,.72-.015*(X-cx)),ramp(LAP,.5-.012*(X-cx))));p.on(m&(np.abs(Y-y-2)<1)&(np.abs(X-cx)<12),'FFC93A')
        q=ell(cx,y-.6,1.6,2.4);p.edge(q);p.put(q,'E8384E')
    s.alpha_composite(p.done())
    if who==0:
        p=pic(48,56,'7A1626');X,Y=D.XX,D.YY;n=39.6+low;m=(np.abs(Y-n-1+.03*(X-cx)**2)<1.7)&(np.abs(X-cx)<8);p.put(m,ramp(['C22840','F24C5C','FF9A98'],.7-.03*(X-cx)));m=poly([(cx-3,n+1.6),(cx+3,n+1.6),(cx,n+6.4)]);p.edge(m);p.put(m,ramp(['C22840','F24C5C'],.8));s.alpha_composite(p.done())
    return s
def cats():
    B=L('harvest/burrow_cats');return [[dress(B.crop((f*48,r*56,f*48+48,r*56+56)),f,r) for f in range(4)] for r in range(3)]
