"""The Dance Studio, three merge levels: python3 studio.py [OUT]. Writes studio_1..3.png, FRAMES pictures side by
side, and night/studio_1..3.png with only what shines at night (see tools/generate_night_assets.gd): the floor lights change, the star sign pulses, the mirror ball turns. The cats that practise on the light
floor are the game's own (cat_fun.png, DANCE); SPOTS says where they stand. Uses the solid renderer of the
Desert Cat Empire, so nothing faces the camera."""
import os,sys,math
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','desert_empire'))
import numpy as np
from PIL import Image
import iso
from iso import C,box,slab,rod,lathe,ball,Field,flat,round_,pick
FRAMES=8
LINE='#3A1640'
PINK=('#FFA9CB','#F9739F','#C94880'); CREAM=('#FFF6E0','#F9E4C4','#DDBB9C'); PLUM=('#8E5BD0','#6B3FAE','#4B2A85')
NIGHT=('#4A3078','#2C1A50','#22133F'); GOLD=('#FFE08A','#F2B63C','#C07E22'); LEAF=('#8FE07A','#55B85A','#2F8A50')
STEEL=('#E9E4F2','#B0A6C6','#7E739C')
LIGHTS=['#FF4F8B','#FFC526','#3FA0FA','#49D162']      # the tiles of the Dance Floor game
# Where cats dance, per level: u, v, z from the middle of the footprint.
SPOTS=([(.4,.9,5)],[(-5.2,5.6,5),(1.2,4.6,5)],[(-8.6,8.4,5),(-2.6,7.6,5),(3.8,6.8,5)])
def start(n,h):
    """n tiles wide, h pixels high; the middle of its tiles is u = v = 0."""
    iso.W,iso.H=32*n,h; iso.CX,iso.CY=16*n,h-8*n; return iso.Scene()
def tint(h,k): return np.clip(C(h)*k,0,255)
def pave(s,n):
    e=4*n-.6
    def paint(c):
        o=pick(c.face,[C('#EBD3DC'),C('#B08AA6'),C('#8C6888')]); t=(c.face==0)&((np.floor((c.u+e)/3.7)+np.floor((c.v+e)/3.7))%2==0); o[t]=C('#DDBFCD'); return o
    s.add([box(-e,-e,0,e,e,2,paint)],LINE)
def lights(s,u0,v0,nu,nv,q,z,k):
    """A stage of nu x nv light tiles, q units each, with a row of bulbs round its side."""
    u1,v1=u0+nu*q,v0+nv*q; b=.5; t=k//2
    def side(c):
        o=pick(c.face,[C(x) for x in PLUM]); a=np.where(c.face==1,c.u-u0,c.v-v0); g=(c.face>0)&(np.floor(c.z-z)==1)&(np.floor(a*2)%4==1)
        on=(np.floor(a/2)+k//2)%2==0; o[g]=C('#C98A4A'); o[g&on]=C('#FFF0A0'); return o
    def top(c):
        i,j=np.clip(np.floor((c.u-u0)/q),0,nu-1).astype(int),np.clip(np.floor((c.v-v0)/q),0,nv-1).astype(int)
        w=(i+2*j+t)%4; lit=((i+j+t)%2==0); o=np.array([tint(x,.92) for x in LIGHTS])[w]
        o[lit]=o[lit]*.5+255*.5
        return o
    s.add([box(u0-b,v0-b,z,u1+b,v1+b,z+3,side)],LINE)
    s.add([box(u0,v0,z+2.9,u1,v1,z+3.02,top)],LINE,outline=False,cast=False); s.noshade[s.id==s.n]=True   # it glows
def star(a,b):
    """How far a point is from the middle of a star with its tips at 1: 1 is the edge. b goes up."""
    t=np.abs((np.arctan2(a,b)/(2*math.pi)*5+.5)%1-.5)*2*math.pi/5; q=.50; m=math.pi/5; x,y=q*math.cos(m)-1,q*math.sin(m)
    return np.hypot(a,b)*(np.cos(t)*y-np.sin(t)*x)/y
def star_sign(s,u,v,z,r,d,k,panel=False):
    """A lit star that looks to +v, as slanted as the wall behind it. Rings of light run outwards from its middle."""
    K=iso.ZK; ring=[C(x) for x in ('#FFFFFF','#FFF0A0','#FFC526','#FF8FC8')]; b=(k//2)%4
    def paint(c):
        q=star((c.u-u)/r,(c.z-z)/K/r); o=pick(c.face,[C(x) for x in ('#FF9CCF','#FF4F8B','#B8306E')]); m=c.v>v+d-.12
        o[m]=C('#FF4F8B'); i=m&(q<.80); o[i]=np.array(ring)[(np.floor(q[i]*3.6).astype(int)-b)%4]; return o
    s.add([Field(lambda a,e,c:np.maximum((star((a-u)/r,(c-z)/K/r)-1)*r*.5,np.maximum(v-e,e-v-d)),((u-r,v,z-r*K),(u+r,v+d,z+r*K)),paint,.1)],LINE,cast=not panel); s.noshade[s.id==s.n]=True
def bulbs(s,u0,v,z,w,h,k):
    """A dark sign board on the wall that looks to +v, with bulbs that run round it. w, h in pixels."""
    def paint(c):
        o=pick(c.face,[C(x) for x in PLUM]); m=c.face==1; A,Z=(c.u-u0)*2,c.z-z; i=m&(A>=2)&(A<w-2)&(Z>=2)&(Z<h-2); o[i]=C(NIGHT[1])
        e=m&~i; r=np.floor(np.where((Z<2)|(Z>=h-2),A,Z)/2); o[e]=C('#C07E22'); o[e&((r+k)%2==0)]=C('#FFF0A0'); return o
    s.add([box(u0,v,z,u0+w/2,v+.7,z+h,paint)],LINE); s.noshade[s.id==s.n]=True
def window(s,face,at,a0,a1,z0,z1,k=0,panes=0):
    """A tall studio window. panes: with that many panes, where the coloured lights of the class inside change on the beat."""
    def paint(c):
        a=c.u if face==1 else c.v; o=pick(c.face,[C(q) for q in CREAM]); A=np.floor((a-a0)*2-1); Z=np.floor(c.z-z0-1); W=int(round((a1-a0)*2))-2; H=z1-z0-2
        i=(c.face==face)&(A>=0)&(A<W)&(Z>=0)&(Z<H); d=1. if face==1 else .84; o[i]=C('#FFEFB0')*d
        if panes:
            w=(W+1)//panes; n=np.clip(A//w,0,panes-1).astype(int); up=(Z>H*.62)
            glow=np.array([C(q)*.55+C('#FFF6E0')*.45 for q in LIGHTS])*d; o[i]=glow[(n+k//2+up)%4][i]
            o[i&(A%w<2)&~up&(Z<H*.62-1)]=(np.minimum(glow*1.14+8,255)[(n+k//2+up)%4])[i&(A%w<2)&~up&(Z<H*.62-1)]
            o[i&((A%w==w-1)&(n<panes-1)|(Z==int(H*.62)))]=C(CREAM[face])
        else: o[i&(Z>=H-2)]=C('#FFD076')*d
        return o
    s.add([box(a0,at-.1,z0,a1,at+.35,z1,paint) if face==1 else box(at-.1,a0,z0,at+.35,a1,z1,paint)],LINE); s.noshade[s.id==s.n]=True
def door(s,at,a0,a1,z0,z1):
    """Double doors on the wall that looks to +u."""
    def paint(c):
        o=pick(c.face,[C(q) for q in CREAM]); A=(c.v-a0)*2-1; Z=c.z-z0; W=(a1-a0)*2-2; H=z1-z0-1; i=(c.face==2)&(A>=0)&(A<W)&(Z<H); o[i]=C(PLUM[1])
        m=np.abs(A-W/2); o[i&(m<.6)]=C(PLUM[2]); g=i&(Z>7)&(Z<H-1.5)&(m>=1.4)&(A>=1)&(A<W-1); o[g]=C('#FFD98A'); o[i&(m>=1)&(m<2)&(np.floor(Z)==5)]=C(GOLD[0]); return o
    s.add([box(at-.1,a0,z0,at+.35,a1,z1,paint)],LINE)
def canopy(s,u0,v0,u1,v1,z,h,k):
    """A flat marquee with running bulbs on its edge."""
    def paint(c):
        o=pick(c.face,[C(x) for x in PLUM]); a=np.where(c.face==1,c.u,c.v); y=np.floor(c.z-z); f=c.face>0
        g=f&(y==h//2)&(np.floor(a*2)%4<2); o[g]=C('#D9963A'); o[g&((np.floor(a/2)+k//2)%2==0)]=C('#FFF0A0'); o[f&(y==h-1)]=C('#FF8FC8'); return o
    s.add([box(u0,v0,z,u1,v1,z+h,paint)],LINE)
def mirror_ball(s,u,v,z,r,k,n=16,m=9):
    """A ball of small mirrors. The pattern repeats after FRAMES pictures."""
    R=r*iso.ZK
    def paint(c):
        x,y,w=(c.u-u)/r,(c.v-v)/r,np.clip((c.z-z)/R,-1,1); la=np.floor((np.arcsin(w)/math.pi+.5)*m); lo=(np.arctan2(y,x)/(2*math.pi)+k/FRAMES*4/n)*n
        i=np.floor(lo).astype(int)%n; a=lo-np.floor(lo); b=(np.arcsin(w)/math.pi+.5)*m-la
        base=round_(['#FFFFFF','#DCD6F0','#B3A8D6','#8578B4','#5F5192'],(.86,.55,.15,-.25))(c); e=((i+la)%2==0); base[e]=base[e]*.86
        h=(i%4)*3+la.astype(int)*5                     # tiles four apart look alike, so the turn has no jump
        for j,q in ((1,'#FF8FC8'),(4,'#7FE3F5'),(6,'#FFE27A')): g=h%8==j; base[g]=base[g]*.45+C(q)*.55
        l=c.n; g=(h+k)%8==0; g&=(iso.light(l)>.35); base[g]=255
        if r>3: base[(a<.10)|(b<.10)]*=.84
        return base
    s.add([ball(u,v,z,r,paint,R)],LINE)
def speaker(s,u,v,z,ex,ey,h,k):
    p=.5 if k%2 else 0
    def paint(c):
        o=pick(c.face,[C(q) for q in NIGHT])
        for f,a,m,e in ((1,c.u,u,ex),(2,c.v,v,ey)):
            r=e*.40; d=np.hypot(a-m,(c.z-z-h*.42)/2.2); g=(c.face==f)&(d<r); o[g]=C('#FF8FC8' if f==1 else '#D8629C'); o[g&(d<r-.55-p*.3)]=C('#1B0F33')
            o[(c.face==f)&(np.floor(c.z-z)>=h-2)]=C('#5CE0F0' if k%4<2 else '#FFE27A')
        return o
    s.add([slab(u,v,z,ex,ey,h,paint)],LINE)
def plant(s,u,v,z,r=1.):
    s.add([slab(u,v,z,2.4*r,2.4*r,4,flat(*CREAM))],LINE)
    s.add([ball(u,v,z+4.5+3*r,1.45*r,round_(LEAF,(.7,.1)))],'#1F4A34')
def walls(s,u0,v0,u1,v1,z1):
    def paint(c):
        o=pick(c.face,[C(q) for q in PINK]); a=np.where(c.face==1,c.u,c.v); g=(c.face>0)&(np.floor(a*2)%6==0); o[g]=o[g]*.94; return o   # thin boards
    s.add([box(u0,v0,2,u1,v1,z1,paint)],LINE)
    s.add([box(u0-.2,v0-.2,2,u1+.2,v1+.2,5,flat(*PLUM))],LINE,outline=False)
def roof(s,u0,v0,u1,v1,z,h=4):
    s.add([box(u0-.6,v0-.6,z,u1+.6,v1+.6,z+h,flat(*CREAM))],LINE)
    s.add([box(u0+.5,v0+.5,z+h,u1-.5,v1-.5,z+h+.6,flat('#B98BC0','#B98BC0','#B98BC0'))],LINE,outline=False,cast=False)

def level1(k):
    """One tile: a little light floor to dance on, with a boombox and a mirror ball on a stand."""
    s=start(1,50)
    lights(s,-3.,-3.,2,2,3,0,k)
    s.add([rod((-2.6,-2.6,3),(-2.6,-2.6,25),.36,round_(STEEL,(.6,.1)))],LINE); mirror_ball(s,-2.6,-2.6,29,2.7,k,12,7)
    def box_(c):
        o=pick(c.face,[C(q) for q in PINK]); f=c.face==1
        for m in (-.3,2.4):
            d=np.hypot(c.u-m,(c.z-6.3)/2.2); o[f&(d<1.05)]=C(CREAM[0]); o[f&(d<.62)]=C(NIGHT[1])
        o[f&(np.abs(c.u-1.05)<.3)&(c.z>6)&(c.z<8)]=C('#5CE0F0'); return o
    s.add([box(-1.5,-3.2,3,3.5,-1.9,10,box_)],LINE)
    s.add([box(-.7,-2.8,12,2.7,-2.3,13,flat(*NIGHT)),box(-.7,-2.8,10,-.2,-2.3,13,flat(*NIGHT)),box(2.2,-2.8,10,2.7,-2.3,13,flat(*NIGHT))],LINE)
    s.shadows(); return s
def level2(k):
    """Four tiles: a small studio with its neon cat on the roof and a light floor in front."""
    s=start(2,92); pave(s,2); U0,U1,V0,V1,Z=-6.8,4.2,-6.8,.4,28
    walls(s,U0,V0,U1,V1,Z); roof(s,U0,V0,U1,V1,Z)
    window(s,1,V1,U0+1,U1-1,6,22,k,3); door(s,U1,-4.8,-.6,2,19); canopy(s,U1,-5.6,U1+2.6,.2,20,4,k)
    s.add([box(-3.1,-3.6,Z+4,.5,-1.6,Z+7,flat(*PLUM))],LINE); star_sign(s,-1.3,-3.2,Z+17.5,5.4,1.2,k)
    lights(s,-7.,1.2,4,2,3,2,k); speaker(s,6.3,3.4,2,2.2,2.2,12,k); plant(s,5.9,.2-7,2,.8)
    s.shadows(); return s
def level3(k):
    """Nine tiles: the full studio, two floors, with a giant mirror ball on its roof."""
    s=start(3,150); pave(s,3); U0,U1,V0,V1,F,Z=-10.8,5.4,-10.8,2.4,26,49
    walls(s,U0,V0,U1,V1,Z); s.add([box(U0-.4,V0-.4,F,U1+.4,V1+.4,F+3,flat(*CREAM))],LINE); roof(s,U0,V0,U1,V1,Z)
    window(s,1,V1,U0+.6,U1-.6,5,24,k,5)
    bulbs(s,U0+2.8,V1,F+1,21,20,k); star_sign(s,U0+8.05,V1+.7,F+10.5,3.8,.5,k,True)
    window(s,1,V1,U0+.5,U0+2.6,F+7,Z-4); window(s,1,V1,U1-2.6,U1-.5,F+7,Z-4)
    window(s,2,U1,V0+1.6,V1-1.6,F+5,Z-3,k,3)
    door(s,U1,-6.6,-1.8,2,20); canopy(s,U1,-7.6,U1+3.4,-.8,21,4,k)
    s.add([lathe(-2.7,-4.2,Z+4,4,lambda q:3.6-q*.35,round_(GOLD,(.7,.1)))],LINE); mirror_ball(s,-2.7,-4.2,Z+21,6.1,k)
    lights(s,-10.8,4.6,6,2,3,2,k)
    speaker(s,9.5,5.4,2,2.8,2.8,15,k); plant(s,8.2,-9,2,1.1)
    s.shadows(); return s
LEVELS=(level1,level2,level3)
def picture(i,k=0):
    s=LEVELS[i](k); return Image.fromarray(np.dstack([np.clip(s.rgb,0,255),s.a*255]).astype('uint8'))
def night(i,k):
    """What shines in a picture: the light floor, windows and signs (all that takes no shade), and a glint here and there on the mirror ball."""
    s=LEVELS[i](k); a=s.a&s.noshade&~s.line; c=s.rgb.copy(); y,x=np.nonzero(s.a&~s.line); m=c[y,x].min(1)>=250; q=m&(y<iso.H*.36); a[y[q],x[q]]=True   # white mirrors
    return Image.fromarray(np.dstack([np.clip(c,0,255),a*255]).astype('uint8'))
def sheet(fr):
    w,h=fr[0].size; S=Image.new('RGBA',(w*len(fr),h)); [S.paste(p,(w*k,0)) for k,p in enumerate(fr)]; return S
if __name__=='__main__':
    out=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/merge')
    os.makedirs(f'{out}/night',exist_ok=True)
    for i in range(3):
        sheet([picture(i,k) for k in range(FRAMES)]).save(f'{out}/studio_{i+1}.png'); sheet([night(i,k) for k in range(FRAMES)]).save(f'{out}/night/studio_{i+1}.png')
