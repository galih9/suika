"""The Haunted Cat Manor: an old brick country house with its garden, drawn with the solid renderer of the Desert Cat Empire.
20 x 20 tiles, u and v from -80 to 80, on a grave land of 24 x 24. python3 manor.py draws a test picture."""
import sys,os,math
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','desert_empire'))
import iso
iso.W,iso.H,iso.CX,iso.CY=800,510,400,290
import big,town
from town import *
DAY=True
OUTL='#241E24'
BRICK=P('#A67C68','#8F6355','#694842','#4C3435'); TRIM=P('#E6DCC8','#CDBFA8','#A0927F','#756A60')
SLATE=P('#8B95A0','#6C7682','#565F6B','#414853','#323841'); STONE=P('#C9C6BE','#A9A69F','#807E7C','#5D5C60')
TIMB=P('#8A6A50','#6B4F3C','#4E392F','#372824'); PLAST=P('#DCD0B8','#C9BA9E','#978A78','#6E645A')
IRON=P('#5A5E68','#3E414B','#2C2E37'); LEAF=P('#8FA65A','#6E8A4A','#50703F','#395634','#263E2B'); IVY=P('#7C9A4C','#5A7E40','#3F6236','#2B482C')
OAK=P('#E0A04C','#C67B3A','#9F5630','#723A2A','#4E2824'); BARK=P('#8D7F74','#655950','#443B38')
GRASS=P('#8C925E','#7C8455','#6C754D','#5C6545'); GRAVEL=P('#BCB09A','#A99D89','#948976','#7B7164'); COB=P('#8F8E92','#7D7C82','#6A6A72','#55565F')
BLOCK=P('#C2BCB0','#ABA59A','#87827A','#65615D'); NEW=P('#CBA273','#B0875A','#86623F')      # bare blocks and fresh wood
RAW=999     # above this height walls are still bare blocks, and roofs are boarded (999: finished, 0: nothing is painted yet)
PUMP=P('#F6AE52','#E6862F','#B95B22','#7F3B1C')
def side(c): return np.where(c.n[:,1]>.12,0,np.where(c.n[:,0]>.12,1,2))
def glass(lit,k,lo,hi,R):
    if DAY: a,b=C('#8FA6B0'),C('#5A7080'); 
    elif lit: a,b=C('#FFD977'),C('#FFB648')
    else: a,b=C('#3E4A66'),C('#2C3550')
    g=np.where((k-lo>(hi-lo)*.5)[:,None],a,b); return np.where(R[:,None],g*(.86 if DAY else .96),g)
def bare_(b,feats,kind):
    """A wall before its brick, plaster, trim and glass: plain blocks, with new boards nailed over every opening."""
    u0,v0,z0,u1,v1,z1=b
    def f(c):
        i=np.where(c.face==0,0,np.where(c.face==1,1,2)); R=c.face==2; s=c.face>0; o=pick(i,BLOCK); al=np.where(c.face==1,c.u-u0,v1-c.v); L=np.where(c.face==1,u1-u0,v1-v0); k=c.z-z0; wd=lambda j:pick(np.where(R,j+1,j).clip(0,2),NEW)
        row=np.floor(k/4); q=noise(np.floor((al+2.5*(row%2))/5),row,int(u0*3+v0)); m=s&(q<.2); o[m]*=.94; m=s&(q>.85); o[m]=np.minimum(o[m]*1.05,255); m=s&((k%4<.8)|((al+2.5*(row%2))%5<.5)); o[m]*=.87
        if kind=='timber': m=s&((al<1)|(al>L-1)|(np.abs(k-(z1-z0)*.5)<1)|(k>z1-z0-2)|(((al+2)%7.5)<.9)); o[m]=wd(1)[m]
        for face,mid,w,lo,hi,kd,_ in feats:
            if kd=='clock': continue
            F=c.face==face; d=al-mid; inn=F&(np.abs(d)<w/2)&(k>=lo)&(k<hi); m=F&(np.abs(d)<w/2+.75)&(k>=lo-1.4)&(k<hi+1.6)&~inn; o[m]=wd(1)[m]*.86; o[inn]=wd(0)[inn]
            m=inn&((d%1.5<.35) if kd=='door' else ((k-lo)%3<.7)); o[m]*=.78
            if kd=='door': m=inn&((np.abs(k-lo-4)<.7)|(np.abs(k-lo-11)<.7)); o[m]=wd(1)[m]*.9
        return o
    return f
def wall_(b,feats=(),pal=BRICK,kind='brick',bands=(),ivy=None,base=True,quoin=True):
    """A finished wall up to RAW, and a bare one above."""
    raw=RAW; done=done_(b,feats,pal,kind,bands,ivy if raw>900 else None,base,quoin)
    if raw>900: return done
    bare=bare_(b,feats,kind); return lambda c:np.where((c.z>raw)[:,None],bare(c),done(c))
def done_(b,feats=(),pal=BRICK,kind='brick',bands=(),ivy=None,base=True,quoin=True):
    """feats: (face, middle, width, low, high, kind, lit). Along face 1 from u0, along face 2 from v1 back."""
    u0,v0,z0,u1,v1,z1=b
    def f(c):
        i=np.where(c.face==0,0,np.where(c.face==1,1,2)); o=pick(i,pal); al=np.where(c.face==1,c.u-u0,v1-c.v); L=np.where(c.face==1,u1-u0,v1-v0); k=c.z-z0; R=c.face==2; s=c.face>0
        if kind=='brick':
            row=np.floor(k/2); q=noise(np.floor((al+1.5*(row%2))/3),row,int(u0*3+v0)); m=s&(q<.13); o[m]*=.90; m=s&(q>.88); o[m]=np.minimum(o[m]*1.09,255)
            big_=smooth(al/7,k/14,int(u0)+9); m=s&(big_>.66); o[m]*=.93
        elif kind=='timber':
            m=s&((al<1)|(al>L-1)|(np.abs(k-(z1-z0)*.5)<1)|(k>z1-z0-2)|(((al+2)%7.5)<.9)); o[m]=pick(np.where(R,2,1),TIMB)[m]
        tr=pick(np.where(R,2,1),TRIM)
        if quoin and kind=='brick': m=s&((al<np.where(np.floor(k/4)%2==0,1.7,1.0))|(al>L-np.where(np.floor(k/4)%2==0,1.7,1.0))); o[m]=tr[m]
        if base: m=s&(k<5); o[m]=pick(np.where(R,2,1),STONE)[m]; m=s&(k<5)&((((al+2*(np.floor(k/2.5)%2))%4)<.5)|((k%2.5)<.6)); o[m]*=.86
        for z in bands: m=s&(np.abs(k-z)<1); o[m]=tr[m]
        if ivy:
            face,mid,wd,top=ivy; h=top*(1-((al-mid)/wd)**2)+10*(smooth(al/2,k/5,5)-.5); m=(c.face==face)&(np.abs(al-mid)<wd)&(k<h)&(noise(al*1.2,k/2,8)<.93); q=smooth(al/1.2,k/2.6,6); o[m]=pick(np.digitize(q,[.3,.6])+(1 if face==2 else 0),IVY)[m]
        for face,mid,wd,lo,hi,kd,lit in feats:
            F=c.face==face; d=al-mid; h=wd/2; inn=F&(np.abs(d)<h)&(k>=lo)&(k<hi); X=lambda a,b_:np.where(R[:,None],b_,a)
            if kd in('win','arch'):
                top=hi-(3.2*(np.abs(d)/h)**2 if kd=='arch' else 0); inn=inn&(k<top); fr=F&(np.abs(d)<h+.75)&(k>=lo-1.6)&(k<top+1.9)&~inn; o[fr]=X(TRIM[0],TRIM[2])[fr]
                o[inn]=glass(lit,k,lo,hi,R)[inn]; m=inn&((np.abs(d)<.3)|(np.abs(k-(lo+hi)/2)<.6)); o[m]=X(TRIM[1],TRIM[2])[m]*(1 if DAY else .7)
            if kd=='shut':
                fr=F&(np.abs(d)<h+.75)&(k>=lo-1.6)&(k<hi+1.9)&~inn; o[fr]=X(TRIM[0],TRIM[2])[fr]; o[inn]=glass(False,k,lo,hi,R)[inn]
                for z in (.22,.52,.8): m=inn&(np.abs((k-lo)/(hi-lo)-z-d*.03)<.11); o[m]=X(TIMB[0],TIMB[1])[m]
            if kd=='door':
                top=hi-2.6*(np.abs(d)/h)**2; inn=inn&(k<top); fr=F&(np.abs(d)<h+1)&(k<top+2)&(k>=lo)&~inn; o[fr]=X(TRIM[0],TRIM[2])[fr]; o[inn]=X(TIMB[1],TIMB[2])[inn]
                m=inn&((np.abs(d)<.3)|((np.abs(d)%1.6)<.35)); o[m]*=.8; m=inn&(np.abs(d-.9)<.4)&(np.abs(k-lo-(hi-lo)*.42)<.9); o[m]=C('#D8B25A')
            if kd=='clock':
                r=np.hypot(d*2,(k-(lo+hi)/2)*1.0)/((hi-lo)/2); m=F&(r<1.18); o[m]=X(TRIM[2],TRIM[3])[m]; m=F&(r<1); o[m]=(X(C('#F3EBD6'),C('#D2C7B2')) if DAY else X(C('#FFEFB8'),C('#EFD79A')))[m]
                kk=k-(lo+hi)/2; m=F&(r<.8)&(((np.abs(d)<.3)&(kk>0))|((np.abs(kk+d*.8)<.6)&(d>0)&(r<.6))); o[m]=C('#2E2A30')
            if kd=='shop':
                fr=F&(np.abs(d)<h+.8)&(k>=lo-1.6)&(k<hi+1.8)&~inn; o[fr]=X(TIMB[0],TIMB[1])[fr]; o[inn]=(C('#3A3036') if DAY else C('#FFC35C'))
                cs=[C(q) for q in lit]; n=np.floor((d+h)/1.5).astype(int); m=inn&(k<lo+4.4)&(((d+h)%1.5)>.35); o[m]=pick(n%len(cs),cs)[m]; m=inn&(np.abs(k-lo-5.4)<.6); o[m]=TIMB[1]
        m=s&(k>z1-z0-1.3); o[m]*=.86
        return o
    return f
def decked(paint):
    """The same walls with a floor of new planks on top."""
    def f(c):
        o=paint(c); m=c.face==0; o[m]=np.where(((c.u%2.2)<.4)[:,None],C('#8E6A48'),np.where((noise(c.u/2.2,c.v/9,3)>.5)[:,None],C('#CBA273'),C('#BD9364')))[m]; return o
    return f
def boards(z0,seed=0):
    """A roof before its slates: long planks nailed over the beams."""
    def f(c):
        s=side(c); row=np.floor((c.z-z0)/3); o=pick(np.where(s==0,0,2),NEW); q=noise(row,c.u*0+seed,5); m=q>.6; o[m]*=.94; m=((c.z-z0)%3)<.7; o[m]*=.84
        al=np.where(s==0,c.u,c.v); m=((al+row*3)%9)<.35; o[m]*=.86; return o
    return f
def slates(ridge_u,z0,seed=0,pal=SLATE):
    if RAW<900: return boards(z0,seed)
    def f(c):
        al=np.where(ridge_u if not isinstance(ridge_u,str) else side(c)==0,c.u,c.v); s=side(c); row=np.floor((c.z-z0)/3.2); fr=(c.z-z0)%3.2; q=noise(np.floor((al+1.1*(row%2))/2.2),row,seed)
        o=pick(np.where(s==0,1,3),pal); m=q<.14; o[m]=pick(np.where(s==0,2,4),pal)[m]; m=q>.86; o[m]=pick(np.where(s==0,0,2),pal)[m]*.6+o[m]*.4
        m=fr<.95; o[m]*=.86; m=((al+1.1*(row%2))%2.2<.3)&(fr>1); o[m]*=.93; m=(q<.022)&(row>1); o[m]=TIMB[3]; return o
    return f
def gabled(u0,v0,u1,v1,z,rise,along_u,feat=None,ov=1.6,seed=0,wallp=BRICK,kind='brick'):
    """A closed pitched roof: the brick gable under two boards of slates, with pale edges."""
    r=[]; gp=wall_((u0,v0,z,u1,v1,z+rise+9),feat or (),wallp,kind,base=False,quoin=False); edge,cap=(TRIM,flat(SLATE[0],SLATE[2],SLATE[4])) if RAW>900 else (NEW,flat(*NEW))
    r.append(gable(u0,v0,z,u1,v1,rise,along_u,gp))
    h=((v1-v0) if along_u else (u1-u0))/2; g=rise/h; sl=slates(along_u,z,seed)
    def paint(c):
        o=sl(c); m=c.plane>=2; o[m]=pick(np.where(c.face==1,1,2),edge)[m]; return o
    t=2.6
    if along_u:
        m=(v0+v1)/2; r+=[slope(u0-ov,m,u1+ov,v1+ov,z+rise+t,z-ov*g+t,t+1,False,paint),slope(u0-ov,v0-ov,u1+ov,m,z-ov*g+t,z+rise+t,t+1,False,paint),box(u0-ov,m-.5,z+rise+t-1,u1+ov,m+.5,z+rise+t+1,cap)]
    else:
        m=(u0+u1)/2; r+=[slope(m,v0-ov,u1+ov,v1+ov,z+rise+t,z-ov*g+t,t+1,True,paint),slope(u0-ov,v0-ov,m,v1+ov,z-ov*g+t,z+rise+t,t+1,True,paint),box(m-.5,v0-ov,z+rise+t-1,m+.5,v1+ov,z+rise+t+1,cap)]
    return r
def spire(u,v,z,a,h,seed=1): return [frustum(u,v,z,a,a,.25,.25,h,slates('x',z,seed))]
def chimney(u,v,z0,z1,s=5):
    b=(u-s/2,v-s/2-.5,z0,u+s/2,v+s/2+.5,z1)
    if RAW<900: return [box(*b,wall_(b,base=False,quoin=False))]        # no cap and pots yet
    return [box(*b,wall_(b,base=False,quoin=False)),slab(u,v,z1,s+1.4,s+2.4,2.4,flat(TRIM[0],TRIM[1],TRIM[2])),*[slab(u,v+q,z1+2.4,1.5,1.5,5,flat(C('#3A3034'),C('#B08468'),C('#80584A'))) for q in (-1.9,1.9)]]
def dormer(u,v,z,lit=True,face=1):
    """A small window house on a roof."""
    w=3.1
    if face==1: b=(u-w,v-9,z,u+w,v,z+11); f=[(1,w,3.6,2.5,9.5,'win',lit)]; return [box(*b,wall_(b,f,PLAST,'x',base=False)),*gabled(b[0],b[1],b[3],b[4],z+11,7.5,False,ov=.9,wallp=PLAST,kind='x')]
    b=(u-9,v-w,z,u,v+w,z+11); f=[(2,w,3.6,2.5,9.5,'win',lit)]; return [box(*b,wall_(b,f,PLAST,'x',base=False)),*gabled(b[0],b[1],b[3],b[4],z+11,7.5,True,ov=.9,wallp=PLAST,kind='x')]

# --- the house ---------------------------------------------------------------------------------------
def house_(sc,upto=999,tower=999,shut=False,porch=True,raw=None):
    """One wide house: a middle part with the front door in a shallow gabled bay, a wing at each end that shares its
    floors and eaves, and the clock tower set back, rising out of the middle of the roof.
    While it's being built: walls up to a height with a closed floor of boards on top (no roofs, no rooms to look into), the
    tower up to a height, boards in front of the windows, and no porch yet.
    raw: how high each part (left, middle, right, tower) is finished; what's above is bare."""
    global RAW
    was=RAW; part=lambda n:(raw or {}).get(n,was)
    def walls(b,f,**k):
        w=wall_(b,[(*q[:5],'shut' if shut and q[5] in('win','arch') else q[5],q[6]) for q in f],**k); lim=tower if k.get('base') is False else upto; z1=min(b[5],lim)
        return [box(*b[:5],z1,w if z1==b[5] and (roofed or lim is tower) else decked(w))] if z1>b[2] else []
    roofed=upto>=900; R=lambda l:l if roofed else []
    st=lambda c:big.courses(c,STONE,0,3,6.,3)[0]; G=4; E=G+48; B=(25.5,)
    sc.add([box(-65,-59,0,49,-11,4,st),box(-65,-12,0,-34,3,4,st),box(18,-12,0,49,1,4,st)],OUTL); p=[]
    # the middle part
    RAW=part('middle')
    b=(-37,-50,G,21,-14,E); f=[]
    for i,m in enumerate((6,14.5,43.5,52)): f+=[(1,m,4.4,9,21,'win',i!=1),(1,m,4.4,29,41,'win',i in(1,2))]
    p+=walls(b,f,bands=B)+R(gabled(b[0],b[1],b[3],b[4],E,37,True,seed=2)+dormer(-26.5,-20.5,E+11,True)+dormer(10.5,-20.5,E+11,False))
    # its entrance bay
    b=(-17.5,-32,G,1.5,-9,E); f=[(1,9.5,6.4,3,20,'door',0),(1,4.6,3.8,29,42,'arch',True),(1,9.5,3.8,29,42,'arch',True),(1,14.4,3.8,29,42,'arch',True)]
    p+=walls(b,f,bands=B)+R(gabled(b[0],b[1],b[3],b[4],E,21,False,[(1,9.5,3.4,2,11,'arch',False)],seed=9))
    # the wings
    RAW=part('left')
    b=(-62,-56,G,-36,0,E); f=[(1,m,4.4,lo,lo+12,k,l) for m,lo,k,l in ((7.5,9,'win',True),(18.5,9,'win',True),(7.5,29,'shut',False),(18.5,29,'win',True))]+[(2,7,4.2,9,21,'win',False),(2,7,4.2,29,41,'win',True)]
    p+=walls(b,f,bands=B,ivy=(1,-1,15,46))+R(gabled(b[0],b[1],b[3],b[4],E,28,False,[(1,13,3.8,4,15,'arch',True)],seed=4))
    p+=R(chimney(-49,-30,E+22,E+44)); RAW=part('right')
    b=(20,-56,G,46,-2,E); f=[(1,13,10,8,21,'win',True),(1,7.5,4.4,29,41,'win',True),(1,18.5,4.4,29,41,'win',False)]+[(2,m,4.2,lo,lo+12,k,l) for m,lo,k,l in ((7,9,'win',True),(17,9,'win',False),(27,9,'win',True),(37,9,'win',True),(47,9,'win',False),(7,29,'win',False),(17,29,'win',True),(27,29,'shut',False),(37,29,'win',False),(47,29,'win',True))]
    p+=walls(b,f,bands=B,ivy=(2,56,11,34))+R(gabled(b[0],b[1],b[3],b[4],E,28,False,[(1,13,3.8,4,15,'arch',False)],seed=6)+dormer(42,-18,E+9,True,2)+dormer(42,-39,E+9,False,2))
    p+=R(chimney(33,-36,E+22,E+44))
    # the clock tower
    RAW=part('tower')
    b=(-15.5,-41,E,-.5,-26,E+65); f=[(1,7.5,0,46,58,'clock',1),(2,7.5,0,46,58,'clock',1)]
    p+=walls(b,f,bands=(43,),base=False)
    ir=flat(IRON[0],IRON[1],IRON[2]); z=E+100
    if tower>=900: p+=[box(-16.7,-42.2,E+65,.7,-24.8,E+68,flat(*(TRIM if RAW>900 else NEW)[:3]))]+spire(-8,-33.5,E+68,8.9,34)+[rod((-8,-33.5,z),(-8,-33.5,z+10),.35,ir),box(-10.2,-33.7,z+6.5,-5.8,-33.3,z+7.5,ir),box(-10.6,-33.7,z+5.5,-9.6,-33.3,z+8.5,ir)]
    RAW=part('middle')
    # the porch
    wd=flat(TRIM[0],TRIM[1],TRIM[2])
    if porch: p+=[slab(u,-3.4,G+1,1.2,1.2,19,wd) for u in (-14,-2)]+[box(-15.6,-9,G+20,-.4,-2.4,G+22.6,wd),slope(-16.4,-9,.4,-1.6,G+27.5,G+22.4,2,False,slates(True,G,8))]
    if porch: p+=[box(-17,-9,0,1,-1,G+1,st),box(-14,-1,0,-2,1.5,3,st),box(-15,1.5,0,-1,4,1.5,st)]
    sc.add(p,OUTL,own=True); RAW=was

# --- the garden ----------------------------------------------------------------------------------------
def land(sc):
    t=Image.open(big.A+'land_grave.png').convert('RGBA'); im=Image.new('RGBA',(iso.W,iso.H)); r=np.random.RandomState(6)
    for s in range(47):
        for i in range(24):
            j=s-i
            if 0<=j<24: f=(i+j)%2+(2 if r.rand()<.03 else 0); im.alpha_composite(t.crop((f*32,0,f*32+32,28)),(iso.CX+16*(i-j)-16,iso.CY-192+8*(i+j)))
    a=np.asarray(im).astype(float); sc.rgb[:]=a[...,:3]; sc.a[:]=a[...,3]>128; sc.t[sc.a]=0; u,v,_=sc.o; m=(abs(u)<=96)&(abs(v)<=96); sc.noshade[sc.a&~m]=True; sc.t[sc.a&~m]=-60
PATHS=[[(-8,76),(-8,46)],[(-8,8),(-8,2)],[(14,24),(74,24)],[(-26,28),(-50,30),(-58,36)],[(2,46),(18,52),(34,52)],[(56,24),(58,-30)]]
POND=(60,-52)
def ground(sc):
    u,v,_=sc.o; m=(abs(u)<80)&(abs(v)<80)&(sc.t==0); U,V=u[m],v[m]; n=smooth(U/7,V/7,1)*.6+smooth(U/2.6,V/2.6,2)*.4
    g=pick(np.digitize(n,[.30,.52,.70]),GRASS); q=noise(U*1.3,V*1.3,3); g[q<.02]=GRASS[3]; g[q>.985]=C('#A3A46C'); q=noise(U,V,14); g[(q<.012)]=C('#B8793E')
    d=np.min([big.seg(U,V,a,b) for t in PATHS for a,b in zip(t,t[1:])],0); r=np.hypot(U+8,V-27); d=np.where((U>-13)&(U<-3)&(V>-2)&(V<80),np.minimum(d,3),d); d=np.minimum(d,np.where(r<20,3,3+r-20)); w=1.2*(smooth(U/3,V/3,9)-.5)
    k=d+w<4.8; g[k]=pick(np.digitize(noise(U*1.4,V*1.4,7),[.10,.82,.93]),[GRAVEL[2],GRAVEL[1],GRAVEL[0],GRAVEL[2]])[k]; e=(d+w>=4.8)&(d+w<5.6); g[e]=GRASS[3]
    # the graveyard's bare earth, the pond, the lane outside the fence
    k=(U>16)&(U<66)&(V>33)&(V<67)&(n>.60); g[k]=pick(np.digitize(noise(U,V,9),[.8]),P('#6F6250','#5F5446'))[k]
    dd=np.hypot((U-POND[0])/7.5,(V-POND[1])/13)+.07*np.sin(np.arctan2(V-POND[1],U-POND[0])*3); k=dd<1.18; g[k]=C('#6A5C48'); k=dd<1.06; g[k]=C('#34505A'); k=dd<.98; g[k]=C('#4C6F78'); k=(dd<.95)&(np.abs((V+np.sin(U)*1.2)%6-3)<.35)&(noise(U/3,V/3,8)>.45); g[k]=C('#86A6A8')
    k=(U>70.6)|(V>70.6); row=np.floor(V/2.5); cu=(U+1.7*(row%2)); cell=noise(cu/3.4,row,11); s=pick(np.digitize(cell,[.25,.8]),[COB[0],COB[1],COB[2]]); s[(cu%3.4<.45)|(V%2.5<.45)]=COB[3]; g[k]=s[k]; k=k&((np.abs(np.maximum(U,V)-71.2)<.6)|(np.maximum(U,V)>79)); g[k]=STONE[2]
    sc.rgb[m]=g
def fence(sc):
    ir=flat(IRON[0],IRON[1],IRON[2]); base=lambda c:big.courses(c,STONE,0,3,5.,13)[0]
    def pier(u,v,h=17,ball_=False): 
        p=[slab(u,v,0,4,4,h,lambda c:big.courses(c,STONE,0,3.4,4.,int(u+v))[0]),slab(u,v,h,5,5,2,flat(TRIM[0],TRIM[1],TRIM[2]))]
        if ball_: p.append(ball(u,v,h+5,1.7,round_([STONE[0],STONE[1],STONE[2],STONE[3]])))
        sc.add(p,OUTL)
    def run(a,b,along,at):
        q=box(a,at-.8,0,b,at+.8,4.5,base) if along else box(at-.8,a,0,at+.8,b,4.5,base); sc.add([q],OUTL)
        r=[]; n=int((b-a)/2)
        for i in range(n):
            x=a+(i+.5)*(b-a)/n; r.append(box(x-.25,at-.2,4.5,x+.25,at+.2,15,ir) if along else box(at-.2,x-.25,4.5,at+.2,x+.25,15,ir))
        for z in (6,12): r.append(box(a,at-.2,z,b,at+.2,z+1,ir) if along else box(at-.2,a,z,at+.2,b,z+1,ir))
        sc.add(r,OUTL,outline=False,cast=True)
    def line(stops,along,at,skip):
        for a,b in zip(stops,stops[1:]):
            if (a,b) not in skip: run(a+2,b-2,along,at)
    wl=lambda c:big.courses(c,STONE,0,3.4,6.,17)[0]                          # behind the house there's an old wall
    sc.add([box(-78,-78,0,66,-76,12,wl),box(-78,-78,0,-76,66,12,wl)],OUTL)
    a=[-77,-54,-33,-16,0,20,43,68]; line(a,True,68,[(-16,0)]); b=[-77,-52,-28,-5,17,31,50,68]; line(b,False,68,[(17,31),(-28,-5)])
    for x in a: pier(x,68,24 if x in(-16,0) else 17,x in(-16,0))
    for x in b[:-1]: pier(68,x,24 if x in(17,31) else 17,x in(17,31))
def twig(p,x,y,an,ln,w,rs,dep):
    n=max(int(ln),2); 
    for i in range(n*3):
        an+=rs.uniform(-.09,.09); x+=math.cos(an)/3; y+=math.sin(an)/3; ww=max(w*(1-.45*i/(n*3)),.35)
        for d in np.arange(-ww,ww+.01,.3): p.put(x-math.sin(an)*d,y+math.cos(an)*d,BARK[0] if d*(1 if math.cos(an)>=0 else -1)*1.<-ww*.3 else BARK[1] if d<ww*.4 else BARK[2])
    if dep:
        for s in (-1,1) if dep<3 else (-1,.25,1.1): twig(p,x,y,an+s*rs.uniform(.38,.72),ln*rs.uniform(.6,.78),w*.52,rs,dep-1)
def tree_pic(k,leaves=None):
    """An old crooked tree: roots in a small mound, a bent trunk, bare twigs or small clumps of leaves."""
    r=np.random.RandomState(k); img=Pic(90,96); mo=Pic(90,96)
    for y in range(-5,6):
        for x in range(-14,15):
            if (x/14)**2+(y/5)**2<1+.2*math.sin(x): mo.put(45+x,87+y,C('#6E5B48') if y<0 else C('#54453A'))
    img.add(mo,'#352B2A'); t=Pic(90,96); lean=r.uniform(-7,7)
    limb(t,(45,87),(45-lean,72),(45+lean*.4,58),3.4,2.3,BARK)
    for dx in (-9,-5,6,10): limb(t,(45,82),(45+dx*.6,85),(45+dx,89-abs(dx)*.1),1.7,.6,BARK)
    x,y=45+lean*.4,58; twig(t,x,y+1,-math.pi/2-.55,14,1.9,r,3); twig(t,x,y+1,-math.pi/2+.55,13,1.8,r,3); twig(t,x,y+1,-math.pi/2+.02,11,1.5,r,2)
    img.add(t,'#241C20')
    if leaves is not None:
        cl=[(r.uniform(-24,24),r.uniform(-34,4)) for _ in range(60)]; cl=[c for c in cl if (c[0]/25)**2+((c[1]+15)/20)**2<1]; cl.sort(key=lambda c:c[1])
        for cx,cy in cl:
            f=Pic(90,96); R=r.uniform(3.6,5.6)
            for yy in range(-7,8):
                for xx in range(-8,9):
                    q=math.hypot(xx,yy*1.25)+1.1*math.sin(xx*1.9+cy)+.9*math.cos(yy*2.3+cx)
                    if q<R: h=(-xx*.5-yy)/R+r.uniform(-.25,.25)-(cy+15)/40; f.put(x+cx+xx,y-8+cy+yy+6,leaves[1 if h>.55 else 2 if h>-.25 else 3])
            img.add(f,'#%02X%02X%02X'%tuple(int(q) for q in leaves[4]))
    return Image.fromarray(img.a.astype('uint8'))
def yew_pic(k,h=46,w=10):
    """A dark, narrow evergreen of many small clumps, as in old churchyards."""
    r=np.random.RandomState(k+50); img=Pic(90,96); t=Pic(90,96); limb(t,(45,88),(45,84),(45,78),2.4,2,BARK); img.add(t,'#241C20')
    for i in range(13):
        q=i/12; yy=84-(h)*(1-q) ; ww=w*(.25+.75*q**.75)
        for s in ((-.62,.0,.62) if q>.25 else (0,)):
            f=Pic(90,96); cx=45+s*ww+r.uniform(-1,1); cy=yy+r.uniform(-1,1)-(2 if s==0 else 0); R=2.6+2.2*q
            for a in range(-6,7):
                for b in range(-6,7):
                    if math.hypot(b,a*1.1)+.9*math.sin(b*2+cy)<R: hh=(-b*.6-a)/R+r.uniform(-.2,.2)-s*.5; f.put(cx+b,cy+a,LEAF[2] if hh>.55 else LEAF[3] if hh>-.35 else LEAF[4])
            img.add(f,'#16261F')
    return Image.fromarray(img.a.astype('uint8'))
def plant(sc,p,u,v,rx=17,ry=7):
    shade(sc,u+2,v-2,rx,ry); x,y=scr(u,v); x,y=round(x),round(y); top=y-88; t=np.maximum(((u+v)-(np.arange(top,top+96)[:,None]+.5-iso.CY))/2,.2); sc.flat(p,x-45,top,t)
def hedge_(sc,u0,v0,u1,v1,h=9):
    def f(c):
        q=smooth(c.u/1.1+c.z*.3,c.v/1.1+c.z*.4,4); o=pick(np.digitize(q,[.34,.62])+np.where(c.face==0,0,np.where(c.face==1,1,2)),LEAF); return o
    sc.add([box(u0,v0,0,u1,v1,h,f)],'#16261F')
def stone(sc,u,v,kind=0,s=1.,tilt=0):
    """Plain old gravestones that look down the hill: a rounded slab, a cross or a small pillar."""
    pal=[STONE[0],STONE[1],STONE[2]] if (int(u*3+v))%3 else [STONE[0]*.9,STONE[1]*.88,STONE[2]*.88]
    if kind==0:
        w,h=2.3*s,13*s
        def fld(a,b,c): x=(a-u)-tilt*c*.05; top=h-w*ZK*.8; return np.maximum(np.maximum(np.where(c>top,np.hypot(x,(c-top)/ZK/.8)-w,np.abs(x)-w),np.abs(b-v)-.75),-c)
        def pt(c):
            o=pick(np.where(c.n[:,1]>.6,1,np.where(c.n[:,2]>.5,0,2)),pal); x=c.u-u-tilt*c.z*.05; m=(c.n[:,1]>.6)&(np.abs(x)<1.4*s)&((np.abs(c.z-h*.62)<.5)|(np.abs(c.z-h*.45)<.5)); o[m]=pal[2]; m=smooth(c.u,c.z/2,int(u))+c.z/40<.34; o[m]=o[m]*.55+LEAF[2]*.45; return o
        p=[Field(fld,((u-w-1.2,v-.8,0),(u+w+1.2,v+.8,h+.5)),pt)]
    elif kind==1: q=flat(*pal); p=[slab(u,v,0,3.6,2.6,2.5,q),slab(u,v,2.5,1.2,1.1,14*s,q),slab(u,v,10*s,4.6,1.1,2.4,q)]
    else: q=flat(*pal); p=[slab(u,v,0,4.4,4.4,3,q),frustum(u,v,3,1.7,1.7,1.1,1.1,15*s,q),frustum(u,v,3+15*s,1.6,1.6,.1,.1,3,q)]
    def mound(c): return pick(np.digitize(noise(c.u*1.3,c.v*1.3,3),[.7]),P('#6B5C4A','#5A4D40'))
    sc.add([ball(u,v+4.2,0,2.6,mound,1.8)],'#3C332E',outline=False,cast=False); sc.add(p,OUTL)
def crypt(sc,u,v):
    st=lambda c:big.courses(c,STONE,0,4,6.,23)[0]; b=(u-7,v-6,3,u+7,v+6,24); w=wall_(b,[(1,7,5,0,15,'door',0)],STONE,'x',base=False)
    sc.add([box(u-8.5,v-7.5,0,u+8.5,v+8.5,3,st),box(*b,lambda c:np.where((np.abs(w(c)-pick(np.where(c.face==0,0,np.where(c.face==1,1,2)),STONE)).sum(1)<1)[:,None],big.courses(c,STONE,3,4,5.,24)[0],w(c))),gable(u-8.2,v-7.5,24,u+8.2,v+7.5,11,False,lambda c:np.where((c.face==1)[:,None],STONE[1],pick(np.where(c.n[:,0]>.1,3,1),SLATE))),slab(u,v+7,33,1,1,8,flat(*STONE[:3])),slab(u,v+7,37,3.4,1,1.6,flat(*STONE[:3]))],OUTL)
def fount(sc,u,v):
    """An old dry fountain: a round stone bowl with fallen leaves and a plain pillar."""
    r=round_([*STONE]); 
    def bowl(c):
        o=r(c); m=(c.n[:,2]>.8)&(np.hypot(c.u-u,c.v-v)<7.4)&(c.z>4); q=noise(c.u*1.2,c.v*1.2,4); o[m]=pick(np.digitize(q,[.72,.86]),[C('#5C6A6C'),OAK[1],OAK[2]])[m]; return o
    sc.add([lathe(u,v,0,7,lambda k:np.where(k<2,9.6,np.where(k>5,9.2,8.6)),bowl),lathe(u,v,6,15,lambda k:np.where(k<3,2.2,np.where(k>11.5,1+ (k-11.5)*1.1,1.2)),r),ball(u,v,23,1.3,r)],OUTL)
def post(sc,u,v,h=24):
    ir=flat(IRON[0],IRON[1],IRON[2]); gl=C('#D9D2B8') if DAY else C('#FFF0B0')
    sc.add([slab(u,v,0,2.6,2.6,2.5,ir),slab(u,v,2,.9,.9,h-2,ir),slab(u,v,h,2.6,2.6,5,lambda c:np.where(((c.face>0)&(c.z>h+.8))[:,None],gl*np.where((c.face==2)[:,None],.88,1),ir(c))),frustum(u,v,h+5,2.1,2.1,.2,.2,4,ir)],OUTL)
def pumpkin(sc,u,v,s=1.,face=False,z=0):
    """Real pumpkins; the carved ones glow at night."""
    r=round_([*PUMP]); R=2.4*s; hot=C('#4A2A20') if DAY else C('#FFE27A')
    def f(c):
        o=r(c); a=np.arctan2(c.v-v,c.u-u); m=(np.abs(np.sin(a*4))<.22)&(c.n[:,2]<.9); o[m]*=.86; k=(c.z-z)/(R*ZK*.72)-1; d=(a-math.pi*.42)*R
        if face: m=((np.abs(np.abs(d)-.9*s)<.42*s)&(np.abs(k-.25)<.2))|((np.abs(k+.28+.10*np.cos(d*1.2))<.13)&(np.abs(d)<1.5*s)); o[m]=hot
        return o
    sc.add([ball(u,v,z+R*ZK*.72,R,f,R*ZK*.72),slab(u,v,z+R*ZK*1.4,.9*s,.9*s,3*s,flat(LEAF[1],LEAF[2],LEAF[3]))],OUTL)
def cottage(sc,u0,v0,u1,v1,h,rise,along,feats,kind='timber',seed=0,ch=None):
    b=(u0,v0,0,u1,v1,h); p=[box(*b,wall_(b,feats,PLAST if kind=='timber' else BRICK,kind))]+gabled(u0,v0,u1,v1,h,rise,along,seed=seed,wallp=PLAST if kind=='timber' else BRICK,kind=kind if kind!='timber' else 'x')
    if ch: p+=chimney(*ch,4)
    sc.add(p,OUTL)
def sign(sc,u,v,z,face,pic,cols):
    """A small wooden sign that hangs from an iron arm."""
    ir=flat(IRON[0],IRON[1],IRON[2]); ic=icon(pic,cols,1.,TIMB[0],TIMB[1])
    if face==1: p=[box(u-.3,v,z+9,u+.3,v+7,z+10,ir),box(u-.4,v+1.2,z,u+.4,v+6.6,z+8.4,lambda c:np.where((c.face==2)[:,None],ic(-(c.v-v-3.9),c.z-z-4.2,c.face==2),pick(c.face,TIMB)))]
    else: p=[box(u,v-.3,z+9,u+7,v+.3,z+10,ir),box(u+1.2,v-.4,z,u+6.6,v+.4,z+8.4,lambda c:np.where((c.face==1)[:,None],ic(c.u-u-3.9,c.z-z-4.2,c.face==2),pick(c.face,TIMB)))]
    sc.add(p,OUTL)
CUP=["........",".wwwww..",".wwwww w",".wwwwwww",".wwwww..","..www...","........"]
HAT=["...kk...","...kk...","..kkkk..","..kkkk..","..oooo..",".kkkkkk.","........"]
def wire(sc,a,b,sag,n,out):
    """A string of small warm bulbs."""
    a,b=np.array(a,float),np.array(b,float); xa,ya=scr(*a); xb,yb=scr(*b); L=int(max(abs(xb-xa),abs(yb-ya)))
    for i in range(L+1):
        k=i/L; p=a+(b-a)*k; s=4*sag*k*(1-k); x,y=int(xa+(xb-xa)*k),int(ya+(yb-ya)*k+s); t=(p[2]-s)/2+.4
        def dot(x,y,c):
            if t>sc.t[y,x]: sc.rgb[y,x]=c; sc.noshade[y,x]=True; sc.t[y,x]=t; sc.a[y,x]=True
        dot(x,y,C('#2E2A30'))
        if i%9==4:
            for dx,dy in ((0,1),(1,1),(0,2),(1,2)): dot(x+dx,y+dy,C('#F0DFA8') if DAY else C('#FFF3B8'))
            out.append((x,y+2,9))
def graveyard(sc):
    crypt(sc,56,43)
    for i,(u,v,k,s,t) in enumerate(((24,38,0,1,0),(32,38,1,1,0),(41,38,0,.9,.6),(24,47,2,1,0),(33,46,0,1.05,-.5),(42,47,0,.95,0),(24,57,0,.9,.5),(33,57,0,1,0),(42,57,1,.9,0),(51,59,0,1,-.4))): stone(sc,u,v,k,s,t)
def shops(sc):
    # the sweet shop and the costume shop: two small timbered cottages
    cottage(sc,-72,28,-54,46,24,22,True,[(1,6,8,8,19,'shop',('#D9583E','#E9C25A','#E6E0CF','#8FA65A')),(1,14,4.4,0,16,'door',0),(2,9,4,8,18,'win',True)],seed=11,ch=(-66,33,34,56)); sign(sc,-54,44,12,2,CUP,{'w':'#F4ECD8'})
    cottage(sc,56,-26,68.5,-7,24,22,False,[(2,7,8,8,19,'shop',('#5E6E8E','#8E4A4A','#D8C9A6','#4E6B4E')),(2,15.5,4.4,0,16,'door',0),(1,4.5,4,8,18,'win',True)],seed=12) ; sign(sc,65,-7,12,1,HAT,{'k':'#2E2A30','o':'#C98A3A'})
BULBS=[]
LAMPS=[(-20,74),(4,74),(-60,74),(44,74),(74,46),(74,14),(74,35),(74,-34),(74,-70)]
TREES=[(-68,-66,1,0),(-30,-72,2,0),(58,-72,3,0),(-70,-18,4,1),(62,60,6,0),(-70,62,7,1),(62,4,8,0),(12,64,12,0)]
YEWS=[(-48,-72,1),(-10,-72,2),(22,-72,3),(40,-71,4),(-70,-46,5),(-24,-4,6),(8,-4,7),(-71,14,8),(64,34,9),(16,34,10)]
def build(sc,parts=None):
    BULBS.clear(); land(sc); ground(sc); 
    for u,v,k in YEWS[:5]: plant(sc,yew_pic(k,50 if k%2 else 42),u,v,9,4)
    for u,v,k,l in TREES[:4]: plant(sc,tree_pic(k,OAK if l else None),u,v)
    house_(sc); fence(sc)
    hedge_(sc,-63,5,-36,8); hedge_(sc,20,4,48,7); hedge_(sc,51,-62,54,-34); hedge_(sc,51,-26,54,4)
    for u,v,k in YEWS[5:]: plant(sc,yew_pic(k,34 if k<8 else 44,8 if k<8 else 10),u,v,8,4)
    fount(sc,-8,27)
    graveyard(sc)
    shops(sc)
    # the party corner: two long tables under strings of bulbs
    pl=[(-64,52),(-26,50),(-30,14),(-62,16)]
    for u,v in pl: sc.add([slab(u,v,0,1.2,1.2,27,flat(*TIMB[:3])),slab(u,v,0,2.6,2.6,2,flat(*STONE[:3]))],OUTL)
    for v in (56,):
        def cl(c): o=pick(c.face,TRIM); m=(c.face==0)&(np.abs(c.v-v)<.9); o[m]=C('#8A4038'); return o
        sc.add([box(-58,v-2.6,6,-32,v+2.6,8.4,cl),*[slab(a,b,0,1,1,6,flat(*TIMB[:3])) for a in (-56.5,-33.5) for b in (v-1.8,v+1.8)]],OUTL)
        for i,u in enumerate((-55,-50,-40,-35)): sc.add([lathe(u,v+(1 if i%2 else -1),8.4,1,lambda k:1.5+0*k,round_([*TRIM])),ball(u,v+(1 if i%2 else -1),10,.9,round_([OAK[0],OAK[1],OAK[2],OAK[3]]),1.4)],OUTL,cast=False)
        pumpkin(sc,-45,v,.72,True,8.4)
    pumpkin(sc,-18,5.5-4,.9,True); pumpkin(sc,3,2,1.05,True); pumpkin(sc,5.5,4.5,.7); pumpkin(sc,-20,64,.9,True); pumpkin(sc,3.5,64.5,1.,True); pumpkin(sc,-74.5,48.5,1); pumpkin(sc,-73.5,51.8,.7); pumpkin(sc,70.5,-8.5,.8); pumpkin(sc,-47,10,.9)
    for u,v,k,l in TREES[4:]: plant(sc,tree_pic(k,OAK if l else None),u,v)
    for u,v in LAMPS: post(sc,u,v)
    for a,b in ((0,1),(1,2),(2,3),(3,0)): wire(sc,(*pl[a],26),(*pl[b],26),8,0,BULBS)
    if DAY: sc.shadows()
if __name__=='__main__':
    import time; t=time.time(); sc=Scene(); build(sc); print(time.time()-t)
    b=picture(sc); b.resize((1600,1020),0).save('/tmp/w/t2.png')
