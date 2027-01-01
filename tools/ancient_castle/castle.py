"""The Ancient Castle: a tall old castle on the ancient land, with a moat, three storeys of terraces, towers, blue flames
and a blue portal. Drawn with the solid renderer of the Desert Cat Empire. 20 x 20 tiles, u and v from -80 to 80, on a land
of 24 x 24. python3 castle.py OUT.png [night] draws a test picture without cats, flames and the portal's light (film.py adds those)."""
import sys,os,math
HERE=os.path.dirname(os.path.abspath(__file__))
sys.path+=[os.path.join(HERE,'..','desert_empire'),os.path.join(HERE,'..','haunted_manor')]
import iso
SIZE=(800,600,400,378)
iso.W,iso.H,iso.CX,iso.CY=SIZE
import big,town
from town import *
import manor                                   # its trees and gables
iso.W,iso.H,iso.CX,iso.CY=SIZE
W,H,CX,CY=SIZE
DAY=True
OUTL='#1E2030'
STONE=P('#D2CEC6','#B4AFAB','#817E8A','#5B5A6C','#434356'); PALE=P('#E9E4D6','#CFC8BC','#98939A','#6C6878')
PAVE=P('#8C93A6','#7C8398','#6B7288','#565C74'); YARD=P('#B5AFA4','#A49E97','#918C8A','#77737A')
ROOF=P('#7387A6','#556A8C','#40527A','#2F3D60','#232D4A'); GOLD=P('#FFEFA0','#F6CC52','#D69A34','#96622A')
RED=P('#D9564E','#B53A40','#842A3A','#5C1F30'); IRON=P('#666C7C','#484D5E','#32364A'); WOODC=P('#A87C54','#85603F','#624531','#452F28')
MOSS=P('#8FA560','#6C8A4C','#4D6C42','#375240'); PLAST=P('#E2D6BE','#CCBEA4','#988A7E','#6C6068')
CY_=P('#F0FFFF','#9DF2FF','#45CDF6','#2585DC','#1D4BA6')           # the blue of the flames
FLAMES=[]; GLOWS=[]
PORTAL=(26.,13.,18.,8.)                                         # middle u, its plane v, foot z, inner radius
YZ=14                                                              # how high the courtyard lies
def side3(c): return np.where(c.face==0,0,np.where(c.face==1,1,2))
RUNES=[["#...#","##..#","#.#.#","#..##","#...#","#...#","#...#"],["..#..",".###.","#.#.#","..#..","..#..","..#..","..#.."],["#....","##...","#.#..","##...","#.#..","#..#.","#...#"],["#...#",".#.#.","..#..",".#.#.","#...#",".#.#.","..#.."],["..#..",".#.#.","#...#",".#.#.","..#..","..#..","..#.."],["#..#.","#.#..","##...","#.#..","#..#.","#....","#...."]]
RUNES=np.array([[[q=='#' for q in l] for l in g] for g in RUNES])
def rune(al,k,seed,w=5.,h=8.,sc_=2.):
    """Signs cut in stone, one every w, each five pixels wide and seven high. al runs along the stone, k up from the middle."""
    i=np.floor(al/w); x=np.floor((al-i*w-w/2)*sc_+2.5).astype(int); y=np.floor(3.5-k).astype(int); g=np.floor(noise(i,i*0+seed,7)*5.99).astype(int)
    return (x>=0)&(x<5)&(y>=0)&(y<7)&RUNES[g,np.clip(y,0,6),np.clip(x,0,4)]
def blocks(al,k,i,pal,u0,hh=5.,jn=7.,seed=0):
    """Old cut stone in rows, with worn and mossy blocks. i: the tone of each pixel."""
    row=np.floor(k/hh); a=al+jn*.5*(row%2)+noise(row,row*0,seed)*2; f1=a%jn; q=noise(np.floor(a/jn),row,int(u0)+seed); o=pick(i,pal)
    m=q<.17; o[m]*=.92; m=q>.86; o[m]=np.minimum(o[m]*1.06,255); m=(q>.48)&(q<.53); o[m]=o[m]*.86+MOSS[2]*.14
    b=smooth(al/8,k/12,seed+9); m=b>.68; o[m]*=.94
    m=(f1<.5)|(k-row*hh<1); o[m]=(pick(np.clip(i+1,0,4),pal)*.62+o*.38)[m]; return o
def tiles(c,pal,s=6.,seed=3):
    row=np.floor(c.v/s); a=c.u+s*.5*(row%2); q=noise(np.floor(a/s),row,seed); o=pick(np.digitize(q,[.2,.85]),[pal[1],pal[0],pal[0]*.5+pal[1]*.5]); m=((a%s)<.5)|((c.v%s)<.5); o[m]=pal[2]; return o
def window(o,F,R,d,k,w,lo,hi,lit,kind='arch'):
    h=w/2; X=lambda a,b:np.where(R[:,None],b,a); top=hi-(4.2*(np.abs(d)/h)**2 if kind!='slit' else 0); inn=F&(np.abs(d)<h)&(k>=lo)&(k<top)
    fr=F&(np.abs(d)<h+.8)&(k>=lo-1.6)&(k<top+2)&~inn; o[fr]=(X(PALE[1],PALE[2])*.94 if kind=='slit' else X(PALE[0],PALE[2]))[fr]
    if kind=='slit': o[inn]=C('#2A2C40') if DAY or not lit else C('#FFC766'); return
    if kind=='magic':                                              # old coloured glass that shines by itself
        g=pick(np.digitize(np.abs(((k-lo)*.5+np.abs(d)*1.6)%5-2.5),[.9,1.8]),[CY_[1],CY_[2],CY_[3]]); o[inn]=X(g,g*.9)[inn]; m=inn&((np.abs(d)<.3)|(np.abs(np.abs(d)-h*.5)<.28)); o[m]=CY_[4]; return
    a,b=(C('#8CA9C4'),C('#50698C')) if DAY else ((C('#FFE08A'),C('#FFB24C')) if lit else (C('#3A4668'),C('#29324E')))
    g=np.where((k-lo>(hi-lo)*.5)[:,None],a,b); o[inn]=X(g,g*(.84 if DAY else .96))[inn]; m=inn&((np.abs(d)<.3)|(np.abs(k-(lo+hi)/2)<.6)); o[m]=X(PALE[2],PALE[3])[m]
def wall(b,feats=(),bands=(),seed=0,ivy=None,foot=True,pal=STONE,plaster=False):
    """feats: (face, middle, width, low, high, kind, lit). Along face 1 from u0, along face 2 from v1 back."""
    u0,v0,z0,u1,v1,z1=b
    def f(c):
        R=c.face==2; s=c.face>0; i=side3(c); al=np.where(c.face==1,c.u-u0,v1-c.v); L=np.where(c.face==1,u1-u0,v1-v0); k=c.z-z0
        o=blocks(al,k,i,pal,u0,seed=seed) if not plaster else pick(i,PLAST); t=c.face==0; o[t]=tiles(c,YARD)[t]; X=lambda a,b_:np.where(R[:,None],b_,a)
        q=np.where(np.floor(k/5)%2==0,3.4,2.1); m=s&((al<q)|(al>L-q)); cor=X(PALE[1]*.6+PALE[0]*.4,PALE[2])*np.where((k%5<1)[:,None],.84,1)
        if plaster: m=s&((al<1)|(al>L-1)|(np.abs(k-(z1-z0)*.5)<1)|(k>z1-z0-2)|(((al+2)%7)<.9)); cor=X(WOODC[1],WOODC[2])
        o[m]=cor[m]
        if foot: m=s&(k<4); o[m]=X(PALE[2]*.5+PALE[1]*.5,PALE[3])[m]; m=s&(k>=3)&(k<4); o[m]=X(PALE[1],PALE[2])[m]
        for z in bands: m=s&(np.abs(k-z)<1.3); o[m]=X(PALE[0],PALE[2])[m]; m=s&(k<z-1.3)&(k>z-2.3); o[m]*=.8
        g=smooth(al/3,k/6,seed+21); m=s&(g-k/30>.42); o[m]=X(MOSS[1],MOSS[2])[m]*.7+o[m]*.3
        for fa,mid,wd,top in ([ivy] if ivy and not isinstance(ivy,list) else ivy or []):
            h=top*(1-((al-mid)/wd)**2)+12*(smooth(al/2,k/5,5)-.5); m=(c.face==fa)&(np.abs(al-mid)<wd)&(k<h)&(noise(al*1.2,k/2,8)<.93); q=smooth(al/1.2,k/2.6,6); o[m]=pick(np.digitize(q,[.3,.6])+(1 if fa==2 else 0),MOSS)[m]
        for face,mid,w,lo,hi,kd,lit in feats:
            F=c.face==face; d=al-mid; h=w/2
            if kd in('arch','slit','magic'): window(o,F,R,d,k,w,lo,hi,lit,kd)
            if kd=='door':
                top=hi-5*(np.abs(d)/h)**2; inn=F&(np.abs(d)<h)&(k>=lo)&(k<top); fr=F&(np.abs(d)<h+1.6)&(k>=lo)&(k<top+3.4)&~inn; o[fr]=X(PALE[0],PALE[2])[fr]; m=fr&((k%5)<.9); o[m]*=.86
                o[inn]=X(WOODC[1],WOODC[2])[inn]; m=inn&((np.abs(d)%1.7)<.4); o[m]*=.8; m=inn&((np.abs(k-lo-5)<.9)|(np.abs(k-lo-15)<.9)); o[m]=IRON[1]; m=inn&(np.abs(d)<.3); o[m]=IRON[2]; m=inn&(np.abs(np.abs(d)-1)<.45)&(np.abs(k-lo-10)<1); o[m]=GOLD[1]
            if kd=='gate':                                          # a raised iron grille over closed oak doors
                top=hi-6*(np.abs(d)/h)**2; inn=F&(np.abs(d)<h)&(k>=lo)&(k<top); fr=F&(np.abs(d)<h+1.8)&(k>=lo)&(k<top+4)&~inn; o[fr]=X(PALE[0],PALE[2])[fr]; m=fr&((k%5)<.9); o[m]*=.86
                o[inn]=X(WOODC[1],WOODC[2])[inn]; m=inn&((np.abs(d)%2)<.4); o[m]*=.8; m=inn&(np.abs(d)<.35); o[m]=C('#2A2130'); m=inn&(np.abs((k-lo)%8-4)<.7)&(k<lo+17); o[m]=IRON[1]
                m=inn&(k>lo+18); o[m]=C('#232234'); m=inn&(k>lo+16)&(((np.abs(d)%2)<.55)|((k%4)<.9)); o[m]=IRON[0]; m=inn&(k>lo+14)&(k<=lo+16)&((np.abs(d)%2)<.5); o[m]=IRON[0]
            if kd=='flag':                                          # a long banner with a shield
                low=lo+3.2*(1-np.abs(d)/h)*1.; inn=F&(np.abs(d)<h)&(k<hi)&(k>=low); o[inn]=X(RED[0],RED[1])[inn]; m=inn&((np.abs(d)>h-.7)|(k>hi-2)); o[m]=X(GOLD[1],GOLD[2])[m]
                y=(k-(lo+hi)/2-2); m=inn&(np.abs(d)<np.minimum(1.55,1.55+(y+1)*.45))&(y<3.6)&(y>-4.4); o[m]=X(PALE[0],PALE[1])[m]; m=m&(d*1.>-.05)&(y>-3.6)&(y<2.8)&(np.abs(d)<1.1); o[m]=X(ROOF[1],ROOF[2])[m]
                m=F&(np.abs(d)<h+.6)&(k>=hi)&(k<hi+1.3); o[m]=X(GOLD[0],GOLD[2])[m]
            if kd=='runes': 
                m=F&(np.abs(d)<h)&(k>lo)&(k<hi); o[m]=X(STONE[2],STONE[3])[m]; m=m&rune(al,(k-(lo+hi)/2),seed+3); o[m]=CY_[1] if lit else CY_[2]
        m=s&(k>z1-z0-1.3); o[m]*=.86
        return o
    return f
def teeth(u0,v0,u1,v1,z,inner=True,n=5.4,w=2.6,h=6,sides='NSEW',seed=0):
    """A wall top that juts out on small brackets, and battlements round it. sides: N is -v, S is +v, W is -u, E is +u."""
    r=[]; p=flat(PALE[0]*.5+STONE[0]*.5,STONE[1],STONE[2]); e=1.5
    def led(c):
        al=np.where(c.face==1,c.u,c.v); o=p(c); m=(c.face>0)&(c.z<z-1.6)&((al%2.4)<1.0); o[m]=pick(np.where(c.face==1,2,3),STONE)[m]; m=c.face==0; o[m]=tiles(c,YARD)[m]; return o
    r.append(box(u0-e,v0-e,z-4,u1+e,v1+e,z,led)); a,b,c_,d=u0-e,v0-e,u1+e,v1+e
    top=z+2.6
    for s,q in (('S',(a,d-1.6,c_,d)),('N',(a,b,c_,b+1.6)),('E',(c_-1.6,b,c_,d)),('W',(a,b,a+1.6,d))):
        if s not in sides: continue
        r.append(box(q[0],q[1],z,q[2],q[3],top,p)); L=(q[2]-q[0]) if s in 'SN' else (q[3]-q[1]); m=max(int(round((L-w)/n)),1)
        for i in range(m+1):
            x=w/2+(L-w)*i/m
            if s in 'SN': r.append(box(q[0]+x-w/2,q[1],top,q[0]+x+w/2,q[3],z+h,p))
            elif 0<i<m or not('S' in sides and 'N' in sides): r.append(box(q[0],q[1]+x-w/2,top,q[2],q[1]+x+w/2,z+h,p))
    return r
def tone5(c): return np.clip(sum((light(c.n)<k).astype(int) for k in (.84,.50,.12,-.22)),0,3)
def rtower(u,v,z0,z1,r,slits=(),roof=None,bands=(),seed=0,flag=None,lamp=False,ivy=False):
    """A round tower. slits: (angle in degrees from +v towards +u, height, lit). roof: height of its cone, or None for battlements."""
    pal=[STONE[0],STONE[1],STONE[1]*.5+STONE[2]*.5,STONE[2],STONE[3]]; h=z1-z0
    R=lambda k:np.where(k>h-4,r+1.5,np.where(k>h-7,r+1.5*(k-(h-7))/3,np.where(k<4,r+.9,r)))
    def f(c):
        an=np.arctan2(c.u-u,c.v-v); al=an*r; k=c.z-z0; i=tone5(c); o=blocks(al,k,i,pal,u,seed=seed); t=c.n[:,2]>.8; o[t]=tiles(c,YARD)[t]
        for z in (*bands,h-4): m=(np.abs(k-z)<1.2)&~t; o[m]=pick(np.clip(i-1,0,4),pal)[m]; m=(k<z-1.2)&(k>z-2.2)&~t; o[m]*=.82
        m=(k<4)&~t; o[m]=pick(np.clip(i+1,0,4),pal)[m]; g=smooth(al/3,k/6,seed+21); m=(g-k/34>.42)&~t; o[m]=(pick(np.clip(i,0,3),MOSS)*.7+o*.3)[m]
        if ivy: m=(k<h*.62*(1-((al+2)/9.)**2)+10*(smooth(al/2,k/5,5)-.5))&(np.abs(al+2)<9)&(noise(al*1.2,k/2,8)<.93); o[m]=pick(np.digitize(smooth(al/1.2,k/2.6,6),[.3,.6])+(an>.4),MOSS)[m]
        for a,z,lit in slits:
            d=(an-math.radians(a))*r; window(o,np.ones(len(d),bool)&~t,np.full(len(d),a>45),d,k,1.4,z,z+11,lit,'slit')
        if flag:
            a,lo,hi=flag; d=(an-math.radians(a))*r; w=2.6; m=(np.abs(d)<w)&(k<hi)&(k>lo+3*(1-np.abs(d)/w)); X=a>45; o[m]=RED[1 if X else 0]; q=m&((np.abs(d)>w-.7)|(k>hi-2)); o[q]=GOLD[2 if X else 1]; q=m&(np.abs(d)<1.1)&(np.abs(k-(lo+hi)/2-1)<2.6); o[q]=PALE[1 if X else 0]
        return o
    p=[lathe(u,v,z0,h,R,f)]; r1=r+1.5
    if roof is None:
        n=max(int(round(2*math.pi*r1/5.2)),6)
        def crown(a,b,c): an=np.arctan2(a-u,b-v)/(2*math.pi)*n; q=np.hypot(a-u,b-v); top=z1+np.where((an%1)<.5,6,2.6); return np.maximum(np.maximum(q-r1,r1-1.7-q),np.maximum(c-top,z1-.5-c))
        p.append(Field(crown,((u-r1-.2,v-r1-.2,z1-.5),(u+r1+.2,v+r1+.2,z1+6)),lambda c:np.where((c.n[:,2]>.8)[:,None],PALE[0]*.5+STONE[0]*.5,pick(tone5(c),pal))))
    else:
        re=r+2.6; sh=[ROOF[0],ROOF[1],ROOF[2],ROOF[3],ROOF[4]]
        def rf(c):
            an=np.arctan2(c.u-u,c.v-v); k=c.z-z1; row=np.floor(k/3.2); i=np.clip(sum((light(c.n)<q).astype(int) for q in (.86,.58,.22,-.12)),0,4); a=(an*re/2.4+.5*(row%2)); q=noise(np.floor(a),row,seed); o=pick(i,sh); m=q<.14; o[m]=pick(np.clip(i+1,0,4),sh)[m]; m=q>.88; o[m]=(pick(np.clip(i-1,0,4),sh)*.6+o*.4)[m]
            m=(k%3.2)<.95; o[m]*=.86; m=k<1.6; o[m]=pick(np.clip(i,0,3),GOLD)[m]*.9; return o
        g=round_([*GOLD])
        p+=[lathe(u,v,z1,roof,lambda k:np.where(k<1.6,re,(re-.4)*np.clip(1-(k-1.6)/(roof-1.6),0,1)**1.12+.15),rf),rod((u,v,z1+roof-3),(u,v,z1+roof+6),.4,g),ball(u,v,z1+roof+1,1.1,g)]
    return p
def pennant(sc,u,v,z,h=13,s=1):
    """A small flag on a pole."""
    w=flat(*GOLD[:3]); L=8*s
    sc.add([rod((u,v,z),(u,v,z+h),.35,w),Solid([((3.6,0,1),3.6*(u+.4)+z+h+.0*L),((-3.6*.0,0,-1),-(z+h-6)),((1,0,0),u+L),((-1,0,0),-(u+.4)),((0,1,0),v+.3),((0,-1,0),-v+.3)][1:]+[((.38*6/L*1.3,0,1),z+h-.5+.38*6/L*1.3*u)],((u,v-.3,z+h-6),(u+L,v+.3,z+h)),flat(RED[0],RED[0],RED[1]))],OUTL)
def brazier(sc,u,v,z=0,h=14,s=1.,stand=True):
    """An iron bowl on a stone foot; the flame is drawn by film.py."""
    ir=round_([*IRON,IRON[2]]); p=[]
    if stand: p=[slab(u,v,z,4*s,4*s,3,flat(*PALE[:3])),slab(u,v,z+3,1.8*s,1.8*s,h-3,flat(STONE[0],STONE[1],STONE[2]))]
    p+=[lathe(u,v,z+h,6*s,lambda k:(1.1+1.7*np.sqrt(k/(6*s)))*s,lambda c:np.where(((c.n[:,2]>.8)&(np.hypot(c.u-u,c.v-v)<2.2*s))[:,None],CY_[3],ir(c)))]
    sc.add(p,OUTL); FLAMES.append((u,v,z+h+6*s-1,s))
def torch(sc,u,v,z,face,s=.62):
    """A bracket on a wall. (u, v, z) is where it meets the wall."""
    a=(u,v+2.2) if face==1 else (u+2.2,v); ir=flat(*IRON); sc.add([rod((u,v,z),(*a,z+3),.4,ir),lathe(*a,z+3,2.6,lambda k:.8+k*.28,ir)],OUTL); FLAMES.append((*a,z+4.8,s))

# --- the land, the moat and the courtyard ---------------------------------------------------------------
M0,M1,N0,N1=-66,58,-74,70                                          # the walls stand from M0 to M1, the moat reaches from N0 to N1
def land(sc):
    t=Image.open(big.A+'land_ancient.png').convert('RGBA'); im=Image.new('RGBA',(W,H)); r=np.random.RandomState(8)
    for s in range(47):
        for i in range(24):
            j=s-i
            if 0<=j<24: f=(i+j)%2+(2 if r.rand()<.05 else 0); im.alpha_composite(t.crop((f*32,0,f*32+32,28)),(CX+16*(i-j)-16,CY-192+8*(i+j)))
    a=np.asarray(im).astype(float); sc.rgb[:]=a[...,:3]; sc.a[:]=a[...,3]>128; sc.t[sc.a]=0; u,v,_=sc.o; m=(abs(u)<=96)&(abs(v)<=96); sc.noshade[sc.a&~m]=True; sc.t[sc.a&~m]=-60
def ground(sc,dry=False):
    u,v,_=sc.o; m=(abs(u)<80)&(abs(v)<80)&(sc.t==0); U,V=u[m],v[m]; row=np.floor(V/4); a=U+3*(row%2); q=noise(np.floor(a/6),row,11); g=pick(np.digitize(q,[.22,.84]),[PAVE[2],PAVE[1],PAVE[0]]); g[((a%6)<.5)|((V%4)<.5)]=PAVE[3]
    n=smooth(U/6,V/6,4); k=(n>.66)&(noise(U*1.2,V*1.2,5)<.9); g[k]=pick(np.digitize(noise(U,V,6),[.3,.8]),[MOSS[2],MOSS[1],MOSS[0]])[k]*.8+g[k]*.2
    e=np.maximum(abs(U),abs(V)); g[e>78.6]=PALE[2]; g[(e>77.9)&(e<=78.6)]=PAVE[3]
    # the moat: you look down on the wall of its far bank, then on the water
    ins=(U>N0)&(U<N1)&(V>N0)&(V<N1); lip=(U>N0-1.6)&(U<N1+1.6)&(V>N0-1.6)&(V<N1+1.6)&~ins; g[lip]=PALE[1]; g[lip&((((U+V)%5)<.6))]=PALE[2]
    w=pick(np.digitize(smooth(U/7+V/9,V/5,2),[.35,.66]),P('#234A78','#2A5A8C','#33709E')); rip=(np.abs((V+U*.3+1.4*np.sin(U*.35))%7-3.5)<.38)&(noise(U/3,V/3,8)>.5); w[rip]=C('#7CD3EA')
    if dry: w=pick(np.digitize(smooth(U/3,V/3,2)*.6+noise(U,V,3)*.4,[.35,.66]),P('#54453F','#64534A','#746156'))
    d=np.minimum(U-N0,V-N0); w[d<2.6]=STONE[3]; w[(d>=2.6)&(d<3.6)]=C('#3A302C' if dry else '#1B3A60'); w[(np.maximum(U-M1,V-M1)<2.2)&(U<M1+2.2)&(V<M1+2.2)]=C('#3F3530' if dry else '#1E4068'); g[ins]=w[ins]
    for a_,b_,r_ in () if dry else ((64,20,2.4),(63,-30,2.),(20,64,2.2),(-44,65,2.5),(65,44,1.8),(40,63,1.7)):       # lily pads
        k=(np.hypot(U-a_,V-b_)<r_)&~((np.abs(U-a_-(V-b_))<.6)&(U>a_)); g[k&ins]=MOSS[1]; k=np.hypot(U-a_+.5,V-b_+.5)<r_*.55; g[k&ins]=MOSS[0]
    sc.rgb[m]=g
def yard_paint(c):
    """The raised courtyard: worn flagstones with a ring of signs round the portal and moss in the joints."""
    o=pick(side3(c),STONE); t=c.face==0; U,V=c.u,c.v; row=np.floor(V/4.5); a=U+3.5*(row%2); q=noise(np.floor(a/7),row,31); g=pick(np.digitize(q,[.25,.8]),[YARD[2],YARD[1],YARD[0]]); g[((a%7)<.5)|((V%4.5)<.5)]=YARD[3]
    n=smooth(U/5,V/5,14); k=(n>.64)&(noise(U*1.2,V*1.2,5)<.9); g[k]=pick(np.digitize(noise(U,V,6),[.3,.8]),[MOSS[2],MOSS[1],MOSS[0]])[k]
    o[t]=g[t]; return o
GATE=-8.
def outer(sc):
    """The curtain wall with its walk, the corner towers, the gatehouse and the bridge."""
    T=7.; h=28
    for b,sd in (((M0,M0,0,M1,M0+T,h),'N'),((M0,M0,0,M0+T,M1,h),'W')): sc.add([box(*b,wall(b,seed=3))]+teeth(b[0],b[1],b[3],b[4],h,sides=sd),OUTL)
    sc.add(rtower(M0+5,M0+5,0,92,10,roof=40,seed=4,bands=(40,66)),OUTL)
    sc.add([box(M0+T,M0+T,0,M1-T,M1-T,YZ,yard_paint)],OUTL,outline=False)
def front(sc):
    T=7.; h=28
    sc.add(rtower(M0+5,M1-5,0,66,10,((-25,18,0),(20,34,1),(70,40,0),(-10,48,0)),roof=36,seed=5,bands=(32,),ivy=True),OUTL); sc.add(rtower(M1-5,M0+5,0,70,10,((20,42,1),(70,16,0),(60,46,1),(105,30,0)),roof=38,seed=6,bands=(34,)),OUTL)
    sl=[(1,m,1.2,9,20,'slit',0) for m in (22,34,82,94,106)]; b=(M0,M1-T,0,M1,M1,h); p=[box(*b,wall(b,sl,seed=7,ivy=(1,96,13,22)))]+teeth(b[0],b[1],b[3],b[4],h,sides='S')
    c=(M1-T,M0,0,M1,M1,h); sl=[(2,m,1.2,9,20,'slit',0) for m in (20,33,46,59,72,85,98)]; p+=[box(*c,wall(c,sl,seed=8,ivy=(2,66,15,24)))]+teeth(c[0],c[1],c[3],c[4],h,sides='E'); sc.add(p,OUTL)
    sc.add(rtower(M1-5,M1-5,0,44,11,((-20,16,0),(45,20,0),(110,16,0)),seed=9,bands=(24,)),OUTL); brazier(sc,M1-5,M1-5,44,6,1.9)
    # the gatehouse
    g=GATE; q=(g-9,M1-9,0,g+9,M1+2,42); sc.add([box(*q,wall(q,[(1,9,11,2,30,'gate',0),(1,9,17,34.5,40.0,'runes',1)],seed=10))]+teeth(q[0],q[1],q[3],q[4],42),OUTL)
    for s in (-1,1): sc.add(rtower(g+s*14,M1-1,0,50,7,((0,24,1),(60,30,0)),seed=11+s,bands=(20,)),OUTL); brazier(sc,g+s*14,M1-1,50,4,1.3)
    bd=lambda c:np.where((c.face==0)[:,None],np.where((((c.v%2.6)<.5)|(np.abs(np.abs(c.u-g)-6)<.5))[:,None],WOODC[2],np.where((noise(np.floor(c.v/2.6),0*c.v,4)>.5)[:,None],WOODC[0],WOODC[0]*.93)),pick(c.face,WOODC))
    sc.add([box(g-7,M1+2,1,g+7,N1+3,3,bd)],OUTL)
    for s in (-1,1): sc.add([box(g+s*7-.7,M1+2,3,g+s*7+.7,N1+3,7,flat(*WOODC[:3]))],OUTL); sc.add([rod((g+s*7,N1+2,6),(g+s*7.6,M1+2,32),.35,flat(*IRON))],OUTL,outline=False)
# --- the keep: three storeys of terraces and the great tower ---------------------------------------------
def keep(sc):
    a=(-58,-58,YZ,36,-10,62); f=[(1,m,4.4,18,30,'arch',l) for m,l in ((14,1),(26,0),(66,1),(78,0))]+[(1,20,6,8,36,'flag',0),(1,72,6,8,36,'flag',0)]+[(2,m,4.4,lo,lo+12,'arch',l) for m,lo,l in ((12,24,1),(22,24,0),(32,24,1),(12,6,0),(22,6,1),(32,6,0))]
    p=[box(*a,wall(a,f,(40,),seed=12,ivy=[(2,42,9,40)]))]+teeth(a[0],a[1],a[3],a[4],62)
    b=(-46,-54,62,22,-24,106); f=[(1,m,4.2,14,27,'arch',l) for m,l in ((9,1),(18,0),(50,1),(59,0))]+[(1,34,13,8,31,'magic',1)]+[(2,m,4.2,14,27,'arch',l) for m,l in ((8,1),(17,1))]+[(1,34,24,34.5,40,'runes',1)]
    p+=[box(*b,wall(b,f,(8,33),seed=13))]+teeth(b[0],b[1],b[3],b[4],106)
    c=(-28,-50,106,4,-30,172); f=[(1,10,4.2,14,28,'arch',1),(1,22,4.2,14,28,'arch',0),(1,16,6.4,14,48,'flag',0),(2,10,4.2,14,28,'arch',1),(2,10,4.2,38,50,'arch',0)]
    p+=[box(*c,wall(c,f,(7,),seed=14))]+teeth(c[0],c[1],c[3],c[4],172,n=5)
    sc.add(p,OUTL,own=True)
    # the last storey: a round crown with the tallest roof
    sc.add(rtower(-12,-40,172,212,8.4,((-20,11,1),(30,11,0),(75,11,1)),roof=48,seed=15,bands=(7,)),OUTL); pennant(sc,-12,-40,264,13,1.2)
    # round towers at the corners, all of different heights
    sc.add(rtower(36,-56,YZ,136,8.5,((20,60,1),(70,40,0),(60,76,1),(75,104,0)),roof=38,seed=16,bands=(48,90)),OUTL); pennant(sc,36,-56,179,11)
    sc.add(rtower(22,-24,62,122,5.6,((5,30,1),(70,40,0)),roof=28,seed=17,bands=(42,)),OUTL); sc.add(rtower(-46,-24,62,130,5.6,((0,24,0),(40,44,1)),roof=30,seed=18,bands=(42,)),OUTL); pennant(sc,-46,-24,165,10)
    sc.add(rtower(-58,-10,0,98,9,((-20,40,0),(15,58,1),(35,74,0)),roof=38,seed=19,bands=(60,),ivy=False),OUTL)
    sc.add(rtower(36,-10,YZ,80,8.5,((5,40,1),(65,18,0),(55,40,0)),seed=20,bands=(46,)),OUTL); brazier(sc,36,-10,80,5,1.7)
    # the way in: a bay with the oak doors under coloured glass
    e=(-22,-12,YZ,2,-2,74); sc.add([box(*e,wall(e,[(1,12,9,5,25,'door',0),(1,12,10,31,50,'magic',1)],(28,),seed=21))]+teeth(e[0],e[1],e[3],e[4],74),OUTL)
    st=lambda c:pick(c.face,[PALE[0],PALE[1],PALE[2]])
    sc.add([box(-16-i*1.2,-2,YZ,-4+i*1.2,0+2.2*i,YZ+5-i*1.6,st) for i in range(3)],OUTL)
    for u in (-18.6,-1.4): torch(sc,u,-2,YZ+17,1)
    for u in (14,): torch(sc,20,-10,YZ+20,1)
def portal(sc,lit=True,upto=999):
    """A ring of old stones on a round dais. Solid: what shines in it is a wall of light."""
    u,v,z,r=PORTAL; R=r+3.2; zc=z+r*ZK*.94
    def dais(c):
        o=pick(np.clip(tone5(c),0,3),STONE); t=c.n[:,2]>.8; d=np.hypot(c.u-u,c.v-v); an=np.arctan2(c.v-v,c.u-u); g=tiles(c,YARD,5,8); m=(d>7.6)&(d<12); g[m]=STONE[3]; x=-an*10.; m=m&rune(x,-(d-9.8)*1.7,5,4.5,6,1.6)&lit; g[m]=CY_[1]; o[t]=g[t]; return o
    sc.add([lathe(u,v,YZ,2,lambda k:14.8+0*k,dais),lathe(u,v,YZ+2,2,lambda k:12.8+0*k,dais)],OUTL)
    def ring(a,b,c): q=np.hypot(a-u,(c-zc)/ZK); an=np.arctan2((c-zc)/ZK,a-u)*7/math.pi; bump=np.where((an%1)<.10,-.5,0)+np.where((np.floor(an)%3)==1,.7,0); return np.maximum(np.maximum(q-R-bump,r-q),np.maximum(np.abs(b-v)-2.1,np.maximum(z-c,c-upto)))
    def pt(c):
        i=np.where(c.n[:,1]>.6,1,np.where(c.n[:,2]>.35,0,np.where(c.n[:,0]>.2,2,3))); x=c.u-u; y=(c.z-zc)/ZK; q=np.hypot(x,y); an=np.arctan2(y,x)*7/math.pi; n=np.floor(an); o=pick(i,STONE)*np.where((noise(n,n*0,3)>.5)[:,None],1,.93); F=c.n[:,1]>.6; m=(an%1)<.10; o[m]=STONE[3]
        m=F&rune(an*4.4,(q-(r+1.6))*2.4,3,4.4)&lit; o[m]=CY_[1]
        m=(smooth(c.u/3,c.z/5,77)>.70)&~m; o[m]=o[m]*.5+MOSS[1]*.5; return o
    disc=lambda a,b,c:np.maximum(np.maximum(np.hypot(a-u,(c-zc)/ZK)-r-.2,np.abs(b-v)-.5),z-c)
    bx=((u-R-1,v-2.7,z),(u+R+1,v+2.7,zc+(R+1)*ZK))
    if upto<900: bx=(bx[0],(*bx[1][:2],upto))
    sc.add([Field(ring,bx,pt)]+([] if not lit else [Field(disc,((u-r-.3,v-.6,z),(u+r+.3,v+.6,zc+(r+.3)*ZK)),lambda c:np.tile(CY_[3],(len(c.u),1)))]),OUTL)
    for s in (-1,1):                                                # two rune stones beside it
        a=u+s*(R+5.5); sc.add([slab(a,v+4,YZ,5.4,5.4,3,flat(*PALE[:3])),frustum(a,v+4,YZ+3,2.1,2.1,1.7,1.7,20,lambda c:np.where((lit&(c.face>0)&rune(np.where(c.face==1,c.u-a,-c.v+v+4)+2.5+5*np.floor((c.z-YZ-6)/9)+20,(c.z-YZ-6)%9-4.5,int(a)+1))[:,None],CY_[1],pick(side3(c),STONE))),frustum(a,v+4,YZ+23,1.8,1.8,.1,.1,4,flat(*PALE[:3]))],OUTL)
def yard(sc):
    st=flat(*STONE[:3])
    # the armoury, a closed timbered house with a slate roof
    b=(-56,4,YZ,-38,20,YZ+21); w=wall(b,[(1,5,5,0,15,'door',0),(1,13,5,7,16,'arch',1),(2,8,5,7,16,'arch',1)],plaster=True,foot=True); 
    def sl(c): s=np.where(c.n[:,1]>.12,0,1); al=np.where(s==0,c.u,c.v); k=c.z-YZ-21; row=np.floor(k/3.2); q=noise(np.floor((al+1.1*(row%2))/2.3),row,3); o=pick(np.where(s==0,1,3),ROOF); m=q<.15; o[m]*=.9; m=(k%3.2)<.9; o[m]*=.86; return o
    r=17.; m_=12.; g=r/8; z=b[5]; rp=lambda c:np.where((c.plane>=2)[:,None],pick(np.where(c.face==1,1,2),WOODC),sl(c))
    sc.add([box(*b,w),gable(b[0],b[1],z,b[3],b[4],r,True,lambda c:pick(np.where(c.face==1,1,2),PLAST)),slope(b[0]-1.5,m_,b[3]+1.5,b[4]+1.5,z+r+2.5,z-1.5*g+2.5,3.4,False,rp),slope(b[0]-1.5,b[1]-1.5,b[3]+1.5,m_,z-1.5*g+2.5,z+r+2.5,3.4,False,rp),box(b[0]-1.5,m_-.5,z+r+1.5,b[3]+1.5,m_+.5,z+r+3.6,flat(ROOF[0],ROOF[2],ROOF[4]))],OUTL)
    # the well
    u,v=-29,22; sc.add([lathe(u,v,YZ,7,lambda k:np.where(k>5,4.6,4.2),lambda c:np.where(((c.n[:,2]>.8)&(np.hypot(c.u-u,c.v-v)<3.2))[:,None],C('#2A6C9C'),blocks(np.arctan2(c.u-u,c.v-v)*4.3,c.z-YZ,tone5(c),STONE,3,3.,4.)))]+[slab(u+s*4,v,YZ,1,1,20,flat(*WOODC[:3])) for s in (-1,1)]+[gable(u-5.6,v-4,YZ+20,u+5.6,v+4,8,True,lambda c:np.where((c.face==2)[:,None],WOODC[1],ROOF[1]*np.where(((c.z%3)<.8)[:,None],.85,1)))],OUTL)
    # straw men to train with, and a rack of spears
    for u,v in ((-50,27),(-40,27)):
        s=round_(P('#F0D48A','#D9B45E','#A88040','#7A5A34')); sc.add([slab(u,v,YZ,1,1,8,flat(*WOODC[:3])),lathe(u,v,YZ+6,11,lambda k:1.2+.75*np.sin(k/11*math.pi),lambda c:np.where((np.abs(c.z-YZ-11)<.8)[:,None],RED[1],s(c))),rod((u-4,v,YZ+14),(u+4,v,YZ+14),.5,s),ball(u,v,YZ+20,1.35,s)],OUTL)
    for u,k in ((6.5,1),):
        p=[box(u-3.5,-9.6,YZ+8,u+3.5,-8.6,YZ+9.5,flat(*WOODC[:3]))]
        for i in range(4): x=u-2.7+i*1.8; p+=[rod((x,-7.4,YZ),(x,-8.8,YZ+19),.3,flat(*WOODC[:3])),frustum(x,-8.8,YZ+19,.6,.35,.05,.05,4.5,flat(PALE[0],PALE[1],PALE[2]))]
        sc.add(p,OUTL)
    for u,v in ((-23,2.5),(3.5,2.5)): brazier(sc,u,v,YZ,12,1.05)
LANE=[(-64,74.6),(-45,74.6),(-27,75),(13,75),(37,74.6),(60,74.6),(74.6,60),(74.6,30),(74.6,0),(74.6,-30),(74.6,-62)]
def build(sc):
    FLAMES.clear(); land(sc); ground(sc); outer(sc); keep(sc); yard(sc); portal(sc); front(sc)
    for u,v in LANE: brazier(sc,u,v,0,13,.95 if (u,v) not in ((-27,75),(13,75)) else 1.25)
    if DAY: sc.shadows()
if __name__=='__main__':
    import time; t=time.time(); DAY='night' not in sys.argv; sc=Scene(); build(sc); print(time.time()-t); picture(sc).resize((W*2,H*2),0).save(sys.argv[1])
