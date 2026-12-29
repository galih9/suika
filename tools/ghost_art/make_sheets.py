"""Draws the pictures of Ghost Light (scenes/manor/ghost_game.gd) into assets/manor. Run: python3 tools/ghost_art/make_sheets.py
ghost_rooms.png   240x400  columns: by lantern light, in the dark; rows: library, dining room, music room.
                           The game's 180 px are the middle of a room.
ghost_ghosts.png  56x56    rows: plain, shy, big; four of floating, caught, boo!, only the eyes. The middle is (28, 27)
ghost_guests.png  48x64    witch's hat, pumpkin cap, red bow; still, blinking, happy, frightened
ghost_keeper.png  48x56    the cat with the lantern, the same four; its flame is at (9, 45)
ghost_menu.png    140x56   the picture in Quick Play and the manor's menu"""
import os
from art import *
import rooms as R
OUT=REPO+'assets/manor/'
def save(im,n):im.save(OUT+'ghost_'+n+'.png',optimize=True)
def sheet(w,h,rows):
    s=Image.new('RGBA',(w*max(map(len,rows)),h*len(rows)))
    for y,r in enumerate(rows):
        for x,i in enumerate(r):s.alpha_composite(i,(x*w,y*h))
    return s
def lit(light,dark,cx,cy,r):
    """the dark room with a round of light, as the game paints it"""
    a=np.asarray(dark).astype(float).copy();b=np.asarray(light).astype(float);yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]];d=np.hypot(xx-cx,yy-cy)
    k=np.where(d<r-7,1,np.where(d<r-3,.7,np.where(d<r,.4,0)))[...,None];return Image.fromarray((a*(1-k)+b*k).astype('uint8')).convert('RGBA')
def faint(i,k):a=np.array(i);a[...,3]=(a[...,3]*k).astype('uint8');return Image.fromarray(a)
def menu(rooms):
    l,d=[q.crop((50,196,190,252)) for q in rooms[0]];im=lit(l,d,70,27,34)
    im.alpha_composite(ghost('plain',4),(42,1));im.alpha_composite(faint(ghost('shy',1),.25),(92,2));im.alpha_composite(ghost('shy',6),(92,2));im.alpha_composite(ghost('big',6),(-12,8));im.alpha_composite(faint(ghost('big',1),.2),(-12,8));return im
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True);rooms=[R.lights(r()) for r in R.ROOMS]
    s=Image.new('RGB',(480,1200))
    for y,r in enumerate(rooms):
        for x,q in enumerate(r):s.paste(q,(x*240,y*400))
    save(s,'rooms');save(sheet(G,G,[[ghost(k,f) for f in range(7)] for k in KINDS]),'ghosts')
    save(sheet(48,64,guests()),'guests');save(sheet(48,56,[keeper()]),'keeper');save(menu(rooms),'menu')
