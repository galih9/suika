"""Draws assets/tournament/frenzy_menu.png (140x56): the picture of Frenzy in the stadium's menu. A dragonfruit in
flames, fruits and a bomb falling around it, like the leaderboard icon. The fruits are the game's own.
Run from the project folder: python3 tools/summer_tournament/frenzy_menu.py"""
import math
import os
from PIL import Image, ImageDraw

W, H = 140, 56
SHEET = Image.open("assets/suika_fruits_spritesheet.png").convert("RGBA")
FRUITS = {"berry": (2, 10), "cherry": (14, 12), "strawberry": (28, 14), "grape": (44, 16), "kiwi": (62, 18), "lime": (82, 20), "orange": (104, 24), "persimmon": (130, 28), "apple": (160, 32), "dragon": (274, 44)}


def fruit(name):
    x, n = FRUITS[name]
    return SHEET.crop((x, 66 - n, x + n, 66))


def main():
    im = Image.new("RGBA", (W, H))
    px = im.load()
    cx, cy = 70, 34
    for y in range(H):
        for x in range(W):
            ray = math.floor((math.atan2(y - cy, x - cx) / math.tau + 0.02) * 18) % 2
            px[x, y] = (196, 32, 104, 255) if ray else (220, 48, 126, 255)
    d = ImageDraw.Draw(im)
    # Flames behind the big one, from the outside in: [half width, top] of each tongue.
    tongues = [(-31, 30), (-24, 20), (-13, 12), (0, 8), (12, 13), (23, 19), (31, 29)]
    for color, grow in (((255, 246, 232), 1), ((240, 72, 32), 0), ((255, 158, 44), -5)):
        for x, top in tongues:
            w = 9 + grow
            d.polygon([(cx + x * (1 + grow * 0.012) - w, H), (cx + x * 1.04, top - grow * 1.6), (cx + x * (1 + grow * 0.012) + w, H)], fill=color + (255,))
    big = fruit("dragon")
    im.alpha_composite(big, (cx - 22, 15))
    for name, x, y in (("orange", 6, 30), ("grape", 26, 12), ("cherry", 9, 11), ("lime", 112, 33), ("strawberry", 101, 12), ("berry", 124, 17)):
        f = fruit(name)
        for i in range(3):  # How fast they fall.
            sx = x + f.width // 4 + i * f.width // 4
            d.line([(sx, y - 6 + (i % 2) * 2), (sx, y - 2)], fill=(255, 190, 214, 255))
        im.alpha_composite(f, (x, y))
    bomb = Image.open("assets/powerup_bomb.png").convert("RGBA")
    im.alpha_composite(bomb, (88, 39))
    for bx, by in ((46, 9), (132, 9)):  # Lightning.
        for x, y in ((3, 0), (2, 1), (3, 1), (1, 2), (2, 2), (1, 3), (2, 3), (3, 3), (4, 3), (3, 4), (2, 5), (1, 6)):
            px[bx + x, by + y] = (255, 226, 74, 255)
    os.makedirs("assets/tournament", exist_ok=True)
    im.save("assets/tournament/frenzy_menu.png")


if __name__ == "__main__":
    main()
