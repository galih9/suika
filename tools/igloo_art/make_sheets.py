"""Draws the sheets of Build the Igloo into assets/ski. Run it from anywhere, with Pillow, numpy and scipy installed:
python3 tools/igloo_art/make_sheets.py
Don't run it over sheets that were edited by hand.

  igloo_field.png   240x400, the place; what's played on is its middle, columns 30 to 210
  igloo_side.png    240x400, the woods next to it, for wide screens
  igloo_frame.png   140x240, the board and its frame, at (0, 112) of the middle; the board's own corner is at (8, 124)
  igloo_blocks.png  12x12. Columns: which sides go on in the same piece (1 up, 2 right, 4 down, 8 left), then the four
                    corners of the square piece (up right, right down, down left, left up). Rows: pieces I O T S Z J L and
                    then frozen, three times over with other bubbles
  igloo_small.png   32x16, the seven pieces, for next and hold; second row smaller
  igloo_stages.png  96x82, the igloo after 0 to 8 rows, then with its light on; the middle of its floor at (48, 54)
  igloo_hut.png     29x25, a finished one far away
  igloo_brick.png   11x9
  igloo_cats.png    48x56, 4 poses (two of waiting, happy, crying) x 3 cats, feet on row 53
  igloo_menu.png    140x56, its picture in the resort's menu
"""
import art
from art import *
OUT=REPO+'assets/ski/igloo_'
KINDS='IOTSZJL'
SHAPE={'I':((0,0),(1,0),(2,0),(3,0)),'O':((0,0),(1,0),(0,1),(1,1)),'T':((1,0),(0,1),(1,1),(2,1)),'S':((1,0),(2,0),(0,1),(1,1)),'Z':((0,0),(1,0),(1,1),(2,1)),'J':((0,0),(0,1),(1,1),(2,1)),'L':((2,0),(0,1),(1,1),(2,1))}
NEXT=((0,-1),(1,-1),(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1))
def piece(k,n):
    c=SHAPE[k];w=max(x for x,_ in c)+1;h=max(y for _,y in c)+1;im=Image.new('RGBA',(w*n,h*n))
    for i,(x,y) in enumerate(c):im.alpha_composite(cell(k,sum(1<<q for q,(a,b) in enumerate(NEXT) if (x+a,y+b) in c),n,i%3),(x*n,y*n))
    return im
def blocks():
    im=Image.new('RGBA',(20*12,24*12))
    for v in range(3):
        for r,k in enumerate(KINDS+'*'):
            for c in range(20):
                m=sum(1<<(2*q) for q in range(4) if c>>q&1) if c<16 else (0b111,0b11100,0b1110000,0b11000001)[c-16]
                if k!='*' or c==0:im.paste(cell(k,m,12,v),(c*12,(v*8+r)*12))
    return im
def menu():
    im=Image.new('RGBA',(140,56));im.paste(field().crop((74,50,214,106)),(0,0));p=stage(8,True);p=p.crop(p.getbbox());p=hard(small(p,.78));im.alpha_composite(p,(8,54-p.height))
    for k,at in(('I',(88,42)),('T',(82,18)),('J',(100,6))):im.alpha_composite(piece(k,12),at)
    p=im.load()
    for x0,sx in((0,1),(139,-1)):
        for y0,sy in((0,1),(55,-1)):
            for a,b in((0,0),(1,0),(2,0),(0,1),(0,2),(1,1)):p[x0+a*sx,y0+b*sy]=(0,0,0,0)
    return im
if __name__=='__main__':
    import sys
    only=sys.argv[1:]
    def save(n,f):
        if not only or n in only:f().save(OUT+n+'.png')
    def catsheet():
        s=Image.new('RGBA',(192,168))
        for r,row in enumerate(cats()):
            for c,i in enumerate(row):s.paste(i,(c*48,r*56))
        return s
    def small_sheet():
        s=Image.new('RGBA',(7*32,32))
        for i,k in enumerate(KINDS):
            for r,n in enumerate((8,6)):q=piece(k,n);s.paste(q,(i*32+16-q.width//2,r*16+8-q.height//2))
        return s
    def stages():
        s=Image.new('RGBA',(960,82))
        for k in range(10):s.paste(stage(min(k,8),k==9),(k*96,0))
        return s
    save('field',field);save('side',lambda:field(True));save('frame',lambda:frame().crop((0,112,140,352)));save('blocks',blocks);save('small',small_sheet);save('stages',stages)
    save('hut',lambda:hut(.30));save('brick',lambda:BRICK.crop(BRICK.getbbox()));save('cats',catsheet);save('menu',menu)
