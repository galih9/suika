# The three rooms of Ghost Light, seen from the front: library, dining room, music room. 240 x 400, pixel for pixel;
# the game's own 180 px are the middle. Calm, real old rooms: the fun is in the cats and ghosts.
import math,random
import numpy as np
from PIL import Image,ImageDraw
W,H=240,400
CEIL,RAIL,FLOOR=78,244,292            # where the wall starts, its panels start, the floor starts
def hx(s):s=s.lstrip('#');return tuple(int(s[i:i+2],16) for i in(0,2,4))
def mix(a,b,k):return tuple(round(x+(y-x)*k) for x,y in zip(hx(a) if isinstance(a,str) else a,hx(b) if isinstance(b,str) else b))
WOOD=['2E1A14','4A2A1C','6A3E26','8A5634','AC7448'];LINE='24140F'
BRASS=['7A5418','B98526','E6B840','FFE28C']
class Room:
    def __init__(s,paper,paper2,seed):
        s.im=Image.new('RGB',(W,H));s.d=ImageDraw.Draw(s.im);s.moon=Image.new('L',(W,H));s.r=random.Random(seed);d=s.d
        # ceiling: beams and boards
        d.rectangle((0,0,W,CEIL),fill='#5A3A28')
        for y in range(0,CEIL,9):d.line((0,y,W,y),fill='#46291C')
        for x in range(-6,W,42):s.box(x,0,x+13,CEIL-6,WOOD,2)
        s.box(-2,CEIL-9,W+1,CEIL,WOOD,3);d.line((0,CEIL-5,W,CEIL-5),fill='#4A2A1C')
        # wallpaper: soft stripes and small leaves
        d.rectangle((0,CEIL+1,W,RAIL),fill='#'+paper)
        for x in range(0,W,20):d.rectangle((x,CEIL+1,x+9,RAIL),fill='#'+paper2)
        lf=mix(paper,'FFFFFF',.13)
        for j,y in enumerate(range(CEIL+10,RAIL,17)):
            for x in range(4+(j%2)*10,W,20):
                d.point([(x,y-2),(x,y-1),(x,y),(x,y+1),(x-2,y-1),(x-1,y),(x+2,y-1),(x+1,y),(x-1,y+2),(x+1,y+2)],fill=lf)
        for y in range(CEIL+1,CEIL+6):d.line((0,y,W,y),fill=mix(paper,'140A10',.42-.07*(y-CEIL)))
        # panels
        d.rectangle((0,RAIL,W,FLOOR),fill='#'+WOOD[2])
        for x in range(-10,W,40):s.panel(x+4,RAIL+9,x+35,FLOOR-11)
        s.box(-2,RAIL-1,W+1,RAIL+4,WOOD,3);s.box(-2,FLOOR-7,W+1,FLOOR,WOOD,3)
        # floor boards, running to the back
        d.rectangle((0,FLOOR+1,W,H),fill='#8A5838')
        for i in range(-14,15):
            a,b=120+i*17,120+i*34;c=mix('8A5838','A06A44',s.r.random())
            d.polygon([(a,FLOOR+1),(a+17,FLOOR+1),(b+34,H),(b,H)],fill=c);d.line((a,FLOOR+1,b,H),fill='#603822')
            for _ in range(2):
                k=s.r.random();y=FLOOR+4+k*k*100;q=(y-FLOOR)/(H-FLOOR);d.line((a+(b-a)*q,y,a+17+(b+17-a)*q,y),fill='#6E4229')
        for y in range(FLOOR+1,FLOOR+6):
            for x in range(W):s.im.putpixel((x,y),mix(s.im.getpixel((x,y)),'1A0C08',.45-.08*(y-FLOOR)))
    def box(s,x0,y0,x1,y1,c,m=2):
        """a block lit from the upper left"""
        d=s.d;d.rectangle((x0,y0,x1,y1),fill='#'+LINE)
        if x1-x0>1 and y1-y0>1:
            d.rectangle((x0+1,y0+1,x1-1,y1-1),fill='#'+c[m]);d.line((x0+1,y0+1,x1-1,y0+1),fill='#'+c[min(m+1,len(c)-1)]);d.line((x0+1,y0+1,x0+1,y1-1),fill='#'+c[min(m+1,len(c)-1)])
            d.line((x0+1,y1-1,x1-1,y1-1),fill='#'+c[max(m-1,0)]);d.line((x1-1,y0+2,x1-1,y1-1),fill='#'+c[max(m-1,0)])
    def panel(s,x0,y0,x1,y1,c=WOOD):
        d=s.d;d.rectangle((x0,y0,x1,y1),fill='#'+c[1]);d.rectangle((x0+1,y0+1,x1,y1),fill='#'+c[3]);d.rectangle((x0+1,y0+1,x1-1,y1-1),fill='#'+c[2])
        d.rectangle((x0+4,y0+4,x1-4,y1-4),outline='#'+c[1]);d.line((x0+4,y0+4,x1-4,y0+4),fill='#'+c[3])
    def rug(s,a,b,c):
        d=s.d;f=lambda k,g:[(120-62+g+k*0,308+g*.6),(120+62-g,308+g*.6),(120+84-g*1.2,372-g*.8),(120-84+g*1.2,372-g*.8)]
        d.polygon(f(0,-1),fill='#3A1418');d.polygon(f(0,0),fill='#'+a);d.polygon(f(0,5),fill='#'+b);d.polygon(f(0,7),fill='#'+a);d.polygon(f(0,14),fill='#'+c)
        for x in range(40,202,5):d.point([(x,373),(x,374)],fill='#E8CFA0')
        for i in range(-3,4):
            x,y=120+i*17,340;d.polygon([(x-5,y),(x,y-4),(x+5,y),(x,y+4)],fill='#'+b);d.polygon([(x-2,y),(x,y-2),(x+2,y),(x,y+2)],fill='#'+a)
    def window(s,x,y,w,h,arch=True,moon=None,curtain=None):
        d=s.d;r=w//2 if arch else 0;m=ImageDraw.Draw(s.moon)
        def shape(dr,g,**k):
            if arch:dr.pieslice((x+g,y+g,x+w-g,y+w-g),180,360,**k)
            dr.rectangle((x+g,y+r+(0 if arch else g),x+w-g,y+h-g),**k)
        shape(d,0,fill='#'+LINE);shape(d,1,fill='#'+WOOD[4]);shape(d,3,fill='#'+WOOD[1]);shape(d,4,fill='#4A6CA8');shape(m,4,fill=255)
        for yy in range(y+4,y+h-3):                       # the night outside, lighter further down
            for xx in range(x+4,x+w-3):
                if s.moon.getpixel((xx,yy)):s.im.putpixel((xx,yy),mix('34508E','7C9CD0',(yy-y)/h))
        if moon:
            mx,my,mr=moon;d.ellipse((mx-mr,my-mr,mx+mr,my+mr),fill='#FFF6D0');d.ellipse((mx-mr+3,my-2,mx-mr+6,my+1),fill='#EADCA8');d.rectangle((mx+2,my+3,mx+4,my+4),fill='#EADCA8')
        for i in range(3):                                 # bare twigs
            bx=x+6+i*(w-12)//2;d.line((bx,y+h-5,bx+(-1)**i*4,y+h-16-i*3),fill='#22345E');d.line((bx+(-1)**i*2,y+h-11,bx-(-1)**i*3,y+h-17),fill='#22345E')
        cx=x+w//2;d.rectangle((cx-1,y+3,cx,y+h-3),fill='#'+WOOD[3])
        for k in range(1,4 if h>70 else 3):yy=y+r+(h-r)*(k-1)//(3 if h>70 else 2)+(0 if arch else (h//4));d.rectangle((x+3,yy,x+w-3,yy+1),fill='#'+WOOD[3])
        s.box(x-4,y+h-1,x+w+4,y+h+4,WOOD,4)
        if curtain:
            c=curtain;top=y-9
            for sd in(0,1):
                for j in range(top,y+h+12):
                    k=(j-top)/(h+21);wd=int(17-9*math.sin(math.pi*min(k*1.35,1))**2 if k<.74 else 9+7*(k-.74)/.26)
                    for i in range(wd):
                        xx=x-9+i if sd==0 else x+w+9-i;f=math.sin(i*1.25+k*2);col=c[1] if f>.35 else c[0] if f<-.45 else c[2]
                        if i==wd-1:col=LINE
                        if 0<=xx<W:s.im.putpixel((xx,j),hx(col));s.moon.putpixel((xx,j),0)
                ty=top+int((h+21)*.72);a=x-9 if sd==0 else x+w;d.rectangle((a,ty,a+9,ty+2),fill='#E6B840')
            s.box(x-13,top-4,x+w+13,top,BRASS,1)
            for a in(x-15,x+w+12):s.box(a,top-6,a+4,top+2,BRASS,2)
    def shadow(s,x0,x1,y=FLOOR+1,n=4):
        for j in range(n):
            for x in range(max(x0+j,0),min(x1+j*2,W)):s.im.putpixel((x,y+j),mix(s.im.getpixel((x,y+j)),'1A0C08',.4-.07*j))
    def books(s,x0,x1,y,h):
        x=x0;C=['8E2F2A','2F5C6E','3E6B3A','B07C2C','5A3A78','7A4A30','A8553A','27466E','C9B48A']
        while x<x1-2:
            w=s.r.choice((3,4,4,5,6));w=min(w,x1-x);k=h-s.r.choice((1,2,3,4,6));c=s.r.choice(C)
            if s.r.random()<.08:x+=w;continue
            s.d.rectangle((x,y-k,x+w-1,y),fill='#'+c);s.d.line((x,y-k,x,y),fill=mix(c,'FFFFFF',.28));s.d.line((x+w-1,y-k,x+w-1,y),fill=mix(c,'000000',.4))
            if w>3:s.d.line((x+1,y-k+3,x+w-2,y-k+3),fill=mix(c,'FFE08A',.6));s.d.line((x+1,y-3,x+w-2,y-3),fill=mix(c,'FFE08A',.5))
            x+=w
    def shelf(s,x0,x1,y0):
        s.shadow(x0+2,x1+3);s.box(x0-3,y0-6,x1+3,y0,WOOD,3);s.box(x0,y0,x1,FLOOR+3,WOOD,2);s.d.rectangle((x0+4,y0+4,x1-4,FLOOR-22),fill='#1E100C')
        n=5;hh=(FLOOR-22-y0-4)/n
        for i in range(n):
            y=round(y0+4+hh*(i+1))-2;s.books(x0+5,x1-4,y-1,round(hh)-4);s.d.rectangle((x0+4,y,x1-4,y+2),fill='#'+WOOD[3]);s.d.line((x0+4,y+2,x1-4,y+2),fill='#'+WOOD[0])
        m=(x0+x1)//2
        for a,b in((x0+3,m-1),(m+1,x1-3)):s.panel(a,FLOOR-18,b,FLOOR);s.d.rectangle(((b-4 if a<m else a+3),FLOOR-10,(b-3 if a<m else a+4),FLOOR-8),fill='#E6B840')
def portrait(s,x,y,w,h,fur,bg,wear):
    p=Image.new('RGB',(w-7,h-7),'#'+bg);d=ImageDraw.Draw(p);c=(w-7)//2;b=h-8
    for j in range(h-7):
        for i in range(w-7):
            if (i+j)%2 and math.hypot(i-c,j-b*.45)>w*.36:p.putpixel((i,j),mix(bg,'000000',.25))
    d.ellipse((c-9,b-7,c+9,b+14),fill='#'+wear);d.polygon([(c-3,b-6),(c+3,b-6),(c,b)],fill='#F4EAD8');dk=mix(fur,'000000',.35)
    for q in(-1,1):d.polygon([(c+q*2,b-22),(c+q*7,b-27),(c+q*8,b-17)],fill='#'+fur);d.point([(c+q*6,b-23),(c+q*6,b-22)],fill='#E89A9A')
    d.ellipse((c-8,b-22,c+8,b-8),fill='#'+fur)
    for q in(-1,1):d.rectangle((c+q*4-(q>0),b-16,c+q*4+(q<0),b-14),fill='#20140E');d.line((c+q*6,b-11,c+q*9,b-12),fill=dk)
    d.point([(c,b-12),(c-1,b-12)],fill='#D8707A');d.line((c-2,b-10,c+1,b-10),fill=dk)
    s.box(x,y,x+w,y+h,BRASS,2);s.d.rectangle((x+3,y+3,x+w-3,y+h-3),fill='#'+LINE);s.im.paste(p,(x+4,y+4))
    for a,e in((x+1,y+1),(x+w-2,y+1),(x+1,y+h-2),(x+w-2,y+h-2)):s.d.rectangle((a,e,a+1,e+1),fill='#FFE28C')
def candle(s,x,y,h=9):
    s.d.rectangle((x-1,y-h,x+1,y),fill='#F6ECD0');s.d.line((x+1,y-h+1,x+1,y),fill='#D6C49A');s.d.line((x,y-h-2,x,y-h-1),fill='#3A2A1A')
def candelabra(s,x,y):
    d=s.d
    for a in(-9,0,9):candle(s,x+a,y-17-(3 if a==0 else 0),8);s.box(x+a-3,y-18-(3 if a==0 else 0),x+a+3,y-15-(3 if a==0 else 0),BRASS,2)
    d.arc((x-9,y-24,x+9,y-6),0,180,fill='#B98526',width=2);d.rectangle((x-1,y-18,x,y-2),fill='#E6B840');s.box(x-6,y-3,x+6,y,BRASS,2)
def library():
    s=Room('3E5A48','466452',1);s.window(92,104,56,112,True,(134,130,9))
    s.shelf(18,80,122);s.shelf(160,222,122)
    s.box(-6,196,4,FLOOR+2,WOOD,3);s.box(236,196,246,FLOOR+2,WOOD,3)
    # a globe and an old bust-sized clock on the shelves
    s.box(38,98,60,115,WOOD,3);s.d.ellipse((42,100,56,114),fill='#F4E8C8',outline='#7A5418');s.d.line((49,107,49,103),fill='#24140F');s.d.line((49,107,52,108),fill='#24140F')
    s.d.ellipse((182,97,199,113),fill='#4E8CA8',outline='#24140F');s.d.ellipse((185,99,192,105),fill='#8AB46A');s.d.ellipse((191,105,197,110),fill='#8AB46A');s.d.rectangle((189,113,192,115),fill='#B98526')
    # desk under the window
    s.shadow(92,150);s.box(88,254,152,260,WOOD,4)
    for a in(91,131):s.box(a,260,a+18,FLOOR+4,WOOD,3);[s.box(a+3,262+k*11,a+15,270+k*11,WOOD,4) or s.d.rectangle((a+8,266+k*11,a+10,266+k*11),fill='#FFE28C') for k in range(3)]
    s.d.rectangle((110,261,130,FLOOR+2),fill='#1E100C');s.books(114,126,253,8);candle(s,97,253,8);s.d.rectangle((134,250,147,253),fill='#F2E6C8');s.d.line((134,253,147,253),fill='#B79E6E');s.d.line((145,249,149,241),fill='#FFFFFF')
    s.rug('7A2A34','C89A4A','5A1E2C');return s
def dining():
    s=Room('6A3338','733A3E',2)
    for x in(12,184):s.window(x,116,44,108,False,(24,140,8) if x<100 else None,['6E5420','B08A34','92702A'])
    # fireplace
    G=['4A444A','6A646A','8C868A','AEA8A8','CCC6C2'];s.shadow(78,166);s.box(76,214,164,FLOOR+3,G,3)
    for j,y in enumerate(range(222,FLOOR,9)):
        s.d.line((78,y,162,y),fill='#6A646A')
        for x in range(82+(j%2)*7,162,14):s.d.line((x,y,x,y+8),fill='#6A646A')
    s.d.rectangle((94,238,146,FLOOR+2),fill='#1A1214');s.d.pieslice((94,226,146,250),180,360,fill='#1A1214')
    for a in(0,1):s.box(100+a*3,282-a*6,140-a*4,288-a*6,WOOD,2)
    for x in range(98,144,6):s.d.line((x,276,x,FLOOR),fill='#4E4850')
    s.d.line((97,276,143,276),fill='#6A646A');s.box(70,206,170,214,G,4)
    candelabra(s,84,205);candelabra(s,156,205)
    portrait(s,98,136,44,54,'E8963E','4A5E50','7A2A34')
    s.box(113,196,127,205,WOOD,3);s.d.rectangle((117,199,123,203),fill='#F4E8C8')
    # chandelier
    d=s.d;d.line((120,60,120,92),fill='#B98526');d.arc((92,78,148,112),0,180,fill='#B98526',width=2);s.box(116,90,124,114,BRASS,2)
    for x in(93,106,134,147):candle(s,x,98 if x in(93,147) else 106,7);s.box(x-3,97 if x in(93,147) else 105,x+3,100 if x in(93,147) else 108,BRASS,2)
    s.rug('2E4C6E','D8B45A','223A58');return s
def music():
    s=Room('4A4470','524C7A',3);s.window(18,112,48,120,True,None,['5A1E34','9A3A54','7C2C44']);s.window(174,112,48,120,True,(197,140,7),['5A1E34','9A3A54','7C2C44'])
    portrait(s,80,128,36,46,'8A8E9C','6A4A34','2F5C6E');portrait(s,124,128,36,46,'F2EAE0','3E5A48','5A3A78')
    # upright piano
    s.shadow(82,166);s.box(78,206,162,212,WOOD,3);s.box(81,212,159,FLOOR+3,WOOD,2);s.panel(85,216,118,240);s.panel(122,216,155,240)
    s.box(76,246,164,256,WOOD,3);s.d.rectangle((80,247,160,252),fill='#F8F2E2')
    for i,x in enumerate(range(80,160,4)):
        s.d.line((x,247,x,252),fill='#C8BCA4')
        if i%7 not in(2,6):s.d.rectangle((x+3,247,x+4,250),fill='#20140E')
    s.d.rectangle((86,258,154,FLOOR-2),fill='#2E1A14');s.panel(90,262,150,FLOOR-6)
    for x in(79,155):s.box(x,256,x+6,FLOOR+3,WOOD,3)
    s.d.rectangle((108,228,132,244),fill='#F6ECD0');s.d.line((120,228,120,244),fill='#B79E6E')
    for y in(232,236,240):s.d.line((110,y,118,y),fill='#8A7A64');s.d.line((122,y,130,y),fill='#8A7A64')
    candelabra(s,92,205);candelabra(s,148,205)
    s.d.ellipse((114,198,126,205),fill='#5E8CB8',outline='#24140F')
    for x,c in((115,'E8607A'),(120,'F2C04A'),(125,'E8607A'),(118,'F4EAD8'),(123,'F4EAD8')):s.d.line((x,197,120,200),fill='#3E6B3A');s.d.rectangle((x-1,190+abs(x-120)//2,x+1,192+abs(x-120)//2),fill='#'+c)
    s.rug('5A2A5E','D8A85A','44204A');return s
def lights(s):
    """the room by lantern light, and the same room in the dark with the moon in its windows"""
    a=np.asarray(s.im).astype(float);warm=np.clip(a*np.array([1.12,1.02,.86])+np.array([8,4,0]),0,255)
    lum=a.mean(-1,keepdims=True);b=a*.55+lum*.45;dark=b*np.array([.24,.26,.40])+np.array([9,10,28]);m=(np.asarray(s.moon)>0)[...,None]
    dark=np.where(m,a*np.array([.60,.64,.74])+np.array([2,6,16]),dark)
    # moonlight on the floor below each window
    f=np.zeros((H,W));w=np.asarray(s.moon)>0;cols=np.nonzero(w.any(0))[0]
    for x in cols:
        for y in range(FLOOR+2,FLOOR+46):
            xx=int(x+(x-120)*.004*(y-FLOOR)+(y-FLOOR)*.35)
            if 0<=xx<W and (y+xx)%2==0:f[y,xx]=1
    dark+=f[...,None]*np.array([14,20,38])*(np.clip(1-(np.arange(H)-FLOOR)/50,0,1)[:,None,None])
    return [Image.fromarray(np.clip(q,0,255).astype('uint8')) for q in(warm,dark)]
ROOMS=(library,dining,music)
if __name__=='__main__':
    o=Image.new('RGB',(W*6,H))
    for i,r in enumerate(ROOMS):
        for j,q in enumerate(lights(r())):o.paste(q,(i*480+j*240,0))
    o.save('/tmp/v/rooms.png')
