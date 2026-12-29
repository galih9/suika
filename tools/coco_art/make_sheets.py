# Art of Lucky Coco, the Summer Melon Island's shell game (scenes/summer/coco_game.gd). Uses tools/sip_art/drinks.py and
# the island's own pictures. Run from the project folder (needs numpy, scipy and Pillow):
#   python3 tools/coco_art/make_sheets.py
# It writes to assets/summer. Never run it over pictures that were edited by hand.
#
#   coco_back.png   560x390: sky, volcano and beach. The middle of the screen starts at x 190.
#   coco_table.png  180x390: the table with its cloth and the empty sign, to put over the cats.
#   coco_shells.png 48x44, 4 columns: a shell on the table, then tipped back further and further. Its foot is at (24, 40).
#   coco_fruits.png 28x28, 6 columns, foot at (14, 25).
#   coco_cats.png   48x64, 4 columns (still, blink, happy, sad), 3 rows (the one who shuffles, two who watch).
#   coco_hearts.png 17x16, 2 columns: full, lost.
#   coco_hand.png   30x44: the hand on the how-to card.
#   coco_menu.png   140x56, the game's picture in the island's menu
import sys,math,random
import numpy as np
from scipy.ndimage import distance_transform_edt as edt
from PIL import Image,ImageDraw
import os
REPO=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/'
sys.path.insert(0,REPO+'tools/sip_art')
import drinks as D
from drinks import Pic,rgb,ramp,ell,poly,tube
W,H=180,390;OUT=REPO+'assets/summer/';BW,BX=560,190
L=lambda n:Image.open(REPO+'assets/'+n+'.png').convert('RGBA')
def pic(w,h,line):D.size(w,h);return Pic(line)
HUSK=['4A2A17','6B3F22','8E5A32','B47A48','D6A066'];LN='3A1D10'
CR=['CDB79A','EADBC0','FFF6E4','FFFFFF']
def shell(k):
    """half a coconut, open side down. k 0: on the table, 1: tipped back so the white inside shows. 48x44, foot centre (24,40)"""
    p=pic(48,44,LN);X,Y=D.XX,D.YY;cx=24;R=18.5
    ry=R*.34;cy=40-ry                                      # the rim
    if k<.05:
        top=8.;m=(((X-cx)/R)**2+(np.minimum(Y-cy,0)/(cy-top))**2<=1)&(Y<=cy)|ell(cx,cy,R,ry)
        rim=None
    else:
        ry=ry+(R*.62-ry)*k;cy=40-ry;top=8+3.*k
        m=(((X-cx)/R)**2+(np.minimum(Y-cy,0)/(cy-top))**2<=1)&(Y<=cy)|ell(cx,cy,R,ry);rim=ell(cx,cy,R,ry)
    u=(X-cx)/R;v=(Y-cy)/(cy-top);z=np.sqrt(np.clip(1-u*u-np.minimum(v,0)**2,0,1))
    s=.52-.34*u-.30*(v+.5)+.12*z
    an=np.arctan2(X-cx,(Y-top+7));                         # fibres run from the crown to the rim
    s=s+.10*np.sin(an*34+1.6*np.sin(Y*.55+an*5))*(Y>top+3)+.05*np.sin(an*71+Y*.3)
    p.put(m,ramp(HUSK,s))
    r=random.Random(4)
    for i in range(17):                                    # loose hairs
        a=r.uniform(-1.05,1.05);q=r.uniform(.3,.75);l=r.uniform(.12,.25)
        pt=lambda t:(cx+math.sin(a)*R*min(1,t*1.12),top+(cy+ry*.8-top)*(1-math.cos(t*1.45)) + 0)
        p.on(tube([pt(q),pt(q+l)],.42)&m,HUSK[4] if a<.1 else HUSK[0],.8)
    if k<.5:                                               # the three eyes of the coconut
        for x,y,w in((-4.6,18.4,1.9),(4.6,18.4,1.9),(0,24,2.2)):
            y=y-2.5*k*2;p.on(ell(cx+x,y,w+1,w+.9),HUSK[3],.75);p.on(ell(cx+x,y,w,w*.95),'2B140B');p.on(ell(cx+x-.6,y-.7,.55,.5),HUSK[3])
    p.on(((u+.50)/.13)**2+((Y-(top+8.5))/4)**2<=1,'F3C98E',.75)
    if rim is None:
        band=m&~(((X-cx)/R)**2+((Y+1.7-cy)/ry)**2<=1)&(Y>cy);p.on(band,ramp(CR,.75-.35*u))
        p.on(m&(Y>cy)&(((X-cx)/R)**2+((Y+2.6-cy)/ry)**2>1)&~band,HUSK[0],.8)
    else:
        p.edge(rim);p.put(rim,ramp(CR,.8-.3*u-.2*(Y-cy)/ry));h=ell(cx,cy,R-3,ry-2.4)
        p.on(h,ramp(['A98F70','D8C3A2','F4E7CF','FFFDF5'],.38+.32*u+.42*(Y-cy)/ry));p.on(h&~ell(cx+.6,cy+1.6*k,R-3,ry-2.4),'B79C7B',.8)
    return p.done()
def fruit(k):
    """28x28, foot centre (14,25)"""
    p=pic(28,28,{'straw':'6E1626','orange':'7A3410','grape':'3B1F5C','melon':'173A26','pine':'6B3A10','cherry':'5E1024'}[k]);X,Y=D.XX,D.YY
    if k=='straw':
        D.berry(p,14,15.6,8.7)
        for a,b in((-.1,.1),(.05,.95),(-.6,.0),(.62,.02),(.02,.4)):p.on(ell(14+a*8.7,16+b*8.7-1,.5,.75),'FFE08A')
    if k=='orange':
        p.ball(14,15.8,9.2,['D9620E','F58A1E','FFAC3C','FFD482'])
        for i in range(14):a=i*2.4;r=1.9*i**.5+1;p.on(ell(14+math.cos(a)*r,16+math.sin(a)*r,.42,.42),'D9620E',.55)
        p.put(ell(14,7.4,1.3,.9),'4C7A2A');D.leaf(p,14.4,7.4,21,3.8,2.1)
    if k=='grape':
        g=['4B1F8A','7335B8','9C59DE','D0A4FA']
        for x,y in((8,11),(14,10.4),(20,11),(11,16),(17,16),(14,21)):p.ball(x,y,3.9,g)
        p.put(tube([(14,7),(14.6,3.2)],.8),'7A4A24');D.leaf(p,14.6,5.6,21.6,3.6,2.)
    if k=='melon':
        m=p.ball(14,15.6,9.8,['2C7A3A','43A047','6CC152','A5DE74'],ry=9.2,shine=False);u=np.clip((X-14)/(9.8*np.sqrt(np.clip(1-((Y-15.6)/9.2)**2,.02,1))),-1,1);an=np.arcsin(u)
        for q in(-1.1,-.55,0,.55,1.1):p.on(m&(np.abs(an-q-.07*np.sin(Y*1.1+q*9))<.13),'1F6636')
        p.on(ell(10,10.6,1.9,1.4),'E4FFC8',.85);p.put(tube([(14,6.6),(15,3.6),(17,3.4)],.8),'4C7A2A')
    if k=='pine':
        for x1,y1 in((7.6,4.4),(20.4,4.4),(10.8,1.8),(17.2,1.8),(14,1)):D.leaf(p,14,11.5,x1,y1,1.9,('2F7D35','5DB548'))
        m=ell(14,17.2,7,8);p.edge(m);p.put(m,ramp(['CF7F12','F0A822','FFCB48','FFE88E'],.62-.045*(X-14)-.04*(Y-17)))
        for s in(-1,1):p.on(m&(np.abs(((X-14)*s+(Y-17)*.9)%4.6-2.3)<.42),'C4740E',.75)
    if k=='cherry':
        p.put(tube([(9,16),(11,9),(17,3.6)],.75),'5C8A2E');p.put(tube([(19.4,17),(18.4,9),(17,3.6)],.75),'5C8A2E');D.leaf(p,16.6,4.4,9.4,2.8,1.9)
        for x,y in((8.6,18.4),(19.6,19)):p.ball(x,y,5.6,['8E1230','C91F38','EC4450','FF9A94'])
    return p.done()
FR=['straw','orange','grape','melon','pine','cherry']
def cat(s,fr,hat):
    """the dealer gets a straw hat, the guests a flower garland"""
    low={0:0,1:0,2:-1,3:5}[fr];a=np.array(s)
    im=Image.new('RGBA',(48,64));im.alpha_composite(Image.fromarray(a),(0,8));p=pic(48,64,'5E3018');X,Y=D.XX,D.YY;cx=23;y=32+low
    if hat:
        b=ell(cx,y+1,15.5,4.2);p.put(b,ramp(['B98234','DDAA4C','F6D274','FFECA8'],.8-.03*(X-cx+6)-.10*(Y-y)))
        c=(np.abs((X-cx)/8.4)**2.6+np.abs((Y-y+0)/9.6)**2.6<=1)&(Y<y+.9);p.edge(c);p.put(c,ramp(['B98234','DDAA4C','F6D274','FFECA8'],.8-.05*(X-cx+4)-.03*(Y-y+8)))
        for i in range(-14,15,3):p.on(b&~c&(np.abs(X-cx-i-(Y-y)*i*.05)<.4),'C8923C',.7)
        p.on(c&(Y>y-3.4),ramp(['B02438','E8415A','FF7C8A'],.7-.05*(X-cx)))
        p.ball(cx+6,y-2.4,2.4,['E85C92','FF9DBB','FFD9E6'],shine=False);p.on(ell(cx+6,y-2.4,.9,.9),'FFD23E')
    else:
        n=47+low
        for i in range(7):
            t=(i-3)/3.;x=cx+t*7.4;q=n+4.2*(1-t*t);c=[['E85C92','FF9DBB','FFD9E6'],['E8A41E','FFD23E','FFF0A0'],['DDE8F0','FFFFFF','FFFFFF']][i%3];p.ball(x,q,1.75,c,shine=False,line='8A3A5A')
    im.alpha_composite(p.done());return im
def shadow(im,cx,cy,rx,ry,c=(120,84,40,70)):
    s=Image.new('RGBA',im.size);ImageDraw.Draw(s).ellipse((cx-rx,cy-ry,cx+rx,cy+ry),fill=c);im.alpha_composite(s)
def paste(im,i,x,y):
    l=max(0,-x);u=max(0,-y);im.alpha_composite(i.crop((l,u,i.width,i.height)),(x+l,y+u))
T0,T1=158,318                                                # table top: back and front edge
def side(y):return 9-8*(y-T0)/(T1-T0)
def scene():
    im=Image.new('RGBA',(BW,H));yy,xx=np.mgrid[0:H,0:BW];xx=xx-BX
    im.paste(Image.fromarray(ramp(['FFF3D6','CDEFF6','93DAF2','5CBFEC'],1-yy/98.).astype(np.uint8)),(0,0))
    p=pic(BW,110,'FFFFFF')
    for x,y,r in((-150,38,8),(-138,33,12),(-122,38,9),(-70,66,7),(-60,63,9),(-49,66,6),(10,60,8),(21,56,11),(34,61,8),(150,49,7),(161,45,10),(174,50,8),(238,70,7),(249,66,10),(262,70,7),(306,40,9),(320,35,13),(336,41,9)):p.put(ell(x+BX,y,r,r*.62),'FFFFFF')
    c=np.array(p.done());c[...,3]=c[...,3]*.85;im.alpha_composite(Image.fromarray(c.astype(np.uint8)))
    a=np.array(im);sea=ramp(['8FE6E0','4CC9DC','2FA6D8','2A8CCB'],1-(yy-92)/26.);g=(yy>=92)&(yy<122);a[g,:3]=sea[g];im=Image.fromarray(a)
    r=random.Random(2);d=ImageDraw.Draw(im)
    for i in range(150):
        x,y=r.randrange(-4,BW),r.randrange(94,116);d.line((x,y,x+r.randrange(2,7),y),fill=(214,247,250,255) if r.random()<.6 else (60,150,206,255))
    m=L('merge/summer_3').crop((160,100,470,305));k=.60;m=m.resize((round(m.width*k),round(m.height*k)),Image.Resampling.LANCZOS)
    q=np.array(m).astype(float);q[...,:3]=q[...,:3]*.86+rgb('C8EEF4')*.14;q[...,3]=np.where(q[...,3]>120,255,0);paste(im,Image.fromarray(q.astype(np.uint8)),BX-4,40)
    # the beach
    a=np.array(im);top=120+2*np.sin(xx*.045+.5)+1.2*np.sin(xx*.13);v=.66+.14*np.sin(yy*.09+1.2*np.sin(xx*.035))+.08*np.sin(xx*.06+yy*.04)
    g=yy>top;a[g,:3]=ramp(['DDB56C','EFCF88','F8E0A0','FCEBB8'],v)[g];e=(yy>top)&(yy<=top+1);a[e,:3]=rgb('FFF6DA');im=Image.fromarray(a)
    for i in range(530):
        x,y=r.randrange(1,BW-2),r.randrange(126,H-2);im.putpixel((x,y),r.choice([(221,181,108,255),(255,246,216,255),(212,168,96,255)]))
    pal=L('merge/decor_palm').crop((0,0,32,57));fl=lambda i:i.transpose(Image.FLIP_LEFT_RIGHT);sun=L('merge/decor_beach');cas=L('merge/decor_sandcastle')
    T=[(pal,x,y,f) for x,y,f in((-9,74,0),(155,72,1),(7,86,1),(143,88,0),(-46,70,1),(-30,84,0),(-92,76,0),(-128,70,1),(-150,88,0),(-184,74,1),(192,72,0),(178,92,1),(228,78,1),(262,70,0),(286,90,1),(318,74,0),(342,86,1))]
    T+=[(sun,-100,150,0),(sun,212,146,1),(sun,-172,240,1),(sun,290,236,0),(cas,-70,262,0),(cas,206,274,1)]
    for t,x,y,f in sorted(T,key=lambda q:q[2]+q[0].height):
        if t is pal:shadow(im,BX+x+16,y+55,12,3)
        paste(im,fl(t) if f else t,BX+x,y)
    r=random.Random(12)
    for i in range(26):                                      # shells and starfish on the sand at the sides
        x=r.choice([r.randrange(-186,-14),r.randrange(196,360)])+BX;y=r.randrange(300,380);c=r.choice([('E88AA4','FFC9D4'),('E0602E','FF9A5A'),('DDE8F0','FFFFFF')])
        for dx,dy,w in((0,0,3),(-1,1,5),(0,2,3)):ImageDraw.Draw(im).line((x+dx,y+dy,x+dx+w-1,y+dy),fill=tuple(int(v) for v in rgb(c[dy!=0]))+(255,))
    return im
def table():
    """a bamboo table with a cloth like a slice of watermelon: green edge, white line, pink"""
    im=Image.new('RGBA',(W,H));p=pic(W,H-150,'5E3018');X,Y=D.XX,D.YY+150
    BB=['9A6424','C98F3A','E9BC5C','FBE09A']
    for x in(13,167):                                         # legs
        m=(np.abs(X-x)<5)&(Y>T1)&(Y<374);p.put(m,ramp(BB,.75-.09*(X-x)))
        for y in(338,356):p.on(m&(np.abs(Y-y)<.7),'8A561E')
    sx=9-8*(Y-T0)/(T1-T0);m=(X>sx)&(X<W-sx)&(Y>T0)&(Y<T1);p.put(m,ramp(BB,.70+.06*np.sin(Y*.4)))
    f=(X>1)&(X<W-1)&(Y>=T1-1)&(Y<T1+9);p.edge(f);p.put(f,ramp(BB,.95-.075*(Y-T1)));
    for x in(20,64,116,160):p.on(f&(np.abs(X-x)<.8),'8A561E');p.on(f&(np.abs(X-x-1.4)<.5),BB[3])
    C=['E8788C','F58E9C','FFA9B0','FFC6C8'];e=4.5
    c=(X>sx+e)&(X<W-sx-e)&(Y>T0+3)&(Y<T1-3);p.edge(c);v=.55+.05*np.sin(X*.05+Y*.03)+.05*np.sin(Y*.07);p.put(c,ramp(C,v))
    u=(X-90)/(W/2-sx-e);t=(Y-T0-3)/(T1-T0-6)
    dist=np.minimum((1-np.abs(u))*82,np.minimum(Y-T0-3,T1-3-Y));p.on(c&(dist>2.4)&(dist<4),'FFFFFF',.9);p.on(c&(dist<2.4),'4FA648');p.on(c&(dist<1.1),'2C7038')
    p.on(c&(dist>5.2)&(dist<6),'FFFFFF',.55)
    for x,y in((30,190),(150,190),(90,172),(24,296),(156,296),(90,308),(60,234),(120,234)):   # pale hibiscus, faint
        for i in range(5):
            a=i*1.2566+x;p.on(ell(x+math.cos(a)*4,y-150+math.sin(a)*3.1,2.9,2.2)&c,C[3],.55)
        p.on(ell(x,y-150,1.3,1),'FFF0EC',.8)
    # grass fringe
    r=random.Random(8)
    for i in range(62):
        x=5+i*2.78;h=r.uniform(17,23);g=tube([(x,T1-141.5),(x+r.uniform(-1.4,1.4),T1-141.5+h)],1.5);p.put(g,ramp(['B07F2C','D9A942','F2CF6C'],r.uniform(.25,.95)*np.ones(X.shape)-.02*(Y-T1-8)+.2))
    q=(X>3)&(X<W-3)&(np.abs(Y-T1-9.5)<1.5);p.edge(q);p.put(q,'E8415A')
    im2=Image.new('RGBA',(W,H));im2.alpha_composite(p.done(),(0,150));return im2
def sign():
    p=pic(136,26,'5E3018');X,Y=D.XX,D.YY;m=(np.abs((X-68)/66)**9+np.abs((Y-13)/11.6)**5<=1);p.put(m,ramp(['A8662E','C98544','E3A761','F3C685'],.72+.05*np.sin(X*.12+Y*.7)-.03*(Y-10)+.05*np.sin(Y*1.3)))
    for x in(7,129):p.on(ell(x,13,1.4,1.4),'5E3018');p.on(ell(x-.4,12.6,.6,.6),'FFE9C4')
    return p.done()
def bits(im):
    """things lying in the sand in front"""
    p=pic(40,30,'8A3A1A');X,Y=D.XX,D.YY
    m=np.zeros(X.shape,bool)
    for i in range(5):a=i*1.2566-1.5;m|=D.poly([(20+math.cos(a)*10,15+math.sin(a)*8),(20+math.cos(a+1.3)*4,15+math.sin(a+1.3)*3.4),(20+math.cos(a-1.3)*4,15+math.sin(a-1.3)*3.4)])
    m|=ell(20,15,5,4);p.put(m,ramp(['E0602E','FF8A4A','FFB47A'],.8-.05*(X-14)-.03*(Y-8)));
    for i in range(5):a=i*1.2566-1.5;p.on(ell(20+math.cos(a)*4.5,15+math.sin(a)*3.6,.7,.6),'FFE0B8')
    shadow(im,BX+150,383,10,2);paste(im,p.done(),BX+130,367)
    p=pic(26,20,'8A4A5E');X,Y=D.XX,D.YY;m=(ell(13,15,10,12)&(Y<15))|poly([(10,13),(16,13),(15.4,17.6),(10.6,17.6)]);p.put(m,ramp(['E88AA4','FFB9C8','FFE6EC'],.85-.05*(X-6)-.02*Y))
    for i in range(-2,3):p.on(tube([(13,16),(13+i*4.2,4+abs(i)*1.6)],.45)&m,'D0708E',.9)
    shadow(im,BX+40,384,10,2);paste(im,p.done(),BX+27,366);return im
def finger():
    """the hand that taps in the film"""
    p=pic(30,44,'3A2430');X,Y=D.XX,D.YY;C=['D6DCEA','F1F4FA','FFFFFF']
    m=tube([(12,5),(12,22)],3.6)|(np.abs((X-16)/9.6)**3+np.abs((Y-26)/10)**3<=1);p.put(m,ramp(C,1-.05*(X-6)))
    for x in(16.4,20.8):p.on(tube([(x,17.6),(x,22)],.45),'3A2430')
    m=tube([(8,29),(4.6,23)],2.7);p.edge(m);p.put(m,C[2]);p.on(ell(9.5,27,3,3.4),'FFFFFF')
    m=(np.abs(X-16)<8.4)&(np.abs(Y-38.4)<3.6);p.edge(m);p.put(m,ramp(['B02438','E8415A','FF7C8A'],.8-.05*(X-9)));return p.done()
def heart(on):
    p=pic(17,16,'5E1024' if on else '4A4458');m=ell(5.4,6,4.1,4)|ell(11.6,6,4.1,4)|poly([(1.9,8),(15.1,8),(8.5,14.6)]);p.put(m,ramp(['B8203C','EE4058','FF7C8A'] if on else ['6A6478','8A849A','A8A2B6'],.85-.05*(D.XX-4)-.04*(D.YY-3)))
    if on:p.on(ell(5,5,1.5,1.2),'FFFFFF',.9)
    return p.done()
def menu():
    """the game's picture in the island's menu"""
    v=Image.new('RGBA',(140,56));v.paste(Image.open(OUT+'coco_back.png').crop((BX+20,98,BX+160,154)),(0,0));C=Image.open(OUT+'coco_cats.png');S=Image.open(OUT+'coco_shells.png');F=Image.open(OUT+'coco_fruits.png')
    for r,x in((1,23),(2,70)):paste(v,C.crop((96,r*64,144,r*64+64)),x,-20)
    v.paste(Image.open(OUT+'coco_table.png').crop((20,158,160,190)),(0,24))
    for x,k in((24,0),(116,0),(70,3)):
        shadow(v,x,52,19,4,(120,28,60,87))
        if k:paste(v,F.crop((4*28,0,5*28,28)),x-14,27);paste(v,S.crop((k*48,0,k*48+48,44)),x-24,-9)
        else:paste(v,S.crop((0,0,48,44)),x-24,13)
    for x,y in((0,0),(139,0),(0,55),(139,55)):
        for dx in range(3):
            for dy in range(3-dx):v.putpixel((x+(dx if x==0 else -dx),y+(dy if y==0 else -dy)),(0,0,0,0))
    return v
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    bits(scene()).convert('RGB').save(OUT+'coco_back.png');tb=table();tb.alpha_composite(sign(),(22,328));tb.save(OUT+'coco_table.png')
    s=Image.new('RGBA',(48*4,44))
    for i,k in enumerate((0,.35,.7,1)):s.alpha_composite(shell(k),(i*48,0))
    s.save(OUT+'coco_shells.png');s=Image.new('RGBA',(28*6,28))
    for i,k in enumerate(FR):s.alpha_composite(fruit(k),(i*28,0))
    s.save(OUT+'coco_fruits.png');B=L('harvest/burrow_cats');s=Image.new('RGBA',(192,192))
    for r,hat in((0,1),(1,0),(2,0)):
        for f in range(4):s.alpha_composite(cat(B.crop((f*48,r*56,f*48+48,r*56+56)),f,hat),(f*48,r*64))
    s.save(OUT+'coco_cats.png');finger().save(OUT+'coco_hand.png');s=Image.new('RGBA',(34,16));s.alpha_composite(heart(1));s.alpha_composite(heart(0),(17,0));s.save(OUT+'coco_hearts.png')
    menu().save(OUT+'coco_menu.png')
