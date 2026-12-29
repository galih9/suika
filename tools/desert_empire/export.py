"""Draws the Desert Cat Empire for the game: python3 tools/desert_empire/export.py [stages, like 1 or 123456]
  assets/merge/empire_1..6.png, empire_1..6_depth.png   the five building phases and the open empire, with their depth
  assets/merge/night/empire_6.png                       what shines in the dark
It also prints the workers' posts for MergeGrand.BUILDINGS. The pictures hold no land, only the 25x25 footprint.
(phases.py and film.py by themselves draw previews with land and cats on it.)"""
import sys
import big, town, film, phases
from phases import *
OUT = big.A
TOP, LEFT, HIGH = 146, CX - 400, 494          # The part of the scene that is the building's picture.
REACH = 205.                                  # u + v goes from -REACH to REACH in a depth picture (see grand_depth.gdshader).
LAMPS = [(-2,97.5),(38,97.5),(-46,97.5),(97.5,62),(97.5,22),(97.5,-32),(97.5,-72),(-92,97.5),(80,97.5)]
# u, v, height, how far it shines
LIGHTS = [(u,v,24,36) for u,v in LAMPS]+[(-80.5,86,12,26),(-59,78,14,44),(-37,86,12,26),(-22,86,12,26),(51,87,12,26),(86,36,12,26),(86,6.5,12,26),(88,-44,14,34),
    (.5,87,20,34),(35.5,87,20,34),(-53,-4,14,34),(-70,64,12,26),(31,-37,12,26),(73,-18,2,46),(70,69,2,40),(17,62,70,74),(17,20,44,60),(-53,-53,166,44),(-70,31,98,30),(31,-70,98,30),(-28,30,20,44),(74,-44,96,34),(73.5,-91,86,26)]
def plate(sc, dirt=True):
    u,v,_=sc.o; m=(abs(u)<100)&(abs(v)<100); sc.a[m]=True; sc.t[m]=0
for mod in (big,town,film,phases): mod.desert=plate
def cut(a): return a[TOP:TOP+HIGH,LEFT:LEFT+800]
def save(sc,n):
    ob=sc.a.copy(); assert not ob[:TOP].any() and not ob[TOP+HIGH:].any(), 'it sticks out'
    Image.fromarray(np.dstack([cut(sc.rgb).clip(0,255),cut(sc.a)*255.]).astype('uint8')).save(f'{OUT}empire_{n}.png',optimize=True)
    s=(sc.yy+.5-CY)+2*sc.t; d=np.where(sc.a,np.floor((s+REACH)/(2*REACH)*255),0).clip(0,255)      # (never nearer than it is)
    Image.fromarray(cut(d).astype('uint8')).save(f'{OUT}empire_{n}_depth.png',optimize=True)
def night(sc):
    im=np.zeros((H,W,4)); rgb=sc.rgb; light_=np.zeros((H,W))
    for u,v,z,r in LIGHTS:
        x,y=scr(u,v,z+3); light_=np.maximum(light_,1-np.hypot(sc.xx+.5-x,(sc.yy+.5-y)*1.3)/r)
    st=light_*5+np.where((sc.xx+sc.yy)%2==0,.25,-.25); al=np.clip(np.round(st)/5,0,.8)*sc.a
    im[...,0]=np.minimum(rgb[...,0]*1.12+8,255); im[...,1]=np.minimum(rgb[...,1]*1.02,255); im[...,2]=rgb[...,2]*.82; im[...,3]=al*255
    def like(c,tol=7):
        c=C(c) if isinstance(c,str) else np.asarray(c,float); return sc.a&((np.abs(rgb-c).max(-1)<tol)|(np.abs(rgb-c*[.80,.72,.80]).max(-1)<tol))
    for c,g in ((PANE[0],'#FFF0A8'),(PANE[1],'#FFD060'),(DARK,'#E89038'),(DARK2,'#F7B04A'),('#FFE98A','#FFFBE0')): m=like(c); im[m]=[*C(g),255]
    for c in ('#58C8EE','#3FAEDD','#46B4E4','#5CC6F0'): m=like(c)&(al<.6); im[m,:3]=rgb[m]; im[m,3]=100
    # the great cat's turquoise eyes keep their colour in the dark
    x,y=scr(17,45,95); m=like(TEAL[1],3)&(np.abs(sc.xx-x)<60)&(np.abs(sc.yy-y)<50)&sc.a; im[m]=np.concatenate([np.tile(C('#6FF5E4'),(m.sum(),1)),np.full((m.sum(),1),255.)],1)
    Image.fromarray(cut(im).clip(0,255).astype('uint8')).save(f'{OUT}night/empire_6.png',optimize=True)
def posts(sc,W_):
    out=[]
    for i,w in enumerate(W_):
        k,u,v=w[:3]; z=w[4] if len(w)>4 else top(sc,u,v,w[3] if len(w)>3 else 160); left=i%2==1
        if 8<=k<12: out.append('[8, %s, %s, %.1f, %s, %s]'%(float(u),float(v),z,'false','true' if (u>56 and v<-56) or v>84 else 'false')); continue
        k={12:0,13:2}.get(k,k//2*2); out.append('[%d, %s, %s, %.1f, %s]'%(k,float(u),float(v),z,'true' if left else 'false'))
    assert len(out)==20; return out
if __name__=='__main__':
    for n in map(int,sys.argv[1] if len(sys.argv)>1 else '123456'):
        if n<6:
            sc,w=phase(n); save(sc,n); print(n,'\n\t'+',\n\t'.join(', '.join(posts(sc,w)[i:i+4]) for i in range(0,20,4))+',')
        else:
            big.STAGE=6; sc=Scene(); build(sc); save(sc,6); night(sc); print('nap',film.napz(sc.t,17,-6),[(int(scr(u,v,z)[0]-LEFT),int(scr(u,v,z)[1]-TOP),r) for u,v,z,r in LIGHTS])
