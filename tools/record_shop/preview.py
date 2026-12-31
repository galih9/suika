"""The three levels on the game's own land with its cats: python3 preview.py OUT."""
import sys
from shop import *
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/merge/'); O=sys.argv[1]
im=lambda f:Image.open(A+f+'.png').convert('RGBA')
G=[im('grass_a'),im('grass_b')]; SH={n:im(n) for n in ('cats','cat_actions')}
def island(nx,ny,things,cats,top=112,sky='#7CCBEA'):
    """things: picture, first tile x, y, tiles wide. cats: sheet, row, frames, x, y in tiles, flipped."""
    w,h=16*(nx+ny)+24,8*(nx+ny)+top+22; ox=16*ny+12; at=lambda x,y:(ox+16*(x-y),top+8*(x+y))
    fr=[]
    for k in range(FRAMES):
        S=Image.new('RGBA',(w,h),sky)
        for y in range(ny):
            for x in range(nx): q=at(x,y); S.alpha_composite(G[(x*7+y*5+x*y)%3==0],(q[0]-16,q[1]))
        D=[]
        for p,x,y,n in things:
            p=p[k%len(p)]; q=at(x+n/2,y+n/2); D.append((x+y+n,p,(int(q[0]-p.width//2),int(q[1]-p.height+p.width//4))))
        for s,r,c,x,y,f in cats:
            c=c[(k//(1 if len(c)>2 else 4))%len(c)]; p=SH[s].crop((c*24,r*20,c*24+24,r*20+20)); p=p.transpose(0) if f else p; q=at(x,y); D.append((x+y,p,(int(q[0]-12),int(q[1]-17))))
        for _,p,q in sorted(D,key=lambda d:d[0]): S.alpha_composite(p,q)
        fr.append(S)
    return fr
R=[[picture(i,k) for k in range(FRAMES)] for i in range(3)]
def save(fr,name,z=4,gif=True):
    big=[f.resize((f.width*z,f.height*z),0).convert('RGB') for f in fr]; big[0].save(f'{O}/{name}.png')
    if gif:
        pal=big[0].quantize(255,dither=0); g=[b.quantize(palette=pal,dither=0) for b in big]; g[0].save(f'{O}/{name}.gif',save_all=True,append_images=g[1:],duration=110,loop=0)
# side by side, then among the game's other buildings with cats that look through the crates
save(island(10,7,[(R[0],0,5,1),(R[1],2,3,2),(R[2],6,1,3)],[],70),'three_levels')
B=[(R[2],6,0,3),(R[1],4,4,2),(R[0],1,7,1),([im('bakery')],3,0,2),([im('juice_6')],0,3,2),([im('cherry')],1,0,1),([im('pine')],0,9,1),([im('lantern')],4,9,1),([im('bench')],8,5,1),([im('fruit_1')],8,7,1),([im('flowerbed').crop((0,0,32,40))],6,9,1)]
CT=[('cats',0,(4,),6.4,3.4,0),('cats',2,(4,),7.85,3.4,0),('cats',1,(4,),9.5,1.7,1),('cats',2,(4,),4.4,6.4,0),('cats',1,(4,),6.5,4.5,1),('cats',0,(0,1,2,3),6.8,7.2,0),('cats',0,(10,),2.0,8.5,0),('cats',1,(12,),3.6,8.3,0),('cats',2,(8,9),8.6,4.6,0)]
save(island(10,10,B,CT,84),'on_the_island')
