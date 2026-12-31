"""Pictures of the Ice Fishing Cabin on the game's own tiles: python3 preview.py OUT."""
import sys
from cabin import *
from PIL import ImageFont
O=sys.argv[1]; os.makedirs(O,exist_ok=True); im=lambda f:Image.open(A+f+'.png').convert('RGBA')
FONT=ImageFont.truetype(A+'../fonts/Fredoka-Bold.ttf',34)
G=[im('grass_a'),im('grass_b')]; WL=im('land_winter'); SN=[WL.crop((c*32,0,c*32+32,28)) for c in range(4)]
def sheet(f,n): p=im(f); return [p.crop((x,0,x+32*n,p.height)) for x in range(0,p.width,32*n)]
def island(nx,ny,things,cats,top,snowy=False,labels=(),sea=99):
    """things: pictures, first tile x, y, tiles wide. cats: jumper look, row, x, y in tiles, flipped."""
    w,h=16*(nx+ny)+24,8*(nx+ny)+top+22; ox=16*ny+12; at=lambda x,y:(ox+16*(x-y),top+8*(x+y)); fr=[]
    for k in range(FRAMES):
        S=Image.new('RGBA',(w,h),'#7CCBEA'); D=[]
        for y in range(ny):
            for x in range(nx):
                q=at(x,y); n=x*7+y*5+x*y; S.alpha_composite(im('land_water').crop((0,0,32,28)) if x>=sea else SN[(x+y)%2 if n%11 else 2+n%2] if snowy else G[(x+y)%2],(q[0]-16,q[1]))
        for p,x,y,n in things: p=p[k%len(p)]; q=at(x+n/2,y+n/2); D.append((x+y+n,p,(int(q[0]-p.width//2),int(q[1]-p.height+8*n))))
        for l,r,x,y,f in cats: p=WARM.crop(((k//2)*24,r*20+l*600,(k//2)*24+24,r*20+l*600+20)); p=p.transpose(0) if f else p; q=at(x,y); D.append((x+y,p,(int(q[0]-12),int(q[1]-17))))
        for _,p,q in sorted(D,key=lambda d:d[0]): S.alpha_composite(p,q)
        b=S.resize((w*4,h*4),0).convert('RGB'); d=ImageDraw.Draw(b)
        for a,x,y in labels: q=at(x,y); d.text((q[0]*4,q[1]*4),a,font=FONT,fill='white',stroke_width=4,stroke_fill='#23406B',anchor='mm')
        fr.append(b)
    return fr
def save(fr,name):
    fr[0].save(f'{O}/{name}.png'); pal=fr[0].quantize(255,dither=0); g=[b.quantize(palette=pal,dither=0) for b in fr]; g[0].save(f'{O}/{name}.gif',save_all=True,append_images=g[1:],duration=190,loop=0)
R=[[picture(i,k) for k in range(FRAMES)] for i in range(3)]
save(island(11,7,[(R[0],1,4,1),(R[1],3,2,2),(R[2],7,1,3)],[],78,labels=[('Level 1',1.95,5.45),('Level 2',5,5),('Level 3',9.6,5.1)]),'three_levels')
B=[(R[2],5,1,3),(R[1],1,5,2),(R[0],7,7,1),([im('decor_snowy_pine')],1,1,1),([im('decor_snowy_pine')],0,8,1),([im('snowman')],5,8,1),([im('lantern')],4,4,1)]
save(island(10,10,B,[(0,2,9.0,4.8,0),(1,0,3.9,7.6,1)],70,True),'on_winter_land')
N=[(R[2],0,1,3),(sheet('ice_shop_3',3),4,1,3),(sheet('ski_shop_3',3),8,1,3),([im('dock_3')],12,1,3)]
save(island(15,5,N,[],100,True,[('Ice Fishing Cabin',2,4.9),('Ice Workshop',6,4.9),('Ski Shop',10,4.9),('Fishing Dock',14,4.9)],12),'beside_the_others')
