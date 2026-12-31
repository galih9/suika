# The cats, rocks and everything else of the ski race, used by make_sheets.py. Drawn like the drinks of
# Juice Slide (tools/sip_art/drinks.py): smooth shapes lit from the upper left, reduced to the pixel grid.
import sys,math,os
sys.path.insert(0,os.path.join(os.path.dirname(__file__),'..','sip_art'))
import numpy as np
from PIL import Image
import drinks as D
from drinks import Pic,ramp,ell,poly,tube
def pic(w,h,line='33222E'):
    D.size(w,h);return Pic(line)
def put(p,m,c,line=None):
    p.edge(m,line);p.put(m,c)
CATS=[ # fur ramp, inner/muzzle, jacket, trousers, ski, hat kind+cols, eye
 dict(n='orange',fur=['B8602A','D98436','F2A24B','FFC47C'],muz='FFE3C2',jac=['2563A8','3C8BD8','6DB6F4'],ski=['A8262E','E2434A','FF8E86'],hat=('bob',['A8262E','E2434A','FF7C74'],'FFF6EA'),mark='stripe',md='C4702C'),
 dict(n='black',fur=['24222F','38364A','4C4A60','6E6C86'],muz='5C5A72',jac=['B4852A','F0B93A','FFE07A'],ski=['2E7F46','4CB862','9AE59A'],hat=('gog',['3A3A46','F06A3C','FFC46A'],None),mark='',eye='FFD34A'),
 dict(n='white',fur=['B9B4BE','DCD8DC','F3F0EE','FFFFFF'],muz='FFFFFF',jac=['B23A6A','EC5C92','FF9DC0'],ski=['2563A8','3C8BD8','8CCBFA'],hat=('muff',['B23A6A','F0709E','FFB0CC'],None),mark=''),
 dict(n='grey',fur=['5F6674','7D8594','9AA3B1','C0C8D2'],muz='E2E7EC',jac=['5E3A94','8A5CCB','B78FEE'],ski=['B4852A','F0B93A','FFE58A'],hat=('bob',['2F7A4A','46AA66','86D898'],'FFF6EA'),mark='stripe',md='666E7E'),
 dict(n='calico',fur=['BDB2AC','DED6CF','F6F1EA','FFFFFF'],muz='FFFFFF',jac=['2E7F46','4CB862','8FDF97'],ski=['5E3A94','9A68DC','CBA6F6'],hat=('band',['B4501A','F07A2C','FFB06A'],None),mark='calico'),
 dict(n='cream',fur=['B79468','DBBB8C','F2D9AE','FFF0D2'],muz='8A6450',jac=['A8262E','E2434A','FF8E86'],ski=['1F7F86','37B4B4','92E6DC'],hat=('gog',['3A3A46','46A8E8','B6E6FF'],None),mark='siam',md='7A5646'),
]
W,H=46,66;CX=23
def px(im,x,y,c):
    if 0<=x<im.width and 0<=y<im.height:im.putpixel((x,y),tuple(int(c[i:i+2],16) for i in(0,2,4))+(255,))
def cat(k,pose='run',f=0,lean=0):
    c=CATS[k];p=pic(W,H);X=D.XX;Y=D.YY;fur=c['fur'];jac=c['jac'];ski=c['ski']
    cheer=pose=='cheer';hit=pose=='hit';tuck=pose=='boost'
    b=(1 if f else 0)+(2 if tuck else 0);hx=CX+lean*2.2;bx=CX+lean*.8
    # skis, tips towards the viewer
    for s in(-1,1):
        x0=CX+s*5.6-lean*3.4;x1=CX+s*(6.4 if not hit else -4)+lean*7;y0,y1=30,57
        q0=x0+(x1-x0)*(Y-y0)/(y1-y0);m=(np.abs(X-q0)<=np.minimum(2.5,np.clip((61.5-Y)*.62,0,9)))&(Y>=y0)&(Y<=61.5);put(p,m,ramp(ski,.62-.22*(X-(x0+(x1-x0)*(Y-y0)/(y1-y0)))));p.on(m&(Y>54),ski[2])
        p.on(m&(np.abs(X-(x0+(x1-x0)*(Y-y0)/(y1-y0)))<.5)&(Y<51),ski[0],.45)
    # tail
    q=tube([(bx+6,35),(bx+13,34),(bx+15,28-b),(bx+13.5,24)],2.);put(p,q,ramp(fur if c['mark']!='siam' else ['5A3E34',c['md'],'9A7460'],.5))
    if c['mark']=='stripe':p.on(q&((Y*1.0)%5<1.6)&(Y<33),c['md'])
    # poles, trailing behind
    for s in(-1,1):
        if cheer: pts=[(bx+s*14.4,19),(bx+s*18.5,7)]
        elif tuck: pts=[(bx+s*10,33),(bx+s*16,13)]
        else: pts=[(bx+s*13.5,32+(1.5*s if f else -1.5*s)),(bx+s*18.4,15+(1.5*s if f else -1.5*s))]
        m=tube(pts,.62);p.put(m,'4A4658');x,y=pts[1];m=ell(x,y+2.4,1.9,1.);put(p,m,'E9EEF6')
    # legs and boots
    for s in(-1,1):
        m=tube([(bx+s*4,33),(CX+s*5.8+lean*.6,38.5)],3);put(p,m,ramp(['2A2F4C','3B4368','56608C'],.6-.12*(X-bx-s*4)))
        m=ell(CX+s*5.9+lean*.6,41.6,3.7,3);put(p,m,ramp(['4A4658','7A7890','B4B4C6'],.8-.2*(Y-39)))
    # jacket
    by=30+b*.5;m=ell(bx,by,9.2,8.2)&(Y<37.4);put(p,m,ramp(jac,.72-.36*(X-bx)/9-.3*(Y-by)/8))
    p.on(m&(np.abs(Y-32.4-.03*(X-bx)**2*-1)<1.05),'FFF6EA');p.on(m&(np.abs(X-bx)<.5),jac[0])
    # arms
    for s in(-1,1):
        if cheer:pts=[(bx+s*7.5,28),(bx+s*12.2,25),(bx+s*14.2,20)] # short arms: the paws come up beside the cheeks
        elif tuck:pts=[(bx+s*7.5,28),(bx+s*10.6,32),(bx+s*8,35)]
        elif hit:pts=[(bx+s*7.5,28),(bx+s*15,24)]
        else:pts=[(bx+s*7.5,28),(bx+s*11.6,29.5),(bx+s*13.2,32+(1.5*s if f else -1.5*s))]
        m=tube(pts,2.5);put(p,m,ramp(jac,.62-.25*s*(1 if s>0 else .4)));x,y=pts[-1];m=ell(x,y,2.8,2.6);put(p,m,ramp(ski,.7))
    # scarf and its loose end, blown back uphill
    sc=c['hat'][1];w=1.6 if f else -1.2
    m=tube([(hx-7,25+b),(hx-13.5,21+b+w),(hx-17.6,18+b-w)],1.9);put(p,m,ramp(sc,.6));p.on(m&(X<hx-17),sc[2])
    m=ell(hx,24.6+b,8.2,3.2);put(p,m,ramp(sc,.65-.05*(X-hx)))
    # head
    hy=15.6+b;ear=fur if c['mark']!='siam' else ['5A3E34',c['md'],'9A7460']
    for s in(-1,1):
        if hit:q=[(hx+s*5,hy-6),(hx+s*13.5,hy-5.5),(hx+s*9.5,hy)]
        else:q=[(hx+s*2.8,hy-7),(hx+s*9.2,hy-14.2),(hx+s*10.4,hy-1.5)]
        e=poly(q);cols=ear
        if c['mark']=='calico':cols=['B8602A','D98436','F2A24B','FFC47C'] if s<0 else ['24222F','38364A','4C4A60']
        put(p,e,ramp(cols,.55-.15*s));mx=sum(a for a,_ in q)/3;my=sum(a for _,a in q)/3
        p.on(poly([(mx+(a-mx)*.5,my+.8+(d-my)*.5) for a,d in q]),'FF9CB4')
    m=ell(hx,hy,11.2,9.3);u=(X-hx)/11.2;v=(Y-hy)/9.3;p.edge(m);p.put(m,ramp(fur,.62-.3*u-.38*v))
    if c['mark']=='stripe':
        for o in(-3.4,0,3.4):p.on(m&(np.abs(X-hx-o)<.75)&(Y<hy-(3.4 if o else 2.6)),c['md'])
        for s in(-1,1):
            for y in(1.4,4.0):p.on(m&(s*(X-hx)>8.6)&(np.abs(Y-hy-y)<.6),c['md'])
    if c['mark']=='calico':
        p.on(m&ell(hx-7,hy-5,6.2,5.6),ramp(['D98436','F2A24B','FFC47C'],.6-.3*v));p.on(m&ell(hx+7.5,hy-5.5,5.6,5.2),ramp(['38364A','4C4A60','6E6C86'],.5-.3*v))
    if c['mark']=='siam':p.on(m&ell(hx,hy+3.2,6.2,5.2),ramp(['7A5646','94705C','B08C74'],.6))
    else:p.on(m&(ell(hx-2.1,hy+4.6,3.3,2.7)|ell(hx+2.1,hy+4.6,3.3,2.7)),c['muz'])
    # headgear
    kind,hc,extra=c['hat']
    if kind=='bob':
        m=ell(hx,hy-4.6,8,7.4)&(Y<hy-4.6);put(p,m,ramp(hc,.6-.35*(X-hx)/8-.25*(Y-hy+8)/5));p.on(m&(np.abs((X-hx)%4-2)<.5),hc[0],.5)
        m=tube([(hx-6.6,hy-4.8),(hx-3,hy-5.6),(hx+3,hy-5.6),(hx+6.6,hy-4.8)],1.65);put(p,m,ramp(['CFC4C6','FFF6EA','FFFFFF'],.75-.05*(X-hx)))
        p.ball(hx,hy-12.4,2.9,['CFC4C6','F0E8E4','FFFFFF'],shine=False)
    if kind=='gog':
        p.on(ell(hx,hy,11.2,9.3)&(np.abs(Y-hy+4.9+.02*(X-hx)**2)<1.2),hc[0])
        m=(ell(hx-3.4,hy-5.6,4.4,3)|ell(hx+3.4,hy-5.6,4.4,3));put(p,m,'F4F6FA');i=(ell(hx-3.4,hy-5.6,3.4,2.1)|ell(hx+3.4,hy-5.6,3.4,2.1));p.put(i,ramp(hc,.5-.12*(X-hx)-.2*(Y-hy+5.6)));p.on(ell(hx-4.6,hy-6.3,1.2,.6),'FFFFFF')
    if kind=='muff':
        m=ell(hx,hy-1,11,10.6)&~ell(hx,hy-.2,10.4,9.5)&(Y<hy-3);put(p,m,hc[1])
        for s in(-1,1):p.ball(hx+s*11,hy-.4,3.2,hc,ry=3.7,shine=False)
    if kind=='band':
        m=ell(hx,hy,11.4,9.5)&(np.abs(Y-hy+5.2-.03*(X-hx)**2)<1.7);put(p,m,ramp(hc,.6-.05*(X-hx)));p.on(m&(np.abs((X-hx)%5-2.5)<.7),'FFF6EA')
    im=p.done();x=int(round(hx));y=int(round(hy))
    # the face, pixel by pixel
    dark='2A1C28'
    if hit:
        for s in(-5,4):
            for a in range(4):
                for d in range(4):px(im,x+s-1+a,y-1+d,'FFFFFF')
            for a in range(3):
                pass
            px(im,x+s,y,dark);px(im,x+s+1,y,dark);px(im,x+s,y+1,dark);px(im,x+s+1,y+1,dark)
        for a in(-1,0):
            for d in(5,6,7):px(im,x+a,y+d,'8E2340')
    elif cheer or tuck:
        for s in(-5,3):
            px(im,x+s-1,y+1,dark if c['n']!='black' else c['eye'])
            for a in(0,1):px(im,x+s+a,y,dark if c['n']!='black' else c['eye'])
            px(im,x+s+2,y+1,dark if c['n']!='black' else c['eye'])
        px(im,x-1,y+3,'F0708E');px(im,x,y+3,'F0708E')
        for a,d in((-2,5),(1,5),(-1,5),(0,5),(-1,6),(0,6)):px(im,x+a,y+d,'8E2340' if d==5 else 'FF8CA0')
    else:
        e=c.get('eye')
        for s in(-5,3):
            for a in(0,1):
                for d in range(3):px(im,x+s+a,y-1+d+1,e if e else dark)
            if e:
                px(im,x+s+(1 if s<0 else 0),y+1,dark);px(im,x+s+(1 if s<0 else 0),y,dark);px(im,x+s+(1 if s<0 else 0),y+2,dark)
            else:px(im,x+s,y,'FFFFFF')
        px(im,x-1,y+3,'F0708E');px(im,x,y+3,'F0708E');l=dark if c['n'] not in('black','cream') else '1A141C'
        for a,d in((-2,5),(-1,6),(0,6),(1,5)):px(im,x+a,y+d,l)
    if not hit:
        for s in(-8,6):px(im,x+s,y+4,'FF9CB4');px(im,x+s+1,y+4,'FF9CB4')
    return im
def snowcap(p,m,f,cols=('BFD8F2','E4F1FD','FFFFFF')):
    s=m&(D.YY<f);p.on(D.grow(s,.7)&~s,'8FA6C8',.8);p.on(s,ramp(cols,.9-.045*(D.XX-D.W/2)-.04*(D.YY-6)))
def drift(im,m,v):
    q=Pic('BCD3EC');q.put(m,ramp(['C6DCF4','E8F3FE','FFFFFF'],v));im.alpha_composite(q.done());return im
def rock(k):
    p=pic(36,32,'2E2A40');X=D.XX;Y=D.YY
    def r(pts,facets,cap):
        m=poly(pts);put(p,m,'8A8499')
        for q,c in facets:p.on(poly(q)&m,c)
        snowcap(p,m,cap)
    if k==0:
        r([(3,27),(5,15),(11,7),(20,4),(28,9),(33,19),(33,27),(26,30),(9,30)],[([(3,27),(5,15),(11,7),(20,4),(18,14),(14,30),(9,30)],'A9A4B6'),([(20,4),(28,9),(33,19),(33,27),(26,30),(24,19),(18,14)],'6C667E'),([(14,30),(18,14),(24,19),(26,30)],'8A8499'),([(24,19),(33,19),(33,27),(26,30)],'575069')],10+1.6*np.sin(X*.75)+.12*(X-16))
        p.on(tube([(9,20),(12,24),(11,27)],.45),'7C768E')
    if k==1:
        r([(17,28),(18,12),(23,3),(29,5),(33,14),(34,27),(28,30)],[([(17,28),(18,12),(23,3),(25,14),(23,30)],'A9A4B6'),([(25,14),(29,5),(33,14),(34,27),(28,30)],'615B74')],9+1.4*np.sin(X*.9))
        r([(2,27),(4,18),(10,13),(17,15),(21,23),(20,29),(8,30)],[([(2,27),(4,18),(10,13),(11,21),(8,30)],'B2ADBE'),([(11,21),(17,15),(21,23),(20,29),(12,30)],'716B83')],17.5+1.2*np.sin(X*.9))
    if k==2:
        r([(2,26),(6,17),(14,11),(24,11),(32,17),(34,26),(27,30),(8,30)],[([(2,26),(6,17),(14,11),(13,20),(9,30),(8,30)],'A9A4B6'),([(24,11),(32,17),(34,26),(27,30),(24,20)],'5F5971')],16.5+1.5*np.sin(X*.65))
        for x0,y0,x1,y1 in((22,12,20,3),(21,8,25,4),(20.6,7,17,4)):m=tube([(x0,y0),(x1,y1)],.7);put(p,m,'8F5A38')
    # drift at the foot
    m=ell(18,31,17,3.2)&(Y>28.4+.8*np.sin(X*.8));return drift(p.done(),m,np.clip(.8-.2*(Y-28),0,1))
def log():
    p=pic(70,26,'3A2130');X=D.XX;Y=D.YY;m=tube([(9,15),(61,15)],7);put(p,m,ramp(['5E3420','85502E','A96F40','CB9560'],.85-.055*(Y-7)))
    for y,a,b in((13,20,34),(17,16,29),(18.5,38,55),(14.5,44,54)):p.on(tube([(a,y),(b,y+.5)],.42),'6B3D24')
    for x in(26,49):
        n=tube([(x,20),(x+2.5,23)],1.6);put(p,n,'85502E')
    m=ell(9,15,4.8,7);put(p,m,'E9C48E');
    for r,c in((.72,'C08E58'),(.52,'E9C48E'),(.3,'C08E58')):p.on(ell(9,15,4.8*r,7*r),c)
    t=tube([(11,14.8),(61,14.8)],7.1);snowcap(p,t,11.3+1.4*np.sin(X*.42)+.7*np.sin(X*.9))
    m=(Y>21.6+.8*np.sin(X*.6))&ell(35,22.5,33,3.4);return drift(p.done(),m,.75-.2*(Y-22))
def ice():
    p=pic(34,46,'6FB4E0');X=D.XX;Y=D.YY;a=np.arctan2(Y-23,X-17);d=np.hypot((X-17)/15,(Y-23)/21)
    m=d<=.93+.05*np.sin(a*3+1)+.04*np.sin(a*5);p.put(m,ramp(['7CC8F0','9ADCF9','BDEBFF'],.75-.4*(X-17)/15-.4*(Y-23)/21))
    for q in([(9,14),(16,8)],[(8,20),(21,9)],[(16,36),(26,27)],[(20,37),(26,31.5)]):p.on(tube(q,.7),'FFFFFF',.9)
    p.on(tube([(12,28),(17,25),(20,28),(25,20)],.4),'6FB4E0',.8);return p.done()
def ball(f=0):
    p=pic(34,34,'5E86B8');p.ball(17,17,14.5,['A8C8EA','CFE3F7','EDF6FF','FFFFFF'],shine=False);X=D.XX;Y=D.YY
    for i in range(7):
        a=i*2.4;x=17+9*math.cos(a);y=5+((i*5+f*8)%24);p.on(ell(x,y,1.9,1.1)&ell(17,17,13,13),'A8C8EA')
    for x,y in((10,12+f*4),(22,20-f*3)):p.on(tube([(x,y),(x+3,y+2)],.6),'8F5A38')
    return p.done()
def bolt(f=0):
    p=pic(28,30,'7A3A10');X=D.XX;Y=D.YY;m=ell(14,15,11.6,11.6);p.put(m,ramp(['E0701A','F99A22','FFC23A'],.75-.3*(X-14)/11-.4*(Y-15)/11))
    p.on(m&~ell(14,15,9.6,9.6),ramp(['FFB52E','FFE27A','FFF7CC'],.8-.4*(Y-15)/11));b=poly([(16.6,6.2),(8.6,16.6),(13.2,16.6),(11.2,24),(19.8,13.4),(15,13.4)]);p.edge(b,'A8420E');p.on(b,'FFFFFF')
    p.on(m&(np.abs((X+Y)-(12 if f==0 else 38))<1.6)&~b,'FFFFFF',.55);return p.done()
def flag(col,flip=0,f=0):
    p=pic(18,26);X=D.XX;Y=D.YY;m=tube([(4,3),(4,23)],.95);put(p,m,ramp(['B48A5A','E8CFA4','FFF4DC'],.7-.3*(X-4)))
    c={'r':['A8262E','E2434A','FF7C74'],'b':['2563A8','3C8BD8','78BEF6']}[col];w=1.0 if f else -.6
    m=poly([(5,3.6),(10,4.6+w),(15.6,7.2-w),(10,9.6+w),(5,11.4)]);put(p,m,ramp(c,.8-.09*(Y-3)));p.put(ell(4,24,3.6,1.6),'FFFFFF')
    im=p.done();return im.transpose(0) if flip else im
def snowman():
    p=pic(28,38,'4A6490');s=['BCD4EE','DDEBFA','F6FBFF','FFFFFF']
    p.ball(14,27.5,10,s,ry=8.6,shine=False)
    for a in(-1,1):m=poly([(14+a*2.5,8),(14+a*7.5,2.5),(14+a*8,10)]);put(p,m,s[2])
    p.ball(14,12.5,8.4,s,ry=7.6,shine=False);m=tube([(7.6,19),(14,20.6),(20.4,19)],1.7);put(p,m,ramp(['2E7F46','4CB862','8FDF97'],.6));m=tube([(18,20.5),(19,26)],1.7);put(p,m,'4CB862')
    for x in(10.5,17.5):p.put(ell(x,11.6,1.1,1.4),'2A1C28')
    m=poly([(13,13.6),(15.4,13.6),(14.4,16.6)]);p.put(m,'F07A2C')
    for y in(25,29):p.put(ell(14,y,.9,.9),'3B4368')
    return p.done()
def fan(k,f):
    """a spectator, seen from the front, waving"""
    c=CATS[k];p=pic(26,30);X=D.XX;Y=D.YY;fur=c['fur'];co=c['jac'];y=1 if f else 0
    m=ell(13,25,7.4,7)&(Y<29);put(p,m,ramp(co,.65-.05*(X-13)))
    for s in(-1,1):
        up=(s>0)==bool(f);q=[(13+s*6,22),(13+s*(9.6),16 if up else 24)];m=tube(q,1.9);put(p,m,ramp(co,.6));e=q[1];m=ell(e[0],e[1],2.1,2.1);put(p,m,fur[2])
        e=poly([(13+s*2.4,8+y),(13+s*7,2.5+y),(13+s*8,11+y)]);put(p,e,fur[2]);p.on(poly([(13+s*4,8+y),(13+s*6.6,4.8+y),(13+s*7,9+y)]),'FF9CB4')
    m=ell(13,13+y,8.4,7);put(p,m,ramp(fur,.65-.3*(X-13)/8-.4*(Y-13)/7));m=ell(13,19.6+y,6,1.9);put(p,m,ramp(c['hat'][1],.6))
    if k!=2:m=ell(13,9.4+y,6.2,5.4)&(Y<9.6+y);put(p,m,ramp(c['ski'],.6-.06*(X-13)));p.ball(13,3.6+y,1.7,['CFC4C6','FFFFFF'],shine=False)
    im=p.done()
    d=c.get('eye','2A1C28')
    for x in(9,10,15,16):px(im,x,13+y,d);px(im,x,14+y,d)
    px(im,12,15+y,'F0708E');px(im,13,15+y,'F0708E')
    for x in(12,13):px(im,x,17+y,'8E2340')
    return im
def head(k):
    im=cat(k);return im.crop((9,0,37,26))
