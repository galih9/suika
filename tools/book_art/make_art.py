"""Draws the collection book (see scripts/ui/book_modal.gd). Run: python3 tools/book_art/make_art.py
Everything is 4 screen pixels a pixel.
cover.png                   128x128  the leather cover, a nine-patch with 48 pixel corners
page_left.png, page_right.png  128x128  an open page, a nine-patch with 32 pixel corners; the spine is on the inner side
ribbon_0.png to ribbon_2.png   168x112  the bookmarks: achievements, certificates, buildings
lumberjack.png              26x26 (one screen pixel a pixel)  the picture of the Lumberjack achievement"""
import os

from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "book", "")
ZOOM = 4


def rgb(s, a=255):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


def save(im, name, zoom=ZOOM):
    im.resize((im.width * zoom, im.height * zoom), Image.NEAREST).save(OUT + name)


def cover():
    n = 32
    im = Image.new("RGBA", (n, n))
    px = im.load()
    line, dark, mid, light = (rgb(c) for c in ("3E1F14", "6B3421", "8C4A2E", "A9623D"))
    gold = [rgb(c) for c in ("8A4B12", "C97F17", "F0B02C", "FFD55A")]
    for y in range(n):
        for x in range(n):
            a, b = min(x, n - 1 - x), min(y, n - 1 - y)
            if a + b < 2:
                continue
            near = min(a, b)
            if near == 0 or a + b == 2:
                c = line
            elif near == 1:
                c = light if y == 1 or x == 1 else dark
            else:
                c = mid
            if near > 0 and a + b > 2 and a + b <= 11:  # A metal corner.
                c = gold[0] if a + b == 11 else gold[3] if near == 1 and (y < 3 or x < 3) else gold[1] if near == 1 else gold[2]
            px[x, y] = c
    save(im, "cover.png")


def page(left):
    n = 32
    im = Image.new("RGBA", (n, n))
    px = im.load()
    sheet, edge, line = rgb("FFF9E8"), rgb("E9D6A8"), rgb("B08A55")
    spine = [rgb(c) for c in ("C9AE7C", "E0CB9C", "EFDFB8", "F8EDD0")]
    for y in range(n):
        for x in range(n):
            out, down = n - 1 - x, n - 1 - y
            if out + down < 2 or out + y < 1:
                continue
            c = sheet
            if out == 0 or down == 0 or y == 0:
                c = line
            elif out < 5 or down < 5:  # The pages below this one.
                c = edge if min(out, down) % 2 else sheet
                if min(out, down) == 4:
                    c = line if min(out, down) == 4 and (out == 4 or down == 4) else c
            elif x < len(spine):
                c = spine[x]
            px[x, y] = c
    save(im.transpose(Image.FLIP_LEFT_RIGHT) if left else im, "page_left.png" if left else "page_right.png")


def ribbon(i, colors):
    w, h = 42, 28
    im = Image.new("RGBA", (w, h))
    px = im.load()
    line, dark, mid, light = (rgb(c) for c in colors)

    def inside(x, y):
        notch = max(0.0, 7.0 - abs(x - (w - 1) / 2) * 0.36)
        return 0 <= x < w and 0 <= y < h - notch and min(x, w - 1 - x) + y >= 2

    for y in range(h):
        for x in range(w):
            if not inside(x, y):
                continue
            if not all(inside(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px[x, y] = line
            elif x in (3, w - 4) and y % 3 != 0 and 2 < y:
                px[x, y] = light  # The stitches.
            else:
                px[x, y] = light if y == 1 else dark if y > 20 and inside(x, y + 1) and not inside(x, y + 2) else mid
    save(im, "ribbon_%d.png" % i)


def lumberjack():
    im = Image.new("RGBA", (26, 26))
    d = ImageDraw.Draw(im)
    bark, bark_dark, bark_light = rgb("8A5A2E"), rgb("6B4220"), rgb("A8713C")
    # The stump, with two roots, on a little grass.
    d.ellipse((1, 19, 24, 24), fill=rgb("6CBF4B"))
    d.rectangle((6, 13, 18, 20), fill=bark)
    d.ellipse((6, 17, 18, 22), fill=bark)
    d.polygon([(6, 17), (3, 21), (8, 21)], fill=bark)
    d.polygon([(18, 17), (21, 21), (16, 21)], fill=bark)
    d.line((15, 15, 15, 21), fill=bark_dark)
    d.line((17, 15, 17, 20), fill=bark_dark)
    d.line((8, 15, 8, 20), fill=bark_light)
    d.line((11, 17, 11, 21), fill=bark_dark)
    d.ellipse((6, 10, 18, 15), fill=rgb("EBC98F"))
    d.ellipse((9, 11, 15, 14), outline=rgb("C99A5B"))
    # The axe: its blade is in the wood, the handle goes up to the right.
    for k in range(10):
        d.rectangle((12 + k, 10 - k, 13 + k, 10 - k), fill=rgb("D9903F"))
        d.point((13 + k, 11 - k), fill=rgb("9C5F25"))
    d.polygon([(8, 5), (12, 5), (16, 9), (15, 12), (10, 12), (8, 9)], fill=rgb("C4D2DF"))
    d.line((12, 5, 16, 9), fill=rgb("8294A6"))
    d.line((8, 5, 8, 9), fill=rgb("FFFFFF"))
    d.line((8, 9, 10, 12), fill=rgb("FFFFFF"))
    # One dark line round it all.
    src = im.copy().load()
    for y in range(26):
        for x in range(26):
            if src[x, y][3] == 0 and any(0 <= x + a < 26 and 0 <= y + b < 26 and src[x + a, y + b][3] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                im.putpixel((x, y), rgb("3B2A20"))
    save(im, "lumberjack.png", 1)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    cover()
    page(True)
    page(False)
    ribbon(0, ("7A1E2B", "A92B3C", "D5404F", "F0808A"))
    ribbon(1, ("43237A", "5F37A3", "8255C8", "B292EA"))
    ribbon(2, ("1E5A38", "2C7A4B", "3F9F63", "86D39C"))
    lumberjack()
