"""Draws the pictures of Haunted Labyrinth (scenes/manor/labyrinth_game.gd) into assets/manor. Run: python3 tools/labyrinth_art/make_sheets.py
labyrinth_walls.png   12x16   columns: which sides go on (1 up, 2 left, 4 down, 8 right); two rows of looks for each place:
                              hedges in the garden, stone in the cellar, bookcases in the library. The square starts at row 4
labyrinth_floors.png  12x12   four looks; rows: gravel, flagstones, carpet
labyrinth_crypt.png   36x50   the ghosts' home, its door closed and open; it stands on the last 36 rows
labyrinth_backs.png   240x230 a column for each place: what's behind the maze (130 rows) and in front of it (100)
labyrinth_cat.png     22x24   four steps to the side, down, up; then two of it caught. Its feet are at (11, 22)
labyrinth_ghosts.png  24x26   rows: the five of them; to the side, down, up (two each), scared (two), nearly over it (two), only eyes (three)
labyrinth_small.png   14x16   three candies, the lantern dark and lit
labyrinth_menu.png    140x56  the picture in Quick Play and the manor's menu"""
import os,sys,math,random
import numpy as np
from PIL import Image,ImageDraw
REPO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','')
sys.path.insert(0,REPO+'tools/sip_art')
import drinks as D
from drinks import rgb,ramp,ell,poly,tube
OUT=REPO+'assets/manor/labyrinth_'
C=12;UP=4
def pic(w,h,line):D.size(w,h);return D.Pic(line)
def h2(s,a=255):return tuple(int(v) for v in rgb(s))+(a,)
def cols(names):return [h2(n) for n in names]
# ------------------------------------------------------------------ walls and floors
LEAF=cols(['16302E','22483C','2F6448','45865A','6DB06A','A4D67E'])
STONE=cols(['2C2838','4A465C','6C6880','8E8AA2','B2AEC4','D2CEDE'])
WOOD=cols(['2A1716','4A2A20','6E4028','7E4A2C','98603A','C08850'])
BOOKS=cols(['B83A3A','2F7F78','D8963A','5A4A9C','C9B48A','3E6FB0','8E3A6A'])
def leaves(seed,w,h):
    """clumps of leaves, seamless in both directions"""
    r=random.Random(seed);v=np.full((h,w),1.4);yy,xx=np.mgrid[0:h,0:w]
    for i in range(int(w*h/9)):
        cx,cy,q=r.randrange(w),r.randrange(h),r.uniform(1.6,2.6);dx=(xx-cx+w/2)%w-w/2;dy=(yy-cy+h/2)%h-h/2
        m=dx*dx+dy*dy<=q*q;v=np.where(m,2.3+r.uniform(-.5,.5)-(dx+dy)*.42,v)
    return np.clip(v+.35,0,4).astype(int)
def wall(place,mask,look):
    h,w=C+UP,C;up,left,down,right=[bool(mask&b) for b in(1,2,4,8)]
    F=np.zeros((h+8,w),bool)                              # the ground it stands on, row 4+4 is the square's first
    o=8;F[o+1:o+11,1:11]=True
    if up:F[:o+6,1:11]=True
    if down:F[o+6:,1:11]=True
    if left:F[o+1:o+11,:6]=True
    if right:F[o+1:o+11,6:]=True
    top=np.zeros_like(F);top[:-UP]=F[UP:];top[-UP:]=F[-1:]
    solid=F.copy()
    for k in range(1,UP+1):solid[:-k]|=F[k:]
    top=top[4:];solid=solid[4:];h2_,w=solid.shape
    im=Image.new('RGBA',(w,h));px=im.load();tex=leaves(place*7+look,12,16);r=random.Random(mask*31+look*7+place)
    # the outline: where nothing goes on
    pad=np.pad(solid,1,mode='edge');P={0:LEAF,1:STONE,2:WOOD}[place]
    for y in range(h):
        for x in range(w):
            if not solid[y,x]:continue
            t=top[y,x];edge=not(pad[y,x+1] and pad[y+2,x+1] and pad[y+1,x] and pad[y+1,x+2])
            tl=t and (y==0 or not top[y-1,x]) and y>0 or (t and x>0 and not top[y,x-1]);below=t and y+1<h and not top[y+1,x]
            fy=0
            if not t:
                while y-fy>=0 and not top[y-fy,x]:fy+=1   # 1 right under the top
            if place==0:
                k=tex[y,x]+(1 if tl else 0) if t else max(0,tex[(y+5)%16,x]-1-(fy>2));c=P[min(5,max(0,k))]
                if t and r.random()<.006:c=h2('F2E6FF')   # a little flower
            elif place==1:
                if t:c=P[4 if tl else 3];c=P[2] if r.random()<.05 else c
                else:c=P[1] if fy==3 or (x+(3 if fy<3 else 0))%6==0 else P[2]
            else:
                if t:c=P[5 if tl else 4 if (y+x//7)%4 else 3]
                else:
                    c=P[2] if fy==1 else BOOKS[(x*5//2+look*3+mask)%7] if fy<4 else P[1]
                    if fy in(2,3) and x%3==2:c=P[0]
            if edge:c=P[0]
            px[x,y]=c
    return im
def floor(place,look):
    r=random.Random(place*50+look);im=Image.new('RGBA',(C,C));d=ImageDraw.Draw(im)
    if place==0:
        d.rectangle((0,0,11,11),fill=h2('51506E'))
        for i in range(9):
            x,y=r.randrange(12),r.randrange(12);d.point((x,y),fill=h2(r.choice(('62617F','454460','6E6C8A','454460'))))
        if look==3:d.point([(3,8),(4,7),(8,3)],fill=h2('3F6E58'))
    elif place==1:
        d.rectangle((0,0,11,11),fill=h2('3E3850'));q=h2('342E44');d.line((0,11,11,11),fill=q);d.line((11,0,11,11),fill=q)
        if look%2:d.line((5,0,5,11),fill=q)
        else:d.line((0,5,11,5),fill=q)
        for i in range(3):d.point((r.randrange(11),r.randrange(11)),fill=h2('4A4460'))
    else:
        d.rectangle((0,0,11,11),fill=h2('5E2238'))
        for x,y in((0,0),(6,6)):d.point([(x+2,y),(x+1,y+1),(x+3,y+1),(x+2,y+2)],fill=h2('6F2C44'))
        if look==3:d.point((8,2),fill=h2('7A3A50'))
    return im
def crypt(open_):
    """a small stone house for the dead: closed walls, a slate roof and one door"""
    p=pic(36,50,'1C1828');X,Y=D.XX,D.YY;S=['3A3650','5E5A76','85819C','ABA7BE','CECADA'];R=['23223A','343556','4A4C74','676A94']
    m=(X>1.5)&(X<34.5)&(Y>45.4)&(Y<49.5);p.put(m,ramp(S,.75-.012*X))                             # the step
    m=(X>3.5)&(X<32.5)&(Y>22)&(Y<46.4);p.edge(m);p.put(m,ramp(S,.66-.013*X))
    row=np.floor(Y/4.);p.on(m&((Y%4<.7)|((X+3*(row%2))%7<.7)),S[1],.55)
    for x in(5.5,30.5):
        q=(np.abs(X-x)<2.2)&(Y>22)&(Y<46.4);p.edge(q,None,.6);p.put(q,ramp(S,.95-.015*X))
    q=poly([(1,25),(18,14.4),(35,25)]);p.edge(q);p.put(q,ramp(S,.92-.012*X));p.on(ell(18,21,2.4,2.4),S[0])
    p.on(ell(18,21.2,1.5,1.4)|poly([(16.6,21),(16.7,18.6),(17.9,20.2)])|poly([(19.4,21),(19.3,18.6),(18.1,20.2)]),'CECADA')
    q=poly([(0.5,26),(0.5,22.6),(9,5),(27,5),(35.5,22.6),(35.5,26),(18,14.6)]);p.edge(q);p.put(q,ramp(R,.95-.016*X-.016*(Y-5)))
    p.on(q&(((Y-5)%4.4<.8)|((X+3*np.floor((Y-5)/4.4))%6<.7)),R[0],.6)
    q=(np.abs(X-18)<10)&(Y>3)&(Y<6);p.edge(q);p.put(q,S[3])
    q=(np.abs(X-18)<5.6)&(Y>32)&(Y<46.4)|ell(18,32,5.6,4.6);p.edge(q,'1C1828',.8);p.on(q,S[4])
    q=(np.abs(X-18)<4.4)&(Y>32)&(Y<46.4)|ell(18,32,4.4,3.6)
    if open_:p.on(q,ramp(['7CD8FF','2E5C96','141828'],(46-Y)/16))
    else:
        p.on(q,ramp(['3C2620','5E3C2C','7E5638'],.8-.05*(X-13)));p.on(q&(np.abs(X-18)<.5),'2A1A18')
        for y in(34,41):p.on(q&(np.abs(Y-y)<.5),'2A1A18')
        for x in(16.6,19.4):p.on(ell(x,38,.7,.8),'E8B84A')
    return p.done()
# ------------------------------------------------------------------ behind and in front of the maze
def noise(im,seed,n,cs,box):
    d=ImageDraw.Draw(im);r=random.Random(seed)
    for i in range(n):d.point((r.randrange(box[0],box[2]),r.randrange(box[1],box[3])),fill=h2(r.choice(cs)))
def night():
    """the old manor from its garden"""
    im=Image.new('RGBA',(240,130));a=np.zeros((130,240,4),np.uint8);yy=np.mgrid[0:130,0:240][0]
    band=np.floor(yy/12)*12;a[...,:3]=ramp(['5A64B4','3E468E','2A2F6C','1C1F4E'],1-band/125);a[...,3]=255;im=Image.fromarray(a);d=ImageDraw.Draw(im)
    r=random.Random(5)
    for i in range(46):
        x,y=r.randrange(240),r.randrange(78);d.point((x,y),fill=h2(r.choice(('FFFFFF','AEB8F0','8C96D8'))))
    d.ellipse((172,12,194,34),fill=h2('FFF3C4'));d.ellipse((177,17,181,21),fill=h2('F2DDA0'));d.ellipse((184,24,189,29),fill=h2('F2DDA0'))
    for x,y,w in((20,30,34),(118,20,30)):
        for i,(o,k) in enumerate(((0,1.),(4,.7),(8,.45))):d.rectangle((x+o,y-i*3,x+o+int(w*k),y-i*3+2),fill=h2('3A4286'))
    W0,W1,W2='4A3448','5E4252','745464';RF,R2='262A44','343A5A';GL='FFD270'
    def window(x,y,lit,w=6,h=9):
        d.rectangle((x-1,y-1,x+w,y+h),fill=h2('A89AA8'));d.rectangle((x,y,x+w-1,y+h-1),fill=h2(GL if lit else '2A2E50'))
        d.line((x+w//2,y,x+w//2,y+h-1),fill=h2('A89AA8'));d.line((x,y+h//2,x+w-1,y+h//2),fill=h2('A89AA8'))
    def house(x0,x1,top,foot,eave,seed):
        d.rectangle((x0,top,x1,foot),fill=h2(W1))
        for y in range(top,foot,3):
            for x in range(x0+(y%2)*2,x1,5):d.point((x,y),fill=h2(W0 if (x*7+y*3+seed)%3 else W2))
        d.polygon([(x0-3,top),(x0+eave,top-22),(x1-eave,top-22),(x1+3,top)],fill=h2(RF))
        for y in range(top-20,top,4):
            k=(top-y)/22*eave;d.line((x0-3+k,y,x1+3-k,y),fill=h2(R2))
        d.line((x0-3,top,x1+3,top),fill=h2('8A7C8C'))
    for x,t in((70,46),(162,48)):d.rectangle((x,t,x+8,t+20),fill=h2(W0));d.rectangle((x-1,t,x+9,t+2),fill=h2('8A7C8C'))
    house(58,182,82,122,14,1)
    d.rectangle((109,34,131,70),fill=h2(W1));d.polygon([(105,34),(120,10),(135,34)],fill=h2(RF));d.line((105,34,135,34),fill=h2('8A7C8C'));d.line((120,4,120,10),fill=h2('8A7C8C'))
    d.ellipse((114,40,126,52),fill=h2('FFF0B8'),outline=h2('2A2438'));d.line((120,46,120,42),fill=h2('2A2438'));d.line((120,46,123,47),fill=h2('2A2438'))
    for x0 in(46,162):
        d.rectangle((x0,84,x0+32,122),fill=h2(W2));d.polygon([(x0-3,84),(x0+16,60),(x0+35,84)],fill=h2(RF));d.polygon([(x0+3,83),(x0+16,66),(x0+29,83)],fill=h2(W2));d.line((x0-3,84,x0+35,84),fill=h2('8A7C8C'))
        window(x0+13,73,x0==46,6,7)
        for x,y,l in((5,90,1),(21,90,x0>99),(5,106,0),(21,106,1)):window(x0+x,y,l)
    for x,l in((86,1),(98,0),(136,0),(148,1)):window(x,88,l)
    for x,l in((86,1),(148,1)):window(x,105,l)
    d.rectangle((108,100,132,122),fill=h2(W2));d.polygon([(104,100),(120,88),(136,100)],fill=h2(R2));d.rectangle((114,105,126,122),fill=h2('2A1A1C'));d.rectangle((116,107,124,122),fill=h2('6E4028'));d.point((122,115),fill=h2(GL));d.line((120,107,120,122),fill=h2('2A1A1C'))
    lv=leaves(9,240,24)                                  # bushes and trees up to the maze
    for x,s in((24,1),(214,1),(6,.8),(233,.9)):
        for y in range(60,128):
            w=int(((y-60)/68)**.75*13*s)
            for q in range(-w,w+1):
                if 0<=x+q<240:im.putpixel((x+q,y),LEAF[max(0,min(3,lv[y%24,x+q]-1+(q<-w//3)))])
    for x in range(240):
        t=116+int(2.5*math.sin(x*.21)+2*math.sin(x*.53+1))
        if 104<x<136:t=122
        for y in range(t,130):im.putpixel((x,y),LEAF[max(0,min(4,lv[y%24,x]-(y>126)))] if t<122 else h2('51506E'))
    return im
def garden_front():
    im=Image.new('RGBA',(240,100),h2('27503F'));noise(im,3,900,('2F6148','21463A','2F6148','39714F'),(0,0,240,100));d=ImageDraw.Draw(im);r=random.Random(8)
    for i in range(46):x,y=r.randrange(240),r.randrange(6,98);d.line((x,y,x,y-2),fill=h2('4C8A5A'));d.point((x+1,y-1),fill=h2('4C8A5A'))
    def stone(x,y,w,h,round_=True):
        d.ellipse((x-3,y-2,x+w+3,y+3),fill=h2('1C3C32'))
        if round_:d.rectangle((x,y-h+w//2,x+w,y),fill=h2('8C8AA2'));d.pieslice((x,y-h,x+w,y-h+w),180,360,fill=h2('8C8AA2'));d.arc((x,y-h,x+w,y-h+w),180,360,fill=h2('1C1828'))
        else:d.rectangle((x+w//2-2,y-h,x+w//2+2,y),fill=h2('8C8AA2'),outline=h2('1C1828'));d.rectangle((x,y-h+5,x+w,y-h+9),fill=h2('8C8AA2'),outline=h2('1C1828'));d.rectangle((x+w//2-1,y-h+4,x+w//2+1,y-h+11),fill=h2('8C8AA2'));return
        d.line((x,y-h+w//2,x,y),fill=h2('1C1828'));d.line((x+w,y-h+w//2,x+w,y),fill=h2('1C1828'));d.line((x+1,y-h+w//2,x+1,y-1),fill=h2('B4B2C8'))
        for q in(6,9):d.line((x+4,y-h+q+3,x+w-4,y-h+q+3),fill=h2('5E5C76'))
    stone(48,34,14,19);stone(86,48,12,20,False);stone(170,36,14,18);stone(196,62,12,20,False);stone(20,62,13,17);stone(132,72,14,18)
    def pumpkin(x,y,s=1.):
        p=pic(26,24,'5E2A0C');X,Y=D.XX,D.YY;m=ell(13,14,10*s,7.6*s);p.put(m,ramp(['B84C0C','E8761A','FF9E3A','FFC270'],.8-.035*(X-8)-.045*(Y-9)))
        for q in(-4.5,0,4.5):p.on((np.abs(X-13-q*s*(1-((Y-14)/(9*s))**2*.4))<.45)&m,'B84C0C')
        for q in(-1,1):p.on(poly([(13+q*6*s,13.6),(13+q*2*s,13.6),(13+q*4*s,10)]),'FFE27A')
        p.on(poly([(13-6*s,16),(13+6*s,16),(13+3*s,19),(13-3*s,19)]),'FFE27A');q=tube([(13,14-7*s),(12.4,14-10*s)],1.2);p.put(q,'5E8A3A');im.alpha_composite(p.done(),(x-13,y-20))
    pumpkin(112,38);pumpkin(152,60,.8);pumpkin(66,72,.9);pumpkin(214,34,.8);pumpkin(34,34,.7);return im
def cellar():
    im=Image.new('RGBA',(240,130));d=ImageDraw.Draw(im);r=random.Random(3)
    for y in range(0,130,6):
        for x in range(-12,240,12):
            q=x+(6 if y//6%2 else 0);c=r.choice(('464058','4E4862','3F394F','4A445C'));d.rectangle((q,y,q+11,y+5),fill=h2(c));d.line((q,y+5,q+11,y+5),fill=h2('2C2838'));d.line((q+11,y,q+11,y+5),fill=h2('2C2838'));d.line((q,y,q+10,y),fill=h2('5C5672'))
    for cx in(-5,75,165,245):                              # the vault's pillars
        d.rectangle((cx-8,40,cx+8,130),fill=h2('6C6880'));d.line((cx-8,40,cx-8,130),fill=h2('1C1828'));d.line((cx+8,40,cx+8,130),fill=h2('1C1828'));d.rectangle((cx-6,40,cx-4,130),fill=h2('8E8AA2'));d.rectangle((cx-11,34,cx+11,41),fill=h2('8E8AA2'),outline=h2('1C1828'))
        for y in range(52,130,13):d.line((cx-7,y,cx+7,y),fill=h2('4A465C'))
    for a,b in((-5,75),(75,165),(165,245)):
        for k,c in((0,'1C1828'),(1,'8E8AA2'),(2,'6C6880'),(3,'6C6880'),(4,'6C6880'),(5,'1C1828')):d.arc((a+8-k,4-k,b-8+k,70+k),180,360,fill=h2(c))
    def barrel(x,y):
        p=pic(34,30,'2A1716');X,Y=D.XX,D.YY;m=ell(17,16,14.5,12.5);p.put(m,ramp(['6E4028','94592F','BC7A40'],.8-.02*(X-8)-.02*(Y-6)));p.edge(ell(17,16,11.5,9.8),'2A1716',.9)
        for q in(-6,-2,2,6):p.on((np.abs(X-17-q)<.4)&ell(17,16,11.5,9.8),'4A2A20')
        p.on(ell(17,16,14.5,12.5)&~ell(17,16,13,11.2),'8E8AA2');p.put((np.abs(X-17)<1.4)&(Y>20)&(Y<25),'E8B84A');im.alpha_composite(p.done(),(x,y))
    for x in(98,130):barrel(x-9,92)
    barrel(105,68);barrel(12,92);barrel(196,92)
    def candle(x,y):
        for k,q in((13,24),(9,40),(5,70)):
            g=Image.new('RGBA',im.size);ImageDraw.Draw(g).ellipse((x-k,y-k-4,x+k,y+k-4),fill=(255,190,90,q));im.alpha_composite(g)
        d.rectangle((x-1,y,x+1,y+6),fill=h2('F6EEDC'));d.rectangle((x-4,y+7,x+4,y+8),fill=h2('1C1828'));d.rectangle((x-1,y-4,x,y-1),fill=h2('FFD25A'));d.point((x,y-5),fill=h2('FFF3B0'))
    for x in(75,165,45,200):candle(x,60 if x in(75,165) else 72)
    d.rectangle((0,122,240,130),fill=h2('342E44'));d.line((0,122,240,122),fill=h2('1C1828'));return im
def tiles(place,h):
    im=Image.new('RGBA',(240,h));r=random.Random(place)
    for y in range(0,h,C):
        for x in range(0,240,C):im.alpha_composite(floor(place,r.randrange(4)),(x,y))if y+C<=h else im.paste(floor(place,0).crop((0,0,C,h-y)),(x,y))
    return im
def cellar_front():
    im=tiles(1,100);d=ImageDraw.Draw(im)
    for x,y in((44,40),(58,42),(180,44)):                  # crates
        d.rectangle((x,y-16,x+18,y),fill=h2('94592F'),outline=h2('2A1716'));d.rectangle((x+1,y-15,x+17,y-11),fill=h2('BC7A40'));d.line((x+1,y-10,x+17,y-10),fill=h2('2A1716'));d.line((x+2,y-2,x+16,y-9),fill=h2('6E4028'));d.line((x,y+1,x+18,y+1),fill=h2('2C2640'))
    p=pic(30,30,'1C1828');X,Y=D.XX,D.YY
    m=ell(15,24,10,4);p.put(m,'F6EEDC')
    for q,t in((10,14),(15,9),(20,15)):p.put((np.abs(X-q)<2)&(Y>t)&(Y<24),ramp(['C8B89A','F6EEDC'],.9-.2*(X-q)));p.put(ell(q,t-3,1.2,2.4),'FFD25A')
    im.alpha_composite(p.done(),(106,14));im.alpha_composite(p.done(),(196,56));im.alpha_composite(p.done(),(28,58));return im
def library():
    src=Image.open(REPO+'assets/manor/ghost_rooms.png').convert('RGBA').crop((0,170,240,300));a=np.array(src).astype(float);a[...,:3]*=np.array([.62,.58,.80]);return Image.fromarray(a.clip(0,255).astype('uint8'))
def library_front():
    im=tiles(2,100);d=ImageDraw.Draw(im);r=random.Random(4)
    for x,y in((40,34),(100,42),(176,36),(140,78),(62,80),(206,74)):
        for k in range(r.randrange(3,6)):
            q=x+r.randrange(-2,3);c=BOOKS[(k+x)%7];d.rectangle((q,y-k*5-4,q+20,y-k*5),fill=c,outline=h2('2A1716'));d.line((q+17,y-k*5-3,q+17,y-k*5-1),fill=h2('F6EEDC'));d.line((q+2,y-k*5-3,q+14,y-k*5-3),fill=tuple(min(255,v+40) for v in c[:3])+(255,))
    return im
# ------------------------------------------------------------------ the cat and the ghosts
FUR=['B4581A','E07A26','F89A40','FFBE72'];CR='FFF0DC';INK=(46,22,30,255)
def cat(view,f,sad=0):
    p=pic(22,24,'3A1C14');X,Y=D.XX,D.YY;g=lambda o=0.:ramp(FUR,.95-.028*(X-5)-.026*(Y-5)+o);s=(0,1,0,-1)[f];up=f%2
    y=-up
    if view=='r':
        p.put(tube([(5.4,16+y),(2.8,13.4+y-s*.5),(2.6,10+y)],1.15),g(-.1))
        for x,q in((7.4,-s),(14,s)):p.put(tube([(x,18+y),(x+q*3,21.4-(abs(q)))],1.15),FUR[0])
        for x,q in((6.4,s),(13,-s)):p.put(tube([(x,18+y),(x+q*3,21.6)],1.25),g(-.05))
        m=ell(10,16.4+y,6.2,3.7);p.put(m,g());p.on(ell(12,18.4+y,3.6,1.5),CR);hx,hy=13.2,9.6+y
    else:
        for a in(-1,1):
            lift=1.8 if s==a else 0;p.put(tube([(11+a*2.6,18+y),(11+a*2.8,21.6-lift)],1.3),g(-.05))
        if view=='d':p.put(tube([(14.6,17+y),(17.6,15+y),(17.6,11.6+y)],1.1),g(-.1))
        m=ell(11,16.6+y,4.4,3.9);p.put(m,g(-.03))
        if view=='d':p.on(ell(11,17.4+y,2,2.3),CR)
        hx,hy=11,10+y
    for a in(-1,1):p.put(poly([(hx+a*6,hy-7.6),(hx+a*6,hy-.6),(hx+a*1.4,hy-3.4)]),g());p.on(poly([(hx+a*5.2,hy-5.6),(hx+a*5.2,hy-2.6),(hx+a*3.2,hy-3.4)]),FUR[2] if view=='u' else 'FF9FA8')
    m=ell(hx,hy,6.1,4.9);p.edge(m,None,.4);p.put(m,g(.03))
    if view=='u':
        for q in(-2,0,2):p.on((np.abs(X-hx-q)<.5)&(Y<hy+.4)&(Y>hy-4)&m,FUR[0])
        p.put(tube([(11,18.4+y),(13.6+s,16+y),(14+s,12+y)],1.15),g(-.1))
    else:
        for q in(-1.8,1.8):p.on((np.abs(X-hx-q)<.45)&(Y<hy-3)&m,FUR[0])
        p.on(ell(hx+(3 if view=='r' else 0),hy+2.4,2.8,1.8),CR)
    if view!='u':p.put(tube([(hx-4,hy+4.6),(hx,hy+5.4),(hx+3.8,hy+4.6)],.95),'3C9CE8')
    else:p.put(tube([(hx-4,hy+4.4),(hx,hy+5),(hx+4,hy+4.4)],.95),'3C9CE8')
    im=p.done();d=ImageDraw.Draw(im)
    if view=='u':return im
    ex=(12,16) if view=='r' else (8,13);e=int(hy)-1
    for x in ex:
        if sad:d.point([(x-1,e-1),(x+1,e-1),(x,e),(x-1,e+1),(x+1,e+1)],fill=INK)
        else:d.rectangle((x,e,x,e+1),fill=INK);d.point((x,e-1),fill=INK);d.point((x+1,e-1),fill=(255,255,255,255))
    n=17 if view=='r' else 10;d.line((n-(view=='r'),e+2,n+(view=='d'),e+2),fill=(240,110,120,255));d.point((n-(view=='r'),e+3),fill=INK)
    if view=='d':d.point((n+1,e+3),fill=INK)
    return im
G=[(['7AA8E0','B4D4F6','E4F2FF','FFFFFF'],'3E5C9C'),(['4EBCA8','8EE4CE','CDF8EA','FFFFFF'],'1F6E6A'),(['9A80DC','C4B0F8','EADFFF','FFFFFF'],'54409C'),(['EE84AC','FFB6CC','FFE2EA','FFFFFF'],'9C3A66'),(['E8A83A','FFD676','FFF2BE','FFFFFF'],'92581A')]
SC=(['3E4AA8','5C6CD4','8C9CF4','B8C6FF'],'1E2460');WH=(['B8C2E8','DCE4FF','FFFFFF','FFFFFF'],'4A5490')
def ghost(k,view,f,mode=''):
    col,line=SC if mode=='scared' else WH if mode=='over' else G[k];p=pic(24,26,line);X,Y=D.XX,D.YY;v=lambda o=0.:ramp(col,1.02-.026*(X-5)-.03*(Y-5)+o);lean={'r':-1.6,'d':0,'u':0}[view]
    if mode!='eyes':
        t=np.clip((Y-13)/11,0,1);sw=lean*t*2+np.sin(t*4+f*math.pi)*1.6*t;w=7.4*(1-t**2.4*.75)
        body=(np.abs(X-12-sw)<w)&(Y>10)&(Y<24.6-1.6*np.abs(np.sin((X-sw+f*2)*.95)));p.put(body,v(-.02))
        for a in(-1,1):p.put(poly([(12+a*7.6,.9),(12+a*7.7,10),(12+a*1.6,6.6)]),v());p.on(poly([(12+a*6.6,3.6),(12+a*6.6,7.4),(12+a*3.9,6.6)]),'F4A6C4' if not mode else col[1])
        h=ell(12,11.6,7.8,6.1);p.put(h,v(.05))
        for a in(-1,1):
            if view=='r' and a<0:continue
            m=ell(12+a*(7.6 if view!='r' else 6.4),16+(f if a>0 else 1-f),1.9,1.5);p.edge(m,None,.5);p.put(m,v())
    im=p.done() if mode!='eyes' else Image.new('RGBA',(24,26));d=ImageDraw.Draw(im);I=(34,30,76,255);W=(255,255,255,255)
    if mode in('scared','over'):
        c=W if mode=='scared' else (200,60,90,255)
        for x in(8,14):d.rectangle((x,9,x+1,10),fill=c)
        d.point([(7,15),(8,14),(9,15),(10,14),(11,15),(12,14),(13,15),(14,14),(15,15),(16,14)],fill=c);return im
    if view=='u' and mode!='eyes':
        return im
    dx,dy={'r':(1,0),'d':(0,1),'u':(0,-1)}[view];s=2 if view=='r' else 0
    for x in(6,13):
        x+=s
        if mode=='eyes':d.rounded_rectangle((x-1,7,x+5,14),2,fill=(124,216,255,255),outline=I)
        d.ellipse((x,8,x+4,13),fill=W);d.rectangle((x+1+dx,10+dy,x+2+dx,11+dy),fill=I)
    if mode!='eyes':d.point([(10+s,15),(11+s,16),(12+s,16),(13+s,15)],fill=I)
    return im
def candy(k):
    c=[('E8486A','FF9CB0'),('F0A030','FFE08A'),('46C0A8','B0F4DC')][k];im=Image.new('RGBA',(14,16));d=ImageDraw.Draw(im);I=h2('2A1838')
    pal={'I':I,'C':h2(c[0]),'W':h2('FFFFFF'),'B':h2(c[1])}
    rows=['..III..','CIBWBIC','ICBBCCI','CICCCIC','..III..']
    for y,row in enumerate(rows):
        for x,ch in enumerate(row):
            if ch!='.':im.putpixel((3+x,5+y),pal[ch])
    return im
def lantern(lit):
    p=pic(14,16,'2A1A10');X,Y=D.XX,D.YY;B=['6A4614','A87820','DCA83A','FFE08A']
    p.put(ell(7,3.4,2.8,2.6)&~ell(7,3.4,1.5,1.4),B[2]);m=poly([(4.4,5),(9.6,5),(11.4,7.4),(2.6,7.4)]);p.put(m,ramp(B,.8-.07*(X-4)))
    g=(np.abs(X-7)<4)&(Y>7)&(Y<12.6);p.edge(g,None,.6);p.put(g,ramp(['FF9E2A','FFD25A','FFF3B0','FFFFFF'] if lit else ['E08A20','FFC24A','FFE48A'],1.1-np.hypot((X-7)/5,(Y-10)/4.4)));m=(np.abs(X-7)<5)&(Y>12.4)&(Y<14.8);p.edge(m,None,.6);p.put(m,ramp(B,.8-.06*(X-3)));return p.done()
def sheet(w,h,rows):
    s=Image.new('RGBA',(w*max(map(len,rows)),h*len(rows)))
    for y,r in enumerate(rows):
        for x,i in enumerate(r):s.alpha_composite(i,(x*w,y*h))
    return s
def menu():
    im=Image.new('RGBA',(140,56));r=random.Random(2)
    M=['############','............','.####.##.##.','.#.......#..','.#.#####.#.#','............'];W=lambda x,y:0<=y<6 and M[y][x%12]=='#'
    def P(i,x,y):im.alpha_composite(i,(max(0,x),max(0,y)),(max(0,-x),max(0,-y)))
    for y in range(6):
        for x in range(12):P(floor(0,r.randrange(4)),x*C-2,y*C-2)
    for y in range(6):
        for x in range(12):
            if W(x,y):
                k=W(x,y-1)*1+W(x-1,y)*2+W(x,y+1)*4+W(x+1,y)*8;i=wall(0,k,x%2);P(i,x*C-2,y*C-6)
    for x in range(4,136,12):
        if x>78 or x<20:P(candy(x//12%3),x-3,8)
    P(cat('r',1),74,5);P(ghost(0,'r',0),47,4);P(ghost(3,'r',1),24,4);P(ghost(2,'d',0),58,27);P(lantern(1),103,32);return im
if __name__=='__main__':
    walls=[[wall(p,m,l) for m in range(16)] for p in range(3) for l in range(2)]
    sheet(12,16,walls).save(OUT+'walls.png',optimize=True);sheet(12,12,[[floor(p,l) for l in range(4)] for p in range(3)]).save(OUT+'floors.png',optimize=True)
    sheet(36,50,[[crypt(0),crypt(1)]]).save(OUT+'crypt.png',optimize=True)
    b=Image.new('RGB',(720,230))
    for i,(x,y) in enumerate(((night(),garden_front()),(cellar(),cellar_front()),(library(),library_front()))):b.paste(x.convert('RGB'),(i*240,0));b.paste(y.convert('RGB'),(i*240,130))
    b.save(OUT+'backs.png',optimize=True)
    sheet(22,24,[[cat(v,f) for v in 'rdu' for f in range(4)]+[cat('d',0,1),cat('d',1,1)]]).save(OUT+'cat.png',optimize=True)
    sheet(24,26,[[ghost(k,v,f) for v in 'rdu' for f in(0,1)]+[ghost(k,'d',f,'scared') for f in(0,1)]+[ghost(k,'d',f,'over') for f in(0,1)]+[ghost(k,v,0,'eyes') for v in 'rdu'] for k in range(5)]).save(OUT+'ghosts.png',optimize=True)
    sheet(14,16,[[candy(0),candy(1),candy(2),lantern(0),lantern(1)]]).save(OUT+'small.png',optimize=True);menu().save(OUT+'menu.png',optimize=True)
