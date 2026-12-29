# Art of Pyramid Tiles, the Desert Cat Empire's tile game (scenes/desert/pyramid_game.gd). Uses tools/sip_art/drinks.py, the
# palms of tools/desert_empire and the game's own cats. Run from anywhere (needs numpy, scipy and Pillow):
#   python3 tools/desert_art/pyramid.py
# It writes to assets/desert. Never run it over pictures that were edited by hand.
#
#   pyramid_back.png   560x400: sky, far pyramids, dunes and palms. The middle of the screen starts at x 190.
#   pyramid_stone.png  175x192, 4 columns: the stone pyramid 5 rows high, closed and with its door open, then 7 rows high.
#                      The foot of all four is on the last row; the middle of the bottom row of tiles is at (87, 161).
#   pyramid_tiles.png  25x31, 12 columns (the kinds), 4 rows: free, picked up, under another tile, lost.
#   pyramid_tray.png   178x42, 2 columns: the tray, and almost full.
#   pyramid_cats.png   48x56, 4 columns (two idle, happy, sad), 3 rows (shemagh, fez, pharaoh's cloth), feet at (24, 54).
#   pyramid_chest.png  56x46: the treasure behind the door.
#   pyramid_clouds.png 46x20, 2 columns
#   pyramid_menu.png   140x56, the game's picture in the empire's menu
import sys,math,random,functools,os
import numpy as np
from PIL import Image,ImageDraw
REPO=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/'
sys.path[:0]=[REPO+'tools/sip_art',REPO+'tools/desert_empire']
import drinks as D
from drinks import Pic,rgb,ramp,ell,poly,tube
W,H=560,400;MID=190;PX=24                    # tiles are 25x25 with a 6 high front, 24 apart
L=lambda n:Image.open(REPO+'assets/'+n+'.png').convert('RGBA')
def pic(w,h,line='2A1F2E'):D.size(w,h);return Pic(line)
KINDS=['cat','scarab','lotus','fish','palm','gem','eye','urn','sun','ankh','moon','teapot']
GOLD=['A8641A','E89B25','FFCB3D','FFEE9A']
@functools.lru_cache(None)
def icon(k):
    """21x21"""
    q=lambda l:pic(21,21,l);c=10.5
    if k=='cat':
        p=q('6A3A10');X,Y=D.XX,D.YY
        for s in(-1,1):p.put(poly([(c+s*8,2.2),(c+s*8,11),(c+s*1.6,6)]),ramp(GOLD,.62-.12*s*np.ones(X.shape)));p.on(poly([(c+s*6.8,4.6),(c+s*6.6,8),(c+s*4,6.6)]),'F0708C')
        m=ell(c,12,8,6.7);p.put(m,ramp(GOLD,.85-.04*(X-3)-.035*(Y-5)))
        for x in(-3.4,0,3.4):p.on(tube([(c+x,5.8),(c+x*.9,8)],.55),'2F62C8')
        for s in(-1,1):p.on(ell(c+s*3.6,12.3,1.7,1.9),'14807C');p.on(ell(c+s*3.6,12.3,.6,1.8),'2A1430');p.on(ell(c+s*3.6-.6,11.5,.5,.5),'FFFFFF')
        p.on(ell(c,14.6,1,.7),'E0506E');p.on(tube([(c-1.6,16.4),(c,15.7),(c+1.6,16.4)],.4),'7A3E10')
    if k=='scarab':
        p=q('14205E');B=['2038A0','2F62DC','5C98FA','B4DAFF']
        for s in(-1,1):
            for y0,y1 in((8,5.5),(12,12),(15,18)):p.put(tube([(c+s*4,y0+1),(c+s*8.4,y1)],.8),'2038A0')
        p.ball(c,12.6,6.3,B,ry=6.6,shine=False);p.edge(ell(c,5.6,4,2.8));p.put(ell(c,5.6,4,2.8),ramp(GOLD,.8-.06*(D.XX-7)));p.on(tube([(c,8.6),(c,19)],.45),'14205E');p.on(tube([(c-6,9.6),(c,8.4),(c+6,9.6)],.45),'14205E');p.on(ell(c-3,11.4,1,1.5),'FFFFFF',.9)
    if k=='lotus':
        p=q('8A1C56');P=['D8408C','FF78B0','FFB0D0','FFE8F2']
        for x,y,r in((-8,8.6,2.4),(8,8.6,2.4),(-5,5,2.7),(5,5,2.7),(0,2.6,3)):
            m=poly([(c+x,y),(c+x*.55+r,y*.5+7.5),(c+1.6,18),(c-1.6,18),(c+x*.55-r,y*.5+7.5)]);p.edge(m,None,.7);p.put(m,ramp(P,1.0-.055*(D.YY-2)))
        p.edge(ell(c,17,3.6,1.8));p.put(ell(c,17,3.6,1.8),'4EBE58')
    if k=='fish':
        p=q('8C3208');O=['D85A14','FA8628','FFB04C','FFE0A0'];m=poly([(13,10.5),(19.6,4.8),(18.3,10.5),(19.6,16.2)]);p.put(m,ramp(O,.42*np.ones(D.XX.shape)));p.put(poly([(6,6),(11,2.4),(14,7)])|poly([(8,15),(12,18.2),(13,13)]),'E8641A')
        m=ell(8.6,10.6,7,5.3);p.edge(m);p.put(m,ramp(O,.95-.075*(D.YY-5)))
        for x in(9,12.2):p.on(tube([(x,6),(x+1.2,10.6),(x,15)],.75)&m,'FFFFFF')
        p.on(ell(5,9.2,1.8,1.8),'FFFFFF');p.on(ell(4.8,9.3,1.05,1.05),'2A1430')
    if k=='palm':
        p=q('1C4A22');G=['1F7A36','35A648','66CC52','B6EE80'];p.put(tube([(c+.8,8),(c-.2,13),(c-1.4,19)],1.5),ramp(['8A4E26','C08244'],(D.YY%2.6)/2.6))
        for e in((-8.6,12),(8.6,12),(-9,6.4),(9,6.4),(-5,1.8),(5,1.8)):
            a=(c+.6,7.6);b=(c+e[0]*.6,min(e[1],7)-1.6);m=poly([a,(b[0],b[1]-1.4),(c+e[0],e[1]),(b[0],b[1]+2.2)]);p.edge(m,None,.6);p.put(m,ramp(G,.95-.06*D.YY-.012*D.XX))
        for x in(-1.2,2.2):p.edge(ell(c+x,9.4,1.6,1.6));p.put(ell(c+x,9.4,1.6,1.6),'D86A2A')
    if k=='gem':
        p=q('3C1670');F=lambda pts,cc:p.put(poly(pts),cc)
        F([(5.5,3.5),(15.5,3.5),(19.4,8.6),(10.5,18.8),(1.6,8.6)],'8E4CE0');F([(5.5,3.5),(1.6,8.6),(7,8.6)],'B684FA');F([(5.5,3.5),(10.5,3.5),(7,8.6)],'E8D4FF');F([(10.5,3.5),(15.5,3.5),(14,8.6),(7,8.6)],'C89CFF');F([(15.5,3.5),(19.4,8.6),(14,8.6)],'8E4CE0');F([(1.6,8.6),(7,8.6),(10.5,18.8)],'A468F0');F([(7,8.6),(14,8.6),(10.5,18.8)],'8040D2');F([(14,8.6),(19.4,8.6),(10.5,18.8)],'5C2AA4')
    if k=='eye':
        p=q('173A5E');p.put(tube([(2,5.6),(7,3),(13,3),(19,5.8)],1.1),'2458A8');p.put(tube([(13,14),(14.6,18.6)],1.),'2458A8');p.put(tube([(7,14),(5,17.4),(2.6,17.6),(2.2,15.8)],.9),'2458A8')
        m=poly([(1,10.6),(6,6.8),(11,6.2),(16,7.8),(20,11.4),(15,14.6),(8,15)]);p.edge(m);p.put(m,'FFFFFF');p.on(ell(10.5,10.7,3.9,3.9)&m,'25B8AE');p.on(ell(10.5,10.7,1.6,3.6),'16243E');p.on(ell(9.2,9.3,1,1),'FFFFFF')
    if k=='urn':
        p=q('5E2412');T_=['A8401E','DA6A34','F89A5C','FFD0A0']
        for s in(-1,1):p.put(tube([(c+s*2.6,4.6),(c+s*7,5.6),(c+s*6,10)],.85),'C0522A')
        m=ell(c,11.4,6.6,5.8)|poly([(c-3,3),(c+3,3),(c+2.6,8),(c-2.6,8)])|poly([(c-4,15),(c+4,15),(c+3,19),(c-3,19)])|ell(c,3,3.8,1.3);p.put(m,ramp(T_,.95-.062*(D.XX-3)))
        p.on((D.YY>9.6)&(D.YY<13),'20A8A0');p.on((D.YY>10.6)&(D.YY<12)&((D.XX+.5)%3.4<1.7),'FFF1C0')
    if k=='sun':
        p=q('8A2A10')
        for i in range(8):
            a=i*math.pi/4;m=poly([(c+math.cos(a-.3)*6,c+math.sin(a-.3)*6),(c+math.cos(a)*9.8,c+math.sin(a)*9.8),(c+math.cos(a+.3)*6,c+math.sin(a+.3)*6)]);p.put(m,'FFC22E')
        m=ell(c,c,5.9,5.9);p.edge(m);p.ball(c,c,5.9,['C82A20','F04C30','FF7C4C','FFC090'],shine=True)
    if k=='ankh':
        p=q('0E4A3C');G=['128A5C','2CC480','8CF2B8'];m=(ell(c,6.2,5.4,5.8)&~ell(c,5.8,2.7,3))|poly([(c-1.6,10),(c+1.6,10),(c+2.4,19.4),(c-2.4,19.4)])|poly([(2.6,10.2),(18.4,10.2),(18.4,14.4),(c,13),(2.6,14.4)]);p.put(m,ramp(G,1.0-.05*D.XX-.012*D.YY))
    if k=='moon':
        p=q('1E2C6A');m=ell(9.6,c,8.4,8.6)&~ell(13.6,8.6,6.8,7);p.put(m,ramp(['6A86D8','A9C2F8','E4EEFF'],.95-.03*D.XX-.025*D.YY));m=np.zeros(D.XX.shape,bool)
        for i in range(5):t=i*2*math.pi/5-1.57;m|=poly([(15+math.cos(t)*4.2,8.6+math.sin(t)*4.2),(15+math.cos(t+.75)*1.9,8.6+math.sin(t+.75)*1.9),(15,8.6),(15+math.cos(t-.75)*1.9,8.6+math.sin(t-.75)*1.9)])
        p.put(m,'FFD84A')
    if k=='teapot':
        p=q('6A1230');R_=['B42850','E84A78','FF86A6','FFC8D6'];p.put(tube([(5,13),(2.6,9.6),(1.8,7)],1.1),'E84A78')
        a=ell(16,11.6,4,4.4)&~ell(15.6,11.6,2,2.4);p.put(a,'FFCB3D');m=ell(c,12.8,6.4,5.6);p.edge(m);p.put(m,ramp(R_,.98-.05*(D.XX-3)-.03*(D.YY-7)));p.put(poly([(6.6,18),(14.4,18),(13.4,19.4),(7.6,19.4)]),'FFCB3D')
        m=poly([(6.4,7.6),(14.6,7.6),(c,3.8)]);p.edge(m,None,.6);p.put(m,'FFCB3D');p.on(ell(c,3.6,1.1,1.1),'FFEE9A');p.put(ell(c,3.2,1,1),'FFCB3D');p.on(ell(c,13,2,1.7)|ell(c-2.2,11,.7,.8)|ell(c,10.4,.7,.8)|ell(c+2.2,11,.7,.8),'FFF1DC')
    return p.done()
T=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4))+(255,)
@functools.lru_cache(None)
def tile(k,shade=0,glow=0):
    """25x31. shade 0 free .. 4 covered"""
    im=Image.new('RGBA',(25,31));d=ImageDraw.Draw(im);ink=T('6B3E1E')
    d.rounded_rectangle((0,3,24,30),3,fill=T('C98A48'),outline=ink)              # the front
    d.rectangle((2,28,22,28),fill=T('AE6E34'));d.rectangle((1,25,23,26),fill=T('E0A65E'))
    d.rounded_rectangle((0,0,24,24),3,fill=T('FFF3D2'),outline=ink)
    d.line((2,1,22,1),fill=T('FFFFFF'));d.line((1,2,1,21),fill=T('FFFFFF'));d.line((3,23,22,23),fill=T('EACB92'));d.line((23,3,23,22),fill=T('EACB92'))
    if glow:d.rounded_rectangle((1,1,23,23),2,outline=T('FFC93C'),width=2)
    i=icon(k);im.alpha_composite(i,(2,2))
    if shade:
        a=np.array(im).astype(float);f=shade/4;a[...,:3]*=1-f*np.array([.44,.50,.40]);im=Image.fromarray(a.astype(np.uint8))
    return im
def palms():
    import town
    out=[]
    for x in town.PALMS:
        x=x[0] if isinstance(x,tuple) else x;x=x if isinstance(x,Image.Image) else Image.fromarray(np.asarray(x).astype(np.uint8));out.append(x.crop(x.getbbox()))
    return out
SKY=122
def far_pyramid(im,cx,foot,h,haze):
    d=ImageDraw.Draw(im);mix=lambda c:tuple(int(a*(1-haze)+b*haze) for a,b in zip(T(c)[:3],(238,232,208)))+(255,);ridge=.3
    for y in range(h):
        w=y*1.08+1;st=y//3*3;w=st*1.08+2 if y>h*.24 else w;X=cx+ridge*w*.5
        l,r=('FFE08A','F2AE2E') if y<h*.24 else (('FBDDA2','DDA766') if y%3 else ('E9BE7C','C08A4E'))
        d.line((round(cx-w),foot-h+y,round(X),foot-h+y),fill=mix(l));d.line((round(X)+1,foot-h+y,round(cx+w),foot-h+y),fill=mix(r))
def back():
    yy,xx=np.mgrid[0:H,0:W];im=Image.fromarray(ramp(['FFF0CC','CDEBEC','8AD4F2','58B6EC'],1-yy/SKY).astype(np.uint8)).convert('RGBA')
    
    for x,y,h,z in((-128,3,30,.5),(-66,4,42,.34),(139,4,36,.42),(38,6,52,.22),(262,5,46,.28),(322,3,28,.5)):far_pyramid(im,MID+x,SKY+y,h,z)
    
    a=np.array(im)
    for base,amp,ph,fr,cs in((SKY+1,3,.4,.035,['E2B26C','F3CF8E','FBE3AE']),(SKY+13,4.5,2.4,.026,['DDA860','F0CB86','FCE6B0']),(SKY+31,4,4.4,.03,['E3B56E','F4D594','FFEDBE'])):
        crest=base+amp*np.sin(xx*fr+ph)+1.2*np.sin(xx*fr*2.7+ph);m=yy>=crest;dp=yy-crest
        v=.86-.5*np.clip(dp/26,0,1)+.28*np.clip((yy-SKY-60)/190,0,1)+.07*np.sin(yy*.35+1.5*np.sin(xx*.05+ph));a[m,:3]=ramp(cs,v)[m];m=(dp>=0)&(dp<1);a[m,:3]=T('FFF6D8')[:3]
    im=Image.fromarray(a);r=random.Random(4)
    for i in range(460):x,y=r.randrange(1,W-2),r.randrange(SKY+20,H-2);im.putpixel((x,y),r.choice((T('D9A968'),T('FFF8DC'))))
    P=palms()
    for n,x,y in((2,-120,150),(1,-52,158),(3,-96,204),(0,-150,240),(1,160,152),(0,15,166),(3,172,176),(2,236,162),(0,292,190),(3,340,154),(1,330,262),(2,-60,262)):
        q=P[n];x+=MID;ImageDraw.Draw(im).ellipse((x-9,y-3,x+9,y+3),fill=T('D8A766'));im.alpha_composite(q,(x-q.width//2,y-q.height+1))
    return im
def cloud(k):
    p=pic(46,20,'CFE9F4')
    for x,y,r in(((9,13,6),(20,9,8),(31,11,7),(39,14,4)),((8,14,5),(17,11,7),(27,13,6),(20,13,8)))[k]:p.put(ell(x,y,r,r*.7),ramp(['D9EEF4','F6FCFE','FFFFFF'],.95-.06*(D.YY-y+r*.68)))
    return p.done()
@functools.lru_cache(None)
def base(n,door=0):
    """the stone pyramid that the tiles lie on, n rows high; also where the middle of its bottom row of tiles is"""
    w=n*PX+7;h=n*PX+24;im=Image.new('RGBA',(w,h));d=ImageDraw.Draw(im);ink=T('6B3E1E');cx=w//2;by=h-12-6-13
    for r in range(n):
        y=by-(n-1-r)*PX-12;x0=cx-(r+1)*12-3;x1=cx+(r+1)*12+3
        d.rectangle((x0,y,x1,y+PX+5),fill=T('E9BE7C'),outline=ink);d.rectangle((x0+1,y+1,x1-1,y+3),fill=T('FCE6B0'))
        for j in(0,1):
            yy=y+4+j*13;o=(j+r)%2*8
            d.line((x0+1,yy+12,x1-1,yy+12),fill=T('C99452'))
            for x in range(x0+10+o,x1-3,16):d.line((x,yy,x,yy+11),fill=T('C99452'));d.line((x+1,yy,x+1,yy+11),fill=T('F3CF8E'))
    a=np.array(im);m=(a[...,3]>0)&(np.mgrid[0:h,0:w][1]>cx+(np.mgrid[0:h,0:w][0]*.10));a[m,:3]=(a[m,:3]*np.array([.90,.84,.80])).astype(np.uint8);im=Image.fromarray(a);d=ImageDraw.Draw(im)
    d.rectangle((0,h-13,w-1,h-1),fill=T('C48A4C'),outline=ink);d.rectangle((1,h-12,w-2,h-9),fill=T('F8E2B0'));
    for x in range(12,w-3,18):d.line((x,h-8,x,h-2),fill=T('9C6430'))
    if door:
        y1=h-13;d.rectangle((cx-37,y1-66,cx+37,y1),fill=T('FCE6B0'),outline=ink);d.rectangle((cx-41,y1-74,cx+41,y1-64),fill=T('F7B733'),outline=ink)
        for i in range(13):d.rectangle((cx-38+i*6,y1-71,cx-35+i*6,y1-67),fill=T(('1FA39C','F2604F')[i%2]))
        d.rectangle((cx-31,y1-63,cx+31,y1),fill=T('3A2230'),outline=ink)
    return im,(cx,by)
def tray(red=0):
    im=Image.new('RGBA',(178,42));d=ImageDraw.Draw(im);ink=T('4A2516')
    d.rounded_rectangle((0,3,177,41),5,fill=T('B4601F'),outline=ink);d.rounded_rectangle((0,0,177,37),5,fill=T('F7B733'),outline=ink)
    d.line((4,1,173,1),fill=T('FFEE9A'));d.line((4,36,173,36),fill=T('D98A22'))
    for i in range(29):d.rectangle((3+i*6,38,5+i*6,39),fill=T(('1FA39C','F2604F')[i%2]))
    d.rectangle((3,2,174,35),fill=T('8A4A22'))
    for i in range(7):
        x=5+i*24;d.rectangle((x,3,x+23,34),fill=T('B4483A' if red else '6E3A1E'));d.rectangle((x+1,5,x+22,33),fill=T('D86A54' if red else 'A8683A'))
    return im
def chest():
    p=pic(56,46,'4A2516');X,Y=D.XX,D.YY
    m=poly([(6,17),(50,17),(48,2),(8,2)]);p.put(m,ramp(['7A3A1C','A85A2C','D08444'],.75-.05*(Y-2)));p.on((abs(X-14)<2)|(abs(X-42)<2),'FFCB3D')
    r=random.Random(3)
    for i in range(34):
        x=r.uniform(10,46);y=19-7*math.sin(math.pi*(x-6)/44)+r.uniform(0,7);q=ell(x,y,3,2.4);p.edge(q,'A8641A',.6);p.put(q,ramp(GOLD,.9-.12*(Y-y+2)))
    for x,y,c,l in((17,15,'F2604F','FFC0B0'),(38,15,'8E4CE0','E8D4FF'),(28,10,'2CC4B8','C8FFF4')):q=poly([(x-4,y),(x-2,y-3),(x+2,y-3),(x+4,y),(x,y+5)]);p.edge(q,None,.7);p.put(q,c);p.on(poly([(x-4,y),(x-2,y-3),(x,y-3),(x-1,y)]),l)
    m=poly([(5,21),(51,21),(49,43),(7,43)]);p.edge(m);p.put(m,ramp(['8A4420','B8662F','E09A52'],1-.035*(Y-20)));p.on(m&((abs(X-14)<2.4)|(abs(X-42)<2.4)|(Y<24)|(Y>40.5)),'FFCB3D');p.on(m&(((Y-30)%7)<.6)&(abs(X-14)>2.4)&(abs(X-42)>2.4),'7A3A1C')
    q=ell(28,28,5,5);p.edge(q);p.put(q,'FFE27A');p.on(ell(28,29.4,2,1.6)|ell(25.6,27,.8,1)|ell(28,26,.8,1)|ell(30.4,27,.8,1),'8A4420');return p.done()
SH=L('harvest/burrow_cats')
@functools.lru_cache(None)
def cat(row,f):
    """short paws, no flower: 48x56, feet at (24,54). f: 0, 1 idle, 2 happy, 3 sad (from the Fruit Shooter)"""
    a=np.array(SH.crop((f*48,row*56,f*48+48,row*56+56)));ax,y1,x0=(47,44,32) if f<3 else (48,46,34)
    a[:y1,x0:]=0
    for x in range(x0,40):a[18:y1,x]=a[18:y1,ax-x]
    return Image.fromarray(a)
@functools.lru_cache(None)
def wearer(kind,f):
    """0 shemagh on the white cat, 1 fez on the orange one, 2 pharaoh's cloth on the black one"""
    im=cat((2,0,1)[kind],f).copy();y=(22,22,21,27)[f];c=23.9 if f<3 else 24.4;p=pic(48,56,'2A1F1A');X,Y=D.XX,D.YY
    if kind==1:
        m=poly([(c-5.4,y+3.5),(c-4,y-5),(c+4,y-5),(c+5.4,y+3.5)])|ell(c,y+3.5,5.4,1.5);p.put(m,ramp(['A8242A','E5423C','FF7A66'],.75-.09*(X-c)));p.on(ell(c,y-4.6,3.8,1.),'FF9A86')
        p.put(tube([(c,y-4.8),(c+5.4,y-3.4),(c+6,y+1)],.6),'FFCB3D');p.put(tube([(c+6,y+1),(c+6,y+3)],1.1),'FFE98A')
    else:
        hd=ell(c,y+6.5,11.6,10)&(Y<y+7.2);hd|=poly([(c-10.5,y-2.6),(c-10.8,y+5),(c-4,y+1)])|poly([(c+10.5,y-2.6),(c+10.8,y+5),(c+4,y+1)])
        side=np.zeros(X.shape,bool)
        for s in(-1,1):side|=poly([(c+s*9.4,y+4),(c+s*11.8,y+5),(c+s*(13 if kind==2 else 12.2),y+18.5),(c+s*8.2,y+18.5),(c+s*9.6,y+12)])
        m=hd|side
        if kind==0:
            p.put(m,'FFFFFF');p.on(m&((np.floor(X)+np.floor(Y))%2<1)&(np.floor(Y)%2<1),'E2483F');p.on(m&(X>c+7),'C9A8A8',.25);b=m&(Y>y+3.4)&(Y<y+6);p.on(b,'2E2624');p.on(b&(Y<y+4.4),'6A5A50')
        else:
            st=np.floor((Y+np.abs(X-c)*.25)/1.7)%2<1;p.put(m,ramp(GOLD,.85-.02*(X-c+8)));p.on(m&st,'2F62C8');b=hd&(Y>y+4.6);p.on(b,'FFCB3D');q=tube([(c,y+5),(c,y)],1.1);p.edge(q,None,.7);p.put(q,'3CCFBE');p.on(ell(c,y-.2,1.3,1.1),'F2604F')
    im.alpha_composite(p.done());return im
def sheet(cols,rows,w,h,f):
    im=Image.new('RGBA',(cols*w,rows*h))
    for c in range(cols):
        for r in range(rows):im.paste(f(c,r),(c*w,r*h))
    return im
def stone(c):
    im=Image.new('RGBA',(175,192));b,(x,y)=base((5,7)[c//2],c%2);im.alpha_composite(b,(87-x,192-b.height));assert 192-b.height+y==161;return im
def menu(bk):
    """140x56: a corner of the pyramid over the tray; its square middle has to work alone"""
    im=bk.crop((MID+20,96,MID+160,152));d=ImageDraw.Draw(im);P=lambda i,x,y:im.alpha_composite(i,(max(0,x),max(0,y)),(max(0,-x),max(0,-y)))
    P(stone(2).crop((0,40,175,192)),-17,8)
    for r,line in enumerate(('gem lotus','scarab cat fish','palm eye urn sun')):
        L_=line.split()
        for c,k in enumerate(L_):P(tile(k),58+c*24-(len(L_)-1)*12,-10+r*24)
    P(tile('cat',0,1),46,6);return im
if __name__=='__main__':
    O=REPO+'assets/desert/pyramid_';bk=back();bk.save(O+'back.png');sheet(4,1,175,192,lambda c,r:stone(c)).save(O+'stone.png')
    sheet(12,4,25,31,lambda c,r:tile(KINDS[c],(0,0,4,2)[r],r==1)).save(O+'tiles.png');sheet(2,1,178,42,lambda c,r:tray(c)).save(O+'tray.png')
    sheet(4,3,48,56,lambda c,r:wearer(r,c)).save(O+'cats.png');chest().save(O+'chest.png');sheet(2,1,46,20,lambda c,r:cloud(c)).save(O+'clouds.png');menu(bk).save(O+'menu.png')
