"""What the guards of the Ancient Castle wear, drawn over the poses of the island's cats in 24 x 26 frames, like cat_headwear.png:
0 an open helmet with a red plume, 1 a great helm with a slit, 2 a wide iron hat. Ears stay free or get ears of steel."""
import os,sys
import numpy as np
from PIL import Image
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','desert_empire'))
from headwear import W,H,UP,C,INK,head_of
ST=[C('#F4F7FB'),C('#C3CCD9'),C('#8C97AB'),C('#5E687E')]; BR=[C('#FFE08A'),C('#E0A83C'),C('#9C6A28')]; PL=[C('#F0605A'),C('#C83A42'),C('#8A2638')]
def wear(p,kind,back=False):
    p=np.asarray(p); out=np.zeros((H+UP,W,4),np.uint8); out[UP:]=p; at=head_of(p); new=np.zeros((H+UP,W),bool)
    if at is None: return Image.fromarray(out)
    hx,hy,w=at; r=w-1; eye=3 if w==6 else 2; chin=eye+3; eyes=C('#8DF0FF')
    def put(x,y,c):
        X,Y=hx+x,hy+y+UP
        if 0<=X<W and 0<=Y<H+UP: out[Y,X]=c; new[Y,X]=True
    tone=lambda x,y:ST[0] if (x==1 and y<1) else ST[2] if x>=r-0 else ST[1]
    if kind==0:
        for x in range(2,r-1): put(x,-3,ST[0] if x==2 else ST[1])
        for y in (-2,-1,*range(0,eye-1)):
            for x in range(0,w):
                if y<1 and x in(0,r): continue                       # its own ears stay out
                put(x,y,tone(x,y))
        for x in range(0,w): put(x,eye-1,BR[0] if x<2 else BR[1] if x<r else BR[2])
        if back:
            for y in range(eye,chin):
                for x in range(w): put(x,y,ST[3] if y==chin-1 else tone(x,y))
        else:
            for y in range(eye,chin): put(0,y,ST[1] if y<chin-1 else ST[2])
            put(r,eye+1,ST[2]); put(r,eye,ST[2]) if w==6 else None
        for x,y,c in ((3,-4,PL[1]),(2,-4,PL[0]),(3,-5,PL[0]),(2,-5,PL[0]),(1,-5,PL[0]),(1,-4,PL[1]),(0,-4,PL[1]),(0,-5,PL[0]),(-1,-4,PL[0]),(-1,-3,PL[1]),(-2,-3,PL[1]),(-2,-2,PL[2])): put(x,y,c)
    elif kind==1:
        put(0,-2,ST[1]); put(r,-2,ST[2])
        for y in range(-1,chin+1):
            for x in range(0,w):
                if y==chin and x in(0,r): continue
                put(x,y,ST[2] if y==chin else tone(x,y))
        m=r//2+(w==6)
        if not back:
            for x in range(1,w): put(x,eye,C('#1E2030'))
            a,b=(2,4) if w==6 else (1,3)
            put(a,eye,eyes); put(b+ (0 if w==6 else 0),eye,eyes)
            for y in (*range(-1,eye),*range(eye+1,chin)): put(m,y,BR[1] if y>0 else BR[0])
            put(m+1,eye+2,ST[3]) if m+1<r else None; put(m-1,eye+2,ST[3])
        else:
            for x in range(0,w): put(x,eye,ST[3])
    else:
        for x in range(1,r): put(x,-3,ST[0] if x==1 else ST[1])
        for y in (-2,-1):
            for x in range(0,w): put(x,y,ST[0] if x==1 else ST[2] if x==r else ST[1])
        for x in range(0,w): put(x,0,BR[1] if x<r else BR[2])
        for x in range(-2,w+2): put(x,1,ST[0] if x<2 else ST[1] if x<r else ST[2])
        for x in range(-1,w+1): put(x,2,ST[3]) if eye>2 or back else None
    line=np.zeros_like(new); line[1:]|=new[:-1]; line[:-1]|=new[1:]; line[:,1:]|=new[:,:-1]; line[:,:-1]|=new[:,1:]
    line&=~new&(out[...,3]<230); out[line]=INK
    return Image.fromarray(out)
if __name__=='__main__':
    A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','assets','merge',''); o=Image.new('RGBA',(24*9,26*5),(120,160,190,255))
    c=Image.open(A+'cats.png').convert('RGBA'); a=Image.open(A+'cat_actions.png').convert('RGBA')
    for r in range(5):
        for k in range(3):
            for j,(s,col) in enumerate(((c,0),(c,5),(a,0))): o.alpha_composite(wear(s.crop((col*24,r*20,col*24+24,r*20+20)),k,col==5),((k*3+j)*24,r*26))
    o.resize((o.width*6,o.height*6),0).save(sys.argv[1])
