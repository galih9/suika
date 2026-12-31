"""The customers of the Midnight Pub, drawn straight on the pixel grid: whole colours only, no blended edges. Fur is shaded in
steps whose borders are broken up into tufts, outlines take a dark tone of what they surround, and each customer has its own
head, ears, eyes, teeth and clothes. python3 cats.py OUT writes a sheet of all of them.
  gus       a heavy orange tabby in a flat cap: underbite, one tooth, a notch in his ear
  countess  a slim black cat in a wine red cape with a high collar: lashes, fangs, an earring
  pearl     an old, very fluffy calico with round glasses and a knitted shawl
  captain   a grey sea cat with a scar, a ragged white beard, a sweater and a fish bone in his mouth"""
import sys,math,functools
import numpy as np
from PIL import Image
CW,CH,HX,HY=132,170,60,74                                  # one picture, and the middle of the head in it
INK='17101E'; FACES=('bored','blink','eager','wink','bliss','cross','soaked')
rgb=lambda s:np.array([int(s[i:i+2],16) for i in(0,2,4)],float)
def grow(m):
    p=np.pad(m,1); return p[1:-1,1:-1]|p[:-2,1:-1]|p[2:,1:-1]|p[1:-1,:-2]|p[1:-1,2:]
class Px:
    def __init__(s,w,h,z=1.):
        s.w,s.h,s.z=w,h,z; H,W=round(h*z),round(w*z); yy,xx=np.mgrid[0:H,0:W]; s.X,s.Y=(xx+.5)/z,(yy+.5)/z; s.i,s.j=xx,yy; s.c=np.zeros((H,W,3)); s.a=np.zeros((H,W),bool)
    def put(s,m,col): s.c=np.where(m[...,None],rgb(col) if isinstance(col,str) else col,s.c); s.a=s.a|m
    def on(s,m,col): s.put(m&s.a,col)
    def seam(s,m,col=INK): s.on(grow(m)&~m,col)
    def steps(s,v,cols): c=np.array([rgb(q) for q in cols]); return c[np.clip(np.floor(v*len(cols)),0,len(cols)-1).astype(int)]
    def ell(s,x,y,a,b): return ((s.X-x)/a)**2+((s.Y-y)/b)**2<=1
    def line(s,pts,w):
        m=np.full(s.X.shape,1e9)
        for (a,b),(c,d) in zip(pts,pts[1:]): t=np.clip(((s.X-a)*(c-a)+(s.Y-b)*(d-b))/max(1e-6,(c-a)**2+(d-b)**2),0,1); m=np.minimum(m,np.hypot(s.X-a-t*(c-a),s.Y-b-t*(d-b)))
        return m<=w/2
    def poly(s,pts):
        o=np.zeros(s.X.shape,bool)
        for (a,b),(c,d) in zip(pts,pts[1:]+pts[:1]):
            if b!=d: o^=((b>s.Y)!=(d>s.Y))&(s.X<(c-a)*(s.Y-b)/(d-b)+a)
        return o
    def furry(s,x,y,a,b,base=.60,k=1.,per=5.2):
        """Light on round fur from the upper left; the borders between the steps come out as tufts."""
        u,w=(s.X-x)/a,(s.Y-y)/b; q=np.sqrt(np.clip(1-u*u-w*w,0,1)); g=np.arctan2(w,u); r=np.hypot(u,w)*(a+b)/2
        t=np.abs((g*(a+b)/2/per+np.floor(r/6.5)*.5)%1-.5)*2; t2=((r/6.5)%1)
        return base-.28*u-.36*w+.24*(q-.5)+k*.17*(t-.5)*(.5+t2)*np.clip(r/12,0,1)
    def done(s,whisk=()):
        o=grow(s.a)&~s.a; n=np.zeros(s.c.shape); k=np.zeros(s.a.shape)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): m=np.roll(s.a,(dy,dx),(0,1)); n+=np.roll(s.c,(dy,dx),(0,1))*m[...,None]; k+=m
        sel=n/np.maximum(k,1)[...,None]*.26+rgb(INK)*.52; s.c=np.where(o[...,None],sel,s.c); a=s.a|o
        for pts,col in whisk: m=s.line(pts,1./s.z*max(1,s.z*.8)); s.c=np.where(m[...,None],rgb(col),s.c); a=a|m
        return Image.fromarray(np.dstack([np.clip(s.c,0,255),a*255]).astype('uint8'))
WHO={'gus':dict(fur=('6E2A22','A94A2A','DC7A34','F4A24C','FFCB80'),light=('C98A62','F0C79A','FFE9C8'),mark='9C4026',rx=38,ry=26.5,n=2.5,taper=-.05,iris=('8FB43A','D8E86A'),ex=15.5,er=(8.2,7),ear=(29,-41),tooth='under'),
 'countess':dict(fur=('14111F','25213A','393556','56537F','8C8CBC'),light=('2E2A46','4A466C','6A6892'),mark='1B1830',rx=33,ry=26,n=2.2,taper=.20,iris=('C98A1E','FFDE5A'),ex=13.6,er=(8,6.8),ear=(25,-52),tooth='fangs'),
 'pearl':dict(fur=('8A7490','BBA9B8','E2D6D8','F8F1EA','FFFFFF'),light=('CDBCC4','F2E9E6','FFFFFF'),mark='B98A6A',rx=35,ry=26,n=2.1,taper=-.08,iris=('3E8CC8','9ADCF4'),ex=14.5,er=(7.4,6.4),ear=(29,-37),tooth='none'),
 'captain':dict(fur=('2B3244','48526C','6C7892','94A0B6','C4CEDA'),light=('A9AFBE','DDE0E6','FFFFFF'),mark='3A4259',rx=34,ry=27,n=2.4,taper=.04,iris=('4E9E8E','A6E8C8'),ex=14,er=(7.8,6.6),ear=(36,-41),tooth='gap')}
TUFTS={'gus':((14,15,.10),(32,14,.13),(50,14,.09)),'countess':((22,10,.09),(36,10,.13)),'pearl':((-22,13,.13),(-4,13,.18),(14,13,.24),(32,13,.28),(50,13,.24),(68,13,.17)),'captain':((10,12,.11),(27,12,.16),(45,12,.14))}
def head_shape(p,who,x,y,extra=1.):
    q=WHO[who]; w=(p.Y-y)/q['ry']; u=np.abs(p.X-x)/q['rx']*(1+q['taper']*np.clip(w,-.3,1.2)); r=(u**q['n']+np.abs(w)**q['n'])**(1/q['n']); g=np.degrees(np.arctan2(w,u)); lim=np.ones(r.shape)
    for a,hw,h in TUFTS[who]: d=(g-a)/hw; lim=np.maximum(lim,1+h*extra*np.where(d<.35,np.clip(1+(d-.35)/1.35,0,1),np.clip(1-(d-.35)/.35,0,1)))
    return r<lim
def cloth(p,m,v,cols): p.put(m,p.steps(v,cols))
def ears(p,who,x,y,face,twitch=0):
    q=WHO[who]; F=q['fur']; tx,ty=q['ear']; flat=face in('cross','soaked')
    for s in(-1,1):
        a,b=(tx,ty) if not flat else (min(tx+15,43),ty*.42); 
        if face=='eager': a,b=a-1,b-3
        if twitch and s==1: a,b=a+5,b+5
        o=[(x+s*6,y-20),(x+s*(a*.62),y+b*.86),(x+s*a,y+b),(x+s*(a+3),y+b*.62),(x+s*(q['rx']-1),y-5)]; m=p.poly(o)
        if who=='gus' and s==-1 and not flat: m&=~p.poly([(x-a-6,y+b*.78),(x-a+5,y+b*.70),(x-a-6,y+b*.56)])
        v=p.furry(x+s*a*.7,y+b*.4,20,26,.62 if s<0 else .46,.8,4); p.put(m,p.steps(v,F))
        if who=='pearl' and s==1: p.on(m,p.steps(v+.12,('7A3A22','B8602C','E68E40','F8B868')))
        i=p.poly([(x+s*13,y-19),(x+s*(a-2.5),y+b+8),(x+s*(q['rx']-7),y-10)])&m; p.on(i,p.steps(.75-(p.Y-(y+b))/60-(.2 if s>0 else 0),('7E3448','B85468','E88A92')))
        for k in range(3): p.on(p.line([(x+s*(11+k*3),y-17),(x+s*(16+k*3.4),y-28-k*1.5)],1.7)&(m),F[3] if s<0 else F[2])      # hair that hangs in the ear
def body(p,who,x,y):
    q=WHO[who]; F=q['fur']; X,Y=p.X,p.Y; t=np.clip((Y-(y+14))/20,0,1); wd={'gus':40,'countess':29,'pearl':37,'captain':34}[who]; half=17+(wd-17)*np.sin(t*math.pi/2)+np.clip(Y-(y+34),0,99)*.05
    m=(np.abs(X-x+2)<half)&(Y>y+12); v=p.furry(x-6,y+62,46,60,.60,1.,6); p.put(m,p.steps(v,F))
    if who in('gus','pearl'):                               # a jagged bib of lighter fur
        g=np.abs((X-x)/6.4%1-.5)*2; b=m&(np.abs(X-x+1)<17+4*np.sin((Y-y)*.7)*(np.floor(Y/4)%2)+np.clip(Y-y-50,0,30)*.12)&(Y>y+28); p.on(b,p.steps(.78-.012*(X-x)-.006*(Y-y-30)+.16*(g-.5)*((Y/7)%1),q['light']))
    if who=='gus':
        for s in(-1,1):
            for k in range(4): yy=y+44+k*13; p.on(m&p.poly([(x-2+s*(wd+3),yy-3),(x-2+s*(wd-14+k%2*3),yy+3),(x-2+s*(wd+3),yy+4)]),q['mark'])
    if who=='countess':
        R=('3A0C1E','6A1630','9C2440','C8405A'); c=m&(np.abs(X-x+1)>5+np.clip(Y-y-34,0,99)*.17); fold=np.sin((X-x)*.55+np.sign(X-x)*(Y-y)*.05); cloth(p,c,.52-.010*(X-x)+.20*fold-.002*(Y-y),R); p.on(grow(c)&~c&m,INK); 
        for k in range(3): p.on(p.ell(x-1,y+52+k*13,1.5,1.5),'E8B445')
    if who=='captain':
        c=m; S=('8C7C78','B8A898','DCCDB4','F2E8D0'); cable=np.abs((X-x+2)%12-6); w=np.abs(((Y+cable*1.2)%7)-3.5)/3.5; cloth(p,c,.60-.010*(X-x)-.10*(cable<1.2)+.20*(w-.5)*(cable>1.6)-.0015*(Y-y),S)
        for s in(-1,1): p.on(p.line([(x-2+s*20,y+36),(x-2+s*22,y+110)],1.6)&m,S[0])
    if who=='pearl':
        g=(X-x); c=m&((np.abs(g+1)>2+np.clip(Y-y-34,0,99)*.36)&(Y<y+66+np.abs(g)*.30)|(Y<y+38)); T=('1E4A52','2E6E74','4A9A98','7CC8BC'); k=((np.floor((Y+np.abs(g)*.6)/3)+np.floor((g+np.floor((Y+np.abs(g)*.6)/3)%2*2)/4))%2); cloth(p,c,.60-.009*g-.004*(Y-y-40)+.13*(k-.5),T); e=c&(np.abs(((Y+np.abs(g)*-.30)-(y+58)))<2); p.on(e,'F4D28A'); p.on(grow(c)&~c&m,INK)
        fr=m&~c&(np.abs(g+1)>2+np.clip(Y-y-34,0,99)*.36)&(Y<y+72+np.abs(g)*.30)&(np.floor(X)%4<2); p.on(fr,T[2])
def neckwear(p,who,x,y):
    X,Y=p.X,p.Y
    if who=='gus':
        R=('5E1426','92243A','C8404C','EC6E64'); m=p.poly([(x-25,y+20),(x+24,y+20),(x+15,y+32),(x+1,y+45),(x-13,y+32)]); p.seam(m); cloth(p,m,.66-.013*(X-x)-.016*(Y-y-24)+.10*np.sin((X-x)*.5+(Y-y)*.3),R)
        for a,b in((-13,26),(-3,31),(7,26),(1,38),(14,24)): p.on(p.ell(x+a,y+b,1.5,1.4)&m,'FFE2B8')
    if who=='captain':
        S=('8C7C78','B8A898','DCCDB4','F2E8D0'); m=(np.abs(X-x+1)<23-np.abs(Y-y-28)*.2)&(Y>y+18)&(Y<y+37); p.seam(m); cloth(p,m,.64-.013*(X-x)+.14*np.sin(X*1.55)-.02*(Y-y-28),S)
def collar(p,x,y):
    for s in(-1,1):
        m=p.poly([(x+s*10,y+44),(x+s*22,y+18),(x+s*47,y-9),(x+s*42,y+22),(x+s*31,y+42)]); p.put(m,p.steps(.62-.012*(p.X-x)*1-.012*(p.Y-y),('3A0C1E','6A1630','9C2440','C8405A'))); i=p.poly([(x+s*12,y+42),(x+s*25,y+18),(x+s*43.5,y-3),(x+s*39,y+20),(x+s*28,y+39)]); p.on(i,p.steps(.70-.010*(p.X-x)-.006*(p.Y-y),('54301C','8A5424','C88A34','F0C060')) if False else p.steps(.6-.010*(p.X-x),('1A1026','2C1A3E','44285A')))
def eye(p,who,x,y,s,face):
    q=WHO[who]; X,Y=p.X,p.Y; F=q['fur']; c,cy=x+s*q['ex'],y-3; rx,ry=q['er']; dk=INK
    arc=lambda up,w=2.1,r=7.4,d=5.4:p.on(p.line([(c-r*math.cos(t),cy+(-1 if up else 1)*d*(math.sin(t)-.5)) for t in np.linspace(0,math.pi,14)],w),dk)
    if face=='soaked' : p.on(p.line([(c-s*7,cy-5),(c+s*4,cy),(c-s*7,cy+5)] if False else [(c+s*7,cy-5.5),(c-s*5,cy),(c+s*7,cy+5)],2.3),dk); return
    if face=='bliss': arc(False); 
    if face=='blink': p.on(p.line([(c-7.6,cy+1),(c-3,cy+2.8),(c+3,cy+2.8),(c+7.6,cy+1)],1.9),dk)
    if face=='wink' and s<0: arc(True)
    if face in('bliss','blink') or (face=='wink' and s<0):
        if who=='countess':
            for k in(0,1,2): p.on(p.line([(c+s*(5+k*1.6),cy+(1.5 if face!='wink' else 0)),(c+s*(9+k*1.4),cy+(4.6-k*2.4 if face!='wink' else -2+k*2))],1.2),dk)
        return
    big=face=='eager'; 
    if big: rx,ry,cy=rx+1.6,ry+3.4,cy-1
    o=p.ell(c,cy,rx,ry); p.seam(o,dk); w=(Y-cy)/ry; I=q['iris']; p.on(o,'FFFFFF' if big else 'F4EFE2')
    lx=2.2 if big else 2.4; ir=p.ell(c+lx,cy+.8,rx*(.80 if big else .66),ry*(.86 if big else .92))&o; p.on(ir,p.steps(.5+.42*w,(I[0],I[0],I[1],I[1]))); 
    if big: p.on(p.ell(c+lx+.4,cy+.8,rx*.60,ry*.68)&o,INK); p.on(p.ell(c+lx-2.2,cy-3.4,2.3,2.5)&o,'FFFFFF'); p.on(p.ell(c+lx+2.6,cy+4,1.3,1.3)&o,'FFFFFF'); p.on(p.line([(c+lx-3,cy+6.4),(c+lx+2.4,cy+7)],1.2)&ir,I[1])
    else: p.on(p.ell(c+lx+.6,cy+.8,1.75,ry*.86)&o,INK); p.on(p.ell(c+lx-1.6,cy-.4,1.1,1.1)&o,'FFFFFF')
    lid={'bored':.50,'cross':.40,'wink':.42,'eager':0}[face]; tilt={'bored':.10,'cross':-.55,'wink':.05,'eager':0}[face]
    if who=='countess': tilt-=.18; lid-=.04
    if lid:
        yl=cy-ry+lid*2*ry+tilt*(X-c)*s*-1*-1; l=(o|(grow(o)))&(Y<yl); p.on(l,p.steps(.42-.02*(X-c)+(yl-Y)*.03,F[1:4])); p.on(grow(o)&(np.abs(Y-yl)<1.15),dk); p.on((grow(o)&~o)&(Y<yl),F[0])
        if face in('bored','cross') and who in('gus','captain'): p.on(p.line([(c-5.5,cy+ry+2.6),(c,cy+ry+4),(c+5.5,cy+ry+2.8)],1.),F[1])     # tired bags
    if who=='countess':
        for k in range(3): e=cy-ry*(.1 if lid else .7)+k*0; p.on(p.line([(c+s*(rx-1-k*2.4),e-(k*1.4 if big else k*.4)),(c+s*(rx+4.4-k*1.6),e-4.6-k*1.6)],1.5),dk)
def brow(p,who,x,y,face):
    q=WHO[who]; C={'gus':'6E2A22','countess':'0E0B16','pearl':'BBA9B8','captain':'E8ECF0'}[who]; w=2.8 if who in('gus','captain') else 1.6 if who=='countess' else 3
    if face in('blink','bliss'): d=(-16,-15)
    else: d={'bored':(-14.6,-14.4),'eager':(-20.5,-22),'wink':(-16,-16),'cross':(-9.4,-16.5),'soaked':(-15,-10.5)}[face]
    for s in(-1,1):
        k=(4 if face=='wink' and s>0 else 0); a=(x+s*(q['ex']-7),y+d[0]-k); b=(x+s*(q['ex']+7.6),y+d[1]-k+1.5); m=p.line([a,((a[0]+b[0])/2,(a[1]+b[1])/2-1.8),b],w); p.on(m,C)
        if who=='captain': p.on(p.line([b,(b[0]+s*3,b[1]+3)],1.6),C); p.on(m&(p.Y>(a[1]+b[1])/2+.2),'A9AFBE')
def mouth(p,who,x,y,face):
    q=WHO[who]; X,Y=p.X,p.Y; L=q['light']; tooth=q['tooth']; jaw=1.16 if who=='gus' else 1
    for s in(-1,1): m=p.ell(x+s*7.4*jaw,y+12,10.6*jaw,8.4); p.on(m,p.steps(.80-.020*(X-x)-.045*(Y-y-12)+.12*(np.abs((X/3.2)%1-.5)*2-.5)*(Y>y+13),L))
    chin=p.ell(x,y+19.5,9*jaw,6); p.on(chin,p.steps(.52-.02*(X-x)-.03*(Y-y-19),L))
    if who=='captain':                                      # the beard: ragged points
        for i,a in enumerate((-16,-10.5,-5,.5,6,11.5,16)): l=(9,14,17,20,17,13,8)[i]; m=p.poly([(x+a-4.6,y+17),(x+a+4.6,y+17),(x+a+1+(i%2)*1.4,y+17+l)]); p.put(m,p.steps(.86-.03*i-(Y-y-17)*.018,L)); p.on(p.line([(x+a+3.4,y+20),(x+a+1.6,y+15+l)],1.),L[0])
    N=p.poly([(x-4.6,y+3),(x+4.6,y+3),(x+2,y+7),(x,y+8.2),(x-2,y+7)]); nc=('A84058','E0708A') if who!='countess' else ('3A2438','6E4A66'); p.seam(N,q['fur'][1] if who!='pearl' else 'BBA9B8'); p.on(N,nc[0]); p.on(N&(Y<y+5),nc[1]); p.on(p.ell(x-1.8,y+4,1.1,.8),'FFD6DC')
    for s in(-1,1):
        for a,b in((8,10),(12,12.4),(8.4,14)): p.on(p.ell(x+s*a*jaw,y+b,.75,.75),L[0] if who!='countess' else '1B1830')
    dk=INK; sm=lambda pts,w=1.7:p.on(p.line(pts,w),dk); cor=lambda h,r=9.4:[[(x+s*r*.5-r*.5*math.cos(t),y+11.6+h*math.sin(t)) for t in np.linspace(0,math.pi,12)] for s in(-1,1)]
    if face in('bored','blink'):
        sm([(x,y+8),(x,y+12)],1.3)
        if who=='gus': sm([(x-13,y+18),(x-9,y+14.6),(x,y+13),(x+9,y+14.6),(x+13,y+18)]); t=p.poly([(x-9.6,y+15.4),(x-4.6,y+14.6),(x-6.8,y+8.4)]); p.seam(t,'5E3A32'); p.on(t,'FFFFFF'); p.on(p.line([(x-6,y+23),(x+6,y+23)],1.),L[0])
        elif who=='countess': sm([(x-9,y+13.4),(x-4,y+14.2),(x,y+12.4),(x+4,y+14),(x+10.4,y+10.6)],1.4); p.on(p.poly([(x+4,y+13.6),(x+7.4,y+13),(x+6,y+18.2)]),'FFFFFF')
        elif who=='pearl': sm([(x-7,y+15.4),(x-3.6,y+13),(x,y+14.4),(x+3.6,y+13),(x+7,y+15.4)],1.5)
        else: sm([(x-10,y+16.4),(x-5,y+13.6),(x,y+13),(x+5,y+13.6),(x+10,y+16.4)])
    elif face in('eager','wink'):
        e=face=='eager'; w,h,t0=(9.6,14,11) if e else (14.5,11.5,10.4); m=(((X-x)/w)**2+(np.maximum(Y-(y+t0),0)/h)**2<1)&(Y>y+t0+(0 if e else -3.4*((X-x)/w)**2)); p.seam(m,dk); p.on(m,'4E1226'); p.on(m&(Y>y+t0+h*.45),p.steps(.62-.05*(X-x),('B84058','E8687C','FF98A0'))); p.on(m&(np.abs(X-x)<.7)&(Y>y+t0+h*.55),'B84058')
        if not e: p.on(m&(Y<y+t0+3.4-3*((X-x)/w)**2),'FFFFFF'); p.on(m&(Y<y+t0+3.4)&(np.floor(X-x)%5==0),'C9C4D4')
        for s in(-1,1):
            if tooth!='none' or e: p.on(p.poly([(x+s*w*.78,y+t0-1),(x+s*w*.30,y+t0-1),(x+s*w*.55,y+t0+(6.4 if tooth=='fangs' else 4.4))])&m,'FFFFFF')
        if tooth=='under': t=p.poly([(x-7.4,y+t0+h-2),(x-2.6,y+t0+h-.6),(x-5.6,y+t0+h-7.6)]); p.on(t&m,'FFFFFF')
        if tooth=='gap' and not e: p.on(p.ell(x+4.4,y+t0+1.4,2,2)&m,'4E1226')
        if e: d=p.line([(x+7.6,y+16),(x+8,y+25)],2.6)|p.ell(x+8,y+26,2.1,2.4); p.seam(d,'3A78A8'); p.put(d,'8AD4F4'); p.on(p.ell(x+7.4,y+25.4,.8,.9),'FFFFFF')
    elif face=='bliss': [sm(c,1.8) for c in cor(5)]; p.on(p.ell(x,y+16.6,2.8,2.6)&(Y>y+15),'E8687C')
    elif face=='cross':
        z=[(x-11,y+17.4),(x-7.4,y+13.4),(x-3.8,y+15.8),(x,y+13),(x+3.8,y+15.8),(x+7.4,y+13.4),(x+11,y+17.4)]; sm(z,1.9)
        if tooth in('under','fangs'): p.on(p.poly([(x-8.6,y+14.8),(x-5,y+15.2),(x-7,y+(9.6 if tooth=='under' else 19.6))]),'FFFFFF')
    else: sm([(x-10,y+15),(x-6,y+18),(x-2,y+14.4),(x+2,y+18),(x+6,y+14.4),(x+10,y+17)],1.8)
def marks(p,who,x,y,H):
    q=WHO[who]; X,Y=p.X,p.Y
    if who in('gus','captain'):                             # a tabby's stripes, thick at the root and pointed
        for s in(-1,1):
            for a,b,l,w in((q['rx']+3,-3,15,5.4),(q['rx']+3,6,17,5.6),(q['rx']+1,15,13,4.8)): p.on(H&p.poly([(x+s*a,y+b-w/2),(x+s*(a-l),y+b+2.4),(x+s*a,y+b+w/2)]),q['mark'])
        for a in(-8,0,8): p.on(H&p.poly([(x+a*1.25-2.6,y-28),(x+a*1.25+2.6,y-28),(x+a*.75,y-(11 if a else 8))]),q['mark'])
    if who=='pearl':
        m=H&(((X-x-24)/20)**2+((Y-y+20)/19)**2<1+.16*np.sin(X*1.3+Y)); p.on(m,p.steps(p.furry(x,y,35,27,.56),('7A3A22','B8602C','E68E40','F8B868'))); m=H&(((X-x+31)/13)**2+((Y-y+12)/13)**2<1+.2*np.sin(X*1.2-Y)); p.on(m,p.steps(p.furry(x,y,35,27,.42),('322838','4E4252','75687A')))
def wear(p,who,x,y,face):
    X,Y=p.X,p.Y; up=-4 if face=='eager' else 0; yy=y+up
    if who=='gus':
        T=('3A3426','5C5238','857650','AE9C6C'); m=(((X-x+1)/31)**2+((Y-yy+21)/14)**2<1)&(Y<yy-15+(X-x)*.05); p.seam(m); ch=((np.floor((X+Y)/3)+np.floor((X-Y)/3))%2); p.put(m,p.steps(.62-.012*(X-x)-.020*(Y-yy+24)+.13*(ch-.5),T))
        for a in(-11,9): p.on(p.line([(x+a*.3,yy-35),(x+a*1.4,yy-17)],1.)&m,T[0])
        b=p.poly([(x-29,yy-17),(x-8,yy-18.6),(x+22,yy-16.6),(x+31,yy-12.4),(x+14,yy-11.4),(x-20,yy-12.4),(x-33,yy-13)]); p.seam(b); p.put(b,p.steps(.52-.012*(X-x)-.10*(Y-yy+15),T)); p.put(p.ell(x,yy-35,2.6,1.7),T[2])
    if who=='captain':
        N=('141C36','22305A','344A82','5470AE'); m=p.poly([(x-23,yy-24),(x-27,yy-34),(x-15,yy-41),(x+3,yy-43),(x+19,yy-40),(x+27,yy-33),(x+23,yy-23)]); p.seam(m); p.put(m,p.steps(.80-.010*(X-x)-.022*(Y-yy+42)+.07*np.sin(X*.35+Y*.2),('B8B4C0','DEDCE2','F6F4F2','FFFFFF')))
        m=(np.abs(X-x)<23.5)&(Y>yy-26+((X-x)/27)**2*2)&(Y<yy-17+((X-x)/27)**2*2); p.seam(m); p.put(m,p.steps(.60-.014*(X-x)-.03*(Y-yy+22),N)); b=p.poly([(x-25,yy-16.6),(x,yy-18.4),(x+25,yy-16.6),(x+19,yy-11.4),(x,yy-9.6),(x-19,yy-11.4)]); p.seam(b); p.put(b,p.steps(.74-.012*(X-x)-.09*(Y-yy+15),N[:3])); p.on(p.line([(x-21,yy-18.4),(x,yy-19.6),(x+21,yy-18.4)],1.4),'E8B445')
        a=p.ell(x,yy-28.6,6.4,6.4); p.seam(a,'8A5420'); p.put(a,'F2BE4C'); d='6E3C18'; p.on(p.line([(x,yy-32),(x,yy-25)],1.3),d); p.on(p.line([(x-2.4,yy-30.6),(x+2.4,yy-30.6)],1.2),d); p.on(p.line([(x-3.4,yy-27.4),(x-1.6,yy-25),(x+1.6,yy-25),(x+3.4,yy-27.4)],1.3),d)
    if who=='pearl':
        for s in(-1,1): c,cy=x+s*14.5,y-2; d=np.hypot((X-c)/11.4,(Y-cy)/10.8); r=(d<1.0)&(d>.86); p.on(grow(r)&~r&(d>.9),'6E3C18'); p.on(r,p.steps(.75-.03*(X-c)-.03*(Y-cy),('A86A24','DCA038','FFE08A'))); p.on((d<.8)&(np.abs((X-c)+(Y-cy)*.8+7.5)<1.1)&(face not in('soaked',)),'FFFFFF')
        p.on(p.line([(x-3.4,y-3.6),(x,y-5),(x+3.4,y-3.6)],1.7),'DCA038')
    if who=='countess':
        a=(x-26,y-24) if face not in('cross','soaked') else (x-35,y-9); r=np.hypot(X-a[0],Y-a[1]-3); p.put((r<3.6)&(r>1.6),'F2BE4C')
def brooch(p,x,y): b=p.ell(x-.5,y+36,5,4.6); p.seam(b); p.put(b,'E8B445'); p.on(p.ell(x-.5,y+36,3,2.8),'3FB88A'); p.on(p.ell(x-1.6,y+34.8,1,1),'D8FFE8')
def scar(p,x,y): p.on(p.line([(x+19,y-13),(x+16,y+7)],1.8),'E0A0A4'); [p.on(p.line([(x+19-k*1.4-2.6,y-10+k*8),(x+19-k*1.4+2.4,y-11+k*8)],1.),'E0A0A4') for k in(0,2)]
def toes(p,x,y,who,s=1,r=1.):
    """A round paw seen from above, with its toes."""
    q=WHO[who]; F=q['fur']; m=p.ell(x,y,9.4*r,8.4*r)|p.ell(x-5.4,y-5.4,4.4,4.2)|p.ell(x,y-7,4.4,4.2)|p.ell(x+5.4,y-5.4,4.4,4.2); p.seam(m); L=q['light'] if who!='captain' else F[2:]; p.put(m,p.steps(p.furry(x,y,12,12,.72,.5,4),L)); [p.on(p.line([(x+a,y-8),(x+a*.9,y-2.6)],1.3),F[0] if who!='pearl' else F[0]) for a in(-2.9,2.9)]
SLEEVE={'countess':('3A0C1E','6A1630','9C2440','C8405A'),'captain':('8C7C78','B8A898','DCCDB4','F2E8D0'),'pearl':('1E4A52','2E6E74','4A9A98','7CC8BC')}
@functools.lru_cache(None)
def cat(who,face,z=1.,twitch=0):
    p=Px(CW,CH,z); x,y=HX,HY; q=WHO[who]; F=q['fur']; lean=5 if face=='eager' else 0
    if who=='countess': collar(p,x,y)
    ears(p,who,x+lean,y,face,twitch)
    if who=='countess': collar(p,x,y)
    body(p,who,x,y); neckwear(p,who,x,y); brooch(p,x,y) if who=='countess' else None; x+=lean
    H=head_shape(p,who,x,y,.45 if face=='soaked' else 1.); p.seam(H,F[0] if who!='pearl' else '6E5A78'); under=(grow(grow(grow(H)))&~H&(p.Y>y+12)&p.a); p.c=np.where(under[...,None],p.c*.62,p.c); p.put(H,p.steps(p.furry(x,y,q['rx']+3,q['ry']+3,.60,1.),F)); marks(p,who,x,y,H)
    mouth(p,who,x,y,face)
    for s in(-1,1):
        c=p.ell(x+s*(q['ex']+9),y+8,4.4,2.6)&((p.i+p.j)%2==0); p.on(c&H,'F08088' if who!='countess' else '9A5078'); eye(p,who,x,y,s,face)
    brow(p,who,x,y,face)
    if who=='captain': scar(p,x,y)
    wear(p,who,x,y,face)
    if who=='captain' and face in('bored','blink','cross'):  # a fish bone in the corner of his mouth
        b=[(x+7,y+14.6),(x+23,y+18.4)]; m=p.line(b,1.6)
        for k in(.35,.55,.75): a=(b[0][0]+16*k,b[0][1]+3.8*k); m|=p.line([(a[0]+1,a[1]-3.6),(a[0]-1,a[1]+3.6)],1.3)
        m|=p.poly([(x+22,y+18),(x+27.6,y+14.6),(x+26.8,y+22.4)]); p.seam(m,'5A5468'); p.put(m,'FFF8E8')
    if face=='bliss':
        for s in(-1,1):
            a=p.line([(x+s*31,y+38),(x+s*25,y+26)],16); p.on(grow(a)&~a&(p.Y<y+42),INK); p.put(a,p.steps(p.furry(x+s*28,y+32,16,16,.62 if s<0 else .48),SLEEVE.get(who,F[:4]))); toes(p,x+s*24,y+20,who); d=p.line([(x+s*(q['ex']+3),y+3),(x+s*(q['ex']+4),y+9)],2.4); p.on(d,'8AD4F4')
    if face=='wink':
        a=p.line([(x-22,y+58),(x-11,y+50)],15); p.on(grow(a)&~a&(p.X>x-21),INK); p.put(a,p.steps(p.furry(x-18,y+54,16,14,.62),SLEEVE.get(who,F))); toes(p,x-4,y+48,who)
    if face=='soaked':
        wet=H&(p.Y<y-10+3*np.sin(p.X*.8)); p.c=np.where((wet&((p.i+p.j)%2==0))[...,None],p.c*.55+rgb('4FA8EE')*.45,p.c)
        for a,b,l in((-30,-12,9),(-13,-24,7),(9,-22,10),(30,-4,9),(-24,20,8),(22,22,9),(-6,26,7)): m=p.line([(x+a,y+b),(x+a,y+b+l)],2.6)|p.ell(x+a,y+b+l,2.8,3); p.seam(m,'1A3E78'); p.put(m,'4FA8EE'); p.on(p.ell(x+a-.8,y+b+l-1,1,1.2),'FFFFFF')
    W={'gus':'FFE9C8','countess':'A8A6CC','pearl':'FFFFFF','captain':'E8ECF0'}[who]; dr={'cross':-3,'soaked':7,'eager':-4}.get(face,2)
    return p.done([([(x+s*19,y+11+k*3),(x+s*(q['rx']+2),y+9+k*5+dr*.5),(x+s*(q['rx']+10),y+9+k*6+dr)],W) for s in(-1,1) for k in(0,1)])
@functools.lru_cache(None)
def paw(who):
    """The paw that shows the line: it comes up from behind the bar. 48 x 84; its toe points at row 20."""
    p=Px(48,84); X,Y=p.X,p.Y; q=WHO[who]; F=q['fur']; half=9.6+.6*np.sin(Y*.4)*(who=='pearl'); m=(np.abs(X-17)<half)&(Y>20); v=p.furry(15,52,15,44,.60,1.,4.4)-.012*(X-17); p.put(m,p.steps(v,F))
    if who in('gus','captain'):
        for k in range(4): p.on(m&p.poly([(28,35+k*12),(15,39+k*12),(28,40.5+k*12)]),q['mark'])
    if who in SLEEVE:
        S=SLEEVE[who]; c=(np.abs(X-17)<11.6)&(Y>40); p.seam(c); p.put(c,p.steps(.62-.030*(X-17)+.12*np.sin(X*(1.5 if who=='captain' else .7)+Y*.1)-.10*(Y<45),S)); u=(np.abs(X-17)<12.6)&(Y>36)&(Y<42.5); p.seam(u); p.put(u,p.steps(.75-.03*(X-17)-.05*(Y-39),S[1:] if who!='countess' else ('A9752E','E8B445','FFE08A')))
    L=q['light'] if who in('gus','pearl') else F[2:] if who=='captain' else F[1:]
    h=p.ell(18,20,12.6,10.6)|p.ell(9,15,5,5.4); p.seam(h,F[0] if who!='pearl' else '6E5A78'); p.on((np.abs(X-17)<8.4)&(Y>27.6)&(Y<32.5),F[2]); p.put(h,p.steps(p.furry(17,20,14,13,.62,.8,4),F))
    t=p.line([(26,20),(36,20)],8.4)|p.ell(37,20,4.4,4.4); p.seam(t); p.put(t,p.steps(.80-.075*(Y-17),L)); p.on(p.poly([(39.6,18.2),(39.6,21.6),(44,20.6)]),'FFF8E8'); p.put(p.poly([(39.8,18.4),(39.8,21.4),(44.4,20.6)]),'FFF8E8')      # the pointing toe and its claw
    for k,(a,b) in enumerate(((23,27),(17,29.4))): f=p.ell(a,b,5.4,4.2); p.seam(f,F[0] if who!='pearl' else '6E5A78'); p.put(f,p.steps(.62-.08*(Y-b)-.05*k,L))       # the folded ones
    return p.done()
if __name__=='__main__':
    S=Image.new('RGBA',(CW*6,CH*4),(68,41,58,255))
    for r,w in enumerate(WHO):
        for c,f in enumerate(('bored','eager','wink','bliss','cross','soaked')): S.alpha_composite(cat(w,f),(c*CW,r*CH))
    S.convert('RGB').resize((S.width*2,S.height*2),0).save(sys.argv[1]+'/cats_sheet.png')
