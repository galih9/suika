"""Draws the Ancient Castle for the game: python3 tools/ancient_castle/export.py [parts, like 1 or 123h]
  assets/merge/castle_1..3.png, castle_1..3_depth.png   the two building phases and the open castle, with their depth
  assets/merge/night/castle_3.png                       (3) what shines in the dark
  assets/merge/castle_flames.png, castle_portal.png     (3) the blue fire in four sizes, what swirls in the portal
  assets/merge/castle_motes.png                         (3) and the small lights that drift out of it
  assets/merge/cat_helmets.png                          (h) the guards: each helmet on cats, cat_actions and cat_fun
It also prints the workers' posts for MergeGrand.BUILDINGS, the flames and the portal for MergeCastle and the lights for
MergeNight. The pictures hold no land, only the 20x20 footprint. (film.py and stages.py draw previews with land and cats.)"""
import sys
import castle, film, stages
from castle import *
from helmets import wear
OUT=big.A; TOP,LEFT=44,CX-320; HIGH=CY+160-TOP; REACH=165.     # u + v goes from -REACH to REACH in a depth picture
SIZES=(.62,1.,1.3,1.8); FRAMES=12; CELL=(21,34); TURNS=18
def plate(sc):
    u,v,_=sc.o; m=(abs(u)<80)&(abs(v)<80); sc.a[m]=True; sc.t[m]=0
castle.land=stages.land=plate
def cut(a): return a[TOP:TOP+HIGH,LEFT:LEFT+640]
def save(sc,n):
    ys,xs=np.nonzero(sc.a); assert ys.min()>=TOP and ys.max()<TOP+HIGH and xs.min()>=LEFT and xs.max()<LEFT+640,(ys.min(),ys.max(),xs.min(),xs.max())
    Image.fromarray(np.dstack([cut(sc.rgb).clip(0,255),cut(sc.a)*255.]).astype('uint8')).save(f'{OUT}castle_{n}.png',optimize=True)
    s=(sc.yy+.5-CY)+2*sc.t; d=np.where(sc.a,np.floor((s+REACH)/(2*REACH)*255),0).clip(0,255)
    Image.fromarray(cut(d).astype('uint8')).save(f'{OUT}castle_{n}_depth.png',optimize=True)
def posts(sc,W_,pick_):
    out=[]
    for i,j in enumerate(pick_):
        k,u,v,*z=W_[j]; z=z[0] if z else stages.hm.top(sc,u,v)
        if 8<=k<12: out.append('[8, %s, %s, %.1f, false, true]'%(float(u),float(v),z)); continue
        k={12:0,13:2}.get(k,k//2*2); out.append('[%d, %s, %s, %.1f, %s]'%(k,float(u),float(v),z,'true' if i%2 else 'false'))
    assert len(out)==12; print('\t'+',\n\t'.join(', '.join(out[i:i+4]) for i in range(0,12,4))+',')
CREW={1:(0,1,2,3,5,6,8,10,12,13,15,16),2:(0,1,3,4,5,7,9,11,14,17,19,20)}   # which of the workers in stages.py
def finished():
    castle.DAY=True; d=Scene(); build(d); fl=list(FLAMES); save(d,3)
    # fire and portal
    row=lambda s:min(range(4),key=lambda i:abs(SIZES[i]-s)); im=Image.new('RGBA',(CELL[0]*FRAMES,CELL[1]*4))
    for r,s in enumerate(SIZES):
        w,h=max(int(round(3.6*s)),2),int(round(15*s))
        for i in range(FRAMES): f=film.flame(w,h,i/FRAMES*film.T,r,(1,2,1)); im.paste(f,(i*CELL[0]+10-w-3,(r+1)*CELL[1]-f.height))
    im.save(OUT+'castle_flames.png',optimize=True)
    print('FLAMES',', '.join('[Vector3(%.1f, %.1f, %.1f), %d]'%(u,v,z,row(s)) for u,v,z,s in fl))
    im=Image.new('RGBA',(6,3)); f=lambda c:tuple(int(x) for x in c)+(255,); im.putpixel((1,1),f(CY_[1])); im.putpixel((4,1),f(CY_[0])); [im.putpixel((4+a,1+b),f(CY_[2])) for a,b in ((1,0),(-1,0),(0,1),(0,-1))]; im.save(OUT+'castle_motes.png')
    m,X,Y,r=film.discmap(d); ys,xs=np.nonzero(m); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1; im=np.zeros((y1-y0,(x1-x0)*TURNS,4)); q=m[y0:y1,x0:x1]
    for i in range(TURNS): c=film.swirl(X,Y,r,i/TURNS*film.T,(1,1))[y0:y1,x0:x1]; im[:,i*(x1-x0):(i+1)*(x1-x0)]=np.dstack([c,q*255.])*q[...,None]
    Image.fromarray(im.astype('uint8')).save(OUT+'castle_portal.png',optimize=True); print('portal',(x1-x0,y1-y0),'at',(int(x0-CX),int(y0-CY)))
    # the night: pools of blue and of warm light on the stones, and all that shines by itself
    castle.DAY=False; n=Scene(); build(n); castle.DAY=True; sh=Scene.shadows; Scene.shadows=lambda s:None; p=Scene(); build(p); Scene.shadows=sh
    em=np.abs(n.rgb-p.rgb).sum(-1)>12; mg=np.zeros((H,W),bool)
    for c in CY_[1:]: mg|=np.abs(n.rgb-c).sum(-1)<1.5
    em=(em&((n.rgb[...,0]>n.rgb[...,2])|(n.rgb[...,2]>150)))|(mg&(n.t!=0)); B,A=film.pools(fl); st=lambda G:np.floor(G*6+film.DIT)/6
    b,a=st(B),st(A); c=d.rgb; blue=c*[.55,1.02,1.22]; warm=c*[1.14,.97,.72]; im=np.zeros((H,W,4)); im[...,:3]=np.where((b>=a)[...,None],blue,warm); im[...,3]=np.clip(np.maximum(b,a),0,.8)*255*d.a
    im[em]=np.concatenate([n.rgb[em],np.full((em.sum(),1),255.)],1); Image.fromarray(cut(im).clip(0,255).astype('uint8')).save(f'{OUT}night/castle_3.png',optimize=True)
    u,v,z,r=PORTAL; H_=[(*scr(u,v,z+6*s),int(9+8*s)) for u,v,z,s in fl]+[(*scr(u,v,z+r),24)]; print('halos',[[int(x-LEFT),int(y-TOP),q] for x,y,q in H_])
def helmets():
    im=Image.new('RGBA',(336,130*9))
    for k in range(3):
        for j,n in enumerate(('cats','cat_actions','cat_fun')):
            s=film.S[n]; assert s.size==(336,100)
            for r in range(5):
                for c in range(14): im.paste(wear(s.crop((c*24,r*20,c*24+24,r*20+20)),k,n=='cats' and 4<=c<8),(c*24,((k*3+j)*5+r)*26))
    im.save(OUT+'cat_helmets.png',optimize=True)
if __name__=='__main__':
    for n in (sys.argv[1] if len(sys.argv)>1 else '123h'):
        if n=='h': helmets()
        elif n=='3': finished()
        else: sc,w=stages.stage(int(n)); save(sc,n); print(n); posts(sc,w,CREW[int(n)])
