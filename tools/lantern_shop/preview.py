"""The Lantern Shop on the game's own tiles, by day and at night, with its cats: python3 preview.py OUT.
The night is worked out like scripts/merge/merge_night.gd and its shaders do it: moonlight, pools of light that buildings
block, and halos round the lanterns."""
import sys
from shop import *
from PIL import ImageDraw,ImageFont
O=sys.argv[1]; os.makedirs(O,exist_ok=True); im=lambda f:Image.open(MERGE+f+'.png').convert('RGBA')
FONT=ImageFont.truetype(MERGE+'../fonts/Fredoka-Bold.ttf',34)
MOON=np.array([.32,.39,.72]); FALL=np.array([.18,.23,.5]); WARM=np.array([.72,.36,0]); COLD=np.array([.04,.4,.34]); LEAK=.22; SKY=((124,203,234),(28,34,74))
CATS,GHOSTS=im('cats'),im('manor_ghosts'); GRASS=[im('grass_a'),im('grass_b')]; GL=im('land_grave'); GRAVE=[GL.crop((c*32,0,c*32+32,28)) for c in range(4)]
def cat(row,cols,k,flip=False): c=cols[(k//2)%len(cols)]; p=CATS.crop((c*24,row*20,c*24+24,row*20+20)); return p.transpose(0) if flip else p
def ghost(row,k): return GHOSTS.crop(((k//2%4)*28,row*28,(k//2%4)*28+28,row*28+28))
def shop(i): return dict(pic=[picture(i,k) for k in range(FRAMES)],glow=[night(i,k) for k in range(FRAMES)],n=i+1,reach=(2.4,3.6,4.6)[i],own=(.4,.38,.4)[i],front=i>0,halos=scene(i,0).halos)
def thing(f,n=1,reach=0,glow=None,color=WARM,own=.3,wall=True): return dict(pic=[im(f)],glow=[im('night/'+glow)] if glow else None,n=n,reach=reach,own=own,front=False,halos=[],color=color,wall=wall)
def island(nx,ny,things,cats,ghosts,top,grave=False,labels=(),dark=False):
    """things: (thing, first tile x, y). cats: row, columns, x, y in tiles, flipped. ghosts: row, x, y, height; only at night."""
    w,h=16*(nx+ny)+24,8*(nx+ny)+top+22; ox=16*ny+12; at=lambda x,y:(ox+16*(x-y),top+8*(x+y)); G=Image.new('RGBA',(w,h)); fr=[]
    for y in range(ny):
        for x in range(nx): q=at(x,y); G.alpha_composite(GRAVE[(x+y)%2 if (x*7+y*5+x*y)%11 else 2+x%2] if grave else GRASS[(x+y)%2],(q[0]-16,q[1]))
    yy,xx=np.mgrid[0:h,0:w]; a,b=(xx+.5-ox)/16,(yy+.5-top)/8; gx,gy=(a+b)/2,(b-a)/2; walls=[(x+.2,y+.2,x+t['n']-.2,y+t['n']-.2) for t,x,y in things if t.get('wall',True)]
    M=np.tile(MOON,(h,w,1))
    for t,x,y in things:                                       # moon shadows: a pixel z up falls z * (.62, .31) away
        p=np.asarray(t['pic'][0])[...,3]>128; q=at(x+t['n']/2,y+t['n']/2); hh,ww=p.shape; vy,vx=np.nonzero(p); z=hh-8*t['n']-vy; X=q[0]-ww/2+vx+z*.62; Y=q[1]+z*.31
        for d in (0,.5): X_,Y_=(X+d).astype(int),(Y+d).astype(int); g=(X_>=0)&(X_<w)&(Y_>=0)&(Y_<h); M[Y_[g],X_[g]]=FALL
    for t,x,y in things:
        if not t['reach']: continue
        n=t['n']; fx,fy=(x+n+.35,y+n+.35) if t['front'] else (x+n/2,y+n/2); dx,dy=gx-fx,gy-fy; d=np.hypot(dx,dy); f=np.clip(1-d/t['reach'],0,1); f=f*(1.5-.5*f); free=np.ones((h,w),bool)
        with np.errstate(divide='ignore',invalid='ignore'):
            for u0,v0,u1,v1 in walls:
                if u0<=fx<=u1 and v0<=fy<=v1: continue
                p,q,r,s=(u0-fx)/dx,(u1-fx)/dx,(v0-fy)/dy,(v1-fy)/dy; lo=np.maximum(np.minimum(p,q),np.minimum(r,s)); hi=np.minimum(np.maximum(p,q),np.maximum(r,s)); free&=~((lo<hi)&(lo>=0)&(lo<1))
        M+=t.get('color',WARM)*(f*np.where(free,1,LEAK))[...,None]
    norm=lambda L:L/np.maximum(1,L.max(-1,keepdims=True))
    bay=(xx%2*.5+(yy%2)*.75)%1; lamps=np.maximum(M-MOON,0); lev=lamps.max(-1); ground=norm(np.minimum(M,MOON)+lamps*(np.floor(lev*11+bay*.8)/11/np.maximum(lev,.01))[...,None])
    def light_at(x,y): X,Y=int(np.clip(x,0,w-1)),int(np.clip(y,0,h-1)); return M[Y,X]
    def dress(p,q,t):
        P=np.asarray(p).astype(float); hh,ww=P.shape[:2]; px=np.arange(ww)+.5-ww/2; e=np.maximum(4*t['n']*2-np.abs(px)*.5,0); L=np.array([np.maximum(light_at(q[0]+a,q[1]+b+3)-MOON,0) for a,b in zip(px,e)])
        z=e[None]-(np.arange(hh)[:,None]+.5-hh+8*t['n']); s=np.clip((z-6)/40,0,1); s=1-s*s*(3-2*s); l=np.floor(L[None]*s[...,None]*10+.5)/10; own=MOON*(1-t['own'])+np.array([1,.9,.76])*t['own']*(t['reach']>0)+MOON*t['own']*(t['reach']==0); P[...,:3]*=norm(np.maximum(MOON+l,own)); return P
    for k in range(FRAMES):
        S=Image.new('RGBA',(w,h),SKY[dark]); g=np.asarray(G).astype(float).copy()
        if dark: g[...,:3]*=ground
        S.alpha_composite(Image.fromarray(g.astype('uint8'))); D=[]; H=[]
        for t,x,y in things:
            p=t['pic'][k%len(t['pic'])]; q=at(x+t['n']/2,y+t['n']/2); c=(int(q[0]-p.width//2),int(q[1]-p.height+8*t['n']))
            if dark:
                P=dress(p,q,t)
                if t['glow']: g=np.asarray(t['glow'][k%len(t['glow'])].crop((0,0,p.width,p.height))); m=g[...,3]>128; P[m]=g[m]
                p=Image.fromarray(P.clip(0,255).astype('uint8')); H+=[(c[0]+a,c[1]+b,r) for a,b,r in t['halos']]
            D.append((x+y+t['n'],p,c))
        def put(p,x,y,d,near):
            if dark and near is not None: P=np.asarray(p).astype(float).copy(); L=norm(np.maximum(light_at(*near),MOON+.45*(1-MOON))[None])[0]; P[...,:3]*=L; p=Image.fromarray(P.astype('uint8'))
            D.append((d,p,(int(x),int(y))))
        for r,cols,x,y,f in cats: q=at(x,y); put(cat(r,cols,k,f),q[0]-12,q[1]-17,x+y,q)
        for t,x,y in things:
            i=t['n']-1
            if t['glow'] and len(t['pic'])>1:
                q=at(x+t['n']/2,y+t['n']/2)
                for j,(u,v,z,f) in enumerate(SPOTS[i]): X,Y=q[0]+2*(u-v),q[1]+u+v-z; put(cat(((3,),(0,2),(1,4,0))[i][j],(10,),k,f),X-12,Y-17,x+y+t['n']+.01+(u+v)/99,(X,Y))
        if dark:
            for r,x,y,z in ghosts: q=at(x,y); D.append((x+y,ghost(r,k),(int(q[0]-14),int(q[1]-22-z-round(math.sin(k*math.pi/4))))))
        for _,p,q in sorted(D,key=lambda d:d[0]):
            S.alpha_composite(p,(max(q[0],0),max(q[1],0)))
        if dark:
            F=np.asarray(S.convert('RGB')).astype(float)
            for x,y,r in H: f=np.clip(1-np.hypot(xx+.5-x,yy+.5-y)/r,0,1); F+=(np.floor(f*f*6+.5)/6*1.1*.5)[...,None]*WARM*255
            S=Image.fromarray(F.clip(0,255).astype('uint8'))
        b=S.resize((w*4,h*4),0).convert('RGB'); d=ImageDraw.Draw(b)
        for a,x,y in labels: q=at(x,y); d.text((q[0]*4,q[1]*4),a,font=FONT,fill='white',stroke_width=4,stroke_fill='#23406B',anchor='mm')
        fr.append(b)
    return fr
def save(fr,name):
    fr[0].save(f'{O}/{name}.png'); pal=fr[0].quantize(255,dither=0); g=[b.quantize(palette=pal,dither=0) for b in fr]; g[0].save(f'{O}/{name}.gif',save_all=True,append_images=g[1:],duration=150,loop=0)
if __name__=='__main__':
    R=[shop(i) for i in range(3)]
    L=[('Level 1',1.95,5.45),('Level 2',5,5),('Level 3',9.6,5.1)]
    T=dict(crypt=thing('decor_crypt',2),tomb=thing('decor_tombstone'),tree=thing('decor_dead_tree',1,wall=False),pumpkins=thing('decor_pumpkins'))
    B=[(R[2],4,1),(R[1],1,6),(R[0],6,7),(T['crypt'],0,1),(T['tree'],3,0),(T['tree'],0,9),(T['tomb'],0,4),(T['tomb'],1,4),(T['pumpkins'],8,4),(T['tomb'],8,1)]
    for dark in (False,True):
        n='at_night' if dark else 'by_day'
        save(island(11,7,[(R[0],1,4),(R[1],3,2),(R[2],7,1)],[],[],72,labels=L,dark=dark),'three_levels_'+n)
        save(island(10,10,B,[(0,(0,1,2,3),8.3,5.4,0),(2,(0,1,2,3),4.6,8.6,1)],[(0,8.2,3.2,8),(2,3.4,4.9,4)],96,True,dark=dark),'on_grave_land_'+n)
    for n in ('three_levels','on_grave_land'):                 # day and night side by side
        a=[Image.open(f'{O}/{n}_{q}.png') for q in ('by_day','at_night')]; w,h=a[0].size; S=Image.new('RGB',(w*2+16,h),'white'); [S.paste(p,((w+16)*j,0)) for j,p in enumerate(a)]; S.save(f'{O}/{n}.png')
