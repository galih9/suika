"""The three levels on the game's own land, then in a winter village: python3 preview.py OUT."""
import sys
from shop import *
O=sys.argv[1]; im=lambda f:Image.open(A+f+'.png').convert('RGBA')
G=[im('grass_a'),im('grass_b')]; WL=im('land_winter'); SN=[WL.crop((c*32,0,c*32+32,28)) for c in range(4)]
def island(nx,ny,things,cats,top,snowy=lambda x,y:False,sky='#7CCBEA'):
    """things: pictures, first tile x, y, tiles wide. cats: jumper look (or None), row, frames, x, y in tiles, flipped."""
    w,h=16*(nx+ny)+24,8*(nx+ny)+top+22; ox=16*ny+12; at=lambda x,y:(ox+16*(x-y),top+8*(x+y)); fr=[]
    for k in range(FRAMES):
        S=Image.new('RGBA',(w,h),sky); D=[]
        for y in range(ny):
            for x in range(nx):
                q=at(x,y); n=x*7+y*5+x*y
                S.alpha_composite(SN[(x+y)%2 if n%11 else 2+n%2] if snowy(x,y) else G[n%3==0],(q[0]-16,q[1]))
        for p,x,y,n in things:
            p=p[k%len(p)]; q=at(x+n/2,y+n/2); D.append((x+y+n,p,(int(q[0]-p.width//2),int(q[1]-p.height+p.width//4))))
        for l,r,c,x,y,f in cats:
            c=c[(k//(1 if len(c)>2 else 4))%len(c)]; Y=r*20+(0 if l is None else l*600); p=(im('cats') if l is None else WARM).crop((c*24,Y,c*24+24,Y+20)); p=p.transpose(0) if f else p; q=at(x,y); D.append((x+y,p,(int(q[0]-12),int(q[1]-17))))
        for _,p,q in sorted(D,key=lambda d:d[0]): S.alpha_composite(p,q)
        fr.append(S)
    return fr
def save(fr,name,z=4):
    big=[f.resize((f.width*z,f.height*z),0).convert('RGB') for f in fr]; big[0].save(f'{O}/{name}.png')
    pal=big[0].quantize(255,dither=0); g=[b.quantize(palette=pal,dither=0) for b in big]; g[0].save(f'{O}/{name}.gif',save_all=True,append_images=g[1:],duration=150,loop=0)
R=[[picture(i,k,True) for k in range(FRAMES)] for i in range(3)]
save(island(10,7,[(R[0],0,5,1),(R[1],2,3,2),(R[2],6,1,3)],[],74),'three_levels')
W=(0,1,2,3)
B=[(R[2],5,1,3),(R[1],1,5,2),(R[0],7,8,1),([im('decor_snowy_pine')],1,1,1),([im('decor_snowy_pine')],0,8,1),([im('snowman')],8,6,1),([im('lantern')],4,4,1),([im('bench')],3,8,1)]
CT=[(0,2,W,8.9,3.3,0),(1,0,W,3.9,7.6,1),(2,3,(10,),3.6,6.0,0),(None,4,W,2.2,8.6,0)]
save(island(10,10,B,CT,66,lambda x,y:True),'on_winter_land')
