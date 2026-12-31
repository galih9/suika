"""The Midnight Pub on the game's own tiles, by day and at night: python3 preview.py OUT. Everything is the Lantern Shop's
preview; only the building is swapped."""
import sys,os
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
import pub; sys.path.insert(0,os.path.join(HERE,'..','lantern_shop'))
import importlib.util
sp=importlib.util.spec_from_file_location('lantern_preview',os.path.join(HERE,'..','lantern_shop','preview.py')); P=importlib.util.module_from_spec(sp); sp.loader.exec_module(P)
from PIL import Image
R=[P.shop(i) for i in range(3)]
if __name__=='__main__':
    T=dict(crypt=P.thing('decor_crypt',2),tomb=P.thing('decor_tombstone'),tree=P.thing('decor_dead_tree',1,wall=False),pumpkins=P.thing('decor_pumpkins'))
    B=[(R[2],4,1),(R[1],1,6),(R[0],6,7),(T['crypt'],0,1),(T['tree'],3,0),(T['tree'],0,9),(T['tomb'],0,4),(T['tomb'],1,4),(T['pumpkins'],8,4),(T['tomb'],8,1)]
    for dark in (False,True):
        n='at_night' if dark else 'by_day'
        P.save(P.island(11,7,[(R[0],1,4),(R[1],3,2),(R[2],7,1)],[],[],72,labels=[('Level 1',1.95,5.45),('Level 2',5,5),('Level 3',9.6,5.1)],dark=dark),'three_levels_'+n)
        P.save(P.island(10,10,B,[(0,(0,1,2,3),8.3,5.4,0),(2,(0,1,2,3),4.6,8.6,1)],[(0,8.2,3.2,8),(2,3.4,4.9,4)],96,True,dark=dark),'on_grave_land_'+n)
    for n in ('three_levels','on_grave_land'):
        a=[Image.open(f'{P.O}/{n}_{q}.png') for q in ('by_day','at_night')]; w,h=a[0].size; S=Image.new('RGB',(w*2+16,h),'white'); [S.paste(p,((w+16)*j,0)) for j,p in enumerate(a)]; S.save(f'{P.O}/{n}.png')
