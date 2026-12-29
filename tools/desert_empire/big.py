"""The ground, the pyramids, the great cat and the ruins of the Desert Cat Empire."""
from iso import *
from PIL import Image
import os
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','assets','merge','')
STAGE=6   # 1 to 5 are the building phases, 6 is open
SAND=P('#FBE7B4','#F4D898','#E9C67E','#D3A860','#B98A48')
PAVE=P('#FFF3D3','#F3DFB2','#DDC08A','#B9955F')
GOLDST=P('#FFDD94','#F7C267','#E3A14A','#BF7B38','#985A2C')
LIME=P('#FFF6DC','#FBE6B8','#EDCB8E','#CFA162','#A5764A')
GOLD=P('#FFF3A6','#FFD84A','#F2AE2E','#C67C22')
TEAL=P('#8FF0DC','#3CCFBE','#1FA39C','#177579')
RED=P('#FF9B86','#F2604F','#CF3F42','#96293A')
INK='#5A3418'

def desert(sc,dirt=True):
    """The island of 32 x 32 desert tiles, from the game's own pictures."""
    t=Image.open(A+'land_desert.png').convert('RGBA'); im=Image.new('RGBA',(W,H))
    r=np.random.RandomState(4)
    for s in range(63):
        for i in range(32):
            j=s-i
            if 0<=j<32:
                f=(i+j)%2+(2 if r.rand()<.06 else 0); im.alpha_composite(t.crop((f*32,0,f*32+32,28)),(CX+16*(i-j)-16,CY-248+8*(i+j)))
    a=np.asarray(im).astype(float); sc.rgb[:]=a[...,:3]; sc.a[:]=a[...,3]>128; sc.t[sc.a]=0
    u,v,_=sc.o; m=(abs(u)<=128)&(abs(v)<=128); sc.noshade[sc.a&~m]=True; sc.t[sc.a&~m]=-60

def seg(u,v,a,b):
    d=(b[0]-a[0],b[1]-a[1]); k=np.clip(((u-a[0])*d[0]+(v-a[1])*d[1])/(d[0]**2+d[1]**2),0,1); return np.hypot(u-a[0]-k*d[0],v-a[1]-k*d[1])
TRACKS=[[(-98,-4),(-14,-4),(-11,4),(-11,60),(-4,73),(10,74)],[(-4,-98),(-4,-34),(46.5,-33),(47,62),(36,74)],[(-11,60),(-44,60),(-60,60.5)],[(47,-33),(62,-34)]]
def marks(U,V,g):
    """Chalk lines on the sand and dug-out ground where things will stand."""
    def sq(u0,v0,u1,v1,dig=True):
        e=np.minimum(np.minimum(U-u0,u1-U),np.minimum(V-v0,v1-V)); w=.6*(smooth(U/3,V/3,3)-.5)
        if dig: m=e>2+w; g[m]=pick(np.digitize(smooth(U/2.5,V/2.5,17),[.4,.7]),[SAND[2],SAND[2]*.55+SAND[3]*.45,SAND[3]])[m]; m=(e>2+w)&(e<3.4+w)&((U-u0<4)|(V-v0<4)); g[m]=SAND[4]
        m=(e>0)&(e<.75)&(noise(U*1.3,V*1.3,2)>.12); g[m]=C('#FFFFFF')
    if STAGE<2:
        for q in ((-96,-96,-10,-10),(-97,4,-43,58),(4,-97,58,-43),(-6,-28,42,68)): sq(*q)
    for q in ((-96,64,-72,83),(-43,73,-16,83),(-6,73.6,7,84.4),(29,73.6,42,84.4),(43,70,59,84),(66,28,83,44),(66,2,83,19),(62,-28,84,-8),(62,-98,86,-34)): sq(*q,STAGE>1)
def paint_ground(sc,oasis):
    STAGE=globals()['STAGE']
    u,v,_=sc.o; m=(abs(u)<100)&(abs(v)<100)&(sc.t==0); U,V=u[m],v[m]
    n=smooth(U/9,V/9,1)*.6+smooth(U/3.5,V/3.5,2)*.4
    g=pick(np.digitize(n,[.30,.62]),[SAND[0],SAND[1],SAND[1]*.45+SAND[2]*.55])
    rip=np.abs(((U*.55+V)+3*np.sin(U/9)+2*np.sin(V/7))%11-5.5)<.35; g[rip&(n<.5)&(smooth(U/14,V/14,5)>.52)]=SAND[2]
    q=noise(U*1.0,V*1.0,3); g[q<.012]=SAND[3]; g[(q>.988)]=C('#FFF6D8')
    # trodden tracks round the pyramids
    d=np.min([seg(U,V,a,b) for t in TRACKS for a,b in zip(t,t[1:])],0)+1.6*(smooth(U/4,V/4,9)-.5)
    k=d<4.6; g[k]=pick(np.digitize(smooth(U/3,V/3,7),[.62]),[SAND[2]*.6+SAND[1]*.4,SAND[2]])[k]
    g[(d>=4.6)&(d<5.3)]=C('#FFF0C8')
    # paving: the plaza of the great cat, the avenue and the street along the two front edges
    pv=((U>-6)&(U<42)&(V>-26)&(V<76))|((U>6)&(U<30)&(V>70))|((V>85)&(V<97)&(U>-97)&(U<97))|((U>85)&(U<97)&(V>-97)&(V<97))|((U>40)&(U<90)&(V>56)&(V<66))
    sx,sy=6.,4.; row=np.floor(V/sy); fu=(U+3*(row%2))%sx; fv=V%sy; cell=noise((U+3*(row%2))/sx,row,11)
    s=pick(np.digitize(cell,[.3,.86]),[PAVE[0],PAVE[1],PAVE[1]*.5+PAVE[2]*.5]); s[(fu<.5)|(fv<.5)]=PAVE[2]
    worn=(smooth(U/6,V/6,21)>{6:.80,5:.70,4:.42}.get(STAGE,-1)); g[pv&~worn]=s[pv&~worn]
    # the border of the avenue: turquoise and red tiles
    b=(STAGE>4)&((abs(U-7.2)<.9)|(abs(U-28.8)<.9))&(V>62)&(V<97); g[b]=np.where((np.floor(V[b]/2)%2==0)[:,None],TEAL[1],PAVE[0])
    ed=np.maximum(abs(U),abs(V)); g[ed>98.7]=SAND[3]
    if STAGE>4: oasis(U,V,g)
    if STAGE<4: marks(U,V,g)
    sc.rgb[m]=g; sc.rgb[m]=sc.rgb[m]

# --- pyramids -------------------------------------------------------------------------------------
def courses(c,pal,z0,hh,joint,seed):
    """Rows of blocks: a light upper edge, a dark lower one, joints that change from row to row."""
    k=c.z-z0; row=np.floor(k/hh+1e-6); f=k-row*hh; al=np.where(c.face==2,-c.v,c.u)
    f1=(al+joint*.5*(row%2)+noise(row,0,seed)*2)%joint; q=noise((al+joint*.5*(row%2)+noise(row,0,seed)*2)/joint,row,seed+c.face.max())
    base=np.where(c.face==1,1,np.where(c.face==2,3,0)); out=pick(base,pal)
    alt=np.where((q<.16)[:,None],out*.94,np.where((q>.88)[:,None],np.minimum(out*1.05,255),out)); out=alt
    j=(f1<.5)|(f<1); out=np.where((j&(c.face>0))[:,None],pick(base+1,pal)*.6+out*.4,out)
    return out,row,f
def pyramid(sc,u,v,half,h,step,cap,casing,seed,pal=GOLDST,upto=None,tip=True):
    """Built of stepped rows of stone, with a gold tip. casing: from which height the smooth skin is left."""
    prims=[]; n=int(h/step); s=half/n
    def stone(z0):
        def f(c):
            o,_,ff=courses(c,pal,z0,step,7.,seed); top=c.face==0; o[top]=C('#FFE9B4'); k=c.z-z0
            if upto and z0+step>=upto:            # the blocks of the last row, seen from above
                rw=np.floor(c.v/5); q=noise(np.floor((c.u+3.5*(rw%2))/7),rw,seed+40); o[top&(q<.22)]=C('#F9DA9C'); o[top&(q>.85)]=C('#FFF1CC'); o[top&((((c.u+3.5*(rw%2))%7)<.5)|((c.v%5)<.5))]=C('#E9BE78')
            o[(c.face==1)&(k>step-1.2)]=pal[0]; o[(c.face==2)&(k>step-1.2)]=pal[2]; return o
        return f
    for i in range(n):
        z=i*step
        if z>=min(cap,casing) or (upto and z>=upto): break
        a=half-s*i-(.0 if i else -.8); prims.append(slab(u,v,z,2*a,2*a,step,stone(z)))
    if upto: return sc.add(prims,'#6B3A1C',own=False)
    if casing<cap:
        a=half*(1-casing/h)+1.6; b=half*(1-cap/h)+.4
        def skin(c):
            o,_,_=courses(c,[LIME[0],LIME[0],LIME[1],LIME[3],LIME[3]*.9],casing,9,10.,seed+3)
            o[(c.z-casing)<1.5]=np.where((c.face==1)[:,None],LIME[2],LIME[4])[(c.z-casing)<1.5]; return o
        prims.append(frustum(u,v,casing,a,a,b,b,cap-casing,skin))
    if not tip: return sc.add(prims,'#6B3A1C',own=False)
    g=half*(1-cap/h)+1.4
    def gold(c):
        o=pick(np.where(c.face==1,1,2),GOLD); k=c.z-cap; o[k<2]=np.where((c.face==1)[:,None],GOLD[2],GOLD[3])[k<2]
        o[(c.face==1)&(np.abs((c.u-u)+(0))>99)]=GOLD[0]; o[(c.face==1)&(c.u-u>(h-c.z)*half/h-.9)&(k>=2)]=GOLD[0]; return o
    prims.append(frustum(u,v,cap,g,g,.05,.05,h+4-cap,gold)); sc.add(prims,'#6B3A1C',own=False)
def portal(sc,u,v,w,h,deep,cat=True):
    """The way into a pyramid on its lit side: a thick stone frame, a dark door and steps."""
    st=lambda c:courses(c,LIME,0,6,5.,9)[0]
    def front(c):
        o=st(c); k=c.z; d=c.u-u; f=c.face==1
        o[f&(abs(d)<w*.20)&(k<h*.62)]=C('#3A2230'); o[f&(abs(d)<w*.20)&(k<h*.62)&(d>w*.20-1)]=C('#5E3A3A')
        e=f&(abs(d)<w*.29)&(k<h*.70)&~((abs(d)<w*.20)&(k<h*.62)); o[e]=TEAL[1]; o[e&(np.floor(k/3)%2==0)]=GOLD[1]
        return o
    p=[box(u-w/2,v-deep,0,u+w/2,v,h,front),box(u-w/2-1.2,v-deep,h,u+w/2+1.2,v+1.2,h+5,lambda c:np.where(((np.floor(np.where(c.face==1,c.u,c.v)/1.5)%2==0)&(c.face>0)&(c.z-h>1)&(c.z-h<4))[:,None],RED[1],pick(c.face,[LIME[0],LIME[1],LIME[3]])))]
    for i in range(3): p.append(box(u-w*.36-i,v,0,u+w*.36+i,v+2+2*i,6-2*i,flat(LIME[0],LIME[2],LIME[3])))
    if cat:  # two ears make the frame a cat
        for sx in (-1,1): p.append(frustum(u+sx*w*.36,v-1,h+5,2.6,1.6,.1,.1,9,flat(LIME[0],LIME[1],LIME[3])))
    sc.add(p,'#6B3A1C')

# --- the great cat ----------------------------------------------------------------------------------
def smin(a,b,k):
    h=np.clip(.5+.5*(b-a)/k,0,1); return b+(a-b)*h-k*h*(1-h)
def el(l,w,h,c,r):
    x,y,z=(l-c[0])/r[0],(w-c[1])/r[1],(h-c[2])/r[2]; q=np.sqrt(x*x+y*y+z*z); return (q-1)*min(r)
def cap(l,w,h,a,b,r,r2=None):
    r2=r if r2 is None else r2; d=[b[i]-a[i] for i in range(3)]; L=sum(x*x for x in d)
    k=np.clip(((l-a[0])*d[0]+(w-a[1])*d[1]+(h-a[2])*d[2])/L,0,1); return np.sqrt((l-a[0]-k*d[0])**2+(w-a[1]-k*d[1])**2+(h-a[2]-k*d[2])**2)-(r+(r2-r)*k)
HEAD=(53.,0.,35.)
def cat_parts(l,w,h):
    a=abs(w)
    torso=smin(el(l,w,h,(25,0,11.5),(25,12,12)),el(l,w,h,(46,0,15),(11.5,11,15.5)),6)
    haunch=el(l,a,h,(9.5,9,9),(12,6.6,10)); body=smin(torso,haunch,2.0)
    body=smin(body,el(l,a,h,(45,8.5,11),(7,4.6,9)),3)
    foot=cap(l,a,h,(12,14.2,2.6),(22,14.4,2.6),3.1); body=np.minimum(body,foot)
    leg=cap(l,a,h,(46,7.6,4.4),(71,7.6,3.8),4.6,4.2); paw=el(l,a,h,(73,7.6,3.9),(6,5.4,4.6)); body=smin(body,np.minimum(leg,paw),1.2)
    body=smin(body,cap(l,w,h,(48,0,20),(52,0,30),8.6,8.2),4)
    head=el(l,w,h,HEAD,(10.5,13.6,11)); head=smin(head,el(l,a,h,(56,6.5,31),(7,6.6,6)),3)
    muzzle=smin(el(l,a,h,(63.4,2.3,31),(3.2,3.2,2.9)),el(l,w,h,(62.4,0,29),(3,2.6,2.4)),1); head=smin(head,muzzle,1.6)
    # pointed ears, flat to the front
    k=np.clip((h-42)/13.5,0,1); ear=np.maximum(np.maximum(np.abs(a-(8.4+1.6*k))-(5.4*(1-k)+.15),np.abs(l-52.5+1.5*k)-(2.8*(1-k)+.5)),np.maximum(40-h,h-55.5))
    head=np.minimum(head,ear*.8)
    pts=[(1,3,6),(-4,9,3.4),(-2,16,2.7),(6,19.6,2.6),(16,20.4,2.6),(25,19.6,2.8)]
    tail=np.min([cap(l,w,h,p,q,2.6,2.6) for p,q in zip(pts,pts[1:])],0)
    return body,head,tail
def great_cat(sc,U,V,z0,pal=LIME,k=1.0):
    """Lies along v and looks to the lower left. U is its middle, V its tail end. Units: 1 = 2.45 px of height."""
    loc=lambda u,v,z:((v-V)/k,(u-U)/k,(z-z0)/ZK/k)
    f=lambda u,v,z:np.min(cat_parts(*loc(u,v,z)),0)
    ramp=[pal[0],pal[1],pal[2],pal[3],pal[4]]; dk=C('#6E4526')
    def paint(c):
        l,w,h=loc(c.u,c.v,c.z); b,hd,tl=cat_parts(l,w,h); g=light(c.n); a=abs(w)
        i=sum((g<x).astype(int) for x in (.80,.45,.06,-.32)); o=pick(i,ramp)
        head=(hd<b)&(hd<tl)
        # rows of the blocks it is cut from
        r=np.floor(h/4.6); al=l+3.5*(r%2); line=(~head)&(h%4.6<.42)&(h>6)&(smooth(l/5,h/5+w/6,33)>.30); jn=(~head)&(al%9<.42)&(h>8)&(smooth(l/5,h/5,37)>.45)
        o[line|jn]=pick(i+1,ramp)[line|jn]*.55+o[line|jn]*.45
        # stripes on its back and tail, like a tabby
        st=(b<tl)&(~head)&(l>14)&(l<42)&(h>13.5)&(np.abs((l-14)%7-3.5)<1.0+(h-13.5)*.05); o[st]=o[st]*.80+C('#C98A3E')*.20
        ts=(tl<b)&(~head)&((l*1.0+w*.3)%6<2); o[ts]=o[ts]*.80+C('#C98A3E')*.20
        # toes
        toe=(~head)&(l>74)&(h<6)&((np.abs(a-6.2)<.36)|(np.abs(a-9.0)<.36)); o[toe]=dk
        t2=(~head)&(l>21.5)&(a>11)&(h<4.5)&((np.abs(a-13.4)<.3)|(np.abs(a-15.4)<.3)); o[t2]=dk
        # the face
        ln=l>HEAD[0]
        ear=head&(h>42.5)&(a>4.6); kk=np.clip((h-42)/13.5,0,1); inn=ear&(c.n[:,1]>.5)&(np.abs(a-(8.4+1.6*kk))<3.4*(1-kk)-.2)&(h>44)&(l>50.5); o[inn]=pick(i+1,ramp)[inn]*.6+C('#C98A62')*.4 if STAGE<5 else C('#E9937C')
        if STAGE<5:
            # eyes cut into the stone: a heavy lid, a blank ball with a shallow slit, and a line drawn out to the side
            x=(a-6.0)/4.1; mid=35.6+.8*x; q=np.sqrt(np.clip(1-np.abs(x)**2.2,0,1)); up,lo=mid+3.5*q,mid-2.7*q; on=head&ln&(np.abs(x)<1)
            cut=lambda m,n:o.__setitem__(m,pick(np.clip(i+n,0,4),ramp)[m])
            m=head&ln&(np.abs(x)<1.16)&(h>=mid)&(h<mid+5.1*np.sqrt(np.clip(1-(np.abs(x)/1.16)**2.2,0,1))); cut(m,-1)          # the lid, catching the light
            ball_=on&(h<up)&(h>lo); cut(ball_,0); o[ball_&(h<mid-.2-.5*x)]=ramp[2]
            m=on&(h<=up)&(h>up-1.15); o[m]=dk                                                              # its shadow
            m=head&ln&(np.abs(x)<.95)&(h<=lo-.5)&(h>lo-1.5); cut(m,-1)                                      # the lower lid
            m=on&(h<=lo+.1)&(h>lo-.6); o[m]=ramp[4]
            m=ball_&(np.abs(a-6.0)<.95*np.sqrt(np.clip(1-((h-35.4)/2.4)**2,0,1))); o[m]=ramp[4]
            m=head&(l>50)&(a>=9.9)&(a<12.8)&(np.abs(h-(36.4+(a-9.9)*.30))<.42); o[m]=dk
        else:
            eye=head&ln&(((a-5.8)/2.9)**2+((h-36.2)/2.7)**2<1); rim=head&ln&(((a-5.8)/3.7)**2+((h-36.2)/3.4)**2<1); o[rim]=dk; o[eye]=TEAL[1]
            o[head&ln&(np.abs(a-5.8)<.85)&(np.abs(h-36.2)<2.2)]=C('#23324A'); o[head&ln&(np.abs(w-5.0)<.55)&(np.abs(h-37.3)<.7)]=C('#FFFFFF'); o[head&ln&(np.abs(w+6.6)<.55)&(np.abs(h-37.3)<.7)]=C('#FFFFFF')
        nose=head&(l>62)&(h>32.2)&(h<34.4)&(a<(h-32.0)*.95+.2); o[nose]=np.where((h>33.7)[:,None],ramp[3],ramp[4])[nose] if STAGE<5 else C('#D9705E')
        mo=head&(l>61)&((a<.32)&(h<32.4)&(h>30.4)|(np.abs(h-(29.5+.32*np.abs(a-2.2)**1.6))<.42)&(a<4.6)&(a>.2)); o[mo]=dk
        for q in (32.6,30.6): 
            wh=head&(a>7.4)&(a<13)&(l>52)&(np.abs(h-(q+(a-7)*.16*(1 if q>32 else -.6)))<.34); o[wh]=o[wh]*.45+dk*.55
        for q in (-3.2,0,3.2): 
            m=head&(l>51)&(np.abs(w-q)<.75)&(h>41.2-abs(q)*.25)&(h<46); o[m]=o[m]*.72+C('#C98A3E')*.28
        sd=head&(l<54)&(w>8)&(h>30)&(h<42)&(np.abs((h-30)%4-2)<.6)&(l>44); o[sd]=o[sd]*.75+C('#C98A3E')*.25
        # a collar of gold and turquoise, with a bell
        cd=(STAGE>=5)&(~head)&(tl>b)&(l>42)&(h-0.28*(56-l)<26.5)&(h-0.28*(56-l)>21.5)&(a<12); hh=(h-0.28*(56-l)-21.5)/5
        gi=np.clip(i,0,3); o[cd]=pick(gi,GOLD)[cd]; q=cd&(hh>.3)&(hh<.72)&(np.floor(np.arctan2(w,l-48)*7)%2==0); o[q]=pick(gi,TEAL)[q]
        return o
    B=((U-23*k,V-7*k,z0),(U+24*k,V+80*k,z0+57*ZK*k)); F=Field(f,B,paint,.3)
    bell=ball(U,V+60*k,z0+20.5*ZK*k,2.7*k,round_([*GOLD]))
    sc.add([F,bell] if STAGE>=6 else [F],'#5E3A20')
def plinth(sc,u0,v0,u1,v1,h):
    def f(c):
        o=courses(c,LIME,0,h/2,8.,41)[0]; al=np.where(c.face==1,c.u,-c.v)
        b=(c.face>0)&(c.z>h-3.5)&(c.z<h-.8); o[b]=np.where((np.floor(al/2)%3==0)[:,None],TEAL[2],np.where((np.floor(al/2)%3==1)[:,None],GOLD[2],o))[b]
        e=np.minimum(np.minimum(c.u-u0,u1-c.u),np.minimum(c.v-v0,v1-c.v)); t=c.face==0; o[t&(e>1.6)&(e<2.3)]=LIME[2]; o[t&(((c.u-u0)%9<.4)|((c.v-v0)%9<.4))&(e>2.3)]=LIME[2]; return o
    sc.add([box(u0,v0,0,u1,v1,h,f),box(u0-2,v0-2,0,u1+2,v1+2,2.5,flat(LIME[0],LIME[2],LIME[3]))],'#6B3A1C')
