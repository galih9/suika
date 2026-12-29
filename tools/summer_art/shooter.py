"""Draws the pictures of Fruit Shooter (assets/summer/shoot_*.png). Run: shooter.py <assets folder>. Needs numpy and Pillow.
Shapes are smooth and lit from the upper left, then reduced to the pixel grid (see ../sip_art/drinks.py).

  shoot_field.png    240x400, everything that stands still: sky, open sea, beach. The game's 180 columns are its middle.
  shoot_trunks.png   240x230 at row 36: the two palm trunks and the rope with the flags, behind the fruit.
  shoot_crowns.png   240x80: the crowns of the palms, in front of the fruit.
  shoot_fruits.png   7 columns (kinds) x 3 rows (smiling, happy, worried) of 24x26, the middle of the fruit at (12, 14).
  shoot_cats.png     4 columns (two idle, happy, sad) x 3 rows of 48x56, feet at (24, 54): the thrower, two with baskets.
  shoot_gull.png     4 columns (wing beats) x 6 rows (smaller each time) of 34x28.
  shoot_plank.png    150x26. shoot_crab.png 20x14.
  shoot_menu.png     140x56, for the island's menu and Quick Play.
"""
import functools, math, os, random, sys
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'sip_art'))
import drinks as D
from drinks import Pic, rgb, ramp, ell, poly, tube
A = sys.argv[1]
W, H = 240, 400        # the field; the game's columns 0 to 180 are 30 to 210 here
SEA, SHORE, LINE = 188, 255, 245    # the horizon, the water's edge, the rope
L = lambda n: Image.open(f'{A}/{n}.png').convert('RGBA')
KINDS = ['straw', 'lemon', 'berry', 'lime', 'grape', 'orange', 'dragon']
def pic(w, h, line='2A1F2E'): D.size(w, h); return Pic(line)
# fruit: outline, shades dark to light
FC={'straw':('7A1026',['B81434','E02C48','F8506A','FF97A2']),'lemon':('8A6408',['DDAA10','FACC1E','FFE452','FFF6A8']),'berry':('1C2A78',['2C42AE','4264DC','648CF6','A8C4FF']),
 'lime':('1F5A1E',['3C9428','62BE34','8ADC4C','C8F68E']),'grape':('3C1670',['5C2AA4','8040CC','A668EC','D6AEFF']),'orange':('8E3C06',['DA6208','FA8618','FFA53A','FFD084']),'dragon':('8C1458',['CC2482','F04CA4','FF7EC2','FFC0E0'])}
@functools.lru_cache(None)
def fruit(k,mood=0):
    """24x26, middle at (12,14), 20 across; mood 0 smile, 1 eyes closed and happy, 2 worried"""
    ln,cs=FC[k];p=pic(24,26,ln);cx,cy,r=12,14,9.1;X,Y=D.XX,D.YY
    b=p.ball(cx,cy,r,cs,shine=False)
    if k=='straw':
        for x,y in((-6,-1),(-3,-4.5),(3.5,-4.2),(6.3,-.6),(-5.6,4.4),(5.6,4.6),(-1.8,7),(2.2,6.8)):p.on(ell(cx+x,cy+y,.55,.8),'FFE9A0')
    if k=='grape':
        for x,y in((-5.5,-3),(-1.5,-5.6),(3.6,-4.4),(6.4,-.4),(-6.6,2.4),(-3.8,6),(1,7.2),(5,5)):p.on(ell(cx+x,cy+y,1.5,1.4)&~ell(cx+x+.5,cy+y+.5,1.4,1.3),'E2C4FF',.85)
    if k=='dragon':
        for x,y,q in((-7,-3,1),(6.6,-3.6,-1),(-6.6,4.6,1),(6.8,4,-1),(0,7.6,1)):p.on(tube([(cx+x,cy+y),(cx+x+1.5*q,cy+y-1.8)],.75),'52B23C')
    if k in('orange','lemon'):
        for x,y in((-6,1),(-4,-5),(4,-5),(6.6,1.6),(-3.6,6.6),(3.8,6.4)):p.on(ell(cx+x,cy+y,.5,.5),cs[0],.55)
    if k=='berry':
        m=np.zeros(X.shape,bool)
        for a in range(5):t=a*2*math.pi/5-1.57;m|=tube([(cx,cy-6),(cx+math.cos(t)*3.6,cy-6+math.sin(t)*2)],.7)
        p.on(m,'1C2A78')
    else:
        g=['2F7A2C','52B23C','92DC5E']
        if k in('straw','dragon'):
            for a in(-1,-.45,.45,1):m=tube([(cx,cy-r+.2),(cx+a*4.6,cy-r+2.2-abs(a)*.6)],1.);p.edge(m,'1F5A1E',.55);p.put(m,ramp(g,.7-.3*a))
        else:
            m=tube([(cx,cy-r+1),(cx+.4,cy-r-1.2)],.75);p.put(m,'7A4A22');D.leaf(p,cx+.6,cy-r+.4,cx+6,cy-r-.8,1.7)
    for x,y in((-4.6,-4.4),(-3.1,-5.6)):p.on(ell(cx+x,cy+y,1.1,.9),'FFFFFF',.92)
    im=p.done();d=ImageDraw.Draw(im);ink=(46,22,40,255)
    if mood==0:
        for x in(8,14):d.rectangle((x,13,x+1,15),fill=ink);im.putpixel((x,13),(255,255,255,255))
        d.point([(10,17),(11,18),(12,18),(13,17)],fill=ink)
    elif mood==1:
        for x in(7,14):d.point([(x,15),(x+1,14),(x+2,15)],fill=ink)
        d.rectangle((10,17,13,18),fill=ink);d.rectangle((11,18,12,18),fill=(255,110,120,255))
    else:
        for x in(8,14):d.rectangle((x,13,x+1,14),fill=ink)
        d.point([(10,18),(11,17),(12,17),(13,18)],fill=ink)
    return im
@functools.lru_cache(None)
def gull(f,k):
    """a seagull from the side, flying right; f 0..3 wing beat, k its size (the one of Hook a Fish)"""
    w,h=round(34*k),round(28*k);p=pic(w,h,'4E6A8C' if k>.6 else '7C9CBC');X,Y=D.XX/k,D.YY/k;c=ramp(['B4CADC','E6F0F8','FFFFFF'],.95-.07*(Y-12))
    P=lambda q:poly([(x*k,y*k) for x,y in q]);E=lambda x,y,a,b:((X-x)/a)**2+((Y-y)/b)**2<=1
    z=(-11,-4,7,-3)[f];wg=lambda dx:P([(13+dx,14),(20+dx,14),(14+dx,14+z*.75),(7+dx,14+z),(10+dx,14+z*.5)])
    m=wg(4);p.put(m,ramp(['8FA8C0','B4CADC'],.6*np.ones(X.shape)))
    m=E(17,15,8,3.3)|P([(10,14),(3,13),(4,17),(11,17)])|E(25,12.8,3.5,3.1);p.put(m,c)
    q=P([(27.6,12.2),(32.4,13.8),(27.6,14.8)]);p.put(q,'F8A72C');p.on(E(26,12.2,.8,.8),'2A2430')
    m=wg(0);p.edge(m,None,.6);p.put(m,ramp(['9DB6CC','C2D4E4','E4EEF6'],.75-.03*(Y-8)));p.on(m&(X<10.4),'46566E');return p.done()
def board(w,h):
    p=pic(w,h,'4A2516');X,Y=D.XX,D.YY;WO=['A3622E','C98544','E3A860','F6CC8C']
    for i in range(2):
        y=2+i*(h-4)/2;hh=(h-4)/2;m=(X>2+i*.8)&(X<w-2-(1-i)*.8)&(Y>y)&(Y<y+hh);p.put(m,ramp(WO,.82-.35*(Y-y)/hh+.08*np.sin(X*.13+i*2)));p.on(m&(Y>y+hh-.9),'7A4420',.8)
    for x in(5,w-5):
        for y in(2+(h-4)*.25,2+(h-4)*.75):p.on(ell(x,y,1,1),'5E3018')
    return p.done()
@functools.lru_cache(None)
def cat(row,f):
    """a cat with two short paws: 48x56, feet at (24,54). The flower goes; the right side of head and paw mirror the left. f: 0, 1 idle, 2 happy, 3 sad"""
    a=np.array(L('harvest/burrow_cats').crop((f*48,row*56,f*48+48,row*56+56)));ax,y1,x0=(47,44,32) if f<3 else (48,46,34)
    a[:y1,x0:]=0
    for x in range(x0,40):a[18:y1,x]=a[18:y1,ax-x]
    return Image.fromarray(a)
def basket():
    """34x15, a flat round basket that sits on a cat's head"""
    p=pic(34,16,'4A2716');X,Y=D.XX,D.YY
    m=poly([(2.5,4),(31.5,4),(27,13.4),(7,13.4)])|ell(17,12.6,10,2);w=((X/3).astype(int)+(Y/2.4).astype(int))%2;p.put(m,ramp(['9A5E2A','C48840','E2AE62','F4CE8C'],.72-.018*(X-3)-.035*(Y-4)+.16*w))
    m=ell(17,4.2,15.2,2.9);p.edge(m);p.put(m,ramp(['C48840','E2AE62','F9DC9E'],.9-.02*X));p.on(ell(17,4.5,12.8,1.7),'7A4822');return p.done()
def lei(p,cx,cy,rx,ry):
    c=['FF6FA8','FFFFFF','FFD84A']
    for i in range(9):
        t=math.pi*(i/8);x=cx-math.cos(t)*rx;y=cy+math.sin(t)*ry;m=ell(x,y,1.75,1.65);p.edge(m,'8C2A50',.5);p.put(m,c[i%3]);p.on(ell(x,y,.6,.6),'FFB030' if i%3!=2 else 'E07A20')
def crab():
    p=pic(20,14,'7A1C1C')
    for s in(-1,1):
        for k in range(3):p.put(tube([(10+s*4,9),(10+s*(7+k*.8),10+k*1.2)],.6),'D8483C')
        p.put(ell(10+s*7,4.5,2.1,2),'FF7A5C');p.put(tube([(10+s*5,8),(10+s*7,5)],.8),'E85A48')
    p.ball(10,8.4,5,['C8342E','EE5A48','FF8C6E','FFC0A0'],ry=3.6,shine=False);im=p.done();d=ImageDraw.Draw(im)
    for x in(8,12):d.rectangle((x-1,4,x,6),fill=(255,255,255,255));d.point((x,5),fill=(30,20,30,255))
    return im


def frond(p, x0, y0, x1, y1, sag, wd, tone=0.):
    G = ['1B6A3A', '2C9A48', '55C455', 'A6EA78']
    P = [(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t - sag * math.sin(math.pi * t * .9)) for t in np.linspace(0, 1, 16)]
    for i in range(1, 16):
        x, y = P[i]; l = wd * math.sin(math.pi * min(1, .18 + .86 * i / 16)) + 1.5; s = 1 if x1 > x0 else -1
        for q in (1, -1):
            m = tube([(x, y), (x + s * 2.6, y + l * (1 if q > 0 else -.45))], .95); p.edge(m, '12492F', .5)
            p.put(m, ramp(G, .62 - tone + (.18 if q < 0 else -.05) - .35 * np.clip((D.YY - y) / 12, 0, 1)))
    p.on(tube(P, .6), G[3])

def crowns():
    """the crowns of the two palms at the sides, meeting above the fruit"""
    p = pic(W, 80, '12492F')
    for a in ((90, 40, 40, 46, 3, 8, .22), (90, 40, 140, 46, 3, 8, .22), (4, 40, 70, 52, 9, 9, .12), (176, 40, 110, 52, 9, 9, .12),
              (4, 40, -26, 50, 8, 8, .1), (176, 40, 206, 50, 8, 8, .1), (4, 38, 34, 62, 7, 8, 0), (176, 38, 146, 62, 7, 8, 0),
              (4, 38, 98, 42, 11, 9, 0), (176, 38, 82, 42, 11, 9, .05), (4, 38, -20, 64, 6, 7, 0), (176, 38, 200, 64, 6, 7, 0),
              (4, 38, 22, 24, 7, 6, 0), (176, 38, 158, 24, 7, 6, 0), (4, 38, -12, 25, 6, 6, 0), (176, 38, 192, 25, 6, 6, 0)):
        frond(p, a[0] + 30, a[1], a[2] + 30, a[3], *a[4:])
    for x in (34, 206):
        for dx, dy in ((-3, 2), (3, 3), (0, 6)): p.ball(x + dx, 41 + dy, 3.7, ['5A2F16', '8A4E26', 'B47440', 'DDA468'], line='3A1C10')
    return p.done()

def trunks():
    """the two trunks, which the thrown fruit bounce off, and the rope with the flags"""
    n = 236; p = pic(14, n, '4A2716'); X, Y = D.XX, D.YY
    x = 7 + .5 * np.sin(Y * .03); w = 3.7 + 1.6 * np.clip((Y - n + 26) / 24, 0, 1); m = (np.abs(X - x) < w) & (Y < n - 3); f = (Y + .5 * np.abs(X - x)) % 7 / 7
    p.put(m, ramp(['7A4522', 'A3662F', 'C98C4A', 'E8B878'], .95 - .5 * (X - x + w) / (2 * w) - .42 * f)); p.on(m & (f > .88), '5E3418', .9); t = p.done()
    im = Image.new('RGBA', (W, 266)); im.alpha_composite(t, (26, 40)); im.alpha_composite(t, (199, 40))
    p = pic(W, 24, '7A3A26'); X, Y = D.XX, D.YY; f = lambda x: 4 + 5 * math.sin(math.pi * (x - 36) / 168)
    for i in range(12):
        x = 43 + i * 14; y = f(x); c = [['D8304C', 'FF6A7C'], ['E0E6EE', 'FFFFFF'], ['E8A41C', 'FFD84E'], ['E0E6EE', 'FFFFFF']][i % 4]
        p.put(poly([(x - 4.6, y), (x + 4.6, y), (x, y + 8.5)]), ramp(c, .9 - .1 * (X - x + 3)))
    m = tube([(x, f(x)) for x in range(36, 206, 6)], 1.); p.edge(m); p.put(m, 'F3D9A0'); im.alpha_composite(p.done(), (0, LINE - 6))
    return im.crop((0, 36, W, 266))

def field():
    """everything that stands still behind the fruit"""
    yy, xx = np.mgrid[0:H, 0:W]; im = Image.fromarray(ramp(['D8F6F4', 'AEE6F6', '86D2F4', '62BCEE'], 1 - yy / SEA).astype(np.uint8)).convert('RGBA')
    far = pic(W, SEA + 6, 'C4E8F6')                           # clouds far off over the horizon, bigger ones higher up
    for x, y, r in ((4, 0, 8), (16, -2, 9), (28, -1, 9), (40, -4, 8), (52, -1, 7), (63, 1, 5), (100, 1, 5), (109, -2, 7), (120, 0, 6), (130, 2, 4), (168, 1, 5), (178, -3, 8), (190, -6, 10), (203, -2, 9), (214, 0, 8), (228, 1, 6)):
        y += SEA; far.put(ell(x, y, r, r * .62), ramp(['D2EFF9', 'EAF9FD'], .9 - .10 * (D.YY - y + 2)))
    im.alpha_composite(far.done()); s = pic(W, SEA, 'BFE4F6')
    for x, y, r in ((22, 150, 7), (33, 144, 11), (47, 140, 13), (61, 145, 10), (72, 150, 6), (47, 150, 10), (110, 162, 6), (120, 157, 9), (132, 155, 10), (143, 159, 8), (152, 163, 5), (130, 163, 9), (118, 108, 6), (128, 103, 9), (140, 101, 10), (151, 105, 8), (136, 109, 9), (188, 128, 6), (197, 123, 9), (208, 121, 10), (219, 126, 8), (204, 129, 9)):
        s.put(ell(x + 6, y - 6, r, r * .68), ramp(['CDEBF8', 'EEFAFE', 'FFFFFF'], .95 - .055 * (D.YY - y + 6 + r * .68)))
    im.alpha_composite(s.done())
    a = np.array(im); y = (yy - SEA) / (SHORE - SEA); v = .95 - .85 * y + .05 * np.sin(xx * .05 + yy * .3); g = yy >= SEA
    a[g, :3] = ramp(['74DCE6', '44BCE4', '2E9ADA', '2A86CC'], v)[g]; a[SEA, :, :3] = (206, 242, 250)
    shore = SHORE + 3 * np.sin(xx * .045 + 1) + 1.5 * np.sin(xx * .13); s = yy >= shore
    v = .72 + .12 * np.sin(yy * .09 + 1.2 * np.sin(xx * .035)) + .08 * np.sin(xx * .06 + yy * .04) - .35 * np.clip((shore + 9 - yy) / 9, 0, 1)
    a[s, :3] = ramp(['D9A968', 'EBC582', 'F7DC9E', 'FFEDBE'], v)[s]
    f = (yy >= shore - 2.5) & (yy < shore); a[f, :3] = (246, 253, 255); f = (yy >= shore - 6) & (yy < shore - 5); a[f, :3] = (214, 246, 250)
    im = Image.fromarray(a); r = random.Random(4)
    for i in range(190): im.putpixel((r.randrange(1, W - 2), r.randrange(SHORE + 12, H - 2)), r.choice(((222, 178, 112, 255), (255, 246, 214, 255))))
    for x, y in ((14, 300), (37, 324), (203, 320), (226, 296)):        # starfish and shells
        p = pic(20, 20, '9A4A3C')
        if x in (37, 226):
            for k in range(5): t = k * 2 * math.pi / 5 - 1.4; p.put(tube([(10, 10), (10 + math.cos(t) * 6, 10 + math.sin(t) * 5)], 2.), ramp(['E0586E', 'FF8FA8', 'FFC0CC'], .7 - .05 * (D.YY - 6)))
        else: p.put(ell(10, 11, 7, 6) & (D.YY < 14), ramp(['E08A3C', 'FFC27A', 'FFE6C0'], .5 + .4 * np.cos(np.arctan2(D.YY - 15, D.XX - 10) * 11)))
        im.alpha_composite(p.done(), (x - 10, y - 10))
    return im

def cats():
    im = Image.new('RGBA', (192, 168))
    for f in range(4):
        c = cat(0, f).copy(); p = pic(48, 56, '8C2A50'); lei(p, 23.8, 38.5 if f < 3 else 41, 8.4, 3.2); c.alpha_composite(p.done()); im.paste(c, (f * 48, 0))
        for row in (1, 2): c = cat(row, f).copy(); c.alpha_composite(basket(), (7, 15 if f == 3 else 11)); im.paste(c, (f * 48, row * 56))
    return im

def sheet(cols, rows, w, h, draw):
    im = Image.new('RGBA', (cols * w, rows * h))
    for r in range(rows):
        for c in range(cols): i = draw(c, r); im.paste(i, (c * w + (w - i.width) // 2, r * h + (h - i.height) // 2))
    return im

def menu(fi, ca):
    """140x56: the cat throws a berry up at rows of fruit; its square middle has to work alone"""
    im = Image.new('RGBA', (140, 56)); im.paste(fi.crop((60, 170, 200, 210)), (0, 0)); im.paste(fi.crop((60, 247, 200, 267)), (0, 36))
    P = lambda i, x, y: im.alpha_composite(i, (max(0, x), max(0, y)), (max(0, -x), max(0, -y)))
    for r, line in enumerate(('straw lemon lemon berry - berry berry straw', 'grape orange - - - berry lime', '- lime - - - - orange grape')):
        for c, k in enumerate(line.split()):
            if k != '-': P(fruit(k, 0), c * 20 - 14 + r % 2 * 10, -12 + r * 17)
    d = ImageDraw.Draw(im)
    for x, y in ((78, 18), (85, 14)): d.rectangle((x - 1, y - 1, x + 2, y + 2), fill=(58, 40, 74, 255)); d.rectangle((x, y, x + 1, y + 1), fill='white')
    P(ca.crop((96, 0, 144, 56)), 42, 13); P(fruit('berry', 1), 55, 2); return im

if __name__ == '__main__':
    out = f'{A}/summer/shoot_'; fi, tr, ca = field(), trunks(), cats()
    fi.save(out + 'field.png'); tr.save(out + 'trunks.png'); ca.save(out + 'cats.png'); crowns().save(out + 'crowns.png')
    sheet(7, 3, 24, 26, lambda c, r: fruit(KINDS[c], r)).save(out + 'fruits.png')
    sheet(4, 6, 34, 28, lambda c, r: gull(c, (1, .85, .7, .55, .45, .35)[r])).save(out + 'gull.png')
    board(150, 26).save(out + 'plank.png'); crab().save(out + 'crab.png'); menu(fi, ca).save(out + 'menu.png')
