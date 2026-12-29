"""Shops, restaurants, the hotel, the oasis and the ruins of the Desert Cat Empire."""
import big
from big import *
import math
ADOBE=P('#FFF4DE','#FBE3BC','#E2B583','#B98657'); ROSE=P('#FFE6D2','#F8C6A4','#D99872','#A9694E'); WHITE=P('#FFFFFF','#FFF3E2','#E0C9BC','#B39A96')
SKYB=P('#D8F2FF','#A9DDF5','#74B4DC','#4A82B4'); WOOD=P('#D9A066','#B9773F','#8E5630','#5E3519'); CREAM=C('#FFF6E4'); DARK=C('#3A2230'); DARK2=C('#54323C'); PANE=P('#8FE3F0','#4FB4D8'); WL='#4E2A1A'
PURP=P('#D9B0F5','#A56BDB','#7B46B4','#53307E'); GREEN=P('#C6EE86','#86CE5A','#52A548','#35803F','#1F5A34'); BLUE=P('#9BD4F7','#4FA6E8','#2F78C4','#23528E'); PINK=P('#FFC9DA','#FF8FB3','#E0608F','#A83F6B')
TERRA=P('#F2A06A','#D87443','#AE5230','#7C3822')

def wall(pal,b,feats=(),band=None,brick=True,base=None):
    """The walls of a house in box b = (u0, v0, z0, u1, v1, z1). feats: (face, middle, width, low, high, kind, colours)."""
    u0,v0,z0,u1,v1,z1=b
    def f(c):
        o=pick(np.where(c.face==0,0,np.where(c.face==1,1,2)),pal); al=np.where(c.face==1,c.u-u0,v1-c.v); k=c.z-z0; side=c.face>0; R=c.face==2
        if brick:
            row=np.floor(k/5); q=noise(np.floor((al+3*(row%2))/6),row,int(u0*3+v0)); m=side&(q<.13)&((k%5)<2.5)&(((al+3*(row%2))%6)<3.4); o[m]=(o*.62+pick(np.where(R,3,2),pal)*.38)[m]
        if base is not None: m=side&(k<4); o[m]=pick(np.where(R,2,1),base)[m]; m=side&(k>=4)&(k<5); o[m]=CREAM
        if band is not None: m=side&(k>z1-z0-6)&(k<z1-z0-2); o[m]=np.where((np.floor(al/1.5)%2==0)[:,None],pick(np.where(R,2,1),band),np.where(R[:,None],pal[2],CREAM))[m]
        for face,mid,wd,lo,hi,kind,col in feats:
            F=c.face==face; d=al-mid; h=wd/2; arch=hi-(0 if kind in('hatch','sq','sign') else 1)*np.maximum(0,(np.abs(d)/h))**2.2*min(hi-lo,wd*1.5)*.45
            inn=F&(np.abs(d)<h)&(k>=lo)&(k<arch); fr=F&(np.abs(d)<h+.8)&(k>=lo-(1.6 if kind in('win','sq') else 0))&(k<arch+1.8)&~inn
            x=lambda a,b:np.where(R[:,None],b,a)
            if kind=='sign': o[inn]=col(d,k-(lo+hi)/2,R)[inn]; o[fr]=WOOD[2]; continue
            o[fr]=x(CREAM,pal[3]*.4+CREAM*.6)[fr] if kind!='door' else x(col[0],col[2])[fr]
            if kind in('win','sq'):
                g=np.where((k-lo>(hi-lo)*.45)[:,None],PANE[0],PANE[1]); o[inn]=g[inn]; m=inn&(np.abs(d)<.26); o[m]=x(CREAM,WHITE[2])[m]
                sh=fr&(np.abs(d)>h)&(k>=lo); o[sh]=x(col[1],col[2])[sh]
            if kind=='door':
                o[inn]=x(col[1],col[2])[inn]; m=inn&((np.abs(d)<.3)|((np.abs(np.abs(d)-h*.5)<.3)&(k>lo+2))); o[m]=x(col[2],col[3])[m]; m=inn&(np.abs(np.abs(d)-.9)<.35)&(np.abs(k-lo-(hi-lo)*.42)<1); o[m]=GOLD[1]
            if kind=='open':
                o[inn]=DARK; o[inn&(d<-h+1.2)]=DARK2; m=inn&(k<lo+1.5); o[m]=x(LIME[1],LIME[3])[m]; m=inn&(k>arch-5)&((np.floor(d/1.2)%2)==0); o[m]=x(col[1],col[2])[m]
            if kind=='hatch':
                o[inn]=DARK2; o[inn&(k>lo+(hi-lo)*.55)]=DARK
                n=len(col); i=np.floor((d+h)/1.7).astype(int); f1=(d+h)%1.7; m=inn&(k<lo+3.2)&(f1>.3)&(np.abs(d)>1.9); g=pick(i%n,col); g=np.where((k>lo+2)[:,None],np.minimum(g*1.18,255),g); o[m]=g[m]
                m=inn&(np.abs(k-lo-(hi-lo)*.62)<.5)&(np.abs(d)>2.2); o[m]=WOOD[1]; m=inn&(k>lo+(hi-lo)*.62+.5)&(k<lo+(hi-lo)*.62+3)&((d%1.3)>.45)&(np.abs(d)>2.4); o[m]=pick((i*2+1)%n,col)[m]
                m=F&(np.abs(d)<h+.9)&(k<lo)&(k>=lo-1.8); o[m]=x(WOOD[0],WOOD[1])[m]; m=F&(np.abs(d)<h+.5)&(k<lo-1.8)&(k>0); bd=x(WOOD[1],WOOD[2])*np.where((d%2<.45)[:,None],.82,1); o[m]=bd[m]
        return o
    return f
def merlons(b,pal,n=4.6,h=5,w=2.3,ears=False):
    """Battlements round a flat roof, as solids. ears: two pointed ones at each corner side."""
    u0,v0,z,u1,v1=b; out=[]; p=flat(pal[0],pal[1],pal[2])
    out+=[box(u0,v1-1.2,z,u1,v1,z+2.5,p),box(u1-1.2,v0,z,u1,v1,z+2.5,p),box(u0,v0,z,u1,v0+1.2,z+2.5,p),box(u0,v0,z,u0+1.2,v1,z+2.5,p)]
    def at(u,v): out.append(slab(u,v,z+2.5,w,w,h-2,p))
    c=int((u1-u0-w)/n); d=int((v1-v0-w)/n)
    for i in range(c+1): x=u0+w/2+(u1-u0-w)*i/max(c,1); at(x,v1-w/2); at(x,v0+w/2)
    for i in range(1,d): y=v0+w/2+(v1-v0-w)*i/max(d,1); at(u1-w/2,y); at(u0+w/2,y)
    return out
RAW=P('#F0CB92','#DDA766','#B67D48','#8A5A34'); BOARD=P('#EFC78A','#D3A05E','#A87440','#7A4E2A')
def shell(b,feats=()):
    """A house in the making: closed walls of raw brick, boards over every opening and a flat roof of planks."""
    u0,v0,z0,u1,v1,z1=b; z1=z0+(z1-z0)*.74
    def f(c):
        al=np.where(c.face==1,c.u-u0,v1-c.v); k=c.z-z0; o=pick(c.face,[BOARD[0],RAW[1],RAW[2]]); row=np.floor(k/3); s=c.face>0
        m=s&((k%3<.8)|(((al+1.6*(row%2))%3.2)<.45)); o[m]=pick(np.where(c.face==1,2,3),RAW)[m]*.6+o[m]*.4
        t=c.face==0; o[t&((c.u%2.4)<.45)]=BOARD[1]; e=np.minimum(np.minimum(c.u-u0,u1-c.u),np.minimum(c.v-v0,v1-c.v)); o[t&(e<1)]=BOARD[2]
        for face,mid,wd,lo,hi,kind,_ in feats:
            if hi>z1-z0-1 or kind=='sign': continue
            d=al-mid; m=(c.face==face)&(np.abs(d)<wd/2)&(k>=lo)&(k<hi); w=pick(np.where(c.face==1,0,1),BOARD); w=np.where(((k-lo)%4<.9)[:,None],pick(np.where(c.face==1,2,3),BOARD),w); o[m]=w[m]; m=m&(np.abs(d)>wd/2-.7); o[m]=WOOD[2]
        return o
    return [box(u0,v0,z0,u1,v1,z1,f)]
def house(b,pal,feats=(),band=None,base=None,mer=True,**k):
    if big.STAGE==4: return shell(b,feats)
    r=[box(*b,wall(pal,b,feats,band,base=base,**k))]
    if mer: r+=merlons((b[0]-.5,b[1]-.5,b[5],b[3]+.5,b[4]+.5),pal)
    return r
def beams(b,z,side,n=6.):
    """Ends of the roof beams that stick out of the wall."""
    if big.STAGE<5: return []
    u0,v0,_,u1,v1,_=b; w=flat(WOOD[0],WOOD[1],WOOD[2]); r=[]
    if side==1:
        x=u0+2.5
        while x<u1-1.5: r.append(box(x,v1,z,x+1,v1+1.8,z+2.4,w)); x+=n
    else:
        x=v0+2
        while x<v1-1.5: r.append(box(u1,x,z,u1+1.8,x+1,z+2.4,w)); x+=n
    return r
def stripes(a,b,step,axis,o0=0):
    def f(c):
        al={'u':c.u,'v':c.v}[axis]; m=np.floor((al-o0)/step)%2==0; A=pick(np.where(c.face==0,0,np.where(c.face==1,1,2)),a); B=pick(np.where(c.face==0,0,np.where(c.face==1,1,2)),b); return np.where(m[:,None],A,B)
    return f
WC=P('#FFFFFF','#FFF1DC','#E2CDBE','#B8A09A')
def tone(p): return [p[1],p[1]*.85+p[2]*.15,p[2]]
def awning(face,at,lo,hi,z,pal,deep=3.6,drop=3):
    """A striped cloth over a hatch. at: the wall it hangs on."""
    if big.STAGE<6: return []
    a,b=tone(pal),tone(WC)
    if face==1:
        return [slope(lo,at,hi,at+deep,z,z-drop,1.2,False,stripes(a,b,2,'u',lo)),box(lo,at+deep-.3,z-drop-2.4,hi,at+deep,z-drop,stripes(a,b,2,'u',lo))]
    return [slope(at,lo,at+deep,hi,z,z-drop,1.2,True,stripes([pal[1]*.9+pal[2]*.1,a[1],pal[2]],[WC[1],WC[1],WC[2]],2,'v',lo)),box(at+deep-.3,lo,z-drop-2.4,at+deep,hi,z-drop,stripes(a,b,2,'v',lo))]
def dome(u,v,z,r,pal,h=None,ribs=8,neck=2,tip=True):
    """An onion dome with gold ribs and a gold ball on its tip."""
    if big.STAGE==4: return []
    if big.STAGE==5: pal,tip=LIME,False
    h=h or r*ZK*1.35; R=lambda k:r*np.where(k<h*.3,.93+.12*np.sin(np.clip(k/(h*.3),0,1)*np.pi*.5),1.05*np.sqrt(np.clip(1-((k-h*.3)/(h*.72))**2,0,1))**1.15)+.25
    base=round_(pal)
    def f(c):
        o=base(c); an=np.arctan2(c.v-v,c.u-u); q=(an/np.pi*ribs/2+.5)%1; o[(q<.10)&(c.z-z<h*.93)]=o[(q<.10)&(c.z-z<h*.93)]*.7+GOLD[1]*.3; k=c.z-z; m=k<2; o[m]=pick(np.where(c.n[:,1]>c.n[:,0],1,3),GOLD)[m]; return o
    p=[lathe(u,v,z,h,R,f)]
    if tip: g=round_([*GOLD]); p+=[rod((u,v,z+h-1),(u,v,z+h+6),.45,g),ball(u,v,z+h+2.5,1.25,g),ball(u,v,z+h+7,.8,g)]
    return p
def keeper(sc,row,u,v,z,flip=False):
    """A cat's head behind a counter; the point is on the wall just over the counter."""
    if big.STAGE<6: return
    s=Image.open(A+'cat_fun.png').convert('RGBA').crop((0,row*20,24,row*20+20)); bb=s.getbbox(); s=s.crop(bb); s=s.transpose(0) if flip else s
    x,y=scr(u,v,z); sc.flat(s,x-s.width//2,y-s.height+1,(z+np.arange(s.height-1,-1,-1)[:,None])/2+.9)
def sprite(sc,name,u,v,foot=None,crop=None,dx=0):
    p=Image.open(A+name+'.png').convert('RGBA'); p=p.crop(crop) if crop else p; x,y=scr(u,v); foot=p.height-9 if foot is None else foot; y=round(y); top=y-foot
    t=np.maximum(((u+v)-(np.arange(top,top+p.height)[:,None]+.5-CY))/2,.2); sc.flat(p,round(x)-p.width//2+dx,top,t)
def shade(sc,u,v,rx,ry,soft=.80):
    x,y=scr(u,v); m=(((sc.xx+.5-x)/rx)**2+((sc.yy+.5-y)/ry)**2<1)&(sc.t<1.2)&sc.a&(sc.t>-50); sc.rgb[m]*=np.array([.82,.74,.80])

# --- plants, drawn like the palms of the game ----------------------------------------------------
class Pic:
    def __init__(s,w,h): s.w,s.h=w,h; s.a=np.zeros((h,w,4))
    def put(s,x,y,c):
        x,y=int(math.floor(x)),int(math.floor(y))
        if 0<=x<s.w and 0<=y<s.h: s.a[y,x,:3]=c; s.a[y,x,3]=255
    def add(s,o,line):
        m=o.a[...,3]>0; g=np.zeros_like(m)
        for q,ax in ((1,0),(-1,0),(1,1),(-1,1)): g|=np.roll(m,q,ax)
        g&=~m; s.a[g]=[*C(line),255]; s.a[m]=o.a[m]
def limb(p,a,b,c,w0,w1,pal):
    a,b,c=map(np.array,(a,b,c)); a=a*1.;n=int(np.hypot(*(b-a))+np.hypot(*(c-b)))*3
    for i in range(n+1):
        k=i/n; q=(a+(b-a)*k)*(1-k)+(b+(c-b)*k)*k; al=(b-a)*(1-k)+(c-b)*k; al=al/max(np.hypot(*al),1e-6); s=np.array([-al[1],al[0]]); s=-s if s[0]+s[1]*.5<0 else s; w=w0+(w1-w0)*k
        for d in np.arange(-w,w+.01,.25): p.put(*(q+s*d),pal[0] if d<-w*.35 else (pal[2] if d>w*.4 else pal[1]))
def frond(img,fr,bend,to,tn):
    G=P('#C2F272','#62C64C','#38A044','#23793C','#175C36'); f=Pic(img.w,img.h); r=Pic(img.w,img.h); fr,bend,to=[np.array(q,float) for q in (fr,bend,to)]; far=0;be=fr
    for i in range(91):
        k=i/90; q=(fr+(bend-fr)*k)*(1-k)+(bend+(to-bend)*k)*k; far+=np.hypot(*(q-be)); be=q; al=(bend-fr)*(1-k)+(to-bend)*k; al=al/max(np.hypot(*al),1e-6); s=np.array([-al[1],al[0]])
        if s[1]<0 or (abs(s[1])<.2 and s[0]*(to[0]-fr[0])>0): s=-s
        w=3.4*math.sin((.12+.86*k)*math.pi)*(.45 if far%4<1.3 else 1)+.3
        for d in np.arange(-w*.7,w+.01,.25): f.put(*(q+s*d),G[tn+1] if d<=.4 else G[tn+2])
        if k<.9: r.put(*q,G[tn])
    img.add(f,'#103F28'); m=r.a[...,3]>0; img.a[m]=r.a[m]
def palm_pic(tall,bow,lean):
    img=Pic(88,100); foot=np.array([44.,92.]); fr=foot+[lean,-tall+14]; t=Pic(88,100); bark=P('#DDA468','#B77A46','#83502C')
    limb(t,foot,foot+[bow,-tall*.42],fr+[0,2],2.8,1.4,bark); limb(t,foot+[-1,-2],foot+[-4,-1],foot+[-7,1],1.8,.6,bark); limb(t,foot+[1,-2],foot+[3,-1],foot+[6,1],1.8,.6,bark)
    for y in range(int(fr[1])+4,89,4):
        n=0
        for x in range(88):
            if t.a[y,x,3]>0: t.put(x,y+(1 if n in(1,2) else 0),C('#6B3F22')); n+=1
    img.add(t,'#472814')
    for a,b,k in [((1,-11),(-11,-16),2),((3,-12),(14,-14),2),((-10,-13),(-20,1),1),((12,-13),(20,2),1),((-15,-6),(-17,14),0),((15,-5),(16,15),0),((-5,-5),(-7,15),0),((7,-4),(6,15),1)]: frond(img,fr,fr+a,fr+b,k)
    n=Pic(88,100); D=P('#F2A04A','#C9682E','#8E4320')          # dates
    for x,y in ((-3,3),(3,3),(0,6),(-1,2),(2,6)):
        for i in range(-2,3):
            for j in range(-2,3):
                if i*i+j*j<5: n.put(fr[0]+x+i,fr[1]+y+j,D[0] if i+j<-1 else D[1] if i+j<2 else D[2])
    img.add(n,'#4A1E10'); return Image.fromarray(img.a.astype('uint8'))
PALMS=[palm_pic(*a) for a in ((58,-7,5),(66,8,-6),(50,5,3),(44,-5,-4))]
def palm(sc,u,v,k):
    shade(sc,u+3,v-3,17,7); p=PALMS[k]; x,y=scr(u,v); x,y=round(x),round(y); top=y-92
    t=np.maximum(((u+v)-(np.arange(top,top+100)[:,None]+.5-CY))/2,.2); sc.flat(p,x-44,top,t)
def tuft(sc,u,v,k=0):
    """Reeds and grass."""
    p=Pic(20,18); r=np.random.RandomState(k); q=Pic(20,18)
    for i in range(7): 
        x=5+i*1.6; limb(q,(x,15),(x+r.uniform(-1,1),10),(x+r.uniform(-4,4),r.uniform(2,8)),.9,.4,[GREEN[1],GREEN[2],GREEN[3]])
    p.add(q,'#1F5A34'); x,y=scr(u,v); y=round(y); t=np.maximum(((u+v)-(np.arange(y-15,y+3)[:,None]+.5-CY))/2,.2); sc.flat(Image.fromarray(p.a.astype('uint8')),round(x)-10,y-15,t)

# --- things to sit and eat at ----------------------------------------------------------------------
def parasol(sc,u,v,pal,r=8.5,h=26,z=0):
    n=10
    def f(c):
        a=np.floor((np.arctan2(c.v-v,c.u-u)/(2*np.pi)+.5)*n)%2==0; i=np.where(c.n[:,1]-c.n[:,0]>.12,0,np.where(c.n[:,1]-c.n[:,0]>-.35,1,2)); o=np.where(a[:,None],pick(i,[pal[0]*.4+pal[1]*.6,pal[1],pal[2]]),pick(i,[WC[0],WC[1],WC[2]])); m=c.z-z<h+1.6; o[m]*=.9; return o
    cone=lathe(u,v,z+h,11,lambda k:np.where(k<1.5,r,r*np.clip(1-(k-1.5)/9.5,0,1)**.8),f)
    sc.add([rod((u,v,z),(u,v,z+h+2),.45,flat(WC[0],WC[1],WC[2])),cone,ball(u,v,z+h+11.5,.8,round_([*GOLD]))],WL)
def table(sc,u,v,cloth,food,z=0,parap=None):
    fl=round_([cloth[0],cloth[0],cloth[1],cloth[2]],(.8,.3,-.3)); p=[lathe(u,v,z,8,lambda k:np.where(k<6.5,1.2,4.6),lambda c:np.where((c.z-z<6.5)[:,None],WOOD[2],fl(c)))]
    for a,b,c in food: p.append(ball(u+a,v+b,z+8.6,1.1,round_([*c]),1.8))
    sc.add(p,WL)
def cushion(sc,u,v,pal,z=0): sc.add([lathe(u,v,z,2.4,lambda k:2.7-abs(k-1.2)*.3,round_([*pal]))],WL)
def pot(sc,u,v,s,pal,z=0,band=TEAL):
    h=19*s
    def R(k): q=k/h; return s*np.where(q<.8,1.5+2.1*np.sin(np.clip(q/.8,0,1)*np.pi*.82+.25),1.55+ (q-.8)*4)
    b=round_([*pal])
    def f(c): o=b(c); k=(c.z-z)/h; m=(k>.42)&(k<.58); o[m]=pick(np.where(light(c.n)>.3,0,1),[CREAM,band[2]])[m]; o[c.n[:,2]>.93]=DARK; return o
    sc.add([lathe(u,v,z,h,R,f)],WL)
def crate(sc,u,v,s,h,fill=None,z=0):
    def f(c):
        al=np.where(c.face==1,c.u-u,c.v-v); o=pick(c.face,[WOOD[0],WOOD[1],WOOD[2]]); o[(c.face>0)&(((c.z-z)%3)<.8)]*=.82; o[(c.face>0)&(np.abs(al)>s/2-.8)]=WOOD[0]*.92
        if fill is not None: e=np.maximum(abs(c.u-u),abs(c.v-v))<s/2-.6; m=(c.face==0)&e; q=noise(c.u*.9,c.v*.9,5); o[m]=pick((q*len(fill)).astype(int),fill)[m]
        return o
    sc.add([slab(u,v,z,s,s,h,f)],WL)
def lamp(sc,u,v,h=22):
    w=flat(WOOD[0],WOOD[1],WOOD[2]); g=flat(GOLD[0],GOLD[1],GOLD[2])
    sc.add([slab(u,v,0,2.6,2.6,2,flat(LIME[0],LIME[2],LIME[3])),slab(u,v,2,1,1,h-2,w),slab(u,v,h,3,3,5,lambda c:np.where(((c.face>0)&(c.z>h+1)&(c.z<h+4))[:,None],C('#FFE98A'),g(c))),frustum(u,v,h+5,2,2,.1,.1,4,flat(TEAL[1],TEAL[1],TEAL[2]))],WL)

# --- the shops -------------------------------------------------------------------------------------
def goods(*a): return [C(x) for x in a]
def icon(rows,cols,s,bg,bg2):
    """A little picture for a sign, painted on the wall itself so that it follows the wall."""
    g=np.array([list(r) for r in rows]); hh,ww=g.shape
    def f(d,k,R):
        x=np.floor(d*2/s+ww/2).astype(int); y=np.floor(hh/2-k/s).astype(int); o=np.where(R[:,None],bg2,bg)*1.; ok=(x>=0)&(x<ww)&(y>=0)&(y<hh); ch=np.where(ok,g[np.clip(y,0,hh-1),np.clip(x,0,ww-1)],'.')
        for q,c in cols.items(): o[ch==q]=C(c)
        return o
    return f
FISH=["...ooo....o","..ooooo..oo",".owoooooooo",".okoooooooo",".oooooooo..","..ooooo..oo","...ooo....o"]
BED=["g..........","g..........","gww........","gwwrrrrrrr.","ggggggggggg","ggggggggggg","g.........g"]
GEM=["..rrrrr..",".rwrrrrd.","rrwrrrrdd",".rrrrrdd.","..rrrdd..","...rdd...","....d...."]
TEA=["..k.k....",".........","wwwwwww..","wttttttww","wwwwwww.w","wwwwwwww.",".wwwww...","..www...."]
PAW=["..o..o..",".oo..oo.",".oo..oo.","o......o","oo.oo.oo","..oooo..",".oooooo.",".oo..oo."]
def stall(sc,u0,u1,v0,v1,pal,gd,row,peak=13):
    """A market stall: closed walls, one hatch to the street, a striped tent for a roof."""
    b=(u0,v0,0,u1,v1,25); m=(u1-u0)/2; f=[(1,m,(u1-u0)-3,8,19,'hatch',gd)]
    pr=[box(*b,wall([WC[0],pal[0]*.35+WC[1]*.65,pal[0]*.35+WC[2]*.65,WC[3]],b,f,brick=False))]
    cu,cv=(u0+u1)/2,(v0+v1)/2
    def tent(c):
        s=np.where(c.face==1,(c.u-cu)/np.maximum((27+peak-c.z)/peak,.05),(c.v-cv)/np.maximum((27+peak-c.z)/peak,.05)); k=np.floor(s/2.6+.5)%2==0
        i=np.where(c.n[:,1]>c.n[:,0],0,1); return np.where(k[:,None],pick(i,[pal[1],pal[2]]),pick(i,[WC[1],WC[2]]))
    pr+=[frustum(cu,cv,25,(u1-u0)/2+2,(v1-v0)/2+3,.2,.2,peak,tent),box(u0-2,v0-3,22.5,u1+2,v1+3,25,lambda c:np.where((np.floor(np.where(c.face==1,c.u-cu,c.v-cv)/2.6+.5)%2==0)[:,None],pick(c.face,[pal[1],pal[1],pal[2]])*.94,pick(c.face,[WC[1],WC[1],WC[2]]))),ball(cu,cv,25+peak,1.1,round_([*GOLD]))]
    sc.add(pr,WL); keeper(sc,row,cu,v1,10,row%2==0)
def big_fish(u,v,z,pal,s=1.):
    """A fat fish that lies along u, for the roof of the restaurant."""
    loc=lambda a,b,c:((a-u)/s,(b-v)/s,(c-z)/ZK/s)
    def f(a,b,c):
        x,y,h=loc(a,b,c); body=el(x,y,h,(0,0,0),(8,2.7,4.2)); k=np.clip((-x-6.5)/5,0,1); tail=np.maximum(np.maximum(np.abs(h)-(1+3.6*k),np.abs(y)-.8),np.maximum(x+6.2,-x-11+np.abs(h)*-.35)); q=np.clip((x+4)/6,0,1); fin=np.maximum(np.maximum(np.abs(y)-.7,h-(4.2+1.8*np.sin(q*np.pi))),np.maximum(-h+2,np.abs(x+1)-3)); return np.minimum(np.minimum(body,tail),fin)
    rp=round_([*pal])
    def paint(c):
        x,y,h=loc(c.u,c.v,c.z); o=rp(c); m=(np.abs(x-4.2)<.4)&(np.abs(h)<3.4); o[m]=pal[3]; m=((x-5.6)**2+(h-1)**2<1.5); o[m]=C('#FFFFFF'); m=((x-5.8)**2+(h-1)**2<.5); o[m]=C('#2A1A2A'); m=(np.abs(((x+h*.5)%2.6)-1.3)<.25)&(x<3)&(x>-6)&(h<2.6); o[m]=o[m]*.8+pal[3]*.2; m=(h<-1.6)&(x<4); o[m]=o[m]*.5+CREAM*.5; return o
    return Field(f,((u-12*s,v-3*s,z-6*ZK*s),(u+9*s,v+3*s,z+7*ZK*s)),paint)
def restaurant(sc):
    b=(-96,64,0,-72,83,30)
    f=[(1,5.5,4.6,0,17,'door',TEAL),(1,15.5,10,9,22,'hatch',goods('#F2604F','#FFD84A','#F59A4A','#8FD06A')),(2,6,4,11,21,'win',TEAL),(2,13,4,11,21,'win',TEAL)]
    sc.add(house(b,ADOBE,f,band=RED,base=TEAL)+beams(b,24,2),WL); keeper(sc,3,-80.5,83,11)
    sc.add(awning(1,83,-86.5,-74.5,27,RED),WL)
    if big.STAGE==4: return
    if big.STAGE==6: sc.add([box(-91,70,30,-77,77,34,flat(WOOD[0],WOOD[1],WOOD[2])),rod((-88,73.5,33),(-88,73.5,40),.6,flat(WOOD[0],WOOD[1],WOOD[2])),rod((-80,73.5,33),(-80,73.5,40),.6,flat(WOOD[0],WOOD[1],WOOD[2])),big_fish(-84,73.5,47,P('#FFD19A','#FF9A4A','#E8702E','#AE4722'),1.15)],WL)
    # the terrace: a tiled floor with a low wall at the back
    def floor(c):
        q=(np.floor(c.u/3)+np.floor(c.v/3))%2==0; o=np.where(q[:,None],C('#F7B98A'),C('#FFE4C0')); o[c.face==1]=LIME[2]; o[c.face==2]=LIME[3]; return o
    sc.add([box(-71,64,0,-46,83,2,floor)],WL); sc.add([box(-71,63,0,-46,65,9,flat(ADOBE[0],ADOBE[1],ADOBE[2]))],WL)
    for i in range(5) if big.STAGE==6 else (): sc.add([box(-70+i*5,62.6,9,-67+i*5,65.4,12,flat(GREEN[1],GREEN[2],GREEN[3])),*[ball(-69+i*5+q,65,12,.7,round_([*PINK])) for q in (0,1.6)]],WL)
def carpet_shop(sc):
    b=(66,2,0,83,19,30); f=[(2,12.5,5,0,18,'open',RED),(1,8.5,5,10,22,'win',RED)]
    sc.add(house(b,ROSE,f,band=None,base=RED)+beams(b,25,1),WL)
    if big.STAGE<6: return
    # rugs hang on its wall and lie rolled up in front
    def rug(p,q,u,lo,hi,a,z):
        def g(c):
            d=c.v-a; k=c.z-z; o=pick(np.where(c.face==2,1,0),[p[1],p[1]*.8+p[2]*.2]); e=(np.abs(d)>2.4)|(k<2)|(k>17); o[e]=q[1]; m=(np.abs(d)/2.2+np.abs(k-9.5)/6)%.55<.2; o[m&~e]=q[0]; o[k<.8]=CREAM; return o
        return box(u,a-3.1,z,u+.7,a+3.1,z+19,g)
    sc.add([rug(PURP,GOLD,83,0,0,14.6,5),rug(TEAL,RED,83,0,0,3.4+.6,5)][:1],WL)
    for i,p in enumerate((RED,BLUE,PURP,GOLD,TEAL)):
        a=round_([p[0],p[1],p[1],p[2],p[3]]); sc.add([rod((69+i*2.5,20.5,0),(69+i*2.5,20.5,15-i%2*2),1.15,lambda c,a=a,p=p:np.where((c.n[:,2]>.8)[:,None],CREAM,np.where(((c.z%5)<1)[:,None],CREAM,a(c))))],WL)
    sc.add(awning(2,83,3.2,10.6,28,RED),WL)
def gem_shop(sc):
    b=(66,28,0,83,44,28); f=[(2,8,10,9,21,'hatch',goods('#FF5F7E','#4FC3F7','#FFD84A','#B07BE8')),(1,8.5,5,0,17,'door',PURP)]
    sc.add(house(b,SKYB,f,band=PURP,base=PURP),WL); keeper(sc,1,83,36,11,True); sc.add(awning(2,83,30,42,26,PURP),WL)
    sc.add(dome(74.5,36,28,6.6,PURP),WL)
def tea_house(sc):
    b=(43,70,0,59,84,25); f=[(1,8,9.5,9,20,'hatch',goods('#8FE0CC','#FFD84A','#FF9FB8')),(2,7,4.6,0,16,'door',GREEN[1:])]
    sc.add(house(b,WHITE,f,band=GREEN[1:],base=None),WL); keeper(sc,4,51,84,11); sc.add(awning(1,84,45,57,24,GREEN[1:]),WL)
    if big.STAGE<6: return
    # a giant teapot on its roof
    t=P('#C9FFF0','#6FE0C8','#38B09C','#1F7C78'); r=round_([*t]); g=round_([*GOLD]); u,v,z=51,77,25
    def bp(c):
        o=r(c); k=c.z-z-2; m=(k>7)&(k<10); o[m]=np.where((np.floor(np.arctan2(c.v-v,c.u-u)*5)%2==0)[:,None],GOLD[1],CREAM)[m]*np.where(light(c.n)[m]>.2,1,.8)[:,None]; return o
    sc.add([lathe(u,v,z,2,lambda k:3.6+0*k,g),lathe(u,v,z+2,21,lambda k:5.9*np.sqrt(np.clip(1-((k-9.5)/12.2)**2,0,1))+.2,bp),lathe(u,v,z+22,2.5,lambda k:2.8-k*.7,g),ball(u,v,z+26,1,g),rod((u+4,v,z+9),(u+9,v,z+21),1.3,r,.9),rod((u-4.5,v,z+18),(u-8.6,v,z+18),.8,g),rod((u-8.6,v,z+18),(u-8.2,v,z+8),.8,g),rod((u-8.2,v,z+8),(u-4.5,v,z+6),.8,g)],WL)
def hotel(sc):
    T=TEAL; w=lambda *a:a
    rows=[]
    for i in range(5):
        for z in (6,21,36): rows.append((2,9+i*6,3.3,z,z+9,'win',T))
    b=(64,-90,0,83,-48,50)
    sc.add(house(b,ADOBE,rows,band=TEAL,base=TERRA),WL)
    for i in range(5) if big.STAGE>4 else ():                         # little balconies with flowers
        for z in (19,34):
            if (i+z)%2: a=-48-(9+i*6); sc.add([box(83,a-2.4,z-1,85.4,a+2.4,z+2,flat(TERRA[0],TERRA[1],TERRA[2])),*[ball(84.4,a+q,z+3,1.0,round_([*[PINK,RED,PINK][j]]))for j,q in enumerate((-1.5,0,1.5))]],WL)
    # the two towers, with domes
    e=(62,-98,0,85,-84,62); f=[(2,7,4,z,z+10,'win',T) for z in (8,25,42)]
    sc.add(house(e,WHITE,f,band=T,base=TERRA),WL); big.STAGE>4 and sc.add([lathe(73.5,-91,62,5,lambda k:7+0*k,round_([*WHITE])),*dome(73.5,-91,67,6.4,TEAL)],WL)
    t=(62,-54,0,86,-34,68)
    bed=icon(BED,{'g':'#FFD84A','w':'#FFFFFF','r':'#F2604F'},1.6,C('#2F78C4'),C('#23528E'))
    f=[(2,10,8,0,24,'open',RED),(2,5,3.4,36,47,'win',T),(2,15,3.4,36,47,'win',T),(1,6,3.8,8,19,'win',T),(1,18,3.8,8,19,'win',T),(1,12,12,28,45,'sign',bed),(1,5,3.4,50,59,'win',T),(1,12,3.4,50,59,'win',T),(1,19,3.4,50,59,'win',T),(2,5,3.4,51,60,'win',T),(2,15,3.4,51,60,'win',T)]
    sc.add(house(t,WHITE,f,band=T,base=TERRA),WL); big.STAGE>4 and sc.add([lathe(74,-44,68,6,lambda k:9.6+0*k,round_([*WHITE])),*dome(74,-44,74,9,TEAL)],WL)
    sc.add(awning(2,86,-50,-38,34,RED,5,4),WL)
    if big.STAGE<6: return
    sc.add([box(86,-47,0,96,-41,.8,lambda c:np.where((np.abs(np.abs(c.v+44)-2.4)<.35)[:,None],GOLD[1],pick(c.face,[RED[1],RED[2],RED[3]])))],WL,outline=False)
    for q in (-50,-38): pot(sc,89,q,.75,TERRA); tuft(sc,89.2,q+.1,int(-q)) if False else None
    for i,p in enumerate((RED,BLUE,GOLD)): parasol(sc,73.5,-78+i*10,p,5.5,14,50)
def pool(sc):
    b=(62,-28,84,-8)
    def f(c):
        o=np.where(((np.floor(c.u/2.5)+np.floor(c.v/2.5))%2==0)[:,None],C('#FFFFFF'),C('#F3E3CE')); o[c.face==1]=LIME[2]; o[c.face==2]=LIME[3]
        d=np.hypot((c.u-73)/8.6,(c.v+18)/7.4); e=(np.abs((c.u-73)/8.6)**3+np.abs((c.v+18)/7.4)**3)**(1/3); t=c.face==0
        o[t&(e<1.10)]=TEAL[2]; o[t&(e<1.0)]=C('#58C8EE'); o[t&(e<1.0)&(c.u-73-(c.v+18)<-12)]=C('#3FAEDD'); g=np.abs((c.u*1.1+np.sin(c.v*.9)*1.6)%6-3)<.4; o[t&(e<.94)&g&(noise(c.u/3,c.v/3,6)>.45)]=C('#D6F6FF'); o[t&(e<1.0)&(c.v<-18-7.4*np.sqrt(np.clip(1-np.abs((c.u-73)/8.6)**3,0,1))+2.2)]=C('#2E93C6'); return o
    dry=lambda c:np.where((np.abs(f(c)-C('#FFFFFF')).sum(1)>150)[:,None]&(c.face==0)[:,None],np.where((((c.u%3)<.5)|((c.v%3)<.5))[:,None],C('#8FCBDD'),C('#BFE6EE')),f(c))
    sc.add([box(b[0],b[1],0,b[2],b[3],2,f if big.STAGE==6 else dry)],WL)
def lounger(sc,u,v,pal,z=2): sc.add([box(u-4.5,v-1.7,z+1.4,u+3,v+1.7,z+2.6,stripes(tone(pal),tone(WC),1.5,'u')),slope(u-8,v-1.7,u-4.5,v+1.7,z+7,z+2.6,1.2,True,stripes(tone(pal),tone(WC),1.5,'u'))][:2],WL)
def gate(sc):
    """Two thick towers and a beam over the avenue, with a gold cat on each."""
    def tower(u):
        def f(c):
            o=courses(c,LIME,0,6,6.,int(u)+70)[0]; al=np.where(c.face==1,c.u-u,c.v-79); k=c.z
            m=(c.face>0)&(k>36)&(k<40); o[m]=np.where((np.floor(al/1.2)%2==0)[:,None],pick(np.where(c.face==1,1,2),TEAL),pick(np.where(c.face==1,1,2),GOLD))[m]
            m=(c.face>0)&(k>30)&(k<32); o[m]=pick(np.where(c.face==1,1,2),RED)[m]; m=(c.face>0)&(k<5); o[m]=pick(np.where(c.face==1,1,2),RED)[m]
            g=icon(PAW,{'o':'#177579'},1.5,LIME[1],LIME[2]); q=(c.face==1)&(np.abs(al)<3)&(np.abs(k-20)<6); pic=g(al,k-20,c.face==2); hit=q&(np.abs(pic-LIME[1]).sum(1)>5); o[hit]=pic[hit]; return o
        if big.STAGE==4: return [frustum(u,79,0,6.4,5.4,5.4,4.5,30,lambda c:courses(c,LIME,0,6,6.,int(u)+70)[0])]
        return [frustum(u,79,0,6.4,5.4,5,4.2,43,f),slab(u,79,43,12.4,10.6,3,flat(LIME[0],LIME[1],LIME[3])),slab(u,79,46,11,9.2,2,flat(LIME[0],LIME[2],LIME[4]))]
    def beam(c):
        o=courses(c,LIME,27,7,6.,5)[0]; m=(c.face==1)&(c.z>30)&(c.z<38); x=c.u-18; dk=np.abs(x)
        o[m]=TEAL[2]; w=m&(dk>3)&(dk<9.5)&(np.abs(c.z-34+ (dk-3)*.15)<3.2-(dk-3)*.35); o[w]=np.where((np.floor(dk/1.1)%2==0)[:,None],GOLD[1],RED[1])[w]
        q=m&((x/2.6)**2+((c.z-33.6)/3)**2<1); o[q]=GOLD[1]; q=m&(np.abs(dk-1.5)<(38-c.z)*.3)&(c.z>35.5)&(dk<2.4); o[q]=GOLD[1]; q=m&(np.abs(dk-1.1)<.35)&(np.abs(c.z-34)<.8); o[q]=DARK
        return o
    sc.add(tower(.5)+tower(35.5),'#6B3A1C')
    for u in (.5,35.5) if big.STAGE==6 else (): sitting_cat(sc,u,79,48,.40,GOLD)
def sitting_cat(sc,U,V,z0,k,pal):
    """A cat that sits and looks along v; one unit high = 1/33 of itself."""
    def f(u,v,z):
        l,w,h=(v-V)/k,(u-U)/k,(z-z0)/ZK/k; a=np.abs(w); b=smin(el(l,w,h,(-3,0,8),(9,8.4,9)),el(l,w,h,(1,0,15),(6.4,6.2,10)),3); b=np.minimum(b,cap(l,a,h,(5,3.2,2),(5,3.2,14),2.5)); b=np.minimum(b,cap(l,a,h,(6,3.2,1.6),(9,3.2,1.6),2.4)); hd=smin(el(l,w,h,(3,0,28),(7,8.6,7.2)),el(l,w,h,(9,0,26),(3,3.6,2.6)),1.5)
        q=np.clip((h-32)/8,0,1); e=np.maximum(np.maximum(np.abs(a-5.4)-(3.2*(1-q)+.2),np.abs(l-2.5)-1.6),np.maximum(31-h,h-40)); return np.minimum(np.minimum(b,hd),e)*k
    r=round_([*pal])
    def paint(c):
        l,w,h=(c.v-V)/k,(c.u-U)/k,(c.z-z0)/ZK/k; o=r(c); m=(l>5)&(np.abs(np.abs(w)-3.6)<1.3)&(np.abs(h-29)<1.7); o[m]=DARK; m=(np.abs(h-20.6)<1.3)&(l>-6); o[m]=pick(np.where(light(c.n)>.2,1,2),TEAL if pal is not TEAL else GOLD)[m]; return o
    sc.add([Field(f,((U-9*k,V-13*k,z0),(U+9*k,V+13*k,z0+40*ZK*k)),paint)],'#6E4010')

# --- the ruins -------------------------------------------------------------------------------------
def column(sc,u,v,h,r=2.6,whole=False,seed=0,add=None,z=0):
    """Fluted, with painted bands. A broken one ends in a ragged edge."""
    def R(k): return np.where(k<2.5,r+.9,np.where(whole&(k>h-7),r+ (k-(h-7))*.30,r-.3*k/50))
    def ff(a,b,c): 
        an=np.arctan2(b-v,a-u); top=h-(0 if whole else 1)*(3+3.4*np.sin(an*2+seed)+2*np.sin(an*5+seed*2)); return np.where((c<=z+top)&(c>=z),np.hypot(a-u,b-v)-R(np.clip(c-z,0,h)),9)
    b=round_([LIME[0],LIME[1],LIME[2],LIME[3],LIME[4]])
    def f(c):
        k=c.z-z; o=b(c); an=np.arctan2(c.v-v,c.u-u); side=c.n[:,2]<.7; m=side&((an/np.pi*7)%1<.3)&(k>3)&(k<h-8); o[m]=o[m]*.86
        m=side&(np.floor(k/12)*12+11.2<k); o[m]=o[m]*.7
        if whole: 
            for q,p in ((h-7,TEAL),(h-10,RED)): m=side&(np.abs(k-q)<1.2); o[m]=pick(np.where(light(c.n)>.3,1,2),p)[m]
        return o
    pr=[slab(u,v,z,2*r+2.4,2*r+2.4,2,flat(LIME[0],LIME[2],LIME[3])),Field(ff,((u-r-3,v-r-3,z),(u+r+3,v+r+3,z+h)),f)]
    if whole: pr.append(slab(u,v,z+h,2*r+2.4,2*r+2.4,3,flat(LIME[0],LIME[1],LIME[3])))
    sc.add(pr+(add or []),'#6B3A1C')
def drum(sc,u,v,r,l,along,z=0):
    """A piece of a column that lies on the ground."""
    z0=r*ZK*.86; a,b=((u-l/2,v),(u+l/2,v)) if along=='u' else ((u,v-l/2),(u,v+l/2)); rp=round_([*LIME])
    def f(x,y,w): q=np.hypot((y-v) if along=='u' else (x-u),(w-z-z0)/ZK)-r; e=np.abs((x-u) if along=='u' else (y-v))-l/2; return np.where(w<z,9,np.maximum(q,e))
    def p(c):
        o=rp(c); q=np.hypot((c.v-v) if along=='u' else (c.u-u),(c.z-z-z0)/ZK); e=(c.n[:,0]>.8) if along=='u' else (c.n[:,1]>.8); o[e&(np.abs(q-r*.55)<.4)]=LIME[4]; an=np.arctan2((c.z-z-z0)/ZK,(c.v-v) if along=='u' else (c.u-u)); m=~e&((an/np.pi*7)%1<.3); o[m]*=.86; return o
    sc.add([Field(f,((u-l/2-r,v-l/2-r,z),(u+l/2+r,v+l/2+r,z+2*r*ZK)),p)],'#6B3A1C')
def block(sc,u,v,ex,ey,h,z=0,seed=0):
    def f(c):
        o=pick(c.face,[LIME[0],LIME[2],LIME[3]]); q=noise(c.u*1.2,c.z/2+c.v*1.2,seed); o[q>.93]*=.88; e=np.minimum(np.minimum(c.u-(u-ex/2),u+ex/2-c.u),np.minimum(c.v-(v-ey/2),v+ey/2-c.v)); m=(c.face==0)&(e<.6); o[m]=C('#FFFDF0'); return o
    sc.add([slab(u,v,z,ex,ey,h,f)],'#6B3A1C')
def temple(sc):
    """The old temple: a raised floor with rows of columns, some whole under a beam, some broken."""
    u0,v0,u1,v1=-38,12,-18,52
    def fl(c):
        o=courses(c,LIME,0,2.6,6.,61)[0]; t=c.face==0; q=noise(np.floor(c.u/5.25),np.floor(c.v/5),8); o[t]=pick((q*3).astype(int),[PAVE[0],PAVE[1],PAVE[1]])[t]; o[t&(((c.u-u0)%5.25<.5)|((c.v-v0)%5<.5))]=PAVE[2]; m=t&(q>.86); o[m]=SAND[1]; return o
    sc.add([box(u0-3,v0-3,0,u1+3,v1+3,2.6,fl),box(u0,v0,2.6,u1,v1,5.2,fl)],'#6B3A1C'); z=5.2
    H=[14,26,44,44,44]
    L=lambda a,b,u,w:box(u-w/2,a,z+47,u+w/2,b,z+54,lambda c:np.where(((c.face>0)&(np.abs(c.z-z-50.5)<1.6)&(np.floor(np.where(c.face==1,c.u,c.v)/1.3)%2==0))[:,None],pick(np.where(c.face==1,1,2),TEAL),pick(c.face,[LIME[0],LIME[1],LIME[3]])))
    vs=[16,24.5,32,40,48]
    for i,v in enumerate(vs): column(sc,-34,v,H[i],whole=H[i]==44,seed=i,z=z)
    sc.add([L(28.5,51.5,-34,6.4)],'#6B3A1C')
    H=[12,22,34,15,44]
    for i,v in enumerate(vs): column(sc,-22,v,H[i],whole=H[i]==44,seed=i+5,z=z)
    block(sc,-28,17,9,6,7,z,2)
    drum(sc,-28,30,2.4,8,'v',z); block(sc,-28,41,4,4,5,z,4)
def fallen_head(sc,U,V):
    """The head of an even older cat, sunk into the sand, one ear broken off."""
    k=.86
    def f(u,v,z):
        l,w,h=(v-V)/k,(u-U)/k,z/ZK/k+1.5; c,s=math.cos(.30),math.sin(.30); w,h=w*c+(h-8)*s,-w*s+(h-8)*c+8; a=np.abs(w)
        d=smin(el(l,w,h,(0,0,8),(9,11,10)),el(l,a,h,(9,2.2,5),(3.2,3,2.8)),1.6); q=np.clip((h-14)/11,0,1); e=np.maximum(np.maximum(np.abs(a-(7+1.2*q))-(4.6*(1-q)+.2),np.abs(l)-2.4*(1-q)-.5),np.maximum(12-h,h-np.where(w>0,17.6+np.sin(l*2)*.5,25.))); return np.where(z<0,9,np.minimum(d,e*.8)*k)
    r=round_([*LIME])
    def p(c_):
        l,w,h=(c_.v-V)/k,(c_.u-U)/k,c_.z/ZK/k+1.5; c,s=math.cos(.30),math.sin(.30); w,h=w*c+(h-8)*s,-w*s+(h-8)*c+8; a=np.abs(w); o=r(c_); dk=C('#6E4526')
        m=(l>3)&(np.abs(h-(9.0-.09*(a-5)**2))<.45)&(np.abs(a-5)<2.7); o[m]=dk; m=(l>9)&(h>6)&(h<7.8)&(a<(h-5.8)*.9); o[m]=C('#C98A62'); m=(l>8)&(np.abs(h-(3.2+.3*np.abs(a-2)**1.6))<.4)&(a<4.2); o[m]=dk
        m=(np.abs(w-3.5-.8*np.sin(h*1.6))<.35)&(h>11.5); o[m]=LIME[4]; m=(h>14.5)&(np.abs(a-7.6)<2.2*(1-np.clip((h-14)/11,0,1)))&(l>0)&(w<0)&(c_.n[:,1]>.5); o[m]=C('#D9A48A'); m=c_.z<2.2+1.5*np.sin(c_.u*.9)+1.0*np.sin(c_.v*1.3); o[m]=pick(np.where(light(c_.n)>.1,1,2),SAND)[m]; return o
    sc.add([Field(f,((U-13,V-10,0),(U+13,V+12,56)),p)],'#6B3A1C')
def ruin_wall(sc):
    """A thick old wall with pictures of cats cut into it; its top is worn down in steps."""
    pics=[["..o..o..","..oooo..","..oooo..","...oo..o",".oooo..o",".ooooo.o",".ooooooo",".oo.oo.."],["..oooo..",".o....o.","o..oo..o",".o....o.","..oooo..","...oo...","..o..o..",".o....o."],["o..oo...","oooooo..",".oooooo.","ooooookoo".replace('k','o')[:8],".oooooo.","oooooo..","o..oo...","........"]]
    def f(v1):
        def g(c):
            o=courses(c,LIME,0,6,7.,77)[0]
            for i,p in enumerate(pics):
                m=(c.face==2)&(np.abs(-c.v+(20-i*9))<4)&(np.abs(c.z-13)<6.5)
                pic=icon(p,{'o':'#A5562E' if i%2==0 else '#177579'},1.5,LIME[3],LIME[3])(-c.v+(20-i*9),c.z-13,c.face==2); h=m&(np.abs(pic-LIME[3]).sum(1)>5); o[h]=pic[h]
            return o
        return g
    p=f(0); sc.add([box(50,-2,0,56,26,20,p),box(50,4,20,56,20,26,p),box(50,7,26,56,14,32,p),box(49,-3,0,57,27,3,flat(LIME[0],LIME[2],LIME[3]))],'#6B3A1C')
def obelisk(sc,u,v,h=62,broken=False):
    def f(c):
        o=pick(c.face,[LIME[0],LIME[1],LIME[3]]); al=np.where(c.face==1,c.u-u,v-c.v); k=c.z-6; q=noise(np.floor(al/1.05),np.floor(k/2.4),int(u)+7); m=(c.face>0)&(np.abs(al)<2.0)&(k>5)&(k<h-9)&((k%2.4)<1.7)&(q>.42)&((k%12)>1.6); o[m]=pick(np.where(c.face==1,1,2),TEAL)[m]; m=(c.face>0)&((k%12)<.9)&(np.abs(al)<2.2)&(k>3)&(k<h-8); o[m]=pick(np.where(c.face==1,2,3),GOLD)[m]; return o
    b=flat(LIME[0],LIME[2],LIME[3]); pr=[slab(u,v,0,11,11,3,b),slab(u,v,3,8.6,8.6,3,b)]
    if broken: pr+=[frustum(u,v,6,3.2,3.2,2.9,2.9,20,f),slab(u-1,v-.8,26,3.4,3.8,4,b)]
    else: pr+=[frustum(u,v,6,3.2,3.2,2.2,2.2,h-8,f),frustum(u,v,h-2,2.5,2.5,.1,.1,9,flat(GOLD[0],GOLD[1],GOLD[2]))]
    sc.add(pr,'#6B3A1C')
def oasis_ground(U,V,g):
    d=np.hypot((U-70)/12.5,(V-68)/13.5)+.10*np.sin(np.arctan2(V-68,U-70)*3+1)+.05*np.sin(np.arctan2(V-68,U-70)*7); n=smooth(U/2,V/2,31)
    m=d<1.5+.22*(n-.5); g[m]=pick(np.digitize(n,[.35,.72]),[C('#98D556'),C('#7CBF46'),C('#A9E063')])[m]; m=(d<1.12); g[m]=SAND[3]; m=d<1.04; g[m]=C('#2E93C6'); m=d<.98; g[m]=C('#46B4E4'); m=d<.72; g[m]=C('#5CC6F0')
    m=(d<.95)&(np.abs((V*1.0+np.sin(U*.8)*1.4)%5.5-2.7)<.35)&(noise(U/3,V/3,8)>.5); g[m]=C('#DDF7FF'); m=(d<1.0)&(np.hypot((U-70)/12.5,(V-70.4)/13.5)+.10*np.sin(np.arctan2(V-68,U-70)*3+1)>1.02)&(V<68); g[m]=C('#2A82B4')
def bunting(sc,a,b,sag=7,cols=(RED,GOLD,TEAL,PURP)):
    """A string of little flags between two points."""
    a,b=np.array(a,float),np.array(b,float); xa,ya=scr(*a); xb,yb=scr(*b); n=int(max(abs(xb-xa),abs(yb-ya)))
    for i in range(n+1):
        k=i/n; p=a+(b-a)*k; s=4*sag*k*(1-k); x,y=xa+(xb-xa)*k,ya+(yb-ya)*k+s; x,y=int(x),int(y); t=(p[2]-s)/2+.3
        def dot(x,y,c):
            if 0<=x<W and 0<=y<H and t>sc.t[y,x]: sc.rgb[y,x]=c; sc.noshade[y,x]=True; sc.t[y,x]=t; sc.a[y,x]=True
        dot(x,y,C('#6B4A3A')); q=i%7
        if q<5 and 3<i<n-3:
            for j in range(1,5-abs(q-2)*2+1): dot(x,y+j,cols[(i//7)%len(cols)][1 if q<3 else 2])
def edging(sc):
    """A low wall along the back edges and short posts along the front ones."""
    p=flat(LIME[0],LIME[2],LIME[3])
    for a,b in ((-99,-70),(-66,-34),(-30,2),(6,38),(42,60)):
        sc.add([box(-99.5,a,0,-97,b,6,p)],'#6B3A1C'); sc.add([box(a,-99.5,0,b,-97,6,p)],'#6B3A1C')
def camp(sc):
    pass
def build(sc,setting=True):
    desert(sc); paint_ground(sc,oasis_ground); edging(sc)
    pyramid(sc,-53,-53,43,166,6.4,146,103,1); pyramid(sc,-70,31,27,100,5.6,86,999,2); pyramid(sc,31,-70,27,100,5.6,86,999,3)
    portal(sc,-53,-8,15,34,8); portal(sc,-70,60,12,28,6,False); portal(sc,31,-41,12,28,6,False)
    plinth(sc,-6,-28,42,68,7); great_cat(sc,17,-19,7,k=1.08)
    temple(sc); ruin_wall(sc); fallen_head(sc,52,41); obelisk(sc,-15,62); obelisk(sc,51,58); obelisk(sc,50,-20,broken=True); drum(sc,54,-9,2.6,9,'u'); block(sc,61,31,5,4,6,0,1); block(sc,58,-28,6,5,8,0,3); block(sc,59,-3.5,3,3,5,0,5)
    for u,v,h,s in ((-92,-30,22,1),(-92,-20,34,2),(-92,-10,12,3),(-22,-92,14,4),(-12,-92,30,5)): column(sc,u,v,h,seed=s)
    drum(sc,-82,-10,2.4,8,'u') if False else None;  block(sc,70,-2,1,1,1) if False else None
    restaurant(sc)
    for u,v,p,q in ((-64,73,RED,0),(-53,77,TEAL,1)):
        table(sc,u,v,WC,[((-1.5,0),0) and (-1.6,.6,TERRA),(1.4,1.4,RED),(.2,-1.6,GOLD)],2); parasol(sc,u,v,p,7.2,27,2)
    stall(sc,-43,-31,73,83,RED,goods('#F2604F','#FFD84A','#7CC24C','#F59A4A'),2); stall(sc,-28,-16,73,83,TEAL,goods('#A56BDB','#F2604F','#4FA6E8','#FFD84A'),0)
    crate(sc,-46.4,80,5,6,[RED[1],RED[0],GREEN[1]]); crate(sc,-13,81,4.6,5,[GOLD[1],GOLD[0],GOLD[2]])
    for a in ((-10.6,76,1.05,TERRA),(-12.4,72,.8,BLUE),): pot(sc,*a)
    gate(sc); tea_house(sc); hotel(sc); pool(sc); carpet_shop(sc); gem_shop(sc)
    for u,v,p in ((79,-25,RED),(79,-11,GOLD)): lounger(sc,u+3,v,p)
    pot(sc,68,46.6,.9,TERRA); pot(sc,72,47.4,.7,TEAL,0,RED); crate(sc,80,46.5,4.4,5,[PURP[1],PURP[0],PINK[1]]); 
    for u,v,k in ((86.5,72,1),(80,86,2),(57,67,3),(64,-31,0),(64,-4,2),(-96,92-34,3),(-44,66,2),(-6,-93,1),(62,-60,3),(-93,8,1)): palm(sc,u,v,k)
    for i,(u,v) in enumerate(((80,74),(78,58),(62,58),(84,68),(66,84),(56,74))): tuft(sc,u,v,i)
    for u,v in ((-74,66),(-36,-94),(-95,-45),(60,-40)): shade(sc,u+1,v-1,10,4); sprite(sc,'decor_cactus',u,v)
    for u,v in ((-2,97.5),(38,97.5),(-46,97.5),(97.5,62),(97.5,22),(97.5,-32),(97.5,-72),(-92,97.5),(80,97.5)): lamp(sc,u,v)
    bunting(sc,(-43,86,20),(-28,86,20),5); bunting(sc,(-16,86,20),(-3,84,40),6); bunting(sc,(6,83,41),(30,83,41),8); bunting(sc,(86,3,24),(97.5,22,24),5) if False else None
    sc.shadows()
def picture(sc,sky=(143,208,240)):
    a=np.dstack([sc.rgb.clip(0,255),sc.a*255.]).astype('uint8'); im=Image.fromarray(a)
    if sky is None: return im
    b=Image.new('RGBA',im.size,sky+(255,)); b.alpha_composite(im); return b.convert('RGB')
if __name__=='__main__':
    import time; t=time.time(); sc=Scene(); build(sc); print(time.time()-t)
    b=picture(sc); b.save('/tmp/w/t.png'); b.resize((W*2,H*2),0).save('/tmp/w/t2.png')
    import pickle; pickle.dump({'rgb':sc.rgb,'a':sc.a,'t':sc.t},open('/tmp/w/base.pkl','wb'))
