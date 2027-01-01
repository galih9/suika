"""python3 tools/pour_art/make_sheets.py : every picture of Purrfect Pour (scenes/manor/pour_game.gd), from pour.py, sculpt.py and spill.py.
pour_cats.png    148x176  a column for each mood (sculpt.MOOD), a row for each cat (sculpt.CATS)
pour_hands.png   148x176  the pointing hands, a column for each cat; row 16 goes on the line
pour_faces.png   240x286  the faces after a perfect pour, a column for each cat
pour_tap.png      48x40   the tap; its spout ends at (14, 34)
pour_glass.png    64x106  0 empty, 1 full of soda, 2 full of foam; the game puts rows of them together. A row for each glass (pour.SHAPES)
pour_edges.png    64x6    a row for each level (12 and down): the bubbly top of the foam, where foam meets soda, the cat's line; three columns for each glass
pour_foam_<glass>.png 132x170 the overflow in front of the glass, 10 in a row, 20 a second
pour_puddle.png  132x66   the same behind the glass, on the bar
pour_wall.png    240x320, pour_bar.png 240x66, pour_dispenser.png 40x64 (the upper 40 rows repeat up to the top of the screen)
pour_drinks.png   24x24   the drinks' icons on the dispenser, one for each tap
pour_menu.png    140x56   the picture in Quick Play"""
import pour as P
from pour import *
from sculpt import Cat,pose,CATS,MOOD,CW,CH,hand
import spill as SP
from multiprocessing import Pool
OUT=REPO+'assets/manor/'; WHO=list(CATS); SPILL=80; OFF=22; FIRST=12
def one(a):
    k,i,j=a
    if k=='cat': return Cat(WHO[i],pose(MOOD_[j])).draw()[0]
    if k=='hand': return hand(WHO[i])
    if k=='face': return Cat(WHO[i],pose('bliss')).draw(1.62)[0].crop((0,0,240,286))
    if k=='foam': return SP.foam(i+1,OFF,KINDS[j])
    if k=='puddle': q=SP.puddle(i+1,OFF); return q.crop((0,104,132,170)) if q else Image.new('RGBA',(132,66))
MOOD_=list(MOOD); KINDS=list(SHAPES)
def sheet(name,pics,cols):
    w,h=pics[0].size; s=Image.new('RGBA',(w*cols,h*-(-len(pics)//cols)))
    for i,p in enumerate(pics): s.paste(p,(i%cols*w,i//cols*h))
    s.save(OUT+name+'.png',optimize=True); return s
def strips():
    """What changes in the glass around a level, as small strips."""
    S=np.zeros((6*83,64*3*len(KINDS),4),np.uint8)
    for n,kind in enumerate(KINDS): strip(S[:,n*192:n*192+192],kind,SHAPES[kind][0][0][0])
    Image.fromarray(S).save(OUT+'pour_edges.png',optimize=True)
def strip(S,kind,rim):
    base=np.array(glass(94,0,None,kind)); full=np.array(glass(rim+4,0,None,kind)); froth=np.array(glass(94,90-rim,None,kind))
    for r in range(rim+4,95):
        y=(r-FIRST)*6
        def put(col,new,old,a): d=(new!=old).any(-1); t=np.where(d[...,None],new,0)[max(a,0):a+6]; S[y:y+len(t),col*64:col*64+64]=t
        top=np.array(glass(94,94-r,None,kind)); was=base.copy(); was[r:]=froth[r:]; put(0,top,was,r-3)
        if r>rim+12: mid=np.array(glass(r,8,None,kind)); was=froth.copy(); was[r:]=full[r:]; was[:r-4]=mid[:r-4]; put(1,mid,was,r-2)
        put(2,np.array(glass(94,0,r,kind)),base,r-3)
if __name__=='__main__':
    jobs=[('cat',i,j) for i in range(4) for j in range(8)]+[('hand',i,0) for i in range(4)]+[('face',i,0) for i in range(4)]+[('foam',i,j) for j in range(len(KINDS)) for i in range(SPILL)]+[('puddle',i,0) for i in range(SPILL)]
    with Pool(4) as p: got=dict(zip(jobs,p.map(one,jobs,chunksize=2)))
    of=lambda k:[got[j] for j in jobs if j[0]==k]
    cats=of('cat'); sheet('pour_cats',cats,8); sheet('pour_hands',of('hand'),4); sheet('pour_faces',of('face'),4); [sheet('pour_foam_'+k,of('foam')[n*SPILL:n*SPILL+SPILL],10) for n,k in enumerate(KINDS)]; sheet('pour_puddle',of('puddle'),10)
    sheet('pour_glass',[glass(*a,None,k) for k in KINDS for r in(SHAPES[k][0][0][0],) for a in((94,0),(r+4,0),(94,90-r))],3); strips()
    yy,xx=np.mgrid[0:320,-30:210]; k=np.clip(1-np.hypot((xx-84)/118,(yy-168)/132),0,1)*2.3; bay=(xx%2*.5+(yy%2)*.75)%1; i=np.clip(np.floor(k+bay*.55-.2),0,2).astype(int)
    Image.fromarray(np.array([rgb(c) for c in WALL])[i].astype('uint8')).save(OUT+'pour_wall.png',optimize=True)
    panel().save(OUT+'pour_dispenser.png',optimize=True); tap().save(OUT+'pour_tap.png',optimize=True); sheet('pour_drinks',[icon(k) for k in DRINKS],len(DRINKS)); P.W=240; b=bar(); P.W=180; b.save(OUT+'pour_bar.png',optimize=True)
    # Quick Play shows the middle 56 columns.
    m=Image.open(OUT+'pour_wall.png').convert('RGBA').crop((40,120,180,176)); c=Cat('gus',pose('happy')).draw(.4)[0]; c=c.crop(c.getbbox()); m.alpha_composite(c,(39,56-min(56,c.height-4)),(0,0,c.width,min(56,c.height-4)))
    g=Image.new('RGBA',(64,106)); g.alpha_composite(glass(34,10,30)); g=g.crop(g.getbbox()); g=g.resize((round(g.width*.42),round(g.height*.42)),Image.NEAREST); m.alpha_composite(g,(97-g.width,56-g.height)); m.save(OUT+'pour_menu.png')
