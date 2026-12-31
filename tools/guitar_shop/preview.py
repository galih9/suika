"""The three levels on the game's own land, then beside the Record Shop: python3 preview.py SHEETS OUT.
SHEETS holds guitar_1..3.png (from shop.py) and record_1..3.png (from tools/record_shop/shop.py)."""
import os,sys
from PIL import Image
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/merge/'); I,O=sys.argv[1:3]; FRAMES=8
im=lambda f:Image.open(A+f+'.png').convert('RGBA')
G=[im('grass_a'),im('grass_b')]; SH={n:im(n) for n in ('cats','cat_actions')}
def island(nx,ny,things,cats,top=112,sky='#7CCBEA'):
    """things: pictures, first tile x, y, tiles wide. cats: sheet, row, frames, x, y in tiles, flipped."""
    w,h=16*(nx+ny)+24,8*(nx+ny)+top+22; ox=16*ny+12; at=lambda x,y:(ox+16*(x-y),top+8*(x+y)); fr=[]
    for k in range(FRAMES):
        S=Image.new('RGBA',(w,h),sky); D=[]
        for y in range(ny):
            for x in range(nx): q=at(x,y); S.alpha_composite(G[(x*7+y*5+x*y)%3==0],(q[0]-16,q[1]))
        for p,x,y,n in things:
            p=p[k%len(p)]; q=at(x+n/2,y+n/2); D.append((x+y+n,p,(int(q[0]-p.width//2),int(q[1]-p.height+p.width//4))))
        for s,r,c,x,y,f in cats:
            c=c[(k//(1 if len(c)>2 else 4))%len(c)]; p=SH[s].crop((c*24,r*20,c*24+24,r*20+20)); p=p.transpose(0) if f else p; q=at(x,y); D.append((x+y,p,(int(q[0]-12),int(q[1]-17))))
        for _,p,q in sorted(D,key=lambda d:d[0]): S.alpha_composite(p,q)
        fr.append(S)
    return fr
def sheet(n,i):
    s=Image.open(f'{I}/{n}_{i}.png').convert('RGBA'); w=32*i; return [s.crop((k*w,0,k*w+w,s.height)) for k in range(FRAMES)]
def save(fr,name,z=4):
    big=[f.resize((f.width*z,f.height*z),0).convert('RGB') for f in fr]; big[0].save(f'{O}/{name}.png')
    pal=big[0].quantize(255,dither=0); g=[b.quantize(palette=pal,dither=0) for b in big]; g[0].save(f'{O}/{name}.gif',save_all=True,append_images=g[1:],duration=130,loop=0)
R=[sheet('guitar',i) for i in (1,2,3)]; V=[sheet('record',i) for i in (1,2,3)]
save(island(10,7,[(R[0],0,5,1),(R[1],2,3,2),(R[2],6,1,3)],[],108),'three_levels')
B=[(R[2],6,0,3),(V[2],1,1,3),(R[1],1,6,2),(R[0],6,7,1),([im('cherry')],0,0,1),([im('lantern')],4,9,1),([im('bench')],9,6,1),([im('flowerbed').crop((0,0,32,40))],8,9,1),([im('bush_2')],0,5,1)]
CT=[('cat_actions',1,(1,13),8.1,4.2,0),('cat_actions',2,(1,4),9.3,4.4,1),('cats',0,(0,1,2,3),5.3,4.6,0),('cat_actions',3,(1,13),5.9,8.7,0),('cat_actions',0,(1,2),3.2,8.9,1),('cat_actions',4,(1,13),7.9,8.2,1)]
save(island(10,10,B,CT,100),'beside_the_record_shop')
