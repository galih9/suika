"""What cats wear when they come out of the Haunted Cat Manor, drawn over every pose of the island's cats: a pumpkin on the
head, Dracula's cape, and Frankenstein's bandage with two bolts. Writes assets/merge/cat_costumes.png, laid out like
cat_headwear.png: the sheets of MergeCustomers.WARDROBE below each other, once for each costume, in 24x26 frames. Run it
again if one of the cat sheets changes: python3 tools/haunted_manor/costumes.py"""
import os, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'desert_empire'))
from headwear import DIR, SHEETS, W, H, UP, C, INK, head_of

ORANGE = [C('#FFB648'), C('#F58A25'), C('#D9661A'), C('#A8450F')]
STEM = [C('#7DB548'), C('#4C7F33')]
NIGHT = [C('#5A4578'), C('#3C2C58'), C('#291C40')]
BLOOD = [C('#F0505A'), C('#C8283C'), C('#8E1730')]
CLOTH = [C('#FBF6E6'), C('#E2D8BE'), C('#A8997A')]
STEEL = [C('#C8D0DC'), C('#7C8798')]


def wear(p, kind, back, torso):
    out = np.zeros((H + UP, W, 4), np.uint8)
    out[UP:] = p
    at = head_of(p)
    new = np.zeros((H + UP, W), bool)

    def dot(X, Y, c):
        if 0 <= X < W and 0 <= Y < H + UP:
            out[Y, X] = c
            new[Y, X] = True

    if kind == 1:  # The cape lies over its back: dark outside, its red lining shows along the hem.
        body = np.argwhere(torso)
        for y, x in body:
            under = [yy for yy in range(y, H) if torso[yy, x]]
            low = y + 1 >= H or not torso[y + 1, x]
            top = y == 0 or not torso[y - 1, x]
            dot(x, y + UP, BLOOD[1] if low and len(under) == 1 and torso[:, x].sum() > 2 else NIGHT[0] if top else NIGHT[1])
        if len(body) and at is not None:  # It hangs down behind.
            x0 = body[:, 1].min()
            ys = [y for y, x in body if x <= x0 + 1]
            y1 = max(ys)
            for x, y, c in ((x0, y1 + 1, BLOOD[1]), (x0 - 1, y1, NIGHT[2]), (x0 - 1, y1 + 1, BLOOD[2])):
                if y + UP < H + UP and (out[y + UP, max(x, 0), 3] < 230 or tuple(out[y + UP, x]) == INK):
                    dot(x, y + UP, c)
    if at is None:
        return finish(out, new)
    hx, hy, w = at
    r, eye = w - 1, 3 if w == 6 else 2
    chin = eye + 3

    def put(x, y, c, over=True):
        X, Y = hx + x, hy + y + UP
        if 0 <= X < W and 0 <= Y < H + UP:
            old = tuple(out[Y, X])
            if over or old[3] < 255 or old == INK:
                dot(X, Y, c)

    if kind == 0:  # A round pumpkin over the whole head.
        for y in range(-1, chin + 1):
            inset = 1 if y in (-1, chin) else 0
            for x in range(-1 + inset, w + 1 - inset):
                rib = (x + 1) % 3 == 2
                c = ORANGE[2] if rib else ORANGE[0] if y <= 0 and x < w - 1 else ORANGE[1]
                if x == w or y == chin:
                    c = ORANGE[2] if not rib else ORANGE[3]
                put(x, y, c, x < w or y < eye)
        for x, y, c in ((2, -2, STEM[1]), (3, -2, STEM[0]), (4, -3, STEM[1])):
            put(x, y, c)
        if not back:  # Its cut-out face, with a candle behind it.
            k, glow = C('#3A160C'), C('#FFE27A')
            a, b = (1, 4) if w == 6 else (1, 3)
            for x in (a, b):
                put(x, eye - 1, k), put(x, eye, glow)
            put(a - 1, eye, k), put(b + 1, eye, k)
            put(0, chin - 2, k), put(r, chin - 2, k)
            for x in range(1, r):
                put(x, chin - 1, k if x != 2 else glow)
    elif kind == 1:  # The high collar, and a clasp.
        if back:
            for x in range(-1, w + 1):
                put(x, chin - 1, NIGHT[0]), put(x, chin, NIGHT[1])
            for x in (-1, w):
                put(x, chin - 2, NIGHT[0]), put(x, chin - 3, NIGHT[0])
        else:
            for x, y, c in ((-1, chin - 3, NIGHT[0]), (-1, chin - 2, NIGHT[1]), (-2, chin - 3, NIGHT[1]), (-1, chin - 1, NIGHT[1]), (0, chin, BLOOD[1]), (1, chin, BLOOD[0]), (0, chin - 1, BLOOD[1])):
                put(x, y, c)
            for x, y, c in ((w, chin - 3, NIGHT[0]), (w, chin - 2, BLOOD[1]), (r, chin, BLOOD[1]), (w, chin - 1, BLOOD[2])):
                put(x, y, c, False)
            put(2, chin, C('#FFD84A')), put(3, chin, BLOOD[1])
    else:  # Bandages round the forehead, ears free, one strip across a cheek, a loose end and bolts in the neck.
        rows = 4 if back else eye
        for y in range(0, rows):
            for x in range(0, w):
                put(x, y, CLOTH[2] if y % 2 == 1 and x != (1 if y == 1 else r - 1) else CLOTH[1] if x == r else CLOTH[0])
        if not back:
            for x, y in ((r - 1, eye), (r, eye), (r, eye + 1)):  # Over one eye.
                put(x, y, CLOTH[0] if y == eye else CLOTH[1])
            put(r - 2, eye, CLOTH[2])
        put(-1, rows - 1, CLOTH[0]), put(-2, rows, CLOTH[0]), put(-2, rows + 1, CLOTH[1])
        for x in (-1, w):
            put(x, chin - 1, STEEL[0], x < 0)
        put(-2, chin - 1, STEEL[1])
    return finish(out, new)


def finish(out, new):
    """A dark line round what's new."""
    line = np.zeros_like(new)
    line[1:] |= new[:-1]; line[:-1] |= new[1:]; line[:, 1:] |= new[:, :-1]; line[:, :-1] |= new[:, 1:]
    line &= ~new & (out[..., 3] < 230)
    out[line] = INK
    return out


def main():
    big = Image.new('RGBA', (W * 14, (H + UP) * 5 * len(SHEETS) * 3))
    outfits = np.asarray(Image.open(DIR + 'cat_outfits.png').convert('RGBA'))
    for i, name in enumerate(SHEETS):
        sheet = np.asarray(Image.open(DIR + name + '.png').convert('RGBA'))
        jumper = outfits[i * sheet.shape[0]:(i + 1) * sheet.shape[0]]  # The first look is a jumper: it shows where the body is.
        torso = (np.abs(jumper.astype(int) - sheet).sum(-1) > 0) & (sheet[..., 3] == 255)
        for kind in range(3):
            for row in range(5):
                for col in range(14):
                    cut = (slice(row * H, row * H + H), slice(col * W, col * W + W))
                    f = wear(sheet[cut], kind, name == 'cats' and 4 <= col < 8, torso[cut])
                    big.paste(Image.fromarray(f), (col * W, ((kind * len(SHEETS) + i) * 5 + row) * (H + UP)))
    big.save(DIR + 'cat_costumes.png')


if __name__ == '__main__':
    main()
