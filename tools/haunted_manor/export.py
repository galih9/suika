"""Draws the Haunted Cat Manor for the game: python3 tools/haunted_manor/export.py [stages, like 1 or 123456g]
  assets/merge/manor_1..6.png, manor_1..6_depth.png     the five building phases and the open manor, with their depth
  assets/merge/night/manor_6.png                        what shines in the dark
  assets/merge/manor_ghosts.png, manor_bats.png         (g) the ghost cats and bats of the night
It also prints the workers' posts for MergeGrand.BUILDINGS and the lights for MergeNight. The pictures hold no land, only
the 20x20 footprint. (phases.py and film.py by themselves draw previews with land and cats.)"""
import sys
import manor, film, phases
from phases import *
W,H,CX,CY=iso.W,iso.H,iso.CX,iso.CY
OUT=big.A; TOP,LEFT,HIGH=70,CX-320,380; REACH=165.      # u + v goes from -REACH to REACH in a depth picture
def plate(sc):
    u,v,_=sc.o; m=(abs(u)<80)&(abs(v)<80); sc.a[m]=True; sc.t[m]=0
manor.land=phases.land=plate
def cut(a): return a[TOP:TOP+HIGH,LEFT:LEFT+640]
def save(sc,n):
    ob=sc.a; ys,xs=np.nonzero(ob); assert ys.min()>=TOP and ys.max()<TOP+HIGH and xs.min()>=LEFT and xs.max()<LEFT+640,(ys.min(),ys.max(),xs.min(),xs.max())
    Image.fromarray(np.dstack([cut(sc.rgb).clip(0,255),cut(sc.a)*255.]).astype('uint8')).save(f'{OUT}manor_{n}.png',optimize=True)
    s=(sc.yy+.5-CY)+2*sc.t; d=np.where(sc.a,np.floor((s+REACH)/(2*REACH)*255),0).clip(0,255)
    Image.fromarray(cut(d).astype('uint8')).save(f'{OUT}manor_{n}_depth.png',optimize=True)
def night(day):
    E_=52
    manor.DAY=False; n=Scene(); build(n); halos=[(x,y,12) for x,y,_ in BULBS[::4]]+[(*scr(-8,-26,E_+52),15),(*scr(-.5,-33.5,E_+52),13),(*scr(-18,1.5,3),12),(*scr(3,2,3),12),(*scr(-42,1,20),16),(*scr(33,-1,18),16)]+[(*scr(u,v,27),15) for u,v in LAMPS]
    manor.DAY=True; sh=Scene.shadows; Scene.shadows=lambda s:None; p=Scene(); build(p); Scene.shadows=sh
    em=(np.abs(n.rgb-p.rgb).sum(-1)>12)&(n.rgb[...,0]>n.rgb[...,2]+20)&(n.rgb[...,0]>200)
    G=np.zeros((H,W))
    for x,y,r,k in film.lights(): G=np.maximum(G,k*np.clip(1-np.hypot(n.xx-x,(n.yy-y)*1.45)/r,0,1)**.8)
    st=np.floor(G*6+np.tile(film.BAY,(H//4+1,W//4+1))[:H,:W])/6; al=np.clip(st,0,.8)*day.a; im=np.zeros((H,W,4)); c=day.rgb
    im[...,0]=np.minimum(c[...,0]*1.12+6,255); im[...,1]=c[...,1]*.97; im[...,2]=c[...,2]*.74; im[...,3]=al*255; im[em]=np.concatenate([n.rgb[em],np.full((em.sum(),1),255.)],1)
    Image.fromarray(cut(im).clip(0,255).astype('uint8')).save(f'{OUT}night/manor_6.png',optimize=True)
    print('halos',[[int(x-LEFT),int(y-TOP),r] for x,y,r in halos if True])
def posts(sc,W_):
    out=[]
    for i,(k,u,v,z) in enumerate(standing(sc,W_)):
        if 8<=k<12: out.append('[8, %s, %s, %.1f, false, true]'%(float(u),float(v),z)); continue
        k={12:0,13:2}.get(k,k//2*2); out.append('[%d, %s, %s, %.1f, %s]'%(k,float(u),float(v),z,'true' if i%2 else 'false'))
    assert len(out)==12; return out
def ghosts():
    im=Image.new('RGBA',(28*4,28*4))
    for r,col in enumerate((3,4,5,7)):
        for c in range(4): im.paste(film.ghost(2,col,False,c*math.pi/2),(c*28,r*28))
    im.save(OUT+'manor_ghosts.png'); im=Image.new('RGBA',(26,6)); im.paste(film.bat(0),(0,0)); im.paste(film.bat(1),(13,0)); im.save(OUT+'manor_bats.png')
if __name__=='__main__':
    for n in (sys.argv[1] if len(sys.argv)>1 else '123456g'):
        if n=='g': ghosts()
        elif n=='6': sc=Scene(); build(sc); save(sc,6); night(sc)
        else: sc,w=phase(int(n)); save(sc,n); p=posts(sc,w); print(n+'\n\t'+',\n\t'.join(', '.join(p[i:i+4]) for i in range(0,12,4))+',')
