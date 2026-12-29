"""What cats wear when they come out of a shop of the Desert Cat Empire, drawn over every pose of the island's cats:
a head scarf, a shemagh, a fez and a pharaoh's mask. Writes assets/merge/cat_headwear.png: the sheets of
MergeCustomers.WARDROBE below each other, once for each of the four. The frames are 24x26, 6 rows taller than the cats'
own, so there's room for a hat on top. Run it again if one of the cat sheets changes: python3 tools/desert_empire/headwear.py"""
import os
import numpy as np
from PIL import Image
DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'merge', '')
SHEETS = ['cats', 'cat_actions', 'cat_meals', 'cat_play', 'cat_orchard', 'cat_fun']
W, H, UP = 24, 20, 6
C = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) + (255,)
INK = C('#2A1F1A')
SCARVES = [('#E8487E', '#B52C5E', '#FFE27A'), ('#8A5BD6', '#643CA8', '#FFD0E4'), ('#22A59B', '#15766F', '#FFF1C9'), ('#F2703A', '#BE4A20', '#FFF1C9'), ('#4A7DE0', '#2E57AE', '#FFFFFF')]
CLOTHS = [('#E2483F', '#FFFFFF'), ('#3A3A48', '#FFFFFF'), ('#2F9E5B', '#FFFFFF'), ('#D9413B', '#FFF1DC'), ('#3F7FD0', '#FFFFFF')]
FEZ = [('#E5423C', '#A8242A', '#FF7A66'), ('#D9364A', '#9E1F38', '#FF7484'), ('#C9302F', '#8E1F26', '#F0645A'), ('#B8324E', '#821E3A', '#E0607A'), ('#E5423C', '#A8242A', '#FF7A66')]
GOLD = [C('#FFE98A'), C('#FFCB3D'), C('#E89B25'), C('#A8641A')]
LAPIS = [C('#3E7BE0'), C('#274FA8')]


def head_of(p):
    """Its left ear, one row below the tip, and how wide the head is: found by the dark line between the ears."""
    ink = lambda x, y: 0 <= x < W and 0 <= y < H and tuple(p[y, x]) == INK
    for y in range(H):
        for x in range(W - 6):
            for wide in (5, 4):
                if ink(x - 1, y) and not ink(x, y) and not ink(x + wide, y) and ink(x + wide + 1, y) and all(ink(x + k, y) for k in range(1, wide)):
                    return x, y + 1, wide + 1
    for y in range(H):
        for x in range(W - 6):
            if ink(x - 1, y) and not ink(x, y) and all(ink(x + k, y) for k in range(1, 5)):
                return x, y + 1, 6
    return None


def wear(p, kind, row, back, first):
    """first: the same pose of the first cat, whose eyes are easy to find."""
    out = np.zeros((H + UP, W, 4), np.uint8)
    out[UP:] = p
    at = head_of(p)
    if at is None:
        return out
    hx, hy, w = at
    r = w - 1  # The last column of the head.
    eye = 3 if w == 6 else 2
    chin = eye + 3
    new = np.zeros((H + UP, W), bool)

    def put(x, y, c, over=True):
        X, Y = hx + x, hy + y + UP
        if not (0 <= X < W and 0 <= Y < H + UP):
            return
        old = tuple(out[Y, X])
        if not over and old[3] == 255 and old != INK:
            return  # A paw held up, or what it eats.
        out[Y, X] = c
        new[Y, X] = True

    def side(y):  # Whether something on the right may go over the picture.
        return y < eye

    if kind == 0:  # A head scarf with dots, tied under the chin; the ears make two bumps in it.
        a, d, dot = map(C, SCARVES[row])
        col = lambda x, y: dot if (x + 2 * y) % 5 == 0 and (x + y) % 2 == 0 else a
        for x in (0, r):
            put(x, -2, a)
        for x in range(0, w):
            put(x, -1, a if 0 < x < r else col(x, -1))
        for y in range(0, chin):
            for x in range(-1, w + 1):
                if back or y < eye - 1 or x < 1:
                    put(x, y, d if x == -1 and y > 0 else col(x, y), back or x < w or side(y))
                elif x == w:
                    put(x, y, d, False)
        for x in range(0, w):
            put(x, eye - 2, d) if not back else None
        if back:
            for y, xs in ((chin, range(0, w)), (chin + 1, range(1, w - 1)), (chin + 2, range(2, w - 2))):
                for x in xs:
                    put(x, y, d if y > chin else a)
        else:
            for x in range(-1, w):
                put(x, chin, a if x % 2 else d, x < w - 1)
            for x, y in ((-2, chin), (-2, chin + 1), (-1, chin + 1), (-3, chin + 1)):
                put(x, y, a if y == chin else d)
            put(r - 2, chin + 1, dot), put(r - 3, chin + 2, a), put(r - 1, chin + 2, a)
    elif kind == 1:  # A shemagh: checked cloth under a black cord, down over the shoulders.
        red, white = map(C, CLOTHS[row])
        shade = tuple(int(v * .84) for v in white[:3]) + (255,)
        cord = INK if row != 1 else C('#B8862E')
        def col(x, y):
            return red if (x + y) % 2 == 0 and y % 2 == 0 or (x % 4 == 1 and y % 2) else white
        for y, a, b in ((-3, 1, r - 1), (-2, 0, r)):
            for x in range(a, b + 1):
                put(x, y, col(x, y))
        for x in range(-1, w + 1):
            put(x, -1, C('#43332C') if row != 1 else cord)
            put(x, 0, C('#1C1412') if row != 1 else C('#8A5F1C'))
        for y in range(1, chin + 3):
            for x in range(-2, w + 1):
                if x == -2 and y < eye:
                    continue
                if back:
                    if y < chin + 2 or -1 < x < r:
                        put(x, y, col(x, y))
                elif y < eye - 1 or x < 1 or (y >= chin and x < w - (y - chin)):
                    if y < chin or x < 2 or y < chin + 2:
                        put(x, y, shade if x == 0 and eye - 1 <= y < chin else col(x, y), x < w or side(y))
                elif x == w and y < chin:
                    put(x, y, col(x, y), False)
    elif kind == 2:  # A fez with a gold tassel.
        a, d, l = map(C, FEZ[row])
        for y in range(-4, 0):
            for x in range(1, r):
                put(x, y, l if y == -4 else (d if x == r - 1 or y == -1 else a))
        put(2, -5, GOLD[2])
        for y in range(-4, -1):
            put(1, y, GOLD[2] if y == -4 else GOLD[1] if y == -2 else GOLD[0])
    else:  # A pharaoh's mask: gold and blue stripes round a gold face, a cobra on the brow, a beard.
        g = lambda y: GOLD[1] if y % 2 == 0 else LAPIS[0]
        face = first[max(hy, 0):hy + chin, hx:hx + w]
        for x in (0, r):  # Its ears.
            put(x, -2, GOLD[1]), put(x, -1, GOLD[1])
        for x in range(1, r):
            put(x, -1, GOLD[0])
        for y in range(0, chin + 2):
            wide = 1 if y < eye else 2
            for x in range(-wide, w + wide):
                inside = 0 <= x <= r
                if y >= chin and (2 <= x <= r - 1) and not back:
                    continue
                if back or not inside or y == 0 or y >= chin:
                    c = g(y) if x > -wide and x < w + wide - 1 else (GOLD[2] if y % 2 == 0 else LAPIS[1])
                    put(x, y, c, x < w or side(y))
                elif y < face.shape[0]:
                    q = face[y, x]
                    dark = q[3] == 255 and int(q[:3].sum()) < 330 and tuple(q) != INK
                    if y == eye and x in (1, 3, r):
                        put(x, y, LAPIS[1] if x != 3 else GOLD[0])
                    elif dark:
                        put(x, y, C('#1E1A3A'))
                    elif y == eye + 1 and x == 3 and w == 6:
                        put(x, y, GOLD[2])
                    else:
                        put(x, y, GOLD[0] if y > eye else GOLD[1])
        if back:
            for y in (chin + 2, chin + 3):
                for x in range(2, 4):
                    put(x, y, g(y))
        else:
            put(2, -2, C('#E5423C')), put(3, -2, GOLD[1]), put(3, -3, LAPIS[0])
            for y in range(chin, chin + 3):
                put(3, y, LAPIS[0] if y % 2 else GOLD[2])
    # A dark line round what's new.
    line = np.zeros_like(new)
    line[1:] |= new[:-1]; line[:-1] |= new[1:]; line[:, 1:] |= new[:, :-1]; line[:, :-1] |= new[:, 1:]
    line &= ~new & (out[..., 3] < 230)
    out[line] = INK
    return out


def main():
    big = Image.new('RGBA', (W * 14, (H + UP) * 5 * len(SHEETS) * 4))
    for i, name in enumerate(SHEETS):
        sheet = np.asarray(Image.open(DIR + name + '.png').convert('RGBA'))
        for kind in range(4):
            for row in range(5):
                for col in range(14):
                    f = wear(sheet[row * H:row * H + H, col * W:col * W + W], kind, row, name == 'cats' and 4 <= col < 8, sheet[:H, col * W:col * W + W])
                    big.paste(Image.fromarray(f), (col * W, ((kind * len(SHEETS) + i) * 5 + row) * (H + UP)))
    big.save(DIR + 'cat_headwear.png')


if __name__ == '__main__':
    main()
