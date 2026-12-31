"""The Ski Shop, three merge levels: python3 shop.py [OUT]. Writes ski_shop_1..3.png (FRAMES pictures side by side:
the chimney smokes, the lights blink) and night/ski_shop_1..3.png with only what shines at night. Drawn with the solid
renderer of the Desert Cat Empire. The cats are the game's own (ski_cats.png, and sitting cats in jumpers from
cat_outfits.png) and only in the previews: in the game they are customers, on the seats in game_shops.gd."""
import os,sys,math
HERE=os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0,os.path.join(HERE,'..','desert_empire'))
import numpy as np
from PIL import Image
import iso
from iso import C,box,slab,rod,ball,slope,gable,Field,flat,round_,pick
FRAMES=8
LINE='#2E1C20'; SLINE='#5B78A8'
LOG=('#F0B368','#D8893F','#A35F2C'); POST=('#A8683C','#87492A','#633420'); CREAM=('#FFF6E0','#F6E3BF','#D9BC96')
PINE=('#3FA06A','#2F8659','#1F6448'); SNOW=('#FFFFFF','#DCE9F8','#B4CBEA'); STONE=('#C9C6CE','#A6A1AE','#7C7788')
RED=('#F2695A','#DB4038','#A32A32'); COAL=('#5B5668','#423D4E','#2F2B39')
SKIS=(('#F0483E','#FFD9A0'),('#3C8FE0','#D8F0FF'),('#FFC93C','#FFF6D0'),('#48B860','#E4FFD0'),('#A062DC','#F4DCFF'),('#FF86B0','#FFEAF2'))
def tint(h,k): return np.clip(C(h)*k,0,255)
def start(n,h):
    """n tiles wide, h pixels high; the middle of its tiles is u = v = 0."""
    iso.W,iso.H=32*n,h; iso.CX,iso.CY=16*n,h-8*n; s=iso.Scene(); s.shine={}; return s

# --- skis ---
def ski(face,at,m,z,L,w,tilt,col,th=.45):
    """A ski that stands in the plane of a wall: m is the middle of its foot along the wall, z the foot's height, L the
    length in pixels, w half its width; tilt leans it. The last bit is the pointed tip."""
    K=iso.ZK; ca,sa=math.cos(tilt),math.sin(tilt); l=L/K; k=1. if face==1 else .86
    def loc(a,c): x,y=a-m,(c-z)/K; return x*ca-y*sa,x*sa+y*ca
    def wide(y): return w*np.where(y>l-1.6*w,np.sqrt(np.clip((l-y)/(1.6*w),0,1)),1.)
    def f(a,b,c):
        p,q=(a,b) if face==1 else (b,a); x,y=loc(p,c); return np.maximum(np.maximum(np.abs(x)-wide(y),np.maximum(-y,y-l)),np.maximum(at-q,q-at-th))
    def paint(c):
        x,y=loc(c.u if face==1 else c.v,c.z); o=np.tile(tint(col[0],k),(len(x),1)); big=w>1
        o[(y>l*.80)&(y<l*.88)]=tint(col[1],k); o[(y>l*.16)&(y<l*.24)]=tint(col[1],k)
        b=(y>l*.42)&(y<l*.56); o[b]=C(COAL[1])
        if big: o[b&(np.abs(x)<w*.45)]=C(COAL[0]); o[(np.abs(x)<w*.3)&(y>l*.62)&(y<l*.76)]=tint(col[1],k); o[(np.abs(x)<w*.3)&(y>l*.28)&(y<l*.38)]=tint(col[1],k)
        o[c.face==0]=o[c.face==0]*1.06
        side=(c.n[:,1] if face==1 else c.n[:,0])<.6; o[side]=o[side]*.74; return np.minimum(o,255)
    r=l*abs(sa)+w+.2; b0,b1=(m-r,m+r); top=z+L*ca+w*K+1
    return Field(f,((b0,at,z-w*K),(b1,at+th,top)) if face==1 else ((at,b0,z-w*K),(at+th,b1,top)),paint,.1)
def pair(s,face,at,m,z,L,i,gap=.95,w=.48):
    for d in (-gap/2-.05,gap/2+.05): s.add([ski(face,at,m+d,z,L,w,0,SKIS[i%6])],LINE)
def crossed(s,at,m,z,L,w,i,j,tilt=.42):
    """The shop's sign: two giant skis, crossed, in the plane of the front wall."""
    dx=math.sin(tilt)*L/iso.ZK*.42
    s.add([ski(1,at,m+dx,z,L,w,-tilt,SKIS[j],.6)],LINE); s.add([ski(1,at+.62,m-dx,z,L,w,tilt,SKIS[i],.6)],LINE)

# --- the chalet ---
def logs(z0,pal=LOG,h=4):
    P=[C(q) for q in pal]
    def f(c):
        o=pick(c.face,P); q=np.floor(c.z-z0)%h; m=c.face>0; o[m&(q==0)]=o[m&(q==0)]*.78; o[m&(q==h-1)]=np.minimum(o[m&(q==h-1)]*1.09,255); return o
    return f
def stones(z0,seed=0):
    P=[C(q) for q in STONE]
    def f(c):
        o=pick(c.face,P); a=np.where(c.face==1,c.u,c.v); r=np.floor((c.z-z0)/4); x=a*2+r*3; m=c.face>0
        j=m&(((c.z-z0)%4<1)|(np.floor(x)%6==0)); n=iso.noise(np.floor(x/6),r,seed); o=o*(.94+.12*n)[:,None]; o[j]=o[j]*.82; return np.minimum(o,255)
    return f
def ground(s,n,path=None):
    """A blanket of trodden snow, with a path of planks to the door."""
    e=4*n-.5
    def paint(c):
        o=pick(c.face,[C(q) for q in SNOW]); t=c.face==0; g=t&(iso.noise(np.floor(c.u*1.2),np.floor(c.v*2.4),n)>.93); o[g]=C('#DDE9F7')
        if path:
            u0,u1,v0=path; p=t&(c.u>u0)&(c.u<u1)&(c.v>v0); o[p]=C('#D9B48A'); o[p&(np.floor(c.v*1.)%2==0)]=C('#C79C70')
        return o
    s.add([box(-e,-e,0,e,e,3,paint)],SLINE)
def roof(s,u0,v0,u1,v1,z,rise,seed=0,low=.40):
    """Green shingles with a cap of snow; the ridge runs along v, so the gable looks to the front."""
    def shingles(c):
        o=pick(c.face,[C(q) for q in PINE]); w=np.abs(c.n[:,2])<.1; o[w]=C(LOG[1]); g=w&(np.floor(c.z-z)%4==0); o[g]=C(LOG[1])*.78; m=~w; q=np.floor(c.z/3); g=m&(c.z%3<1); o[g]=o[g]*.84
        g=m&((np.floor(c.v+q*1.5)%3)==0)&(c.z%3>=1); o[g]=np.minimum(o[g]*1.10,255); return o
    s.add([gable(u0,v0,z,u1,v1,rise,False,shingles)],LINE)
    def snow(c):
        o=pick(c.face,[C(SNOW[0]),C(SNOW[0]),C('#E6F0FB')]); w=np.abs(c.n[:,2])<.1; e=z+rise*low+1.7*np.sin(c.v*.9+seed)+.9*np.sin(c.v*2.1+seed*2)
        o[c.z<e+2]=C(SNOW[1]); o[w]=C(SNOW[1]); o[w&(c.z<z+3+rise*(1-np.abs(c.u-(u0+u1)/2)*2/(u1-u0))-3.4)]=-1; o[~w&(c.z<e)]=-1; return o
    s.add([gable(u0-.1,v0-.2,z+3,u1+.1,v1+.25,rise,False,snow)],SLINE)
def window(s,face,at,a0,a1,z0,z1,show=0,door=False,frame=CREAM):
    """A framed window (show: skis stand in it) or the red door."""
    d=.35; k=1. if face==1 else .86; fr=frame if not door else POST
    def paint(c):
        a=c.u if face==1 else c.v; o=pick(c.face,[C(q) for q in fr]); i=(c.face==face)&(a>a0+.55)&(a<a1-.55)&(c.z>z0+1)&(c.z<z1-1)
        X=np.floor((a-a0-.55)*2); Z=np.floor(c.z-z0-1); W=int((a1-a0-1.1)*2); H=z1-z0-2
        if door:
            o[i]=tint(RED[1],k); o[i&(Z>H*.5)&(X>=1)&(X<W-1)&(Z<H-1)]=tint('#FFE9A8',k); o[i&(X==W-2)&(Z==int(H*.3))]=C('#FFD45A'); return o
        o[i]=tint('#FFE9A8',k); o[i&(Z>=H-2)]=tint('#FFCF74',k)
        if show:
            q=np.floor(X/3).astype(int); x=X-q*3; ok=i&(x>=1)&(Z<=H-3-(q%2)); col=np.array([tint(g[0],k) for g in SKIS])[(q+show)%6]; o[ok&(x==1)]=col[ok&(x==1)]
            o[ok&(x==1)&(Z==H//3)]=C(COAL[1])
        elif W>3: o[i&(X==W//2)]=tint(fr[1],k); 
        return o
    s.add([box(a0,at-.1,z0,a1,at+d,z1,paint) if face==1 else box(at-.1,a0,z0,at+d,a1,z1,paint)],LINE)
    m=s.id==s.n; s.shine[s.n]=m&~s.line&np.any([np.abs(s.rgb-tint(q,k)).sum(-1)<3 for q in ('#FFE9A8','#FFCF74',*(g[0] for g in SKIS))],0)
    if not door: s.add([box(a0-.1,at,z0,a1+.1,at+.8,z0+1.6,flat(*SNOW)) if face==1 else box(at,a0-.1,z0,at+.8,a1+.1,z0+1.6,flat(*SNOW))],SLINE,cast=False,outline=False)
def posts(s,U0,U1,V1,V0,z,h):
    s.add([box(a-.45,b-.45,z,a+.45,b+.45,h,flat(*POST)) for a,b in ((U0,V1),(U1,V1),(U1,V0))],LINE,outline=False)
def chimney(s,u,v,z,h):
    s.add([box(u-1.1,v-1.1,z,u+1.1,v+1.1,z+h,stones(z,3))],LINE); s.add([box(u-1.4,v-1.4,z+h,u+1.4,v+1.4,z+h+2.5,flat(*SNOW))],SLINE)
def bench(s,u,v,z,L,i):
    """A work bench with a ski on it, ready for wax."""
    s.add([slab(u+d,v,z,.7,1.6,6,flat(*POST)) for d in (-L/2+.8,L/2-.8)],LINE); s.add([slab(u,v,z+6,L,2.2,2,flat(*LOG))],LINE)
    def paint(c):
        o=pick(c.face,[C(SKIS[i][0]),tint(SKIS[i][0],.86),tint(SKIS[i][0],.7)]); t=np.abs(c.u-u); o[t<.8]=C(COAL[1]); o[(np.abs(t-L*.36)<.35)]=C(SKIS[i][1]); return o
    s.add([box(u-L/2-.6,v-.55,z+8.6,u+L/2+.6,v+.35,z+10,paint),rod((u+L/2+.5,v-.1,z+9.3),(u+L/2+1.5,v-.1,z+11.6),.4,flat(SKIS[i][0],SKIS[i][0],SKIS[i][0]))],LINE)
def rack(s,u,v,z,L,cols,h=17):
    """Skis that stand in a wooden rack along u."""
    e=L/2
    s.add([box(u-e,v-.9,z,u+e,v+1.1,z+2.5,flat(*POST))],LINE); s.add([box(u-e,v-.6,z+10,u+e,v-.1,z+12,flat(*LOG))],LINE)
    n=len(cols)
    for j,i in enumerate(cols): s.add([ski(1,v,u-e+L*(j+.5)/n,z+2,h+(j%2)*2,.46,0,SKIS[i])],LINE)
def pile(s,u,v,z,r,h): s.add([ball(u,v,z,r,round_(SNOW,(.62,.25)),h)],SLINE)
def pine(s,u,v,z,h):
    s.add([rod((u,v,z),(u,v,z+5),.5,flat(*(POST[1],)*3))],LINE)
    def cone(z0,r,k,q):
        def f(a,b,c): return np.hypot(a-u,b-v)-r*(1-np.clip((c-z0)/k,0,1))-.12*np.sin(np.arctan2(b-v,a-u)*7+q)
        def paint(c):
            o=round_(PINE,(.55,.15))(c); g=((c.z-z0)/k>.45+.16*np.sin(np.arctan2(c.v-v,c.u-u)*4+q)); o[g]=C(SNOW[0]); o[g&(iso.light(c.n)<.35)]=C(SNOW[1]); return o
        return Field(lambda a,b,c:np.where((c>=z0)&(c<=z0+k),f(a,b,c),9.),((u-r-.3,v-r-.3,z0),(u+r+.3,v+r+.3,z0+k)),paint,.12)
    for j,(a,r) in enumerate(((.12,2.),(.36,1.6),(.6,1.1))): s.add([cone(z+h*a,r*h/26,h*.42,j)],'#17403A')

# --- cats ---
A=os.path.join(HERE,'../../assets/merge/')
SKIER=Image.open(A+'ski_cats.png').convert('RGBA'); WARM=Image.open(A+'cat_outfits.png').convert('RGBA')
def skier(row,k): c=(0,0,1,1,2,2,1,1)[k%8]; return SKIER.crop((c*40,row*36,c*40+40,row*36+36)),(18,30)
def sitter(row,k,look=0,flip=False):
    """A sitting cat in a jumper (the ACTIONS sheet of wardrobe look): its tail swings and it blinks."""
    c=(0,2,3,3,2,0,1,4)[k%8]; y=((look*6+1)*5+row)*20; p=WARM.crop((c*24,y,c*24+24,y+20)); return (p.transpose(0) if flip else p),(12,18)
CATS=False; NIGHT=False
def done(s,k,cats,smoke=None,lamps=()):
    if NIGHT:
        a=np.zeros_like(s.a)
        for n,m in s.shine.items(): a|=m&(s.id==n)
        s.rgb*=a[...,None]; s.a=a; cats=(); smoke=None; s.shadows=lambda:0
    if not CATS: cats=()
    s.shadows(); n=9 if NIGHT else sum(np.roll(s.a,(y,x),(0,1)).astype(int) for y in (-1,0,1) for x in (-1,0,1)); s.a&=n>2   # no lonely pixels
    im=Image.fromarray(np.dstack([np.clip(s.rgb,0,255),s.a*255]).astype('uint8'))
    def put(p,x,y): o=Image.new('RGBA',im.size); o.paste(p,(int(x),int(y))); im.alpha_composite(o)
    for i,(u,v,z) in enumerate(lamps):
        x,y=iso.scr(u,v,z); x,y=int(x),int(y); on=(i+k//2)%2; q=('#FFE36A','#FF7A6A','#7AD0FF')[i%3]
        im.putpixel((x,y),(*C(q).astype(int),255)) if on else im.putpixel((x,y),(*tint(q,.62).astype(int),255))
    if smoke:
        x,y=iso.scr(*smoke)
        for j in (0,1):
            t=((k+j*4)%8)/8; r=1.9+1.8*t; a,b=int(x+1+5*t),int(y-4-15*t)
            if t>.86: continue
            yy,xx=np.mgrid[0:im.height,0:im.width]; m=np.hypot(xx-a,yy-b)<=r; e=(np.hypot(xx-a,yy-b)<=r+1.05)&~m; P=np.asarray(im).copy(); P[e]=(*C('#8FA3BE').astype(int),255); P[m]=(*C('#F4F8FD').astype(int),255); m2=m&(yy>b+r*.3); P[m2]=(*C('#D3DFEE').astype(int),255); im.paste(Image.fromarray(P))
    for (p,f),(u,v,z) in cats:
        x,y=iso.scr(u,v,z); put(p,int(x)-f[0],int(y)-f[1])
    return im

def level1(k):
    """One tile: a roofed ski rack on a patch of snow, with a cat that minds it."""
    s=start(1,62); ground(s,1)
    s.add([box(-3.2,-2.7,3,3.2,-1.9,31,logs(3))],LINE)
    s.add([box(-3.3,-2.0,3,3.3,-.2,6,flat(*POST))],LINE)
    for i,a in enumerate((-2.4,-1.2,0,1.2,2.4)): s.add([ski(1,-1.4,a,5,22+(i%2)*2,.46,0,SKIS[(0,2,1,3,4)[i]])],LINE)
    roof(s,-4.1,-3.7,4.1,-.2,30,9,1,.3)
    im=done(s,k,[(sitter(4,k),(1.2,2.6,3))])
    if NIGHT:                                      # a bulb that hangs there after dark
        for y,r in enumerate(('.YY.','YWWY','YWWY','.YY.')):
            for x,q in enumerate(r):
                if q!='.': im.putpixel((11+x,25+y),(*C('#FFC95C' if q=='Y' else '#FFF6CF').astype(int),255))
    return im
def level2(k):
    """Four tiles: a small log chalet; crossed skis over its gable."""
    s=start(2,104); ground(s,2,(-.6,2.8,2.4)); U0,U1,V0,V1,Z=-6.4,4.0,-6.6,2.4,27
    m=(U0+U1)/2
    s.add([box(U0,V0,3,U1,V1,Z+1,logs(8))],LINE); s.add([box(U0-.25,V0-.25,3,U1+.25,V1+.25,8,stones(3))],LINE,outline=False)
    posts(s,U0,U1,V1,V0,8,Z)
    s.add([gable(U0,V0,Z,U1,V1,14,False,logs(8))],LINE,outline=False)
    window(s,1,V1,U0+.9,U0+5.4,9,21,1); window(s,1,V1,-.6,2.8,4,22,0,True); window(s,2,U1,V0+1.2,V0+5,10,21,0)
    roof(s,U0-1.5,V0-.9,U1+1.5,V1+1.6,Z-1,17,.5)
    chimney(s,2.2,-4.6,Z+7,14)
    crossed(s,V1+1.9,m,Z+7,34,.85,0,1)
    pair(s,2,U1+.5,V1-1.7,3,20,2,1.5)
    bench(s,-4.2,5.4,3,5,3)
    return done(s,k,[(sitter(1,k),(5.6,5.4,3))],(2.2,-4.6,Z+24))
def level3(k):
    """Nine tiles: the full shop, a two-floor chalet with a balcony, giant skis, a rack and cats that try skis on."""
    s=start(3,150); ground(s,3,(-3.6,.8,4)); U0,U1,V0,V1,F,Z=-10.4,5.6,-10.6,3.6,27,45
    m=(U0+U1)/2
    s.add([box(U0,V0,3,U1,V1,F,stones(3))],LINE); s.add([box(U0,V0,F,U1,V1,Z+1,logs(F))],LINE)
    posts(s,U0,U1,V1,V0,F,Z)
    s.add([gable(U0,V0,Z,U1,V1,20,False,logs(F))],LINE,outline=False)
    window(s,1,V1,U0+.9,U0+6.2,8,22,1); window(s,1,V1,-3.5,.7,4,22,0,True); window(s,1,V1,1.2,U1-.6,8,22,3)
    window(s,2,U1,V0+1,V0+6,8,22,4); window(s,2,U1,V0+1.4,V0+4.8,F+5,F+15,0); window(s,2,U1,V0+8.6,V0+12,F+5,F+15,0)
    # the balcony along the front, on a beam
    window(s,1,V1,U0+1.6,U0+5.4,F+5,F+16,0); window(s,1,V1,U1-5.4,U1-1.6,F+5,F+16,0); window(s,1,V1,m-1.6,m+1.6,F+3,F+17,0,True)
    s.add([box(U0-.3,V1,F-2,U1+.3,V1+2.2,F+1,flat(*POST))],LINE)
    def rail(c):
        o=pick(c.face,[C(q) for q in RED]); q=c.z-F-1; g=(c.face==1)&(q>1.5)&(q<5.5)&(np.floor((c.u-U0)*2)%4>=2); o[g]=C(POST[2]); return o
    s.add([box(U0-.3,V1+1.8,F+1,U1+.3,V1+2.2,F+8,rail)],LINE); s.add([box(U0-.3,V1+1.6,F+7.4,U1+.3,V1+2.4,F+9,flat(*SNOW))],SLINE,outline=False)
    s.add([box(U1-.1,V1,F+1,U1+.3,V1+2.2,F+8,flat(*RED))],LINE)
    roof(s,U0-1.8,V0-1,U1+1.8,V1+2.6,Z-2,25,1.3)
    chimney(s,3.2,-7.2,Z+9,18)
    crossed(s,V1+2.9,m,Z+9,50,1.25,0,1)
    pair(s,2,U1+.5,V1-1.4,3,21,2,1.4); pair(s,2,U1+.5,V1-4.3,3,23,4,1.4)
    rack(s,-7.6,8.8,3,6.4,(0,3,1,2,5)); pine(s,9.2,-8.6,3,26); pile(s,9.8,1.6,3,1.5,3.5)
    n=9; lamps=[(U0+(U1-U0)*(i+.5)/n,V1+2.7,F-1-(i%2)) for i in range(n)]
    return done(s,k,[(sitter(0,k+3,0),(9.6,-3.6,3)),(skier(3,k),(4.4,9.2,3))],(3.2,-7.2,Z+30),lamps)
LEVELS=(level1,level2,level3)
def picture(i,k=0,cats=False,night=False):
    global CATS,NIGHT
    CATS,NIGHT=cats,night; return LEVELS[i](k)
if __name__=='__main__':
    out=sys.argv[1] if len(sys.argv)>1 else A
    os.makedirs(out+'/night',exist_ok=True)
    for i in range(3):
        for sub,night in (('',False),('night/',True)):
            f=[picture(i,k,night=night) for k in range(FRAMES)]; w,h=f[0].size; S=Image.new('RGBA',(w*FRAMES,h)); [S.paste(p,(w*k,0)) for k,p in enumerate(f)]; S.save(f'{out}/{sub}ski_shop_{i+1}.png')
