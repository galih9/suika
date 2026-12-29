# Draws the sheets of Patch the Ice (scenes/ski/ice_holes_game.gd). Run: python3 make_sheets.py [only this one]
#   ice_field.png   240x400       the lake with everything that stands still; a phone shows columns 30 to 209
#   ice_side.png    240x400       the same place without the lake, for both sides of a wide screen
#   ice_water.png   16 x 9 of 20  the water round one corner of the grid: columns by the open cells around it (1 upper left,
#                                 2 upper right, 4 lower left, 8 lower right), rows by the corner, row % 3 * 3 + column % 3
#   ice_blocks.png  15 x 2 of 84x66  every block in the order of IceHoles.SHAPES, the corner of its first cell at (1, 1): with fruit, frozen
#   ice_small.png   15 x 1 of 50x40  the same with cells of 12, for the sled
#   ice_cats.png    4 x 3 of 72x72   the fishing cats: waiting, happy, crying, on skates
#   ice_bits.png    4 of 36x52    fish swimming to the right (2), a mitten
#   ice_holes_menu.png  140x56    the picture in the resort's menu
import sys
from multiprocessing import Pool
from art import *
OUT=REPO+'assets/ski/'
def grid(cols,rows,w,h,at):
    im=Image.new('RGBA',(cols*w,rows*h))
    for(c,r),p in at.items():assert p.width<=w and p.height<=h,(c,r,p.size);im.alpha_composite(p,(c*w,r*h))
    return im
def tile(a):return corner(*a)
def ice_field():return lake(scenery())
def ice_side():return scenery(False)
def ice_water():
    k=[(c,v%3,v//3) for v in range(9) for c in range(1,16)]
    with Pool(4) as p:t=p.map(tile,k,chunksize=4)
    return grid(16,9,N,N,{(c,y*3+x):i for(c,x,y),i in zip(k,t)})
def ice_blocks():return grid(15,2,84,66,{(i,f):block(s,N,bool(f)) for i,s in enumerate(SHAPES) for f in(0,1)})
def ice_small():return grid(15,1,50,40,{(i,0):block(s,12) for i,s in enumerate(SHAPES)})
def ice_cats():
    at={}
    for k,c in enumerate(cats()):
        for i,f in enumerate((0,2,3)):at[i,k]=fisher(c[f],f,0)[0]
        s=Image.new('RGBA',(72,72));s.alpha_composite(skates(c[2]),(0,14));at[3,k]=s
    return grid(4,3,72,72,at)
def ice_bits():return grid(4,1,36,52,{(0,0):fish(0),(1,0):fish(1),(2,0):paw().crop((0,0,34,52))})
def water(im,cells,x,y):
    w=Image.open(OUT+'ice_water.png')
    for j in range(9):
        for i in range(9):
            c=((i-1,j-1) in cells)+2*((i,j-1) in cells)+4*((i-1,j) in cells)+8*((i,j) in cells);v=j%3*3+i%3
            if c:im.alpha_composite(w.crop((c*N,v*N,c*N+N,v*N+N)),(x+i*N-10+40,y+j*N-10+40))
def ice_holes_menu():
    im=Image.new('RGBA',(240,150));im.paste(ice_field().crop((40,150,220,240)),(40,40));im.paste(ice_field().crop((40,150,220,240)).crop((0,0,180,60)),(40,100))
    put=lambda p,x,y:im.alpha_composite(p,(x+40,y+40))
    water(im,{(0,0),(1,0),(2,0),(3,0),(0,1),(1,1),(2,1),(3,1)},32,13);water(im,{(0,0),(0,1),(1,1),(1,0)},-22,11)
    put(block('O'),31,12);put(block('V'),-23,10);put(fish(0),82,38);b=block('V');h=Image.new('RGBA',b.size,(8,20,50,255));h.putalpha(b.getchannel('A').point(lambda v:v//4))
    put(h,72,12);put(b,69,5);put(cats()[1][2],103,-1);im=im.crop((40,40,180,96));im.putalpha(L('ski/igloo_menu').getchannel('A'));return im
if __name__=='__main__':
    for f in(ice_field,ice_side,ice_water,ice_blocks,ice_small,ice_cats,ice_bits,ice_holes_menu):
        if len(sys.argv)<2 or f.__name__ in sys.argv[1:]:f().save(OUT+f.__name__+'.png',optimize=True)
