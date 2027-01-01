"""The overflow: foam swells round the spout, folds over the rim, runs down the glass in streams, splashes and makes a puddle that
drips off the bar. Everything comes from T, the frames (20 a second) since the glass was full, and OFF, the frame the tap closed."""
from pour import *
PW,PH=132,170; OX,OY=60,158                                # the picture's place on the screen; the glass's middle is at x 66, its top row at y 14
MX,GT=66,14; EASE=lambda q:(lambda v:v*v*(3-2*v))(min(1,max(0,q)))
# side of the glass (-1..1), half width, first frame, speed, how far down it comes
RUN=[(-1.0,3.5,4,1.5,101),(-.56,2.5,9,1.05,62),(-.16,3.0,6,1.25,101),(.30,2.1,12,.95,45),(.62,3.1,7,1.4,101),(1.0,3.7,5,1.6,101)]
def tip(k,T,r0=8): _,_,a,v,end=RUN[k]; t=max(0,T-a); end=r0+(end-8)*(93-(r0-8))/93; return min(end,r0+1+v*t*(.45+t*.085)),end
def drops(OFF,R0=19.5):
    """frame, place and speed of every drop that leaps off the rim while the tap runs"""
    r=__import__('random').Random(5); return [(f,s*(R0-1.5+r.random()*4),s*(.7+r.random()*1.5),-2.2-r.random()*1.9,1.2+r.random()*.9,258+r.randrange(5,30),r.random()<.35) for f in range(3,int(OFF)+4,2) for s in ((-1,1) if f%4==3 else (1 if f%8==1 else -1,))]
def puddle(T,OFF,dry=0.):
    """On the bar, behind the glass."""
    q=EASE((T-10)/30)*(1-dry); 
    if q<=.03: return None
    p=pic(PW,PH,'173F7E'); y=274-OY; rx,ry=10+36*q,3+6.5*q; blobs=[(0,0,rx,ry),(-.62,.30,.42*rx,.62*ry),(.55,.42,.46*rx,.66*ry),(.80,-.18,.34*rx,.5*ry),(-.15,.62,.4*rx,.6*ry)]
    m=functools.reduce(lambda a,b:a|b,[ell(MX+a*rx,y+b*ry,c,d) for a,b,c,d in blobs]); e=EASE((T-26)/12)*(1-dry)      # the tongue that finds the edge of the bar
    if e>0:
        end=280+e*24; m|=(np.abs(D.XX-(MX-24)-1.2*np.sin(D.YY*.35))<3.6)&(D.YY>y)&(D.YY<end-OY)|ell(MX-24,end-OY,4.2,2.6)
        if e>=1:
            n=min(9,(T-38)*.5); m|=(np.abs(D.XX-MX+24)<2.4)&(D.YY>302-OY)&(D.YY<304+n-OY)|ell(MX-24,304+n-OY,2.9,2.7)
    p.put(m,SODA[1]); up=np.roll(m,int(1.5*D.S),0)&np.roll(m,int(-1.6*D.S),0); p.on(m&~np.roll(m,int(1.3*D.S),0),SODA[2]); p.on(m&~np.roll(m,int(-1.3*D.S),0),SODA[0])
    for a,b,w in ((-.5,.25,.2),(.62,.1,.16),(.2,.68,.14)): p.on(ell(MX+a*rx,y+b*ry,w*rx,.8)&up,'BFE6FF')
    for i in range(9):                                      # foam that floats out from the foot
        a=i*2.4; g=min(1,max(0,(T-14-i)/16)); x,z=MX+math.cos(a)*rx*(.35+.5*g),y+1+math.sin(a)*ry*(.3+.55*g); s=(1.2+(i*5)%4*.55)*(1-dry); p.on(ell(x,z,s*1.5,s)&up,FOAM[1]); p.on(ell(x-.4,z-.4,s*.8,s*.5)&up,FOAM[2])
    return p.done()
def foam(T,OFF,kind='pint'):
    """In front of the glass: one mass of foam, so the head and the streams never come apart."""
    r0,R0=SHAPES[kind][0][0]; F=R0/19.5; E=max(.6,min(1,F)); w_=lambda v:width(v,kind); foot=float(w_(100))
    p=pic(PW,PH,'6E93B8'); X,Y=D.XX,D.YY; left=max(0,T-OFF); up=EASE(T/7); sink=EASE((left-6)/26); h=(3+8.5*up)*(1-.62*sink); R=R0-.5+4.6*E*up*(1-.35*sink); y=GT+r0; h*=max(.72,F)
    m=ell(MX,y,R,h)&(Y<y+.2)|ell(MX,y,R,4.2+.8*up)
    for i in range(9):                                      # the head's lumps, which swell and turn
        a=math.pi*(i+.5)/9; b=1+.16*math.sin(T*.55*(1-sink*.8)+i*2.1); m|=ell(MX-math.cos(a)*(R-2.6),y+1.4-math.sin(a)*(h-2.4),4.1*E*b*(1-.22*sink),3.6*E*b*(1-.3*sink))
    lines=[]
    for k,(s,e,a,v,end) in enumerate(RUN):
        if T<=a: continue
        if E<.9 and k in(1,3): continue                      # a thin glass has no room for them
        b,end=tip(k,T,r0); e*=E; top=r0+1+max(0,left-10-k%3*4)*(.9+.35*(k%2))    # later it lets go of the rim and slides on down
        if k in(0,5): top=min(top,r0+22)                        # the two at the sides cling longer
        if top>b-3: continue
        yy=Y-GT; cx=MX+s*w_(np.clip(yy,r0,100))+.9*np.sin(yy*.11+k*1.7); thin=1-.28*EASE((left-4)/24); w=e*thin*(1+.18*np.sin(yy*.21-T*.5+k)+.55*np.clip(1-(yy-r0+2)/9,0,1)*(top<r0+2))
        q=(np.abs(X-cx)<w)&(yy>top)&(yy<b); hx_=MX+s*float(w_(min(b,100)))+.9*math.sin(b*.11+k*1.7); q|=ell(hx_,GT+b-1,e*thin+1.1,e*thin+1.9)
        if top>=r0+2: q|=ell(MX+s*float(w_(top))+.9*math.sin(top*.11+k*1.7),GT+top,e*thin*.9,2)
        m|=q; lines.append((q,cx,w,yy,k,b))
        if b>=end and end>100 and top<max(60,r0+30): m|=ell(MX+s*foot+(2.5 if s>0 else -2.5 if s<0 else 0),GT+101.5,e+2.4+.5*math.sin(T*.6+k),2.6)   # it piles up at the foot
    p.put(m,FOAM[1]); sh=int(1.5*D.S); p.on(m&~np.roll(m,-sh,1),FOAM[0]); p.on(m&~np.roll(m,-sh,0)&(Y<y+7),FOAM[0]); p.on(m&~np.roll(np.roll(m,sh,1),int(.8*D.S),0),FOAM[2])
    for q,cx,w,yy,k,b in lines:                             # soda and bubbles that travel down inside the streams
        if k in(0,2,4,5): p.on(q&(np.abs(X-cx-.3)<w*.36*np.clip(np.sin((yy-T*3.4)*.17+k*1.3)+.35,0,1)*(.3 if left>16 else 1))&(yy>r0+7)&(yy<b-3),SODA[2])
        for j in range(3): z=(j*37+k*13+T*2.6)%96; p.on(ell(MX+RUN[k][0]*float(w_(max(r0,z)))+(-1 if j%2 else .9),GT+z,.9,.9)&q&(yy>r0+6),FOAM[2])
    for i in range(8): a=-.8+i*.23; p.on(ell(MX+a*R*.8,y-h*(.15+.55*((i*5)%7)/7)+.6*math.sin(T*.4+i),1.2,1.1)&m,FOAM[2] if i%2 else FOAM[0])
    for f,x,vx,vy,r,land,white in drops(OFF,R0):                 # drops fly in an arc and splash on the bar
        t=T-f
        if t<=0: continue
        c=FOAM[1] if white else SODA[1]; g=.42; fall=(-vy+math.sqrt(vy*vy+2*g*(land-(OY+GT+r0-4))))/g; px,py=MX+x+vx*min(t,fall),GT+r0-4+vy*t+.5*g*t*t
        if t<fall: v=vy+g*t; st=min(1.1,abs(v)*.2); n=ell(px,py,r*(1-.15*st),r*(1+.45*st)); p.put(n,c); p.on(ell(px-r*.3,py-r*.4,r*.4,r*.45),'FFFFFF')
        elif t<fall+5:
            z=t-fall; 
            for a in(-1,-.35,.4,1): p.put(ell(px+a*(1.5+z*1.5),land-OY-(2.6-abs(a))*z*.9+z*z*.38,.95,.95),c)
            p.put(ell(px,land-OY,1.5+z*.9,.9),SODA[2])
    if T>44:                                                # drops from the edge of the bar
        z=(T-44)%13; 
        if z<8 and left<34: p.put(ell(MX-24,315-OY+z*z*.35,1.5,2),SODA[1])
    return p.done()
