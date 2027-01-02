"""What the cats of the Grand Summer Tournament wear, drawn over the poses of the island's cats in 24 x 26 frames:
hats 0 a straw hat, 1 a cap, 2 a wide sun hat, 3 a headband (athletes), None; sunglasses; team shirts; and cats seen from behind."""
import os,sys
import numpy as np
from PIL import Image
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','desert_empire'))
from headwear import W,H,UP,C,INK,head_of
STRAW=[C('#FFE9A8'),C('#F2C766'),C('#C98F3C')]
PALS=[[C('#FF8A78'),C('#E4524F'),C('#AE3446')],[C('#7BE3DE'),C('#2FAEBB'),C('#1F7F99')],[C('#FFE27A'),C('#F4AC2C'),C('#C47A22')],[C('#FFFFFF'),C('#E6EAF2'),C('#A9B3C6')],[C('#FFB3CC'),C('#F0709C'),C('#B84572')],[C('#8FB8FF'),C('#4A7DE0'),C('#2F55AE')]]
LENS=[C('#2C2F55'),C('#15162E'),C('#86B4E4')]
def dress(p,hat=None,color=0,shades=False,back=False,shirt=None,base=None):
    """p: a frame of 24 x 20. shirt: the same frame in a jumper, whose place shows where the shirt goes."""
    p=np.asarray(p).copy(); base=p if base is None else base
    at=head_of(p)
    if shirt is not None:
        q=np.asarray(shirt); m=(q!=p).any(-1)&(q[...,3]>250)&(q[...,:3].max(-1)>70); lum=q[...,:3]@np.array([.3,.59,.11]); L=np.median(lum[m]) if m.any() else 0; pal=PALS[color]; p[m]=np.array(pal)[np.where(lum[m]>L+18,0,np.where(lum[m]>L-14,1,2))]
    out=np.zeros((H+UP,W,4),np.uint8); out[UP:]=p; new=np.zeros((H+UP,W),bool)
    if at is None: return Image.fromarray(out)
    hx,hy,w=at; r=w-1; e=3 if w==6 else 2
    def put(x,y,c):
        X,Y=hx+x,hy+y+UP
        if 0<=X<W and 0<=Y<H+UP: out[Y,X]=c; new[Y,X]=True
    if back:
        fur=out[hy+UP+1,hx+r//2+1].copy()
        for y in range(1,e+3):
            for x in range(0,w):
                X,Y=hx+x,hy+y+UP
                if out[Y,X,3]>250 and tuple(out[Y,X])!=INK or (1<=x<r and y<e+2): out[Y,X]=fur
    pal=PALS[color]
    if hat==0:
        for x in range(1,r): put(x,-3,STRAW[0] if x<r//2+1 else STRAW[1])
        for x in range(0,w): put(x,-2,STRAW[0] if x==1 else STRAW[1] if x<r else STRAW[2])
        for x in range(0,w): put(x,-1,pal[1] if x<r else pal[2])
        for x in range(-2,w+2): put(x,0,STRAW[0] if x<2 else STRAW[1] if x<r else STRAW[2])
    if hat==1:
        for x in range(1,r): put(x,-2,pal[0] if x<3 else pal[1])
        for x in range(0,w): put(x,-1,pal[0] if x==1 else pal[1] if x<r else pal[2])
        for x in range(0,w if back else w+3): put(x,0,pal[2] if x>=w or x==0 else pal[1])
        if not back: put(2,-1,PALS[3][0]); put(3,-1,PALS[3][0])
    if hat==2:
        for x in range(1,r): put(x,-2,pal[0])
        for x in range(0,w): put(x,-1,PALS[3][0] if color!=3 else PALS[0][1])
        for x in range(-2,w+2): put(x,0,pal[0] if x<3 else pal[1])
        put(-3,1,pal[1]); put(w+2,1,pal[2])
    if hat==3:
        for x in range(0,w): put(x,1 if e==3 else 0,pal[1] if x<r else pal[2])
        put(-1,2 if e==3 else 1,pal[1])
    line=np.zeros_like(new); line[1:]|=new[:-1]; line[:-1]|=new[1:]; line[:,1:]|=new[:,:-1]; line[:,:-1]|=new[:,1:]
    line&=~new&(out[...,3]<230); out[line]=INK
    if shades and not back:
        for x in range(0 if w==6 else 0,w): out[hy+e+UP,hx+x]=LENS[1]
        a,b=(1,4) if w==6 else (0,3)
        for k in (a,b):
            for x in (k,k+1):
                if x<w: out[hy+e+1+UP,hx+x]=LENS[0]
        out[hy+e+UP,hx+a]=LENS[2]
    return Image.fromarray(out)
if __name__=='__main__':
    A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','assets','merge',''); S={n:Image.open(A+n+'.png').convert('RGBA') for n in ('cats','cat_actions','cat_fun','cat_outfits')}
    K=[('cats',0),('cats',5),('cat_actions',0),('cat_fun',4),('cat_fun',5),('cat_fun',6),('cat_fun',7)]; V=[dict(hat=0,shades=1),dict(hat=1,color=1,shades=1),dict(hat=2,color=4,shades=1),dict(hat=3,color=0,sh=1),dict(hat=2,color=1,back=True)]
    off={'cats':0,'cat_actions':1,'cat_fun':5}
    o=Image.new('RGBA',(24*len(K)*2,26*len(V)*2),(120,160,190,255))
    for vi,v in enumerate(V):
        for ci in range(4):
            row=[0,1,2,4][ci]; X=ci%2; Y=ci//2
            for j,(n,c) in enumerate(K):
                bx=(c*24,row*20,c*24+24,row*20+20); k=dict(v); s=k.pop('sh',0); o.alpha_composite(dress(S[n].crop(bx),shirt=S['cat_outfits'].crop((c*24,off[n]*100+row*20,c*24+24,off[n]*100+row*20+20)) if s else None,**k),((X*len(K)+j)*24,(vi*2+Y)*26))
    o.resize((o.width*6,o.height*6),0).save(sys.argv[1])
