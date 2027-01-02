"""Draws the certificates of the grand buildings (see scripts/ui/certificate_modal.gd). Run: python3 tools/certificate_art/make_art.py
medals.png  36x46 a medal, in the order of Certificates.ORDER: a rosette with the building's sign, and two ribbons
paper.png   192x192  the paper they're on, 4 screen pixels a pixel, stretched as a nine-patch with 64 pixel corners"""
import math
import os

from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "certificates", "")
W, H = 36, 46


def rgb(s, a=255):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


GOLD = [rgb(c) for c in ("8A4B12", "C97F17", "F0B02C", "FFD55A", "FFF0A8")]
# The cloth of each medal, dark to light, the disc behind its sign, and the sign.
SIGNS = [
    # A note: Cat Music Festival
    (("5A2C96", "8248C4", "A877EA"), "FFF3D6", {"X": "5A2C96", "o": "8248C4"}, [
        "......XXXXXX.",
        "....XXXooooX.",
        "....XooXXXXX.",
        "....XXX....X.",
        "....X......X.",
        "....X......X.",
        "....X......X.",
        "....X...XXXX.",
        ".XXXX..XoooX.",
        "XoooX..XooXX.",
        "XooXX...XX...",
        ".XX..........",
    ]),
    # An apple: Cat Harvest Market
    (("9C3F12", "D0641C", "F2913A"), "FFF3D6", {"X": "8E1F2A", "o": "E0413F", "w": "FF9C8C", "s": "6B4220", "g": "3E8F3A", "l": "7CCB55"}, [
        "......s......",
        "......s.ggg..",
        "......sgllg..",
        "..XXX.sgg....",
        ".XoooXXXXXX..",
        "XowwoooooooX.",
        "XowoooooooooX",
        "XoooooooooooX",
        "XoooooooooooX",
        ".XoooooooooX.",
        ".XoooooooooX.",
        "..XooXXXooX..",
        "...XX...XX...",
    ]),
    # A snowy mountain: Winter Skiing Resort
    (("1F5C9E", "3389D0", "6FBDF0"), "DDF3FF", {"X": "2B4470", "o": "5F86B8", "d": "46699C", "w": "FFFFFF", "c": "BCD9F0"}, [
        "......X......",
        ".....XwX.....",
        "....XwwcX....",
        "....XwwcX....",
        "...XwwwccX.X.",
        "...XwowcdXXwX",
        "..XoowodcXwwX",
        "..XooooddXwcX",
        ".XoooooddXodX",
        ".XooooodddXdX",
        "XoooooodddXdX",
        "XXXXXXXXXXXXX",
    ]),
    # A slice of melon: Summer Melon Island
    (("0E7C74", "1FAE9C", "63D8BE"), "FFF3D6", {"X": "1F6B34", "g": "57B84B", "c": "E8F6C0", "r": "F2505A", "p": "FF8A8A", "s": "4A1C24"}, [
        "XXXXXXXXXXXXX",
        "XgcprrrrrrcgX",
        "XgcprsrrsrcgX",
        "XgcrrrrrrrcgX",
        ".XgcrsrrscgX.",
        ".XgcrrrrrcgX.",
        "..XgccrccgX..",
        "...XggcggX...",
        "....XXgXX....",
        "......X......",
    ]),
    # The ghost of a cat: Haunted Cat Manor
    (("2E3550", "4E5A80", "8390B8"), "C9D2F2", {"X": "39406A", "w": "FFFFFF", "c": "DDE4FA", "e": "2B2F4A", "p": "F2A0B8"}, [
        ".XX.....XX...",
        ".XwX...XwX...",
        ".XwwXXXwwX...",
        ".XwwwwwwwcX..",
        "XwwewwewwcX..",
        "XwwewwewwcX..",
        "XwpwwewpwcX..",
        "XwwwwwwwwcXX.",
        "XwwwwwwwwccwX",
        ".XwwwwwwwwcX.",
        ".XwXwwXwwXX..",
        "..X.XX.XX....",
    ]),
    # A tower with blue fire on top: Ancient Castle
    (("1B3A80", "2C62BE", "6C9EEC"), "E6F1FF", {"X": "2B3557", "o": "B9B3B6", "w": "E9E4DE", "d": "868292", "b": "2585DC", "c": "9DF2FF"}, [
        "......b......",
        ".....bb......",
        ".....bcb.....",
        "....bccb.....",
        ".XX.XbbX.XX..",
        ".XwXXwoXXdX..",
        ".XwooooodddX.",
        ".XXXXXXXXXX..",
        "..XwoooodX...",
        "..XwoXXodX...",
        "..XwoXXodX...",
        "..XwoXXodX...",
        ".XXXXXXXXXX..",
    ]),
    # Pyramids: Desert Cat Empire
    (("8E2A2A", "C4443A", "EC7A5C"), "BFE9F5", {"X": "7A4A1E", "o": "F2C46A", "d": "C98F3C", "s": "FFF0B0", "y": "FFB72E"}, [
        "..........yy.",
        ".....X....yy.",
        "....XsX......",
        "....XodX.....",
        "...XoodX.....",
        "...XoooddX...",
        "..XoooodXsX..",
        "..XoooodXodX.",
        ".XoooooXoodX.",
        ".XoooooXooddX",
        "XoooooXooooddX"[:13],
        "XXXXXXXXXXXXX",
    ]),
    # A gold cup: Grand Summer Tournament
    (("1F7F99", "2FAEBB", "7BE3DE"), "FFF3D6", {"X": "6E4010", "o": "FFD54A", "w": "FFF6C8", "r": "E4524F", "d": "E09A2C"}, [
        "..XXXXXXXXX..",
        "XXXwooooodXXX",
        "XoXwooooodXoX",
        "XoXworrrodXoX",
        "XooXwooodXooX",
        ".XXXwooodXXX.",
        "....XwodX....",
        ".....XoX.....",
        ".....XoX.....",
        "....XwodX....",
        "...XXXXXXX...",
        "...XrrrrrX...",
        "...XXXXXXX...",
    ]),
]


def medal(cloth, face, colors, sign):
    im = Image.new("RGBA", (W, H))
    px = im.load()
    dark, mid, light = (rgb(c) for c in cloth)
    line = tuple(int(v * 0.55) for v in dark[:3]) + (255,)
    # The ribbons: two tails that spread, each with a notch at its end.
    for side in (-1, 1):
        for y in range(24, 45):
            left = 17.5 + side * (5.5 + (y - 24) * 0.22)
            for x in range(W):
                d = (x - left) * side
                if abs(d) > 4.6 or y > 44 - max(0.0, 3.6 - abs(d)):
                    continue
                edge = abs(d) > 3.6 or y > 43 - max(0.0, 3.6 - abs(d))
                px[x, y] = line if edge else light if abs(d + 1.5) < 0.6 else mid if y > 32 else dark
    cx, cy = 17.5, 16.5
    for y in range(H):
        for x in range(W):
            dx, dy = x - cx, y - cy
            r = math.hypot(dx, dy)
            petal = 15.6 + 1.0 * math.cos(math.atan2(dy, dx) * 14.0)
            lit = -(dx + dy) / max(r, 0.1) / 1.42  # 1 at the upper left, -1 at the lower right.
            if r > petal:
                continue
            if r > petal - 1.1:
                px[x, y] = line
            elif r > 13.2:
                px[x, y] = light if lit > 0.45 else dark if lit < -0.45 else mid
            elif r > 12.4:
                px[x, y] = GOLD[0]
            elif r > 10.2:
                px[x, y] = GOLD[4] if lit > 0.8 else GOLD[3] if lit > 0.2 else GOLD[2] if lit > -0.5 else GOLD[1]
            elif r > 9.5:
                px[x, y] = GOLD[1]
            else:
                px[x, y] = rgb(face)
    w, h = len(sign[0]), len(sign)
    x0, y0 = round(cx - (w - 1) / 2), round(cy - (h - 1) / 2)
    for y, row in enumerate(sign):
        for x, c in enumerate(row):
            if c != ".":
                px[x0 + x, y0 + y] = rgb(colors[c])
    return im


def paper():
    n = 48
    im = Image.new("RGBA", (n, n))
    px = im.load()
    sheet, shade, thin = rgb("FFF9E8"), rgb("F3E3BC"), rgb("E3B95A")
    for y in range(n):
        for x in range(n):
            a, b = min(x, n - 1 - x), min(y, n - 1 - y)  # From the nearest sides.
            near, far = min(a, b), max(a, b)
            if a + b < 2:
                continue  # Round corners.
            if near == 0 or a + b == 2:
                c = GOLD[0]
            elif near < 3:
                top = y < 3 or x < 3
                c = (GOLD[3] if top else GOLD[1]) if near == 1 else GOLD[2]
            elif near == 3:
                c = GOLD[1]
            elif near == 4:
                c = shade
            elif near == 6 and far >= 12 or far == 12 and 6 <= near <= 12 or near == 12 and far == 12:
                c = thin  # The thin line goes round a square in each corner...
            elif a == b and a in (8, 9) or abs(a - 8.5) + abs(b - 8.5) <= 1.01:
                c = GOLD[2]  # ...with a stud in it.
            else:
                c = sheet
            px[x, y] = c
    return im.resize((n * 4, n * 4), Image.NEAREST)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    row = Image.new("RGBA", (W * len(SIGNS), H))
    for i, s in enumerate(SIGNS):
        assert all(len(r) == len(s[3][0]) for r in s[3]), i
        row.paste(medal(*s), (i * W, 0))
    row.save(OUT + "medals.png")
    paper().save(OUT + "paper.png")
