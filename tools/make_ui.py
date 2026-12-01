#!/usr/bin/env python3
"""Éléments d'interface (cadres 9-slice, boutons, jauges, étoiles, icônes, curseur), enseigne néon et décors annexes."""
import random
from pathlib import Path
from PIL import Image, ImageFilter
import make_sprites as ms
from make_sprites import px, rect, ellipse, shade, outline

OUT = ms.OUT

GOLD = (222, 176, 64)
GOLD_L = (255, 226, 140)
GOLD_D = (130, 90, 34)
VEL = (34, 14, 30)
VEL2 = (46, 18, 38)
WINE = (104, 22, 44)
CREAM = (240, 226, 190)
INK = (22, 14, 26)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def panel_velvet():
    n = 32
    im = Image.new("RGBA", (n, n), VEL + (255,))
    r = random.Random(4)
    for y in range(n):
        for x in range(n):
            if (x + y) % 6 == 0:
                im.putpixel((x, y), VEL2 + (255,))
    # contour
    rect(im, 0, 0, n - 1, 0, INK); rect(im, 0, n - 1, n - 1, n - 1, INK)
    rect(im, 0, 0, 0, n - 1, INK); rect(im, n - 1, 0, n - 1, n - 1, INK)
    # anneau or
    rect(im, 1, 1, n - 2, 2, GOLD); rect(im, 1, n - 3, n - 2, n - 2, GOLD)
    rect(im, 1, 1, 2, n - 2, GOLD); rect(im, n - 3, 1, n - 2, n - 2, GOLD)
    rect(im, 1, 1, n - 2, 1, GOLD_L); rect(im, 1, 1, 1, n - 2, GOLD_L)
    rect(im, 1, n - 2, n - 2, n - 2, GOLD_D); rect(im, n - 2, 1, n - 2, n - 2, GOLD_D)
    # filet vin
    rect(im, 3, 3, n - 4, 3, WINE); rect(im, 3, n - 4, n - 4, n - 4, WINE)
    rect(im, 3, 3, 3, n - 4, WINE); rect(im, n - 4, 3, n - 4, n - 4, WINE)
    # losanges de coin
    for cx, cy in ((5, 5), (n - 6, 5), (5, n - 6), (n - 6, n - 6)):
        for k in range(-2, 3):
            px(im, cx + k, cy + (2 - abs(k)), GOLD_L)
            px(im, cx + k, cy - (2 - abs(k)), GOLD_L)
        px(im, cx, cy, WINE)
    # coins coupés
    for (x, y) in ((0, 0), (n - 1, 0), (0, n - 1), (n - 1, n - 1)):
        im.putpixel((x, y), (0, 0, 0, 0))
    return im


def panel_slim():
    n = 24
    im = Image.new("RGBA", (n, n), VEL + (255,))
    for y in range(n):
        for x in range(n):
            if (x + y) % 6 == 0:
                im.putpixel((x, y), VEL2 + (255,))
    rect(im, 0, 0, n - 1, n - 1, INK)
    rect(im, 1, 1, n - 2, n - 2, GOLD_D)
    rect(im, 2, 2, n - 3, n - 3, VEL)
    for y in range(2, n - 2):
        for x in range(2, n - 2):
            if (x + y) % 6 == 0:
                im.putpixel((x, y), VEL2 + (255,))
    rect(im, 1, 1, n - 2, 1, GOLD); rect(im, 1, 1, 1, n - 2, GOLD)
    for (x, y) in ((0, 0), (n - 1, 0), (0, n - 1), (n - 1, n - 1)):
        im.putpixel((x, y), (0, 0, 0, 0))
    return im


def panel_paper():
    n = 32
    im = Image.new("RGBA", (n, n), CREAM + (255,))
    r = random.Random(8)
    for y in range(n):
        for x in range(n):
            v = r.randint(-4, 4)
            im.putpixel((x, y), (CREAM[0] + v, CREAM[1] + v, CREAM[2] + v, 255))
    rect(im, 0, 0, n - 1, 0, (170, 150, 120)); rect(im, 0, n - 1, n - 1, n - 1, (170, 150, 120))
    rect(im, 0, 0, 0, n - 1, (170, 150, 120)); rect(im, n - 1, 0, n - 1, n - 1, (170, 150, 120))
    for i in range(3, n - 3, 4):  # perforations
        px(im, 2, i, (190, 170, 140)); px(im, n - 3, i, (190, 170, 140))
    return im


def button(kind, state):
    n = 24
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    if kind == "gold":
        top, bot, hi, lo = {"n": ((246, 206, 100), (196, 142, 52), (255, 238, 170), (124, 82, 30)),
                            "h": ((255, 226, 130), (214, 160, 64), (255, 248, 200), (140, 96, 36)),
                            "p": ((176, 126, 46), (214, 160, 64), (130, 90, 34), (255, 226, 130)),
                            "d": ((120, 112, 110), (92, 86, 86), (140, 134, 132), (64, 60, 62))}[state]
    else:
        top, bot, hi, lo = {"n": ((150, 28, 50), (104, 18, 38), (214, 90, 110), (60, 8, 24)),
                            "h": ((178, 40, 64), (126, 24, 46), (240, 120, 140), (70, 10, 28)),
                            "p": ((90, 14, 32), (120, 22, 44), (60, 8, 24), (200, 80, 100)),
                            "d": ((100, 90, 94), (80, 72, 76), (120, 112, 116), (56, 50, 54))}[state]
    rect(im, 1, 0, n - 2, n - 1, INK)
    rect(im, 0, 1, n - 1, n - 2, INK)
    for y in range(1, n - 1):
        c = lerp(top, bot, (y - 1) / (n - 3))
        rect(im, 1, y, n - 2, y, c)
    rect(im, 2, 1, n - 3, 1, hi)
    rect(im, 1, 2, 1, n - 3, hi)
    rect(im, 2, n - 2, n - 3, n - 2, lo)
    rect(im, n - 2, 2, n - 2, n - 3, lo)
    if kind == "red":
        for x in range(2, n - 2, 2):
            px(im, x, 2, GOLD)
    return im


def bar_back():
    im = Image.new("RGBA", (16, 8), (0, 0, 0, 0))
    rect(im, 0, 0, 15, 7, INK)
    rect(im, 1, 1, 14, 6, GOLD_D)
    rect(im, 2, 2, 13, 5, (20, 8, 18))
    return im


def bar_fill(c):
    im = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    for y in range(8):
        rect(im, 0, y, 7, y, lerp(shade(c, 1.25), shade(c, 0.7), y / 7))
    return im


STAR = ["....#....", "....#....", "...###...", "...###...", "#########", ".#######.", "..#####..", "..#####..", ".###.###.", ".##...##.", "##.....##"]


def star(kind):
    w = len(STAR[0])
    im = Image.new("RGBA", (w + 2, len(STAR) + 2), (0, 0, 0, 0))
    for y, row in enumerate(STAR):
        for x, c in enumerate(row):
            if c == "#":
                if kind == "full" or (kind == "half" and x < w // 2 + 1):
                    col = lerp(GOLD_L, GOLD, y / len(STAR))
                else:
                    col = (60, 40, 56)
                px(im, x + 1, y + 1, col)
    outline(im, (16, 8, 18))
    return im


def icon(name):
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    c = GOLD_L
    if name == "pause":
        rect(im, 4, 3, 6, 12, c); rect(im, 9, 3, 11, 12, c)
    elif name == "p1":
        for k in range(8):
            rect(im, 5 + k // 2 * 0 + 0, 3 + k, 5 + (7 - abs(k - 4) * 2 if False else 0), 3 + k, c)
        for y in range(3, 13):
            w = 7 - abs(y - 7) * 7 // 5
            rect(im, 5, y, 5 + max(w, 0), y, c)
    elif name in ("p2", "p4"):
        n = 2 if name == "p2" else 3
        off = 0 if name == "p2" else -2
        for i in range(n):
            for y in range(4, 12):
                w = 3 - abs(y - 7) * 3 // 4
                rect(im, 3 + off + i * 4, y, 3 + off + i * 4 + max(w, 0), y, c)
    elif name == "mop":
        rect(im, 10, 1, 11, 9, (170, 130, 90))
        rect(im, 4, 9, 13, 14, (230, 230, 220))
        for x in range(4, 14, 2):
            px(im, x, 14, (190, 190, 180)); px(im, x, 15, (190, 190, 180))
    elif name == "wrench":
        for k in range(8):
            rect(im, 3 + k, 12 - k, 4 + k, 13 - k, (210, 214, 224))
        rect(im, 9, 2, 12, 5, (210, 214, 224)); rect(im, 10, 2, 11, 3, (0, 0, 0, 0))
    elif name == "coins":
        ellipse(im, 6, 10, 4, 3, GOLD); ellipse(im, 10, 7, 4, 3, GOLD_L); ellipse(im, 10, 7, 2, 1, GOLD)
    elif name == "person":
        ellipse(im, 8, 5, 3, 3, c); rect(im, 4, 9, 11, 14, c)
    elif name == "hammer":
        rect(im, 7, 5, 8, 14, (170, 130, 90)); rect(im, 3, 2, 12, 5, (200, 204, 214))
    elif name == "speech":
        rect(im, 2, 3, 13, 10, c); rect(im, 4, 11, 6, 13, c)
    elif name == "gift":
        rect(im, 3, 7, 12, 14, (200, 50, 80)); rect(im, 3, 5, 12, 7, (230, 70, 100)); rect(im, 7, 5, 8, 14, GOLD_L)
    elif name == "check":
        for k in range(3):
            px(im, 3 + k, 8 + k, (110, 230, 140)); px(im, 3 + k, 9 + k, (110, 230, 140))
        for k in range(6):
            px(im, 6 + k, 10 - k, (110, 230, 140)); px(im, 6 + k, 11 - k, (110, 230, 140))
    elif name == "cross":
        for k in range(8):
            px(im, 4 + k, 4 + k, (230, 90, 90)); px(im, 11 - k, 4 + k, (230, 90, 90))
    elif name == "moon":
        ellipse(im, 8, 8, 5, 5, c); ellipse(im, 11, 6, 4, 4, (0, 0, 0, 0))
    elif name == "sun":
        ellipse(im, 8, 8, 3, 3, c)
        for dx, dy in ((0, -6), (0, 6), (-6, 0), (6, 0), (4, 4), (-4, -4), (4, -4), (-4, 4)):
            px(im, 8 + dx, 8 + dy, c)
    elif name == "cart":
        rect(im, 3, 4, 13, 10, c); ellipse(im, 5, 13, 1, 1, c); ellipse(im, 11, 13, 1, 1, c)
    outline(im, (16, 8, 18))
    return im


ICON_NAMES = ["pause", "p1", "p2", "p4", "mop", "wrench", "coins", "person", "hammer", "speech", "gift", "check", "cross", "moon", "sun", "cart"]


def cursor():
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    shape = ["#...........", "##..........", "#.#.........", "#..#........", "#...#.......", "#....#......",
             "#.....#.....", "#......#....", "#.......#...", "#....#####..", "#..#.#......", "#.#..#......", "##....#....."]
    for y, row in enumerate(shape):
        for x, c in enumerate(row):
            if c == "#":
                px(im, x + 1, y + 1, GOLD_L)
    # remplissage
    for y in range(2, 11):
        for x in range(2, 9):
            if im.getpixel((x, y))[3] == 0 and im.getpixel((x - 1, y))[3] > 0 and x - 1 < 9:
                pass
    outline(im, (16, 8, 18))
    return im


# ---------------------------------------------------------------- enseigne néon
def neon_letter(ch, color, lit=True):
    from make_font import raster
    rows = raster(ch)
    S = 6
    w = len(rows[0])
    top = min(i for i, r in enumerate(rows) if "#" in r)
    bot = max(i for i, r in enumerate(rows) if "#" in r)
    pad = 12
    W = w * S + pad * 2
    H = (bot - top + 1) * S + pad * 2
    base = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    tube = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for y in range(top, bot + 1):
        for x, c in enumerate(rows[y]):
            if c == "#":
                x0 = pad + x * S
                y0 = pad + (y - top) * S
                if lit:
                    rect(tube, x0 + 1, y0 + 1, x0 + S - 2, y0 + S - 2, color)
                    rect(tube, x0 + 2, y0 + 2, x0 + S - 3, y0 + S - 3, (255, 245, 250))
                else:
                    rect(tube, x0 + 1, y0 + 1, x0 + S - 2, y0 + S - 2, (70, 40, 60))
                    rect(tube, x0 + 2, y0 + 2, x0 + S - 3, y0 + S - 3, (96, 60, 84))
    if lit:
        glow = tube.filter(ImageFilter.GaussianBlur(5))
        glow2 = tube.filter(ImageFilter.GaussianBlur(2))
        base.alpha_composite(glow)
        base.alpha_composite(glow)
        base.alpha_composite(glow2)
    base.alpha_composite(tube)
    return base


def logo_letters():
    pink = (255, 70, 150)
    cyan = (70, 220, 255)
    for ch, col, tag in (("C", pink, "C"), ("S", cyan, "S"), ("N", pink, "N"), ("O", cyan, "O"), ("A", pink, "A"), ("I", cyan, "I")):
        neon_letter(ch, col, True).save(OUT / f"logo_{tag}.png")
        neon_letter(ch, col, False).save(OUT / f"logo_{tag}_off.png")
    # tube du « _ » cassé
    from make_font import raster
    neon_letter("_", (255, 70, 150), False).save(OUT / "logo_gap.png")


# ---------------------------------------------------------------- décors annexes
def extra_tiles():
    # rue mouillée
    r = random.Random(21)
    st = Image.new("RGBA", (32, 32), (0, 0, 0, 255))
    for y in range(32):
        for x in range(32):
            v = 34 + r.randint(-4, 4)
            st.putpixel((x, y), (v, v, v + 8, 255))
    for k in range(3):
        y = r.randint(6, 28)
        rect(st, r.randint(0, 10), y, r.randint(14, 30), y, (70, 66, 96))
    rect(st, 0, 0, 31, 3, (92, 88, 100))
    rect(st, 0, 3, 31, 3, (60, 56, 70))
    st.save(OUT / "street.png")
    # case d'achat (fantôme)
    gh = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    for i in range(3, 29, 4):
        rect(gh, i, 3, i + 1, 3, (222, 176, 64, 150)); rect(gh, i, 28, i + 1, 28, (222, 176, 64, 150))
        rect(gh, 3, i, 3, i + 1, (222, 176, 64, 150)); rect(gh, 28, i, 28, i + 1, (222, 176, 64, 150))
    rect(gh, 14, 10, 17, 21, (255, 226, 140, 200)); rect(gh, 10, 14, 21, 17, (255, 226, 140, 200))
    gh.save(OUT / "buy_spot.png")
    # plante
    pl = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    rect(pl, 10, 20, 21, 29, (170, 84, 52)); rect(pl, 9, 19, 22, 21, (200, 110, 70)); rect(pl, 11, 22, 20, 23, (120, 60, 40))
    for (cx, cy, rx, ry) in ((16, 10, 7, 7), (10, 14, 5, 5), (22, 14, 5, 5), (16, 6, 4, 5)):
        ellipse(pl, cx, cy, rx, ry, (60, 150, 80))
    for (cx, cy) in ((14, 9), (19, 12), (10, 14)):
        ellipse(pl, cx, cy, 2, 2, (100, 190, 110))
    outline(pl)
    pl.save(OUT / "plant.png")
    # poubelle
    b = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    rect(b, 10, 10, 21, 29, (120, 126, 140)); rect(b, 9, 8, 22, 10, (150, 156, 170))
    for x in (12, 15, 18):
        rect(b, x, 13, x, 27, (90, 96, 108))
    outline(b)
    b.save(OUT / "bin.png")
    # déchets au sol (2 variantes)
    d = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
    for k, pts in enumerate((((10, 20), (14, 22), (18, 19)), ((12, 18), (17, 21), (20, 20)))):
        for (x, y) in pts:
            rect(d, x + k * 32, y, x + k * 32 + 2, y + 1, (210, 200, 170))
        ellipse(d, 22 + k * 32, 22, 2, 2, (120, 190, 220))
    d.save(OUT / "dirt.png")
    # lampadaire
    l = Image.new("RGBA", (32, 64), (0, 0, 0, 0))
    rect(l, 15, 12, 16, 63, (40, 40, 54)); rect(l, 10, 8, 21, 12, (40, 40, 54)); ellipse(l, 15, 6, 5, 4, (255, 214, 120))
    outline(l)
    l.save(OUT / "lamp.png")
    # goutte de pluie / étincelle
    Image.new("RGBA", (1, 6), (150, 170, 220, 160)).save(OUT / "rain.png")
    Image.new("RGBA", (2, 2), (255, 240, 130, 255)).save(OUT / "spark.png")
    # lueur ronde pour les lumières
    gl = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    for y in range(128):
        for x in range(128):
            dd = ((x - 63.5) ** 2 + (y - 63.5) ** 2) ** 0.5 / 64.0
            if dd < 1:
                a = int(255 * (1 - dd) ** 1.6)
                gl.putpixel((x, y), (255, 255, 255, a))
    gl.save(OUT / "light.png")


def main():
    ms.save_tiles()
    ms.machine_sheet()
    ms.PALS["caissier"] = dict(shirt=(168, 36, 52), pants=(30, 30, 40), hair=(40, 30, 30), skin=ms.SKIN[1])
    ms.PALS["technicien"] = dict(shirt=(60, 100, 170), pants=(50, 64, 100), hair=(110, 70, 40), skin=ms.SKIN[0])
    for k, v in ms.PALS.items():
        ms.char_sheet(k, v)
    panel_velvet().save(OUT / "ui_panel.png")
    panel_slim().save(OUT / "ui_panel_slim.png")
    panel_paper().save(OUT / "ui_paper.png")
    for kind in ("gold", "red"):
        for s in "nhpd":
            button(kind, s).save(OUT / f"ui_btn_{kind}_{s}.png")
    bar_back().save(OUT / "ui_bar_back.png")
    for name, col in (("gold", GOLD), ("green", (84, 200, 120)), ("red", (220, 70, 70)), ("cyan", (80, 210, 240)), ("pink", (240, 90, 170))):
        bar_fill(col).save(OUT / f"ui_bar_{name}.png")
    for k in ("full", "half", "empty"):
        star(k).save(OUT / f"ui_star_{k}.png")
    sheet = Image.new("RGBA", (16 * len(ICON_NAMES), 16), (0, 0, 0, 0))
    for i, n in enumerate(ICON_NAMES):
        sheet.paste(icon(n), (i * 16, 0))
    sheet.save(OUT / "ui_icons.png")
    cursor().save(OUT / "ui_cursor.png")
    logo_letters()
    extra_tiles()
    print("ui ok")


if __name__ == "__main__":
    main()
