"""What Royal Rubies merge into, ruby levels 4 to 6: python3 mine.py [OUT]. Writes mine_1..3.png (FRAMES pictures side by
side), night/mine_1..3.png with only what shines at night, and mine_props.png: the gems visiting cats take home, and mine_ready.png, the bubble over a full mine.
  mine_1  Ruby Mining Cave, 2x2: a closed hill with a timbered way in; a cart full of rubies rolls in and out.
  mine_2  Deep Ruby Mine, 2x2: a bigger hill, a boarded winding tower whose wheel turns, a tin roof, lamps.
  mine_3  Ruby Mining Facility, 3x3: a concrete portal, a steel tower, a works hall, a belt with rubies, a tank.
Every building is whole and closed. The cats are the game's own; SPOTS says where (the seats in scripts/data/ruby_mine.gd)."""
import os,sys,math
HERE=os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode=True
sys.path.insert(0,os.path.join(HERE,'..','lantern_shop'))
import shop as L
from shop import np,Image,iso,C,box,slab,rod,ball,frustum,flat,pick,MERGE,FRAMES,start,glow,lantern,hung,post,window,sheet
from iso import Solid,Field,lathe,gable,light,noise,slope
LINE='#2E1B2B'; RLINE='#5A0A28'
SPOTS=([(3.2,6.2,2,1)],[(-5.8,6.2,2,0),(3.2,6.4,2,1)],[(-9.6,8.8,2,0),(-.6,9.6,2,1),(9.4,8.6,2,1)])
ROCK=('#EBD2B6','#CCA88E','#A27E79','#7B5D69'); MOSS=('#9AD86A','#74BC50','#4F9444'); DIRT=('#DDB98C','#BC9068','#8E6650')
TIMBER=('#D9A062','#A86F42','#784A36'); RUBY=('#FFD3DC','#FF7F95','#F03A5C','#C41A45','#8C0F38'); STEEL=('#E9EEF6','#BAC5D6','#8794AC'); DARK=('#66708A','#4A526B','#343A50')
YEL=('#FFDF5A','#F7BE2C','#C88A1E'); CREAM=('#FFF7E8','#EFE3D2','#C2B4B4'); TEAL=('#5FC9C6','#37A0A6','#257683'); CONC=('#DCDDE2','#B6B8C4','#888C9E')
def shade(c,cuts=(.72,.28,-.12)): return sum((light(c.n)<q).astype(int) for q in cuts)
def ground(s,n,pal=DIRT,line=LINE):
    e=4*n-.6
    def p(c):
        o=pick(c.face,[C(q) for q in pal]); t=c.face==0; q=noise(c.u*1.4,c.v*1.4,4); o[t&(q>.90)]=C(pal[1]); o[t&(q<.07)]=np.minimum(C(pal[0])*1.07,255); return o
    s.add([box(-e,-e,0,e,e,2,p)],line)
def slabs(s,n):
    e=4*n-.6
    def p(c):
        o=pick(c.face,[C(q) for q in CONC]); t=c.face==0; o[t&(((c.u+e)%5.6<.5)|((c.v+e)%5.6<.5))]=C('#C3C5CF'); return o
    s.add([box(-e,-e,0,e,e,2,p)],LINE)
def crag(s,u,v,z,ru,rv,h,seed,moss=True,top=.5,lean_=.42):
    """A rock with big broken faces that lean in, and grass where it is flat on top."""
    r=np.random.RandomState(seed); pl=[((0,0,-1),-z),((0,0,1),z+h)]; n=7
    for i in range(n):
        a=2*math.pi*(i+.35*(r.rand()-.5))/n+math.pi/4; co,si=math.cos(a),math.sin(a); k=lean_*(.75+.5*r.rand())
        for lean,cut in ((k,1.),(1.5+.6*r.rand(),1.+top+.55+.35*r.rand())): pl.append(((co/ru,si/rv,lean/h),cut+co*u/ru+si*v/rv+lean*z/h))
    cols=[C(q) for q in ROCK]; green=[C(q) for q in MOSS]
    def p(c):
        i=shade(c,(.80,.50,.05)); o=pick(i,cols); q=noise((c.u-c.v)*.5,c.z*.22,seed); o=o*(.96+.08*q)[:,None]
        b=(noise((c.u-c.v)*.7+np.floor(c.z/4)*.3,c.z*.25,seed+3)>.88)&(c.n[:,2]<.6); o[b]=pick(np.minimum(i+1,3),cols)[b]
        if moss:
            t=c.n[:,2]>.62; d=z+h-c.z; m=t|((c.n[:,2]<=.62)&(d<h*.10+4*noise((c.u-c.v)*1.1,0*c.z,seed+9))); o[m]=pick(np.where(t,0,np.clip(i,1,2)),green)[m]
        return np.minimum(o,255)
    m=1.05; s.add([Solid(pl,((u-ru*m,v-rv*m,z),(u+ru*m,v+rv*m,z+h)),p)],LINE)
def gem(u,v,z,r,h,tilt=(0,0),k=0,i=0):
    """A six-sided ruby crystal with a pointed end, leaning by tilt. A glint runs over it once a round."""
    K=iso.ZK; a=np.array([tilt[0],tilt[1],1.]); a/=np.linalg.norm(a); b=np.cross(a,[.31,.95,0]); b/=np.linalg.norm(b); d=np.cross(a,b); o0=np.array([u,v,z/K]); pl=[]; H=h/K
    def plane(n,q): pl.append(((n[0],n[1],n[2]/K),q+n@o0))
    plane(-a,.6)
    for j in range(6):
        g=math.pi*(j+.3)/3; n=math.cos(g)*b+math.sin(g)*d; plane(n,r); m=n+.62*a; plane(m,.62*H-(0 if r>.5 else 0))
    cols=[C(q) for q in RUBY]
    def p(c):
        e=shade(c,(.80,.42,.02)); o=pick(1+e,cols); t=((c.z-z)/max(h,1)+(c.u-u)*.10-((k+i*3)%8)/3.2); o[(np.abs(t+.3)<.10)]=cols[0]; return o
    R=r*1.3+abs(tilt[0])*H+abs(tilt[1])*H+.4; return Solid(pl,((u-R,v-R,z-3),(u+R,v+R,z+h*1.2+2)),p)
def cluster(s,u,v,z,size,k,i=0):
    """Three or four crystals out of one foot."""
    q=size; s.add([gem(u,v,z,.95*q,10*q,(.05,.0),k,i),gem(u+1.3*q,v-.3*q,z-.5,.62*q,6.5*q,(.42,-.08),k,i+1),gem(u-.9*q,v+1.0*q,z-.5,.66*q,6*q,(-.30,.40),k,i+2)],RLINE); glow(s,[C(x) for x in RUBY])
def planks(s,u0,v0,z0,u1,v1,z1,pal=TIMBER,w=1.5,line=LINE):
    def p(c):
        o=pick(c.face,[C(q) for q in pal]); a=np.where(c.face==1,c.u-u0,c.v-v0); m=(c.face>0)&(np.floor(a*2)%int(w*2)==0); o[m]*=.84; return o
    s.add([box(u0,v0,z0,u1,v1,z1,p)],line)
def mouth(s,at,a0,a1,z0,z1,pal=TIMBER,stripe=False,foot=3.):
    """The way in, in a face that looks to +v: two thick posts and a beam round a dark tunnel with a warm end. The tunnel is painted on a solid block."""
    D=[C('#2A1526'),C('#47203A'),C('#8A3A3A'),C('#E07A3C')]; mid=(a0+a1)/2
    def p(c):
        o=pick(c.face,[C('#8E6C68'),C('#664B55'),C('#503A48')]); x=(c.u-mid)/((a1-a0)/2); y=(c.z-z0)/(z1-z0); i=c.face==1
        o[i]=D[0]; d=np.hypot(x*1.0,(y-.18)/.9); o[i&(d<.78)]=D[1]; o[i&(d<.50)]=D[2]; o[i&(d<.27)]=D[3]; return o
    s.add([box(a0,at-foot,z0,a1,at,z1,p)],LINE); glow(s,[D[2],D[3]])
    w=1.3; f=flat(*pal)
    def st(c):
        o=pick(c.face,[C(q) for q in pal]); m=(c.face>0)&(np.floor((c.u+c.v+c.z*.5)/1.5)%2==0); o[m]=pick(c.face,[C('#3A3244')]*3)[m]; return o
    s.add([box(a0-w,at-foot,z0,a0,at+.9,z1,f),box(a1,at-foot,z0,a1+w,at+.9,z1,f)],LINE); s.add([box(a0-w-.7,at-foot,z1,a1+w+.7,at+1.3,z1+3.6,st if stripe else f)],LINE)
def rails(s,u,v0,v1,z=2):
    for b in np.arange(v0+.5,v1-.3,1.5): s.add([box(u-1.9,b,z,u+1.9,b+.6,z+.6,flat('#96623E','#784A36','#5B382F'))],LINE,outline=False,cast=False)
    for d in (-1.25,1.25): s.add([box(u+d-.2,v0,z+.5,u+d+.2,v1,z+1.5,flat(*STEEL))],LINE,outline=False,cast=False)
def heap(s,u,v,z,a,b,k,i=0,n=5):
    r=np.random.RandomState(7+i); g=[]
    for j in range(n):
        x,y=u+(r.rand()-.5)*a*1.3,v+(r.rand()-.5)*b*1.3; g.append(gem(x,y,z-.5+1.3*(1-abs(x-u)/a),.62,3.4,((r.rand()-.5)*1.3,(r.rand()-.5)*1.3),k,j*2+i))
    s.add(g,RLINE); glow(s,[C(x) for x in RUBY])
def cart(s,u,v,k,z=3.5,pal=DARK,full=True):
    for d in (-1.1,1.1): s.add([rod((u+1.35,v+d,z+.9),(u+1.6,v+d,z+.9),.52,flat('#8F98AE','#5D6580','#3A4058'))],LINE)
    def p(c):
        o=pick(c.face,[C(q) for q in pal]); m=(c.face>0)&(c.z>z+6); o[m]=pick(c.face,[C(q) for q in STEEL])[m]; o[c.face==0]=C('#5B1430'); return o
    s.add([frustum(u,v,z+1.2,1.25,1.5,1.75,2.1,6,p)],LINE)
    if full: heap(s,u,v,z+7,2.3,2.8,k,0,6)
def wheel(s,u,v,z,r,k,pal=YEL,spokes=4):
    """The winding wheel: it turns in the plane that looks to +v."""
    K=iso.ZK; f=lambda c:pick(shade(c,(.55,.05)),[C(q) for q in pal])
    s.add([Field(lambda a,b,c:np.hypot(np.hypot(a-u,(c-z)/K)-r,(b-v)*.8)-.42,((u-r-.6,v-.7,z-(r+.6)*K),(u+r+.6,v+.7,z+(r+.6)*K)),f,.12)],LINE)
    g=[]
    for j in range(spokes):
        t=2*math.pi*(j/spokes+k/FRAMES/spokes); g.append(rod((u,v,z),(u+math.cos(t)*r,v,z+math.sin(t)*r*K),.2,flat(*pal)))
    s.add(g,LINE,outline=False); s.add([rod((u,v-.9,z),(u,v+.8,z),.55,flat(*STEEL))],LINE)
def tin(z,pal):
    def f(c):
        o=pick(c.face,[C(q) for q in pal]); a=np.where(c.plane<2,c.v,c.u); o[np.floor((c.u if True else a)*2)%3==0]*=.90; return o
    return f

def level1(k):
    """Four tiles: a closed hill with a timbered way in. The cart is out in frames 0 to 3 and rolls in over 4 to 7."""
    s=start(2,90); ground(s,2)
    crag(s,-3.9,-3.6,2,4.4,4.6,36,3,lean_=.6); crag(s,.6,-3.6,2,6.6,5.2,46,11,lean_=.72); crag(s,-4.9,-1.4,2,3.4,3.4,24,8,lean_=.6); crag(s,4.6,-1.4,2,4.0,4.4,27,14,lean_=.7)
    crag(s,-.5,-1.6,2,5.0,2.9,27,22,lean_=.5)
    mouth(s,1.3,-3.3,2.3,2,19); rails(s,-.5,1.5,7.5)
    if k<6: cart(s,-.5,(6.1,6.1,6.1,6.1,4.6,2.8)[k],k if k<4 else 9)
    cluster(s,.6,-3.6,45,1.2,k,0); cluster(s,4.6,-1.6,27,.95,k,3); cluster(s,-5.2,-1.4,24,.8,k,5); cluster(s,6.4,3.4,2.5,.8,k,2); s.add([gem(7.0,-3.6,13,.8,7,(.75,.1),k,6),gem(7.0,-2.6,11,.55,5,(.8,.2),k,7)],RLINE); glow(s,[C(x) for x in RUBY])
    hung(s,3.7,2.6,21,k,1,'amber',1.8,4.5,1.0)
    return s
def level2(k):
    """Four tiles: the hill has grown, with a boarded winding tower in it, a tin-roofed way in, and rubies all over."""
    s=start(2,118); ground(s,2)
    crag(s,-4.0,-3.8,2,4.4,4.6,48,3,lean_=.6); crag(s,4.4,-4.2,2,4.2,4.4,42,5,lean_=.6)
    # the winding tower, closed all round
    u,v,z=.2,-4.2,30; planks(s,u-2.9,v-2.6,z,u+2.9,v+2.6,z+34,w=1.5)
    window(s,2,u+2.9,v-1.3,v+1.5,z+20,z+29,1)
    s.add([gable(u-3.7,v-3.4,z+34,u+3.7,v+3.4,9,True,flat('#F0705E','#D2443F','#96283A'))],LINE)
    crag(s,.2,-3.0,2,6.0,4.4,42,11,lean_=.6); wheel(s,u+.2,v+4.0,z+33,3.1,k)
    crag(s,-5.0,-1.2,2,3.3,3.5,28,8,lean_=.6); crag(s,4.7,-1.2,2,3.9,4.4,29,14,lean_=.7); crag(s,-.5,-1.6,2,5.0,2.9,29,22,lean_=.5)
    mouth(s,1.3,-3.3,2.3,2,19); rails(s,-.5,1.5,7.5)
    def roof(c):
        o=pick(c.face,[C(q) for q in ('#F0705E','#D2443F','#96283A')]); o[(np.floor((c.u+5.2)*2)%3==0)]*=.90; return o
    s.add([slope(-4.9,.2,3.9,3.9,30,25,1.6,False,roof)],LINE)
    cart(s,-.5,6.1,k)
    cluster(s,-4.2,-3.8,48,1.1,k,2); cluster(s,4.8,-4.0,42,1.2,k,0); cluster(s,4.9,-1.,29,1.05,k,1); cluster(s,6.4,3.4,2.5,1.0,k,3); cluster(s,-5.6,-1.,28,.9,k,5)
    hung(s,3.7,3.0,24,k,1,'amber',1.9,4.5,1.0); hung(s,-4.5,3.2,24,k,3,'amber',1.9,4.5,1.0)
    return s
def panels(z0,pal=CREAM,band=None,step_=2.5):
    def f(c):
        o=pick(c.face,[C(q) for q in pal]); a=np.where(c.face==1,c.u,c.v); m=(c.face>0)&(np.floor(a*2)%int(step_*2)==0); o[m]*=.93
        if band: b=(c.face>0)&(c.z-z0>=band[0])&(c.z-z0<band[1]); o[b]=pick(c.face,[C(q) for q in band[2]])[b]
        return o
    return f
def glass(s,face,at,a0,a1,z0,z1,bars,red=False):
    """A wide works window; the light inside is warm or ruby red."""
    P=[C('#FF9DB0'),C('#F0506E')] if red else [C('#FFF0B4'),C('#FFCF6A')]; q=1. if face==1 else .9; P=[x*q for x in P]
    def p(c):
        a=(c.u if face==1 else c.v)-a0; o=pick(c.face,[C(x) for x in DARK]); X=np.floor(a*2)-1; Z=np.floor(c.z-z0)-1; W=int(round((a1-a0)*2))-2; H=int(z1-z0)-2
        i=(c.face==face)&(X>=0)&(X<W)&(Z>=0)&(Z<H); o[i]=P[0]; o[i&(Z<H*.4)]=P[1]; w=(W+1)/(bars+1); o[i&(np.floor((X+1)%w)==0)&(X>0)]=C(DARK[face]); return o
    s.add([box(a0,at-.1,z0,a1,at+.35,z1,p) if face==1 else box(at-.1,a0,z0,at+.35,a1,z1,p)],LINE); glow(s,P)
def emblem(s,at,b,z,r):
    """A ruby sign on the wall that looks to +u."""
    def p(c):
        x=(c.v-b)/r; y=(c.z-z)/(r*iso.ZK); o=pick(c.face,[C(q) for q in STEEL]); i=(c.face==2)&(np.abs(x)<.9)&(np.abs(y)<.9); o[i]=C('#3A4560')
        g=i&(np.abs(x)+np.maximum(-y,0)*.9<.72)&(y<.5)&(np.abs(x)+np.maximum(y-.2,0)<.72); o[g]=C(RUBY[2]); o[g&(y>.12)]=C(RUBY[1]); o[g&(x<-.1)&(y<=.12)]=C(RUBY[3]); return o
    s.add([box(at-.1,b-r,z-r*iso.ZK,at+.5,b+r,z+r*iso.ZK,p)],LINE); glow(s,[C(RUBY[1]),C(RUBY[2])])
def floodlight(s,u,v,h,du=0,dv=1):
    s.add([slab(u,v,2,1.5,1.5,2,flat(*CONC)),slab(u,v,2,.6,.6,h,flat(*DARK))],LINE)
    s.add([slab(u+.2*du,v+.2*dv,2+h,2.6,1.4,4,lambda c:np.where(((c.face==1))[:,None],C('#FFF3BE'),pick(c.face,[C(q) for q in DARK])))],LINE); glow(s,[C('#FFF3BE')]); x,y=iso.scr(u,v,4+h); s.halos.append([int(x),int(y),13])
def level3(k):
    """Nine tiles: the modern mining facility."""
    s=start(3,160); slabs(s,3)
    # what is left of the hill, at the back
    crag(s,-7.8,-7.2,2,4.6,5.0,56,3,lean_=.6); crag(s,-9.2,-3.6,2,3.0,4.0,42,8,lean_=.6)
    # steel winding tower, clad all round down to the ground
    u,v,z=-1.8,-7.6,44; s.add([box(u-3.2,v-3.,2,u+3.2,v+3.,z+34,panels(z,STEEL,(24,29,YEL),2.))],LINE); glass(s,1,v+3.,u-2.,u+2.,z+5,z+16,1)
    s.add([box(u-3.8,v-3.6,z+34,u+3.8,v+3.6,z+37,flat(*DARK))],LINE); wheel(s,u,v+4.3,z+30,3.9,k,YEL); s.add([slab(u+2.,v-1.,z+37,.5,.5,10,flat(*DARK))],LINE)
    s.add([ball(u+2.,v-1.,z+48,.8,lambda c:pick(shade(c,(.5,)),[C('#FF9DA8'),C('#F03A4C')] if k%8<4 else [C('#B04A58'),C('#8C2C40')]))],LINE); glow(s,[C('#FF9DA8'),C('#F03A4C')])
    crag(s,-5.0,-3.4,2,5.6,3.6,42,21,lean_=.6)
    cluster(s,-8.4,-7.6,50,1.5,k,0); cluster(s,-10.0,-2.8,34,1.1,k,2); cluster(s,-5.4,-3.4,42,1.25,k,4)
    # the works hall on the right
    a0,a1,b0,b1,Z=2.4,10.6,-10.6,2.2,38; s.add([box(a0,b0,2,a1,b1,Z,panels(2,CREAM,(0,7,TEAL)))],LINE)
    for i in range(3):                                   # a saw-tooth roof
        b=b0+i*(b1-b0)/3; e=b+(b1-b0)/3; n=(0,-8,(e-b)); q=Solid([((0,8/(e-b),1),Z+8+8*b/(e-b)),((0,-1,0),-b),((1,0,0),a1+.4),((-1,0,0),-a0+.4),((0,0,-1),-Z)],((a0-.4,b,Z),(a1+.4,e,Z+8)),lambda c:pick(np.where(c.plane==0,0,c.face),[C('#4FB6B8'),C(TEAL[1]),C(TEAL[2])])); s.add([q],LINE)
    s.add([box(a0-.3,b1-.1,Z-1,a1+.3,b1+.4,Z+2,flat(*DARK))],LINE)
    glass(s,1,b1,a0+4.3,a1-.7,11,26,1,True); planks(s,a0+.6,b1-.1,2,a0+3.6,b1+.4,19,DARK,1.); s.add([box(a0+.2,b1,20,a0+4.,b1+2.,21.6,flat(*YEL))],LINE)
    glass(s,2,a1,b0+1.,b0+5.2,11,25,2); glass(s,2,a1,b1-4.4,b1-.8,11,25,1); emblem(s,a1,-4.3,22,1.9)
    for b in (-8.6,-5.4): s.add([lathe(a0+2.2,b,Z+5,15,lambda q:0*q+.95,lambda c:np.where((((c.z-Z-5)>10)&((c.z-Z-5)<13))[:,None],C('#E8485A'),pick(shade(c,(.5,.0)),[C(q) for q in STEEL])))],LINE)
    for i in range(3):
        t=((k+i*2.67)%8)/8; s.add([ball(a0+2.2-t*1.2,-5.4+t*.5,Z+22+t*12,.55+.7*math.sin(math.pi*min(t*1.1+.12,1)),lambda c:pick(shade(c,(.3,)),[C('#FFFFFF'),C('#D5DCE8')]))],'#A9B2C6',cast=False)
    # the portal and its belt, which carries rubies into the hall's tank
    s.add([box(-9.8,-1.6,2,-.6,2.6,28,panels(2,CONC,None,4))],LINE); mouth(s,2.9,-8.2,-2.4,2,20,YEL,True)
    rails(s,-5.3,3.,11.4); cart(s,-5.3,8.2,k,pal=TEAL)
    # glass tank of rubies
    def tank(c):
        i=shade(c,(.5,.02)); o=pick(i,[C('#F6FBFF'),C('#CFE2F0'),C('#9DB6CF')]); q=(c.z-6)/15; m=(q>.06)&(q<.74); o[m]=pick(1+i,[C(x) for x in RUBY])[m]; g=noise((c.u-c.v)*1.3,c.z*.42,5); o[m&(g>.72)]=C(RUBY[1]); o[m&(g<.22)]=C(RUBY[3]); o[m&(noise((c.u-c.v)*1.3,c.z*.42,11+k//2)>.95)]=C(RUBY[0]); return o
    tu,tv=4.4,7.0; s.add([lathe(tu,tv,2,4,lambda q:0*q+3.,flat(*DARK))],LINE); s.add([lathe(tu,tv,6,15,lambda q:0*q+2.6,tank)],LINE); glow(s,[C(x) for x in RUBY]); s.add([lathe(tu,tv,21,3,lambda q:2.95-q*.35,flat(*YEL))],LINE)
    s.add([rod((tu,tv,24),(tu,tv,31),.55,flat(*STEEL)),rod((tu,tv,31),(tu,b1,31),.55,flat(*STEEL))],LINE)
    floodlight(s,-10.6,3.6,28); floodlight(s,10.2,4.6,22)
    return s
LEVELS=(level1,level2,level3); L.LEVELS=LEVELS; L.SPOTS=SPOTS
from shop import scene,picture,night
INK={'#':'#5A0A28','r':'#F03A5C','p':'#FF8FA3','d':'#C41A45','w':'#FFE3E9'}
GEMS=(('.#####.','#pwprr#','#prrrd#','.#rrd#.','..#d#..','...#...'),('..###..','.#wpr#.','.#prd#.','.#prd#.','.#rrd#.','..###..'),('.##.##.','#wp#pr#','#prrrd#','.#rrd#.','..#d#..','...#...'))
def props():
    im=Image.new('RGBA',(24*len(GEMS),20))
    for i,rows in enumerate(GEMS):
        for y,r in enumerate(rows):
            for x,q in enumerate(r):
                if q!='.': im.putpixel((24*i+15+x,10+y),(*(int(v) for v in C(INK[q])),255))
    return im
def ready():
    """The bubble over a mine with rubies in it."""
    im=Image.new('RGBA',(17,18)); w,o,e=(255,250,240,255),(46,27,43,255),(226,208,214,255)
    for y in range(15):
        c={0:3,1:1,2:1,12:1,13:1,14:3}.get(y,0)
        for x in range(c,17-c): im.putpixel((x,y),o if y in(0,14) or x in(c,16-c) else e if y==13 else w)
    for y,(a,b) in ((14,(7,9)),(15,(7,9)),(16,(8,8))):
        for x in range(a-1,b+2): im.putpixel((x,y),w if a<=x<=b and y<16 and not(y==15 and x!=8) else o)
    for y,r in enumerate(('..#####..','.#pwprr#.','#pwprrrd#','#rrrrrdd#','.#rrrdd#.','..#rdd#..','...#d#...','....#....')):
        for x,q in enumerate(r):
            if q!='.': im.putpixel((4+x,3+y),(*(int(v) for v in C(INK[q])),255))
    return im
if __name__=='__main__':
    from concurrent.futures import ProcessPoolExecutor
    out=sys.argv[1] if len(sys.argv)>1 else MERGE; os.makedirs(f'{out}/night',exist_ok=True); props().save(f'{out}/mine_props.png'); ready().save(f'{out}/mine_ready.png')
    todo=[(i,k) for i in range(3) for k in range(FRAMES)]
    with ProcessPoolExecutor() as ex: day=list(ex.map(picture,*zip(*todo))); dark=list(ex.map(night,*zip(*todo)))
    for i in range(3):
        S=sheet(day[i*FRAMES:(i+1)*FRAMES]); assert not np.asarray(S)[0,:,3].any(),f'level {i+1} sticks out at the top'
        S.save(f'{out}/mine_{i+1}.png',optimize=True); sheet(dark[i*FRAMES:(i+1)*FRAMES]).save(f'{out}/night/mine_{i+1}.png',optimize=True); print(i+1,'halos for MergeNight:',scene(i,0).halos)
