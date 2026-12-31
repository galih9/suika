"""The three levels on the game's own land, with its cats dancing on them: python3 preview.py OUT."""
import sys
from studio import *
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/merge/'); O=sys.argv[1]
im=lambda f:Image.open(A+f+'.png').convert('RGBA')
G=[im('grass_a'),im('grass_b')]; SH={n:im(n) for n in ('cats','cat_actions','cat_fun')}
def cell(s,row,c): return SH[s].crop((c*24,row*20,c*24+24,row*20+20))
R=[[picture(i,k) for k in range(FRAMES)] for i in range(3)]
def studio(i,rows):
    """A level with its dancers; rows are the cats' colours."""
    out=[]
    for k in range(FRAMES):
        p=R[i][k].copy()
        for n,((u,v,z),r) in enumerate(zip(SPOTS[i],rows)): p.alpha_composite(cell('cat_fun',r,4+(k//2+n%2*2)%4),(int(p.width/2+2*(u-v)-12),int(p.height-8*(i+1)+u+v-z-17)))
        out.append(p)
    return out
def island(nx,ny,things,cats,top=112,sky='#7CCBEA'):
    """things: picture, first tile x, y, tiles wide. cats: sheet, row, frames, x, y in tiles, flipped."""
    w,h=16*(nx+ny)+24,8*(nx+ny)+top+22; ox=16*ny+12; at=lambda x,y:(ox+16*(x-y),top+8*(x+y)); fr=[]
    for k in range(FRAMES):
        S=Image.new('RGBA',(w,h),sky)
        for y in range(ny):
            for x in range(nx): q=at(x,y); S.alpha_composite(G[(x*7+y*5+x*y)%3==0],(q[0]-16,q[1]))
        D=[]
        for p,x,y,n in things: p=p[k%len(p)]; q=at(x+n/2,y+n/2); D.append((x+y+n,p,(int(q[0]-p.width//2),int(q[1]-p.height+p.width//4))))
        for s,r,c,x,y,f in cats: p=cell(s,r,c[(k//(1 if len(c)>2 else 4))%len(c)]); p=p.transpose(0) if f else p; q=at(x,y); D.append((x+y,p,(int(q[0]-12),int(q[1]-17))))
        for _,p,q in sorted(D,key=lambda d:d[0]): S.alpha_composite(p,q)
        fr.append(S)
    return fr
def save(fr,name,z=4):
    big=[f.resize((f.width*z,f.height*z),0).convert('RGB') for f in fr]; big[0].save(f'{O}/{name}.png')
    pal=big[0].quantize(255,dither=0); g=[b.quantize(palette=pal,dither=0) for b in big]; g[0].save(f'{O}/{name}.gif',save_all=True,append_images=g[1:],duration=130,loop=0)
save(island(10,7,[(studio(0,[0]),0,5,1),(studio(1,[3,2]),2,3,2),(studio(2,[1,0,4]),6,1,3)],[],70),'three_levels')
B=[(studio(2,[4,1,0]),6,0,3),(studio(1,[2,3]),4,5,2),(studio(0,[0]),1,7,1),([im('bakery')],3,0,2),([im('juice_6')],0,3,2),([im('cherry')],1,0,1),([im('pine')],0,9,1),([im('lantern')],3,9,1),([im('bench')],8,5,1),([im('fruit_1')],8,7,1)]
save(island(10,10,B,[('cats',0,(0,1,2,3),7.2,7.6,0),('cats',1,(4,),5.5,3.9,1),('cats',2,(4,),9.4,4.3,0)],84),'on_the_island')
