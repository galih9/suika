# Ghost cats, guests and lanterns of Ghost Light. Uses tools/sip_art/drinks.py: smooth shapes lit from the upper left,
# reduced to the pixel grid with a tinted outline. The cats are those of the other mini-games (harvest/burrow_cats.png).
import sys,math,os
import numpy as np
from PIL import Image
REPO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','')
sys.path.insert(0,REPO+'tools/sip_art')
import drinks as D
from drinks import rgb,ramp,ell,poly,tube
L=lambda n:Image.open(REPO+'assets/'+n+'.png').convert('RGBA')
def pic(w,h,line):D.size(w,h);return D.Pic(line)
G=56                                     # a ghost's picture is 56 x 56, the middle of its head and body at (28, 27)
KINDS=('plain','shy','big')
LOOK={'plain':(['86AEDA','B4D2F0','DCECFC','FFFFFF'],'5C80B8',1.),'shy':(['6CC0B4','9CE0D0','CDF6EA','FFFFFF'],'3E8E8C',.8),'big':(['A090D8','C6BAF0','E6DEFC','FFFFFF'],'6E5CB0',1.22)}
def ghost(kind,f):
    """0-3 floating, 4 caught in the light, 5 boo!, 6 only its eyes"""
    C,line,z=LOOK[kind];p=pic(G,G,line);X,Y=D.XX,D.YY;cx,cy=28,27;t=f if f<4 else 1
    E=lambda x,y,a,b:ell(cx+x*z,cy+y*z,a*z,b*z);T=lambda ps,r:tube([(cx+x*z,cy+y*z) for x,y in ps],r*z);P=lambda ps:poly([(cx+x*z,cy+y*z) for x,y in ps])
    wide=1.22 if kind=='big' else 1.;boo=f==5;sh=ramp(C,.86-.022*(X-cx+6)/z-.020*(Y-cy+9)/z)
    # the body thins out into a wisp that sways
    y=(Y-cy)/z;x=(X-cx)/z;k=np.clip((y-1)/19,0,1);sway=np.sin(t*math.pi/2+k*3.2)*3.4*k**1.3+k*k*4;w=(9.4*(1-k)**.72+.9)*wide
    body=(np.abs(x-sway)<w)&(y>-3)&(y<20)
    p.put(body,sh)
    for s in(-1,1):                                       # paws: hanging, up in surprise, or up to scare
        a=[(s*6.5*wide,1),(s*11.5*wide,4.5+.8*math.sin(t*1.57+s))] if f<4 or f==6 else [(s*6.5*wide,1),(s*13*wide,-3.5)] if f==4 else [(s*6.5*wide,1),(s*12*wide,-3),(s*13.4*wide,-9)]
        m=T(a,2.7);p.edge(m);p.put(m,sh)
    for s in(-1,1):
        e=P([(s*2.5*wide,-15),(s*10.4*wide,-21.5 if f!=4 else -18),(s*12*wide,-9)]);p.edge(e);p.put(e,sh);p.on(P([(s*5.8*wide,-15),(s*9.4*wide,-18.6 if f!=4 else -16),(s*10*wide,-12)]),'F4B6D0')
    h=E(0,-7.5,12.6*wide,10.2);p.edge(h);p.put(h,ramp(C,.92-.020*(X-cx+5)/z-.030*(Y-cy+13)/z));p.on(E(-6*wide,-13.4,2.6,1.2),'FFFFFF')
    ex=5.3*wide;I='2A2E5C'
    if f==4:
        for s in(-1,1):p.on(T([(s*(ex+2.4),-10),(s*(ex-1.6),-8.2),(s*(ex+2.4),-6.4)],.75),I)
        p.on(E(0,-2.8,2.1,1.7),I);p.on(E(0,-2.3,1.2,.9),'F08CA8')
    elif boo:
        for s in(-1,1):p.on(E(s*ex,-9,3,3.4),I);p.on(E(s*ex,-9,1.1,1.3),'FFE27A')
        p.on(E(0,-1.9,4.4,3.4),I);p.on(E(0,-.4,2.9,1.6),'F08CA8')
        for s in(-1,1):p.on(P([(s*3.2,-4.4),(s*1.4,-4.6),(s*2.2,-2.4)]),'FFFFFF')
    else:
        for s in(-1,1):p.on(E(s*ex,-8,2.3,2.9),I);p.on(E(s*ex-.8,-9.2,.95,1.),'FFFFFF')
        p.on(T([(-2,-4),(-1,-3.3),(0,-4.1),(1,-3.3),(2,-4)],.45),I)
    if not boo:
        for s in(-1,1):p.on(E(s*8.6*wide,-4.6,1.9,1.1),'F8B4CC')
    if f!=6:
        im=p.done();a=np.array(im);yy=np.arange(G)[:,None];fade=np.clip(1-(yy-(cy+8*z))/(13*z),.25,1);a[...,3]=(a[...,3]*fade*.94).astype('uint8');return Image.fromarray(a)
    p=pic(G,G,'2E4A7E')
    for s in(-1,1):p.put(E(s*ex,-8,2.7,3.2),ramp(['7CD8FF','D8F8FF','FFFFFF'],.9-.1*(D.YY-cy+8*z)));p.on(E(s*ex,-7.8,.95,2.2),'1C2C58')
    return p.done()
# --- guests in their party clothes, and the cat with the lantern: still, blinking, happy, frightened
def tint(im,k):a=np.array(im).astype(float);a[...,:3]*=np.array(k);return Image.fromarray(a.clip(0,255).astype('uint8'))
def witch_hat():
    p=pic(34,26,'1E1430');X,Y=D.XX,D.YY;C=['2E2248','483470','664C98','8C70C0']
    m=poly([(9,20),(13,9),(20,3),(24.5,5),(21,8),(25,20)]);p.put(m,ramp(C,.7-.035*(X-17)));b=m&(Y>14.5);p.on(b,ramp(['C85A14','F08A28','FFB860'],.7-.04*(X-17)));q=ell(17.5,17.4,2.2,2.2);p.on(q,'FFE070');p.on(ell(17.5,17.4,1,1),'C85A14')
    m=ell(17,20.5,15,3.3);p.edge(m);p.put(m,ramp(C,.75-.025*(X-17)-.06*(Y-20)));return p.done()
def pumpkin_cap():
    p=pic(30,18,'5E2A0C');X,Y=D.XX,D.YY;m=(ell(15,15,12,10.6))&(Y<15.6);p.put(m,ramp(['C8560E','EE7E1E','FF9E3A','FFC270'],.75-.035*(X-13)-.04*(Y-9)))
    for x in(-6,0,6):p.on(tube([(15+x*.5,5),(15+x,15.6)],.45)&m,'C8560E')
    s=tube([(15,5),(14.4,2.4),(16.6,1.4)],1.3);p.edge(s);p.put(s,ramp(['3E7A2E','6CB04A'],.7));return p.done()
def bow():
    p=pic(20,12,'3A1020')
    for s in(-1,1):p.put(poly([(10,6),(10+s*8,1.6),(10+s*8,10.4)]),ramp(['9E1E34','D83C50','FF7C84'],.7-.06*(D.YY-5)))
    m=ell(10,6,2.2,2.4);p.edge(m);p.put(m,'E85064');return p.done()
LOW=(0,0,-1,5)                           # how much lower the head is in each picture
def cats():
    """black, white and grey guests and the orange cat, without the flowers they hold in burrow_cats.png"""
    B=L('harvest/burrow_cats');rows=[]
    for r in range(3):
        row=[]
        for f in range(4):
            a=np.array(B.crop((f*48,r*56,f*48+48,r*56+56)))
            if f<3:a[17:39+LOW[f],33:46]=0;a[14:26,34:]=0
            else:a[30:48,33:46]=0
            row.append(Image.fromarray(a))
        rows.append(row)
    return rows[0],rows[1],rows[2],[tint(i,(.70,.74,.84)) for i in rows[2]]
def guests():
    """48 x 64, their feet 8 lower than in burrow_cats.png so that the hats have room"""
    _,black,white,grey=cats();out=[]
    for cat,wear,at in((black,witch_hat(),(-17,-20)),(white,pumpkin_cap(),(-15,-13)),(grey,bow(),(-10,15))):
        row=[]
        for f,i in enumerate(cat):s=Image.new('RGBA',(48,64));s.alpha_composite(i,(0,8));s.alpha_composite(wear,(23+at[0],max(0,30+LOW[f]+at[1])));row.append(s)
        out.append(row)
    return out
def lantern(z=1.):
    p=pic(20,28,'2A1A10');X,Y=D.XX,D.YY;B=['6A4614','A87820','DCA83A','FFE08A']
    ring=ell(10,5,4.4,4.2)&~ell(10,5,2.7,2.6);p.put(ring,B[1]);m=poly([(6.4,8),(13.6,8),(15.4,11.4),(4.6,11.4)]);p.edge(m);p.put(m,ramp(B,.75-.06*(X-8)))
    g=(np.abs(X-10)<5.2)&(Y>11.4)&(Y<21.6);p.edge(g);p.put(g,ramp(['FF9E2A','FFD25A','FFF3B0','FFFFFF'],1.05-np.hypot((X-10)/6,(Y-16.6)/6.5)));p.on((np.abs(np.abs(X-10)-4.7)<.6)&g,B[1])
    m=poly([(4,21.4),(16,21.4),(15,25.4),(5,25.4)]);p.edge(m);p.put(m,ramp(B,.7-.06*(X-8)));return p.done(z)
def keeper():
    """the orange cat with its lantern, whose flame is at (9, 45)"""
    out=[]
    for f,i in enumerate(cats()[0]):s=Image.new('RGBA',(48,56));s.alpha_composite(i);s.alpha_composite(lantern(),(0,28+max(0,LOW[f])//2));out.append(s)
    return out
