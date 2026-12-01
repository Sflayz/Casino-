#!/usr/bin/env python3
"""Génère les sprites pixel art 32x32 du prototype (placeholders originaux, dessinés en code).
Sortie : ../assets/*.png  (remplaçables plus tard par du vrai pixel art Aseprite).
"""
import random
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parent.parent / "assets"
OUT.mkdir(exist_ok=True)
T = 32


def px(img, x, y, c):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c if len(c) == 4 else c + (255,))


def rect(img, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px(img, x, y, c)


def ellipse(img, cx, cy, rx, ry, c):
    for y in range(cy - ry, cy + ry + 1):
        for x in range(cx - rx, cx + rx + 1):
            if ((x - cx) / max(rx, 0.5)) ** 2 + ((y - cy) / max(ry, 0.5)) ** 2 <= 1.0:
                px(img, x, y, c)


def shade(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c[:3])


def outline(img, col=(22, 14, 26)):
    """Contour 1 px autour des pixels opaques (4 voisins)."""
    w, h = img.size
    src = img.copy()
    for y in range(h):
        for x in range(w):
            if src.getpixel((x, y))[3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and src.getpixel((nx, ny))[3] > 200:
                        img.putpixel((x, y), col + (255,))
                        break


# ------------------------------------------------------------------ personnages
SKIN = [(238, 196, 160), (214, 160, 120), (166, 112, 80), (120, 78, 54)]
PALS = {
    "curieux": dict(shirt=(60, 150, 160), pants=(50, 60, 90), hair=(70, 50, 30), skin=SKIN[0]),
    "habitue": dict(shirt=(150, 110, 60), pants=(60, 50, 50), hair=(150, 150, 150), skin=SKIN[1]),
    "mauvais_perdant": dict(shirt=(170, 50, 50), pants=(40, 40, 50), hair=(30, 30, 30), skin=SKIN[2]),
    "voyageur": dict(shirt=(70, 80, 120), pants=(30, 30, 40), hair=(100, 70, 40), skin=SKIN[1]),
    "avatar": dict(shirt=(212, 170, 60), pants=(34, 30, 44), hair=(60, 30, 20), skin=SKIN[1]),
}


def draw_char(pal, d, step=0, pose=None):
    im = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    skin, shirt, pants, hair = pal["skin"], pal["shirt"], pal["pants"], pal["hair"]
    dark = shade(shirt, 0.7)
    head_dy = 1 if pose == "sad" else 0
    if pose == "angry":
        skin = tuple(min(255, int(v * 1.0)) if i == 0 else int(v * 0.8) for i, v in enumerate(skin))
    # jambes
    if d in "du":
        l_end, r_end = (28, 27) if step == 0 else ((27, 28) if step == 1 else (28, 28))
        rect(im, 13, 23, 15, l_end, pants)
        rect(im, 17, 23, 19, r_end, pants)
        rect(im, 13, l_end, 15, l_end, (30, 24, 30))
        rect(im, 17, r_end, 19, r_end, (30, 24, 30))
    else:
        if step == 0:
            rect(im, 12, 23, 14, 28, pants)
            rect(im, 18, 23, 20, 28, shade(pants, 0.8))
        else:
            rect(im, 15, 23, 18, 28, pants)
        rect(im, 12 if step == 0 else 15, 28, 14 if step == 0 else 18, 28, (30, 24, 30))
        if step == 2:
            rect(im, 14, 23, 18, 28, pants)
    # corps
    rect(im, 11, 15, 20, 23, shirt)
    rect(im, 11, 22, 20, 23, dark)
    rect(im, 15, 15, 16, 22, shade(shirt, 1.12)) if d in "du" else None
    # bras
    sw = 1 if step == 1 else 0
    if pose == "happy":
        rect(im, 8, 8, 10, 15, shirt)
        rect(im, 21, 8, 23, 15, shirt)
        rect(im, 8, 6, 10, 8, skin)
        rect(im, 21, 6, 23, 8, skin)
    elif pose == "play":
        rect(im, 9, 16, 10, 22, shirt)
        up = 1 if step else 0
        rect(im, 21, 11 + up, 22, 19, shirt)
        rect(im, 21, 9 + up, 22, 10 + up, skin)
    elif pose == "angry":
        rect(im, 9, 16, 10, 21, shirt)
        rect(im, 21, 16, 22, 21, shirt)
        rect(im, 9, 22, 10, 23, skin)
        rect(im, 21, 22, 22, 23, skin)
    elif d in "du":
        rect(im, 9, 16 + sw, 10, 21 + sw, shirt)
        rect(im, 21, 16 + (1 - sw), 22, 21 + (1 - sw), shirt)
        rect(im, 9, 22 + sw, 10, 22 + sw, skin)
        rect(im, 21, 22 + (1 - sw), 22, 22 + (1 - sw), skin)
    else:
        ax = 14 if step == 0 else 15
        rect(im, ax, 16, ax + 2, 21, dark)
        rect(im, ax, 22, ax + 2, 22, skin)
    # tête
    hy = head_dy
    rect(im, 12, 6 + hy, 19, 14 + hy, skin)
    if d == "d":
        rect(im, 12, 5 + hy, 19, 8 + hy, hair)
        rect(im, 12, 8 + hy, 12, 9 + hy, hair)
        rect(im, 19, 8 + hy, 19, 9 + hy, hair)
        eye = (255, 255, 255)
        for ex in (14, 17):
            px(im, ex, 10 + hy, (24, 20, 30))
        if pose == "happy":
            rect(im, 14, 12 + hy, 17, 12 + hy, (24, 20, 30))
            px(im, 13, 11 + hy, (24, 20, 30))
            px(im, 18, 11 + hy, (24, 20, 30))
        elif pose == "angry":
            for ex in (13, 14):
                px(im, ex + 0, 9 + hy, (150, 20, 20))
            for ex in (17, 18):
                px(im, ex, 9 + hy, (150, 20, 20))
            rect(im, 14, 12 + hy, 17, 12 + hy, (120, 20, 20))
        elif pose == "sad":
            rect(im, 14, 12 + hy, 17, 12 + hy, (24, 20, 30))
            px(im, 14, 13 + hy, (24, 20, 30))
            px(im, 17, 13 + hy, (24, 20, 30))
        else:
            rect(im, 15, 12 + hy, 16, 12 + hy, shade(skin, 0.6))
    elif d == "u":
        rect(im, 12, 5 + hy, 19, 13 + hy, hair)
    elif d == "l":
        rect(im, 12, 5 + hy, 19, 8 + hy, hair)
        rect(im, 15, 8 + hy, 19, 12 + hy, hair)
        px(im, 13, 10 + hy, (24, 20, 30))
    else:
        rect(im, 12, 5 + hy, 19, 8 + hy, hair)
        rect(im, 12, 8 + hy, 16, 12 + hy, hair)
        px(im, 18, 10 + hy, (24, 20, 30))
    # accessoires
    if pal.get("long") and d in "du":
        rect(im, 11, 8 + hy, 12, 15 + hy, hair)
        rect(im, 19, 8 + hy, 20, 15 + hy, hair)
    if pal.get("long") and d in "lr":
        rect(im, 17 if d == "l" else 12, 8 + hy, 19 if d == "l" else 14, 15 + hy, hair)
    if pal.get("hat"):
        hc = pal["hat"]
        rect(im, 11, 4 + hy, 20, 6 + hy, hc)
        rect(im, 12, 3 + hy, 19, 3 + hy, shade(hc, 1.15))
        if d == "d":
            rect(im, 11, 7 + hy, 20, 7 + hy, shade(hc, 0.7))
        elif d == "l":
            rect(im, 9, 7 + hy, 20, 7 + hy, shade(hc, 0.7))
        elif d == "r":
            rect(im, 11, 7 + hy, 22, 7 + hy, shade(hc, 0.7))
    if pal.get("glasses") and d == "d":
        for ex in (13, 17):
            rect(im, ex, 9 + hy, ex + 2, 10 + hy, (190, 215, 235))
            px(im, ex + 1, 10 + hy, (24, 20, 30))
    if pal.get("tie") and d == "d" and pose != "play":
        rect(im, 15, 15, 16, 19, pal["tie"])
    if pal.get("apron") and d in "du":
        rect(im, 12, 17, 19, 23, pal["apron"])
    if pal.get("badge") and d == "d":
        rect(im, 12, 16, 13, 17, pal["badge"])
    if pose == "mop":
        rect(im, 22, 10, 23, 26, (150, 110, 70))
        mx = 18 + step * 3
        rect(im, mx, 26, mx + 5, 28, (235, 235, 225))
        rect(im, mx, 28, mx + 5, 28, (190, 190, 180))
    outline(im)
    # ombre
    sh = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    ellipse(sh, 16, 29, 7, 2, (0, 0, 0, 70))
    sh.alpha_composite(im)
    return sh


def char_sheet(name, pal):
    frames = []
    for d in "dulr":
        for s in (0, 2, 1, 2):
            frames.append(draw_char(pal, d, s))
    frames += [draw_char(pal, "u", 0, "play"), draw_char(pal, "u", 1, "play")]
    frames += [draw_char(pal, "d", 0, "happy"), draw_char(pal, "d", 0, "angry"), draw_char(pal, "d", 0, "sad")]
    frames += [draw_char(pal, "d", 0, "mop"), draw_char(pal, "d", 1, "mop")]
    sheet = Image.new("RGBA", (T * len(frames), T), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        sheet.paste(f, (i * T, 0))
    sheet.save(OUT / f"char_{name}.png")
    return sheet


# ------------------------------------------------------------------ machine à sous
def draw_machine(state, f):
    im = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    rnd = random.Random(7)
    body = (150, 74, 46)
    rect(im, 5, 3, 26, 29, body)
    rect(im, 5, 3, 6, 29, shade(body, 0.75))
    rect(im, 25, 3, 26, 29, shade(body, 0.7))
    rect(im, 5, 3, 26, 4, shade(body, 1.2))
    for _ in range(14):  # taches de rouille
        x, y = rnd.randint(6, 25), rnd.randint(5, 28)
        px(im, x, y, (110, 50, 30))
        px(im, x + 1, y, (96, 44, 28))
    # bandeau 777
    rect(im, 8, 5, 23, 8, (30, 22, 30))
    for i, x in enumerate((9, 14, 19)):
        c = (230, 190, 60) if state != "broken" else (90, 80, 60)
        rect(im, x, 6, x + 3, 6, c)
        rect(im, x + 2, 7, x + 3, 7, c)
    # écran
    rect(im, 8, 10, 23, 19, (18, 14, 22))
    cells = [(9, 10), (14, 15), (19, 20)]
    if state == "idle":
        for a, b in cells:
            rect(im, a, 11, b + 2, 18, (210, 200, 180))
            rect(im, a + 1, 13, b + 1, 13, (190, 40, 40))
            rect(im, b, 14, b + 1, 17, (190, 40, 40))
    elif state == "active":
        pal = [(200, 60, 60), (60, 160, 70), (230, 190, 60), (80, 110, 200)]
        for i, (a, b) in enumerate(cells):
            rect(im, a, 11, b + 2, 18, (230, 230, 220))
            for k in range(4):
                c = pal[(k + i + f) % 4]
                rect(im, a, 11 + 2 * k + (f % 2), b + 2, 11 + 2 * k + (f % 2), c)
                rect(im, a + 1, 12 + 2 * k - (f % 2), b + 1, 12 + 2 * k - (f % 2), shade(c, 0.8))
    elif state == "win":
        glow = (255, 225, 90) if f == 0 else (255, 250, 170)
        rect(im, 8, 10, 23, 19, glow)
        for a, b in cells:
            rect(im, a, 11, b + 2, 18, (255, 245, 200))
            rect(im, a + 1, 12, b + 1, 17, (220, 60, 50))
            rect(im, a + 1, 14, b + 1, 14, (255, 255, 255))
    else:  # broken
        rect(im, 8, 10, 23, 19, (10, 8, 12))
        for x, y in ((11, 11), (12, 12), (13, 13), (14, 14), (15, 15), (20, 11), (19, 12), (18, 14)):
            px(im, x, y, (70, 70, 80))
    # panneau boutons
    rect(im, 8, 21, 23, 24, (60, 40, 40))
    for i, x in enumerate((10, 15, 20)):
        c = [(200, 50, 50), (60, 150, 60), (220, 190, 60)][i]
        if state == "broken":
            c = shade(c, 0.4)
        rect(im, x, 22, x + 2, 23, c)
    # plateau
    rect(im, 8, 26, 23, 28, (30, 24, 28))
    rect(im, 10, 27, 21, 27, (60, 50, 50))
    # levier
    rect(im, 27, 9, 28, 17, (170, 170, 175))
    ellipse(im, 28, 8, 2, 2, (200, 50, 50))
    if state == "win":
        for (x, y) in (((8, 29), (20, 29), (14, 30)) if f == 0 else ((10, 30), (17, 29), (23, 30))):
            ellipse(im, x, y, 2, 1, (250, 205, 60))
        for x in (6, 25):
            px(im, x, 9 if f == 0 else 11, (255, 250, 200))
    if state == "broken":
        sparks = [((9, 1), (22, 3), (15, 2)), ((11, 2), (20, 0), (24, 3))][f % 2]
        for x, y in sparks:
            px(im, x, y, (255, 240, 120))
            px(im, x + 1, y + 1, (255, 150, 60))
        px(im, 6 + 6 * (f % 2), 0, (110, 110, 120, 200))
    outline(im)
    sh = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    ellipse(sh, 16, 30, 11, 1, (0, 0, 0, 60))
    sh.alpha_composite(im)
    return sh


def machine_sheet():
    frames = [draw_machine("idle", 0), draw_machine("active", 0), draw_machine("active", 1),
              draw_machine("win", 0), draw_machine("win", 1),
              draw_machine("broken", 0), draw_machine("broken", 1)]
    sheet = Image.new("RGBA", (T * len(frames), T), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        sheet.paste(f, (i * T, 0))
    sheet.save(OUT / "machine_777.png")
    return sheet


# ------------------------------------------------------------------ décor
def tile_concrete(seed, cracked):
    r = random.Random(seed)
    im = Image.new("RGBA", (T, T), (0, 0, 0, 255))
    for y in range(T):
        for x in range(T):
            v = 84 + r.randint(-6, 6)
            im.putpixel((x, y), (v, v - 2, v + 4, 255))
    if cracked:
        x, y = r.randint(4, 12), 0
        while y < T:
            px(im, x, y, (40, 38, 46))
            y += 1
            x += r.choice((-1, 0, 1))
            if r.random() < 0.15:
                px(im, x + 1, y, (40, 38, 46))
    for gx in (0, 31):
        for y in range(T):
            px(im, gx, y, (70, 68, 76))
    for x in range(T):
        px(im, x, 0, (96, 94, 102))
    return im


def tile_carpet():
    im = Image.new("RGBA", (T, T), (0, 0, 0, 255))
    r = random.Random(3)
    for y in range(T):
        for x in range(T):
            v = r.randint(-5, 5)
            im.putpixel((x, y), (112 + v, 22 + v // 2, 38 + v // 2, 255))
    for cx, cy in ((8, 8), (24, 8), (8, 24), (24, 24), (16, 16)):
        for k in range(-3, 4):
            px(im, cx + k, cy + (3 - abs(k)), (200, 160, 60))
            px(im, cx + k, cy - (3 - abs(k)), (200, 160, 60))
        px(im, cx, cy, (230, 190, 80))
    return im


def tile_wall(damaged):
    im = Image.new("RGBA", (T, T), (0, 0, 0, 255))
    r = random.Random(11 if damaged else 5)
    mortar = (60, 44, 46)
    rect(im, 0, 0, 31, 31, mortar)
    for row in range(4):
        off = 0 if row % 2 == 0 else 8
        for bx in range(-1, 3):
            x0 = bx * 16 + off
            col = (126 + r.randint(-12, 12), 66 + r.randint(-8, 8), 56 + r.randint(-8, 8))
            if damaged and r.random() < 0.18:
                col = (46, 36, 40)
            rect(im, x0 + 1, row * 8 + 1, x0 + 14, row * 8 + 6, col)
            rect(im, x0 + 1, row * 8 + 1, x0 + 14, row * 8 + 1, shade(col, 1.15))
    rect(im, 0, 28, 31, 31, (40, 30, 36))
    return im


def tile_door():
    im = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    rect(im, 4, 2, 27, 31, (92, 56, 40))
    rect(im, 6, 4, 25, 31, (122, 78, 52))
    rect(im, 15, 4, 16, 31, (96, 60, 40))
    rect(im, 20, 17, 22, 19, (230, 190, 70))
    rect(im, 8, 6, 13, 14, (60, 90, 120))
    rect(im, 18, 6, 23, 14, (60, 90, 120))
    outline(im)
    return im


def puddle(f):
    im = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    ellipse(im, 16, 18, 12, 6, (70, 120, 190, 190))
    ellipse(im, 14, 17, 9, 4, (100, 160, 225, 200))
    px(im, 10 + f * 2, 16, (230, 245, 255))
    px(im, 11 + f * 2, 16, (230, 245, 255))
    px(im, 20 - f * 2, 19, (200, 230, 250))
    return im


def counter():
    im = Image.new("RGBA", (T * 3, T), (0, 0, 0, 0))
    rect(im, 0, 10, 95, 31, (92, 56, 40))
    rect(im, 0, 10, 95, 14, (150, 100, 64))
    rect(im, 0, 15, 95, 15, (60, 36, 28))
    for x in range(4, 92, 14):
        rect(im, x, 18, x + 9, 29, (110, 70, 48))
    # caisse enregistreuse
    rect(im, 38, 0, 58, 12, (60, 62, 70))
    rect(im, 40, 1, 56, 6, (30, 160, 120))
    rect(im, 42, 3, 54, 3, (120, 255, 200))
    for k in range(5):
        rect(im, 41 + k * 3, 8, 42 + k * 3, 9, (200, 200, 205))
    # jetons
    ellipse(im, 12, 9, 3, 1, (210, 60, 60))
    ellipse(im, 12, 7, 3, 1, (240, 240, 240))
    ellipse(im, 80, 9, 3, 1, (60, 90, 200))
    outline(im)
    return im


def sign(f):
    im = Image.new("RGBA", (T * 3, T), (0, 0, 0, 0))
    rect(im, 2, 6, 93, 25, (30, 24, 34))
    rect(im, 4, 8, 91, 23, (46, 36, 52))
    col = [(255, 80, 160), (80, 220, 255)][f]
    for x in range(4, 92, 6):
        px(im, x, 7, col)
        px(im, x, 24, col)
    outline(im)
    return im


def icons():
    names = ["wrench", "anger", "coin", "star", "exclam", "dollar"]
    sheet = Image.new("RGBA", (16 * len(names), 16), (0, 0, 0, 0))
    for i, n in enumerate(names):
        im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
        if n == "wrench":
            for k in range(8):
                rect(im, 4 + k, 11 - k, 5 + k, 12 - k, (200, 205, 215))
            rect(im, 10, 2, 13, 5, (200, 205, 215))
            rect(im, 11, 2, 12, 3, (0, 0, 0, 0))
        elif n == "anger":
            c = (220, 40, 40)
            for dx, dy in ((4, 4), (11, 4), (4, 11), (11, 11)):
                rect(im, dx - 2, dy, dx + 2, dy, c)
                rect(im, dx, dy - 2, dx, dy + 2, c)
        elif n == "coin":
            ellipse(im, 8, 8, 5, 5, (250, 205, 60))
            ellipse(im, 8, 8, 3, 3, (255, 232, 130))
        elif n == "star":
            for k in range(-5, 6):
                px(im, 8 + k, 8, (255, 215, 70))
                px(im, 8, 8 + k, (255, 215, 70))
            ellipse(im, 8, 8, 3, 3, (255, 215, 70))
        elif n == "exclam":
            rect(im, 7, 2, 8, 9, (255, 220, 60))
            rect(im, 7, 12, 8, 13, (255, 220, 60))
        else:
            rect(im, 7, 2, 8, 13, (90, 220, 120))
            rect(im, 5, 4, 10, 5, (90, 220, 120))
            rect(im, 5, 7, 10, 8, (90, 220, 120))
            rect(im, 5, 10, 10, 11, (90, 220, 120))
        outline(im)
        sheet.paste(im, (i * 16, 0))
    sheet.save(OUT / "icons.png")


def save_tiles():
    tile_concrete(1, False).save(OUT / "floor_concrete_a.png")
    tile_concrete(2, True).save(OUT / "floor_concrete_b.png")
    tile_carpet().save(OUT / "floor_carpet.png")
    tile_wall(False).save(OUT / "wall_a.png")
    tile_wall(True).save(OUT / "wall_b.png")
    tile_door().save(OUT / "door.png")
    sheet = Image.new("RGBA", (T * 2, T), (0, 0, 0, 0))
    sheet.paste(puddle(0), (0, 0))
    sheet.paste(puddle(1), (T, 0))
    sheet.save(OUT / "puddle.png")
    counter().save(OUT / "counter.png")
    sh = Image.new("RGBA", (T * 3, T * 2), (0, 0, 0, 0))
    sh.paste(sign(0), (0, 0))
    sh.paste(sign(1), (0, T))
    sh.save(OUT / "sign.png")
    icons()


if __name__ == "__main__":
    save_tiles()
    machine_sheet()
    for k, v in PALS.items():
        char_sheet(k, v)
    # planche de contrôle (x4)
    names = ["char_curieux", "char_habitue", "char_mauvais_perdant", "char_avatar", "machine_777", "puddle", "icons"]
    ims = [Image.open(OUT / f"{n}.png") for n in names]
    W = max(i.width for i in ims)
    H = sum(i.height for i in ims) + 40
    prev = Image.new("RGBA", (W, H), (60, 56, 70, 255))
    y = 4
    for i in ims:
        prev.alpha_composite(i, (0, y))
        y += i.height + 4
    # tuiles
    x = 0
    for n in ["floor_concrete_a", "floor_concrete_b", "floor_carpet", "wall_a", "wall_b", "door"]:
        t = Image.open(OUT / f"{n}.png").convert("RGBA")
        prev.alpha_composite(t, (x, y))
        x += 34
    prev.alpha_composite(Image.open(OUT / "counter.png"), (x, y))
    prev = prev.resize((prev.width * 3, prev.height * 3), Image.NEAREST)
    prev.save(OUT.parent / "tools" / "preview.png")
    print("ok", [p.name for p in sorted(OUT.glob("*.png"))])
