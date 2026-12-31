"""The Ice Fishing Cabin, three merge levels: python3 cabin.py [OUT]. Writes ice_cabin_1..3.png (FRAMES pictures side by
side: the cats fish, the stove smokes), night/ice_cabin_1..3.png with only what shines at night, and ice_cabin_props.png,
the fried fish that guests eat. Navy planks, white trim, a snowy roof with a giant red and white float, and a
frozen pond with fishing holes. Drawn with the Desert Cat Empire's solid renderer and some parts of the Ski Shop. The
cats are the game's own sitting cats in jumpers (cat_outfits.png)."""
import os,sys
HERE=os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode=True
sys.path.insert(0,os.path.join(HERE,'..','ski_shop'))
import shop
from shop import *
from PIL import ImageDraw
NLINE='#1C2140'
NAVY=('#6C86C4','#3F599C','#2C3F78'); WHITE=('#FFFFFF','#F2F0EA','#C6CADB'); SLATE=('#7A7F98','#5C617C','#444862')
ICE=C('#B4DDF5'); ICE2=C('#9CCBEC'); SHINE=C('#E4F6FF'); RIM=C('#7FB0DA'); DEEP=C('#1D4E86'); DEEP2=C('#2F70B0')
PIECE={'pink':('#FFB0C4','#F0708F','#C44A70'),'yellow':('#FFE98A','#F6C93C','#CE9A28'),'orange':('#FFC58A','#F59648','#CB6C2C')}
HOLE=1.15

def planks(z0,horizontal=True):
    P=[C(q) for q in NAVY]
    def f(c):
        o=pick(c.face,P); a=np.where(c.face==1,c.u,c.v); m=c.face>0
        q=np.floor(c.z-z0)%4; o[m&(q==0)]*=.80; g=m&(q==3); o[g]=np.minimum(o[g]*1.10,255); return o
    return f
def ground(s,n,pond,holes,patch=()):
    """Snow with a frozen pond in it. pond: ellipses (u, v, ru, rv); holes: (u, v); patch: a closed hole (u, v, colour) a square."""
    e=4*n-.5
    def inside(u,v): return np.min([np.hypot((u-a)/p,(v-b)/q)+.05*np.sin(u*1.7+b)+.05*np.sin(v*2.1+a) for a,b,p,q in pond],0)
    def paint(c):
        o=pick(c.face,[C(q) for q in SNOW]); t=c.face==0; u,v=c.u,c.v
        g=t&(iso.noise(np.floor(u*1.2),np.floor(v*2.4),n)>.93); o[g]=C('#DDE9F7')
        d=inside(u,v); w=t&(d<1); o[w]=ICE; o[w&(np.minimum(inside(u-.5,v-.5),9)>=1)]=RIM     # the bank's shadow
        o[t&(d>=1)&(inside(u-.5,v-.5)<1)]=C('#FFFFFF')
        k=(u-v)*1.0+20; x=w&(d<.93)&((np.floor(k)%7==1)|(np.floor(k)%7==3))&(iso.smooth(u*.5+v*.5,k*.1,3)>.45); o[x]=SHINE
        x=w&(iso.smooth(u*.45,v*.45,8)>.66); o[x]=ICE2
        for a,b,col in patch:
            m=t&(np.abs(u-a)<=.8)&(np.abs(v-b)<=.8); o[m]=C(PIECE[col][1]); o[m&(u-a<.3)&(v-b<.3)]=C(PIECE[col][0])
        for a,b in holes:
            r=np.hypot(u-a,v-b); o[t&(r<HOLE+.62)]=C('#FFFFFF'); o[t&(r<HOLE)]=DEEP2; o[t&(np.hypot(u-a-.3,v-b-.3)>HOLE)&(r<HOLE)]=DEEP
            o[t&(r<HOLE)&(u+v-a-b<-.5)]=DEEP
        return o
    s.add([box(-e,-e,0,e,e,3,paint)],SLINE)
def roof(s,u0,v0,u1,v1,z,rise,seed=0,low=.24):
    """Slate under thick snow; the ridge runs along u, so the long side looks to the front."""
    def slate(c):
        o=pick(c.face,[C(q) for q in SLATE]); w=np.abs(c.n[:,2])<.1; o[~w&(c.z%3<1)]*=.84; j=w&(np.floor(c.z-3)%4==0); o[w]=C(NAVY[2]); o[j]*=.8
        o[w&(c.z>z+rise*(1-np.abs(c.v-(v0+v1)/2)*2/(v1-v0))-3)]=C(WHITE[1]); return o
    s.add([gable(u0,v0,z,u1,v1,rise,True,slate)],NLINE)
    def snow(c):
        o=pick(c.face,[C(SNOW[0]),C(SNOW[0]),C(SNOW[1])]); w=np.abs(c.n[:,2])<.1; e=z+3+rise*low+1.5*np.sin(c.u*1.1+seed)+1.*np.sin(c.u*2.3+seed*2)
        o[c.z<e+2]=C(SNOW[1]); o[w]=C(SNOW[1]); o[w&(c.z<z+3+rise*(1-np.abs(c.v-(v0+v1)/2)*2/(v1-v0))-3.6)]=-1; o[~w&(c.z<e)]=-1; return o
    s.add([gable(u0-.2,v0-.1,z+3,u1+.25,v1+.1,rise,True,snow)],SLINE)
def house(s,u0,v0,u1,v1,z,rise):
    """A closed cabin: stone foot, planks, white corners, planked gable."""
    s.add([box(u0,v0,3,u1,v1,z+1,planks(3))],NLINE)
    s.add([box(a-.35,b-.35,3,a+.35,b+.35,z,flat(*WHITE)) for a,b in ((u0+.1,v1),(u1,v1),(u1,v0+.1))],NLINE,outline=False)
    s.add([gable(u0,v0,z,u1,v1,rise,True,planks(3))],NLINE,outline=False)
def stove(s,u,v,z,h):
    r=lambda a,b,w=.62:rod(a,b,w,round_(COAL,(.5,.0)))
    s.add([r((u,v,z),(u,v,z+h))],NLINE); s.add([lathe_cap(u,v,z+h)],NLINE)
def lathe_cap(u,v,z): return iso.lathe(u,v,z,3,lambda k:1.35-.38*k,round_(COAL,(.5,.0)))
def bobber(s,u,v,z,r):
    """The shop's sign: a giant fishing float, tipped a little, half sunk in the roof's snow."""
    n=np.array([.22,-.10,1.]); n/=np.linalg.norm(n); K=iso.ZK; zc=z+r*K*1.0
    def paint(c):
        h=((c.u-u)*n[0]+(c.v-v)*n[1]+(c.z-zc)/K*n[2])/r; o=round_(('#FFFFFF','#F3F1F0','#CDD3E6','#A9B2D0'),(.75,.25,-.1))(c)
        t=h>.02; o[t]=round_(('#FF8A74','#EE4438','#C02C36','#962236'),(.88,.35,.0))(c)[t]; o[np.abs(h-.02)<.45/r/1.6]=C(NLINE)
        o[(np.hypot(c.n[:,0]+.40,c.n[:,1]-.34)<.24)&t]=C('#FFE2D8'); return o
    a=np.array([u,v,zc])+n*[1,1,K]*r*.9; b=np.array([u,v,zc])+n*[1,1,K]*r*1.75
    s.add([rod(a,b,.18*r,flat('#FFE08A','#F4B838','#C88A24')),ball(u,v,zc,r,paint)],NLINE)
FISH=["..aaaa...a",".aabbba.aa","aeabbbbaa.","aabbbbbaaa",".accccaa.a","..aaaa...a"]
def fishboard(s,u,v,z,flip=1):
    """A white board with a blue fish, on the front wall."""
    def paint(c):
        o=pick(c.face,[C(q) for q in WHITE]); x=np.floor((c.u-u+3.0)*2).astype(int)-1; y=np.floor(z+8-c.z).astype(int)-1
        for j,row in enumerate(FISH):
            for i,ch in enumerate(row):
                if ch!='.': o[(c.face==1)&(x==i)&(y==j)]=C({'a':'#2F78C8','b':'#6FB6F0','c':'#D8F0FF','e':'#16213E'}[ch])
        return o
    s.add([box(u-3,v,z,u+3,v+.5,z+8,paint)],NLINE)
def drying(s,u,v,z,L,n,h=14):
    """A rack where silver fish hang to dry, along v."""
    w=lambda a,b,r=.33:rod(a,b,r,flat(*(POST[1],)*3))
    s.add([w((u,v+d,z),(u,v+d,z+h)) for d in (-L/2,L/2)]+[w((u,v-L/2-.5,z+h),(u,v+L/2+.5,z+h))],LINE)
    for i in range(n):
        q=v-L/2+L*(i+.5)/n
        def f(a,b,c,q=q):
            y=(z+h-1-c)/7.; r=.62*np.sqrt(np.clip(1-((y-.42)/.45)**2,0,1)); r=np.where(y>.8,.25+(y-.8)*2.4,r); return np.maximum(np.maximum(np.abs(b-q)-r,np.abs(a-u-.2)-.2),np.maximum(-y,y-1))
        def paint(c): o=pick(np.where(c.b<0,0,1) if hasattr(c,'b') else (c.z<z+h-5).astype(int),[C('#A8C6E6'),C('#6E94C4')]); return o
        s.add([Field(f,((u-.1,q-.85,z+h-8.2),(u+.5,q+.85,z+h-1)),paint,.1)],NLINE,cast=False)
def lump(s,u,v,z,e,h,col): s.add([box(u-e/2,v-e/2,z,u+e/2,v+e/2,z+h,flat(*PIECE[col]))],NLINE)
def sled(s,u,v,z,L=5.4):
    """The sled of Patch the Ice, with coloured ice on it."""
    s.add([box(u-L/2,v+d-.2,z,u+L/2,v+d+.2,z+1.4,flat('#FF8A7A','#DB4038','#A32A32')) for d in (-1.2,1.2)],NLINE)
    s.add([rod((u+L/2,v+1.2,z+.8),(u+L/2+1.1,v+1.2,z+4),.3,flat(*('#DB4038',)*3)),rod((u+L/2,v-1.2,z+.8),(u+L/2+1.1,v-1.2,z+4),.3,flat(*('#A32A32',)*3)),box(u-L/2,v-1.5,z+2,u+L/2,v+1.5,z+3,flat(*LOG))],NLINE)
    for a,b,q,c in ((-1.3,0,0,'orange'),(.8,0,0,'orange'),(-1.3,0,4.5,'yellow')): lump(s,u+a,v+b,z+3+q,2.1,4.5,c)
def bucket(s,u,v,z):
    s.add([iso.lathe(u,v,z,5,lambda k:.95+.07*k,round_(('#D4DCEA','#A3AEC6','#737E9C'),(.6,.2)))],NLINE)
    for d,c in ((-.4,'#6FB6F0'),(.5,'#FFA45C')): s.add([rod((u+d,v,z+4),(u+d*1.5,v,z+7.5),.35,flat(c,c,c),.2)],NLINE)

# --- cats that fish ---
CATCH=['.ooo.','oaabo','oaabo','oaabo','.oao.','oaaao','ooooo']
def fisher(row,k,flip=False):
    c=10 if k%8 in (5,6) else 9; y=(10+row)*20; p=WARM.crop((c*24,y,c*24+24,y+20)); return (p.transpose(0) if flip else p),((12 if flip else 11),18)
def rods(im,cats,k):
    """cats: (cat u, v, hole u, v, flipped, shift). A short rod in the paw, its line in the hole; a fish comes up once a loop."""
    d=ImageDraw.Draw(im); R=lambda h,a=255:(*C(h).astype(int),a)
    for u,v,a,b,fl,sh in cats:
        q=(k+sh)%8; x,y=[int(t) for t in iso.scr(u,v,3)]; hx,hy=[int(t) for t in iso.scr(a,b,3)]; g=-1 if fl else 1
        up=q in (5,6); px,py=x+7*g,y-(11 if up else 8); ty=py-(9 if up else 6)
        d.line((px,py+1,hx,ty+1),fill=R('#5A3418')); d.line((px,py,hx,ty),fill=R('#C98A4B')); d.line((px,py,px+g,py-1),fill=R('#E2463A'))
        end=hy-(8 if q==6 else 5) if up else hy-1+(q in (1,3))-(q in (0,2))*0
        d.line((hx,ty+1,hx,end),fill=R('#F4FAFF'))
        if up:
            for m,row in enumerate(CATCH):
                for n,ch in enumerate(row):
                    if ch!='.': im.putpixel((hx-2+n,end+m),R({'o':NLINE,'a':'#5AA6EC','b':'#D8F0FF'}[ch]))
        elif q!=4: d.point([(hx,end),(hx+1,end)],fill=R('#F0483E')); d.point([(hx,end+1),(hx+1,end+1)],fill=R('#FFFFFF'))
        if q in (4,5,7): d.point([(hx-2,hy-1),(hx+3,hy-1),(hx-1,hy+(q==5)),(hx+2,hy)],fill=R('#E4F6FF'))
    return im
def finish(s,k,cats,smoke=None,extra=()):
    im=done(s,k,[(fisher(r,k+sh,fl),(u,v,3)) for r,u,v,_,_,fl,sh in cats]+list(extra),smoke); return im if shop.NIGHT else rods(im,[c[1:] for c in cats],k)

def level1(k):
    """One tile: a small closed hut with a float on its roof, and a cat at a fishing hole."""
    s=start(1,68); h=(2.7,.5); ground(s,1,[(.6,1.1,3.4,2.8)],[h])
    u0,v0,u1,v1,z=-2.6,-3.3,2.6,-1.2,20
    house(s,u0,v0,u1,v1,z,5); window(s,2,u1,-3.1,-1.4,9,17,0,frame=WHITE)
    roof(s,u0-.6,v0-.3,u1+.7,v1+.8,z-1,7,1,.1); bobber(s,-.2,-2.3,z+6.5,1.6)
    im=finish(s,k,[(0,-1.2,1.9,*h,False,0)])
    if shop.NIGHT:                                 # a lamp that burns under the eaves after dark
        for y,r in enumerate(('.YY.','YWWY','YWWY','.YY.')):
            for x,q in enumerate(r):
                if q!='.': im.putpixel((17+x,43+y),(*C('#FFC95C' if q=='Y' else '#FFF6CF').astype(int),255))
    return im
def level2(k):
    """Four tiles: the cabin beside a frozen pond."""
    s=start(2,102); h=(3.4,3.5); ground(s,2,[(.2,3.6,7.0,3.4)],[h])
    u0,v0,u1,v1,z=-6.2,-7.0,3.6,-1.4,26
    house(s,u0,v0,u1,v1,z,10)
    window(s,1,v1,u0+1.2,u0+4.4,11,20,0,frame=WHITE); window(s,1,v1,-.4,2.6,3,20,0,True); window(s,2,u1,v0+1.4,v0+4.0,11,20,0,frame=WHITE)
    roof(s,u0-1.1,v0-.9,u1+1.2,v1+1.5,z-2,14,.5); stove(s,2.,-5.4,z+7,11); bobber(s,-2.4,-4.,z+12,2.1)
    drying(s,6.1,-3.4,3,4.6,3); bucket(s,-4.6,.5,3)
    return finish(s,k,[(1,-3.6,6.3,*h,False,2)],(2.,-5.4,z+21))
def level3(k):
    """Nine tiles: the big cabin with a side wing, a pond with two holes and one closed with coloured ice, and a sled of ice blocks."""
    s=start(3,146); A1,B1=(-3.4,4.6),(5.4,8.4)
    ground(s,3,[(.2,6.3,10.6,4.7)],[A1,B1],[(-2.4,8.1,'pink'),(-.8,8.1,'pink'),(-2.4,9.7,'pink')])
    u0,v0,u1,v1,z=-10.2,-10.6,4.0,-2.4,36
    house(s,4.0,-9.8,9.,-4.8,22,8); window(s,1,-4.8,5.2,7.8,9,18,0,frame=WHITE)
    roof(s,3.,-10.6,10.1,-3.4,20,11,2.)
    house(s,u0,v0,u1,v1,z,15)
    window(s,1,v1,u0+1.6,u0+4.8,11,22,0,frame=WHITE); window(s,1,v1,-4.2,-.6,3,22,0,True); window(s,1,v1,.6,3.0,11,22,0,frame=WHITE)
    fishboard(s,-2.4,v1+.1,23.5)
    roof(s,u0-1.3,v0-.9,u1+1.4,v1+1.7,z-1,20,1.3); stove(s,1.6,-8.4,z+11,14); bobber(s,-4.4,-6.6,z+17,3.1)
    drying(s,10.4,-6.4,3,5.2,3); sled(s,-8.0,.2,3,5.); bucket(s,9.4,-.6,3)
    return finish(s,k,[(2,-9.0,8.8,*A1,False,0),(3,9.6,3.6,*B1,True,4)],(1.6,-8.4,z+28))
LEVELS=(level1,level2,level3)
def picture(i,k=0,night=False):
    shop.CATS,shop.NIGHT=True,night; return LEVELS[i](k)
MEALS=((['.oo...o','oaaaooa','oeaabaa','oaaaooa','.oo...o'],{'o':'#2A1F1A','a':'#5AA6EC','b':'#D8F0FF','e':'#16213E'}),
       (['.oo...o','oaaaooa','oeaabaa','oaaaooa','.oo...o'],{'o':'#2A1F1A','a':'#FF9A4C','b':'#FFE0B0','e':'#16213E'}))
def props():
    """Whole, bitten, nearly gone; in the same place as the Cheese Shop's cheese, pointed at the mouth."""
    S=Image.new('RGBA',(24*6,20))
    for n,(art,key) in enumerate(MEALS):
        for f in range(3):
            for y,row in enumerate(art):
                for x,ch in enumerate(row[2*f:]):
                    if f and x==0 and ch!='.': ch='o'
                    if ch!='.': S.putpixel((24*(3*n+f)+17+2*f+x,8+y),(*C(key[ch]).astype(int),255))
    return S
if __name__=='__main__':
    out=sys.argv[1] if len(sys.argv)>1 else A; os.makedirs(out+'/night',exist_ok=True); props().save(f'{out}/ice_cabin_props.png')
    for i in range(3):
        for sub,night in (('',False),('night/',True)):
            f=[picture(i,k,night) for k in range(FRAMES)]; w,h=f[0].size; S=Image.new('RGBA',(w*FRAMES,h)); [S.paste(p,(w*k,0)) for k,p in enumerate(f)]
            assert not np.asarray(S)[0,:,3].any(),'sticks out at the top'
            S.save(f'{out}/{sub}ice_cabin_{i+1}.png')
