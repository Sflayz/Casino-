#!/usr/bin/env python3
"""Passe graphique : looks de clients, personnel, symboles de machines, machine Rouillée v2, décors animés, façade."""
import random
from pathlib import Path
from PIL import Image
import make_sprites as ms
from make_sprites import px, rect, ellipse, shade, outline, SKIN

OUT = ms.OUT
T = 32

# ------------------------------------------------------------------ looks
def L(shirt, pants, hair, skin, **kw):
    d = dict(shirt=shirt, pants=pants, hair=hair, skin=SKIN[skin])
    d.update(kw)
    return d

LOOKS = {
    "curieux_a": L((60, 150, 160), (50, 60, 90), (70, 50, 30), 0),
    "curieux_b": L((190, 90, 140), (60, 50, 80), (230, 200, 90), 1, long=True),
    "curieux_c": L((90, 170, 90), (70, 70, 60), (40, 30, 30), 3, hat=(200, 120, 40)),
    "habitue_a": L((150, 110, 60), (60, 50, 50), (150, 150, 150), 1),
    "habitue_b": L((110, 80, 120), (40, 40, 50), (90, 60, 40), 0, glasses=True),
    "habitue_c": L((70, 100, 70), (60, 55, 40), (160, 160, 160), 2, hat=(90, 70, 50)),
    "mauvais_perdant_a": L((170, 50, 50), (40, 40, 50), (30, 30, 30), 2),
    "mauvais_perdant_b": L((60, 60, 70), (30, 30, 36), (120, 40, 30), 0, hat=(40, 40, 50)),
    "voyageur_a": L((70, 80, 120), (30, 30, 40), (100, 70, 40), 1, tie=(190, 50, 60), glasses=True),
    "voyageur_b": L((200, 200, 210), (40, 44, 60), (30, 30, 30), 0, tie=(60, 90, 160)),
    "vip_a": L((30, 30, 36), (24, 24, 30), (200, 200, 205), 0, tie=(230, 190, 70), glasses=True),
    "vip_b": L((120, 20, 60), (30, 20, 40), (40, 20, 20), 2, long=True),
    "avatar": L((212, 170, 60), (34, 30, 44), (60, 30, 20), 1),
    "caissier": L((168, 36, 52), (30, 30, 40), (40, 30, 30), 1, badge=(240, 220, 120), tie=(240, 220, 120)),
    "technicien": L((60, 100, 170), (50, 64, 100), (110, 70, 40), 0, hat=(240, 190, 40)),
    "entretien": L((70, 170, 190), (50, 80, 100), (90, 60, 40), 3, apron=(230, 230, 220)),
    "barman": L((235, 235, 235), (30, 30, 36), (50, 30, 20), 0, tie=(20, 20, 24)),
    "croupier": L((30, 30, 36), (20, 20, 28), (40, 30, 30), 1, tie=(190, 30, 50), badge=(230, 190, 70)),
    "vigile": L((30, 40, 70), (24, 28, 50), (30, 30, 30), 2, hat=(30, 40, 70), badge=(230, 190, 70)),
}


def looks():
    for k, v in LOOKS.items():
        ms.char_sheet(k, v)


# ------------------------------------------------------------------ symboles 8x8 (Rouillée 777)
def sym_cherry():
    im = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    g = (60, 170, 70)
    for p in ((4, 0), (4, 1), (3, 2), (5, 2), (2, 3), (6, 3)):
        px(im, *p, g)
    for cx, cy in ((2, 5), (5, 5)):
        ellipse(im, cx, cy, 1, 1, (210, 30, 50))
        rect(im, cx - 1, cy - 1, cx + 1, cy + 1, (210, 30, 50))
        px(im, cx - 1, cy - 1, (255, 170, 180))
    return im


def sym_lemon():
    im = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    y = (250, 220, 60)
    rect(im, 1, 3, 6, 5, y)
    rect(im, 2, 2, 5, 6, y)
    px(im, 0, 4, y); px(im, 7, 4, y)
    px(im, 2, 3, (255, 250, 170)); px(im, 3, 3, (255, 250, 170))
    rect(im, 2, 6, 5, 6, (210, 170, 30))
    px(im, 6, 1, (70, 170, 70)); px(im, 5, 2, (70, 170, 70))
    return im


def sym_plum():
    im = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    p = (130, 60, 180)
    rect(im, 1, 3, 6, 6, p)
    rect(im, 2, 2, 5, 7, p)
    rect(im, 2, 3, 3, 4, (190, 140, 230))
    rect(im, 2, 7, 5, 7, (80, 30, 120))
    px(im, 4, 1, (90, 60, 30)); px(im, 5, 0, (70, 170, 70)); px(im, 6, 1, (70, 170, 70))
    return im


def sym_bell():
    im = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    g = (250, 200, 50)
    rect(im, 3, 0, 4, 0, g)
    rect(im, 2, 1, 5, 2, g)
    rect(im, 1, 3, 6, 5, g)
    rect(im, 0, 6, 7, 6, (210, 150, 30))
    rect(im, 3, 7, 4, 7, (120, 70, 30))
    px(im, 2, 2, (255, 245, 170)); px(im, 2, 3, (255, 245, 170)); px(im, 2, 4, (255, 245, 170))
    return im


def sym_bar():
    im = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    rect(im, 0, 1, 7, 6, (20, 16, 24))
    rect(im, 0, 1, 7, 1, (230, 190, 70)); rect(im, 0, 6, 7, 6, (230, 190, 70))
    rect(im, 0, 1, 0, 6, (230, 190, 70)); rect(im, 7, 1, 7, 6, (230, 190, 70))
    w = (245, 245, 245)
    for x0 in (1, 3, 5):   # B A R en 2 colonnes
        rect(im, x0, 3, x0, 5, w)
        px(im, x0 + 1 if x0 < 5 else x0 + 1, 3, w) if False else None
    px(im, 2, 3, w); px(im, 2, 5, w)
    px(im, 4, 3, w); px(im, 4, 4, w)
    px(im, 6, 3, w); px(im, 6, 5, w)
    return im


def sym_seven():
    im = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    r = (230, 40, 50)
    rect(im, 1, 1, 6, 2, r)
    rect(im, 5, 3, 6, 4, r)
    rect(im, 4, 5, 5, 6, r)
    rect(im, 3, 7, 4, 7, r)
    rect(im, 1, 1, 6, 1, (255, 150, 150))
    outline(im, (250, 210, 70))
    return im


ROUILLEE = [sym_cherry, sym_lemon, sym_plum, sym_bell, sym_bar, sym_seven]


def symbol_sheet(name, fns):
    pad = 2
    sheet = Image.new("RGBA", (8 * len(fns), 8), (0, 0, 0, 0))
    for i, f in enumerate(fns):
        im = f()
        im = im.crop((0, 0, 8, 8)) if im.size != (8, 8) else im
        sheet.paste(im, (i * 8, 0))
    sheet.save(OUT / f"symbols_{name}.png")


# ------------------------------------------------------------------ machine Rouillée 777 v2 (32x40)
RUST = (150, 74, 44)
W_, H_ = 32, 40


def machine_frame(state, f):
    im = Image.new("RGBA", (W_, H_), (0, 0, 0, 0))
    r = random.Random(11)
    # pieds
    rect(im, 4, 36, 8, 38, (60, 46, 44)); rect(im, 23, 36, 27, 38, (60, 46, 44))
    # corps
    rect(im, 2, 5, 29, 36, RUST)
    rect(im, 2, 5, 29, 6, shade(RUST, 1.25)); rect(im, 2, 5, 3, 36, shade(RUST, 1.15))
    rect(im, 28, 5, 29, 36, shade(RUST, 0.7)); rect(im, 2, 35, 29, 36, shade(RUST, 0.65))
    for _ in range(26):
        x, y = r.randint(3, 28), r.randint(7, 35)
        px(im, x, y, shade(RUST, r.choice((0.6, 0.8, 1.3))))
    for _ in range(5):
        x, y = r.randint(4, 27), r.randint(28, 34)
        px(im, x, y, (190, 110, 60))
    # marquise
    rect(im, 4, 1, 27, 6, (40, 24, 28))
    rect(im, 4, 1, 27, 1, (90, 60, 50))
    bulbs = [6, 11, 16, 21, 26]
    for i, bx in enumerate(bulbs):
        if state == "idle":
            c = (150, 110, 50)
        elif state == "active":
            c = (255, 220, 90) if (i + f) % 2 == 0 else (110, 60, 40)
        elif state == "win":
            c = (255, 240, 150) if (i + f) % 2 == 0 else (255, 150, 60)
        else:
            c = (200, 40, 40) if (i * 3 + f) % 4 == 0 else (60, 30, 30)
        rect(im, bx - 1, 3, bx + 1, 4, c)
    # écran
    rect(im, 3, 11, 28, 24, (60, 34, 30))
    scr = {"idle": (150, 130, 110), "active": (250, 238, 200), "win": (255, 248, 190), "broken": (14, 12, 18)}[state]
    rect(im, 4, 12, 27, 23, scr)
    if state in ("active", "win"):
        rect(im, 4, 12, 27, 13, shade(scr, 0.9)); rect(im, 4, 22, 27, 23, shade(scr, 0.85))
    if state == "broken":
        for y in range(12, 24):
            for x in range(4, 28):
                if r.random() < 0.18 + 0.1 * f:
                    px(im, x, y, r.choice(((60, 60, 70), (110, 110, 120), (30, 30, 40))))
        # fissure
        for k in range(10):
            px(im, 10 + k, 13 + (k * 7) % 9, (200, 200, 210))
        # étincelles
        for _ in range(5 + 3 * f):
            px(im, r.randint(2, 29), r.randint(0, 12), r.choice(((255, 240, 120), (255, 180, 60), (255, 255, 255))))
    elif state == "win":
        rect(im, 4, 12, 27, 12, (255, 220, 90)); rect(im, 4, 23, 27, 23, (255, 220, 90))
    # séparations de rouleaux
    if state != "broken":
        for x in (11, 19):
            rect(im, x, 12, x, 23, (150, 90, 70))
    # panneau de commandes
    rect(im, 4, 27, 27, 32, (70, 56, 54))
    rect(im, 4, 27, 27, 27, (110, 90, 84))
    rect(im, 6, 29, 9, 30, (220, 60, 60) if state != "broken" else (90, 40, 40))
    rect(im, 12, 29, 15, 30, (240, 200, 70) if state != "broken" else (90, 80, 50))
    rect(im, 18, 29, 21, 30, (70, 190, 90) if state != "broken" else (40, 70, 50))
    rect(im, 24, 28, 25, 31, (15, 12, 16))   # fente à pièces
    # levier (tiré quand la machine tourne : frame 1)
    pulled = state == "active" and f == 1
    rect(im, 28, 18, 29, 25, (70, 54, 52))
    if pulled:
        rect(im, 30, 20, 30, 27, (190, 190, 200)); rect(im, 29, 27, 31, 29, (230, 50, 60)); px(im, 29, 27, (255, 160, 160))
    else:
        rect(im, 30, 10, 30, 20, (190, 190, 200)); rect(im, 29, 7, 31, 9, (230, 50, 60)); px(im, 29, 7, (255, 160, 160))
    if state == "broken":
        pass
    # bac
    rect(im, 8, 33, 23, 35, (24, 18, 22))
    if state == "win":
        for cx in (10, 14, 18, 21):
            rect(im, cx, 33 - (f % 2), cx + 1, 34 - (f % 2), (255, 220, 90))
    outline(im)
    return im


def machine_sheet():
    frames = [machine_frame("idle", 0), machine_frame("active", 0), machine_frame("active", 1),
              machine_frame("win", 0), machine_frame("win", 1), machine_frame("broken", 0), machine_frame("broken", 1)]
    sheet = Image.new("RGBA", (W_ * len(frames), H_), (0, 0, 0, 0))
    for i, fr in enumerate(frames):
        sheet.paste(fr, (i * W_, 0))
    sheet.save(OUT / "machine_777.png")


# ------------------------------------------------------------------ décors animés
def extras():
    # goutte (3 frames) et éclaboussure
    d = Image.new("RGBA", (16, 8), (0, 0, 0, 0))
    for i in range(2):
        px(d, 2 + i * 8, 2, (130, 190, 240)); px(d, 2 + i * 8, 3, (180, 225, 255)); px(d, 2 + i * 8, 4, (130, 190, 240))
    d.save(OUT / "drop.png")
    # pièce (4 frames de rotation)
    c = Image.new("RGBA", (24, 6), (0, 0, 0, 0))
    for i, w in enumerate((5, 3, 1, 3)):
        x0 = i * 6 + (5 - w) // 2
        rect(c, x0, 0, x0 + w - 1, 5, (255, 220, 90))
        if w > 1:
            rect(c, x0, 0, x0, 5, (255, 245, 170))
        outline(c) if False else None
    c.save(OUT / "coin.png")
    # fumée
    s = Image.new("RGBA", (6, 6), (0, 0, 0, 0))
    ellipse(s, 3, 3, 2, 2, (90, 90, 100, 150))
    s.save(OUT / "smoke.png")
    # affiches murales 16x24
    for k, (bg, fg) in enumerate((((200, 60, 80), (255, 230, 150)), ((60, 90, 170), (255, 200, 80)), ((40, 120, 90), (250, 240, 200)))):
        p = Image.new("RGBA", (16, 24), (0, 0, 0, 0))
        rect(p, 0, 0, 15, 23, (20, 14, 20))
        rect(p, 1, 1, 14, 22, bg)
        rect(p, 3, 4, 12, 5, fg); rect(p, 5, 8, 10, 15, fg)
        for y in range(17, 21, 2):
            rect(p, 3, y, 12, y, shade(fg, 0.8))
        # coin déchiré
        rect(p, 12, 0, 15, 3, (0, 0, 0, 0))
        p.save(OUT / f"poster_{k}.png")
    # lueur de porte (jour)
    g = Image.new("RGBA", (32, 24), (0, 0, 0, 0))
    for y in range(24):
        for x in range(32):
            a = max(0, 150 - y * 6) * (1 - abs(x - 15.5) / 18)
            g.putpixel((x, y), (255, 230, 170, int(max(0, a))))
    g.save(OUT / "doorlight.png")


# ------------------------------------------------------------------ façade (écran titre)
def facade():
    W, H = 360, 200
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    r = random.Random(5)
    # bâtiment briques
    for y in range(40, H):
        for x in range(20, W - 20):
            row = (y - 40) // 8
            off = 8 if row % 2 else 0
            edge = (y - 40) % 8 == 0 or (x - 20 + off) % 16 == 0
            base = (74, 36, 40) if not edge else (40, 22, 28)
            v = r.randint(-6, 6)
            im.putpixel((x, y), (base[0] + v, base[1] + v // 2, base[2] + v // 2, 255))
    # toit
    rect(im, 14, 32, W - 15, 42, (38, 26, 34)); rect(im, 14, 32, W - 15, 33, (70, 52, 60))
    # fenêtres condamnées
    for wx in (46, W - 94):
        rect(im, wx, 74, wx + 48, 130, (24, 18, 24))
        rect(im, wx + 3, 77, wx + 45, 127, (34, 40, 70))
        for k in range(4):
            rect(im, wx + 3, 82 + k * 12, wx + 45, 85 + k * 12, (110, 80, 54))   # planches
    # porte
    rect(im, W // 2 - 22, 100, W // 2 + 22, H - 1, (40, 24, 20))
    rect(im, W // 2 - 19, 104, W // 2 + 19, H - 1, (92, 54, 36))
    rect(im, W // 2, 104, W // 2, H - 1, (40, 24, 20))
    rect(im, W // 2 - 4, 150, W // 2 - 2, 154, (230, 190, 70)); rect(im, W // 2 + 2, 150, W // 2 + 4, 154, (230, 190, 70))
    # auvent
    for i in range(0, 52, 4):
        rect(im, W // 2 - 26 + i, 90, W // 2 - 23 + i, 98, (170, 40, 56) if (i // 4) % 2 == 0 else (230, 220, 200))
    # panneau d'enseigne
    rect(im, 70, 46, W - 71, 82, (22, 16, 24))
    rect(im, 72, 48, W - 73, 80, (34, 24, 36))
    # affiche déchirée
    rect(im, 24, 140, 44, 176, (150, 130, 100)); rect(im, 24, 140, 44, 142, (110, 90, 70))
    im.save(OUT / "facade.png")


if __name__ == "__main__":
    looks()
    symbol_sheet("rouillee", ROUILLEE)
    machine_sheet()
    extras()
    facade()
    print("art2 ok")


def pause_room():
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    # tapis
    rect(im, 2, 6, 61, 62, (58, 38, 60)); rect(im, 4, 8, 59, 60, (84, 52, 78))
    for x in range(6, 58, 6):
        px(im, x, 10, (120, 80, 100)); px(im, x + 3, 58, (120, 80, 100))
    # canapé
    rect(im, 6, 36, 40, 54, (120, 50, 60)); rect(im, 6, 36, 40, 40, (150, 70, 80))
    rect(im, 4, 40, 8, 54, (100, 40, 50)); rect(im, 38, 40, 42, 54, (100, 40, 50))
    rect(im, 10, 44, 36, 52, (140, 62, 72))
    for x in (17, 27):
        rect(im, x, 44, x, 52, (100, 40, 50))
    # table basse + tasses
    rect(im, 14, 24, 32, 30, (90, 62, 44)); rect(im, 14, 24, 32, 25, (130, 96, 66))
    rect(im, 17, 21, 19, 24, (240, 235, 225)); rect(im, 26, 21, 28, 24, (240, 235, 225))
    # machine à café
    rect(im, 46, 14, 58, 36, (50, 44, 56)); rect(im, 46, 14, 58, 16, (90, 80, 96))
    rect(im, 49, 20, 55, 24, (230, 70, 60)); rect(im, 49, 28, 55, 32, (18, 14, 18))
    rect(im, 51, 30, 53, 32, (240, 235, 225))
    px(im, 52, 18, (255, 220, 120))
    # plante
    rect(im, 48, 44, 56, 54, (110, 70, 50)); rect(im, 46, 36, 58, 46, (60, 140, 70)); rect(im, 50, 32, 54, 38, (80, 170, 90))
    # panneau pause
    rect(im, 12, 10, 36, 16, (28, 22, 30)); rect(im, 14, 12, 34, 14, (255, 210, 110))
    outline(im)
    im.save(OUT / "pause_room.png")


def atm_frame(state, f):
    """Distributeur de billets 32x40 : corps bleu nuit, néon cyan, écran, clavier, fente à billets."""
    im = Image.new("RGBA", (32, 40), (0, 0, 0, 0))
    body = (46, 52, 84)
    rect(im, 5, 37, 9, 39, (30, 28, 40)); rect(im, 22, 37, 26, 39, (30, 28, 40))
    rect(im, 4, 4, 27, 37, body)
    rect(im, 4, 4, 27, 5, shade(body, 1.35)); rect(im, 4, 4, 5, 37, shade(body, 1.2))
    rect(im, 26, 4, 27, 37, shade(body, 0.7)); rect(im, 4, 36, 27, 37, shade(body, 0.65))
    # enseigne néon
    rect(im, 6, 0, 25, 4, (24, 20, 34))
    neon = {"idle": (80, 230, 255), "busy": (255, 255, 255), "broken": (90, 40, 50)}[state]
    if state == "idle" and f == 1:
        neon = (60, 180, 210)
    if state == "broken" and f == 1:
        neon = (200, 50, 50)
    rect(im, 8, 1, 23, 3, neon)
    # écran
    rect(im, 6, 8, 25, 19, (20, 20, 30))
    scr = {"idle": (90, 200, 230), "busy": (240, 250, 255), "broken": (12, 10, 16)}[state]
    rect(im, 7, 9, 24, 18, scr)
    if state != "broken":
        rect(im, 9, 11, 22, 12, shade(scr, 0.75))                  # ligne de texte
        rect(im, 9, 14, 17, 15, shade(scr, 0.75))
        if state == "busy":
            rect(im, 19, 14, 22, 16, (60, 200, 90))
        else:
            px(im, 21 + f, 15, (255, 255, 255))
    else:
        r = random.Random(5 + f)
        for _ in range(26):
            px(im, r.randint(7, 24), r.randint(9, 18), r.choice(((60, 60, 70), (110, 110, 120))))
        for k in range(9):
            px(im, 9 + k, 10 + (k * 5) % 8, (200, 200, 210))
        for _ in range(4 + 3 * f):
            px(im, r.randint(4, 27), r.randint(0, 9), r.choice(((255, 240, 120), (255, 180, 60))))
    # clavier
    rect(im, 6, 22, 25, 30, (30, 32, 50))
    for yy in (23, 26, 29 - 1):
        for xx in range(8, 23, 4):
            rect(im, xx, yy, xx + 2, yy + 1, (170, 175, 200) if state != "broken" else (70, 70, 80))
    # fente à billets
    rect(im, 9, 32, 22, 34, (10, 8, 12))
    if state == "busy":
        rect(im, 11, 31, 20, 33, (235, 225, 150)); rect(im, 11, 31, 20, 31, (250, 240, 180))
    outline(im)
    return im


def atm_sheet():
    frames = [atm_frame("idle", 0), atm_frame("idle", 1), atm_frame("busy", 0), atm_frame("busy", 1), atm_frame("broken", 0), atm_frame("broken", 1)]
    sheet = Image.new("RGBA", (32 * len(frames), 40), (0, 0, 0, 0))
    for i, fr in enumerate(frames):
        sheet.paste(fr, (32 * i, 0))
    sheet.save(OUT / "atm.png")


def ticket():
    im = Image.new("RGBA", (8, 10), (0, 0, 0, 0))
    rect(im, 1, 0, 6, 9, (245, 240, 220))
    rect(im, 1, 0, 6, 0, (255, 255, 255))
    for yy in (2, 4, 6):
        rect(im, 2, yy, 5, yy, (150, 140, 110))
    px(im, 2, 8, (200, 60, 60)); px(im, 3, 8, (200, 60, 60))
    outline(im)
    im.save(OUT / "ticket.png")


def bar_room():
    """Bar 4x2 tuiles (128x64) : étagère de bouteilles au fond, comptoir en bois, enseigne néon."""
    im = Image.new("RGBA", (128, 64), (0, 0, 0, 0))
    # étagère du fond
    rect(im, 2, 2, 125, 30, (44, 28, 40)); rect(im, 2, 2, 125, 4, (86, 56, 70))
    rect(im, 4, 15, 123, 16, (110, 74, 52)); rect(im, 4, 27, 123, 28, (110, 74, 52))
    cols = [(210, 70, 80), (80, 190, 120), (240, 200, 80), (90, 150, 230), (200, 110, 220), (240, 140, 60)]
    for i, x in enumerate(range(8, 120, 8)):
        c = cols[i % len(cols)]
        h = 7 + (i * 5) % 5
        rect(im, x, 15 - h, x + 3, 14, c); rect(im, x + 1, 15 - h - 3, x + 2, 15 - h, shade(c, -30))
        px(im, x + 1, 15 - h + 2, (255, 255, 255))
        c2 = cols[(i + 3) % len(cols)]
        rect(im, x, 27 - 8, x + 3, 26, c2); rect(im, x + 1, 27 - 11, x + 2, 27 - 8, shade(c2, -30))
    # enseigne néon BAR
    rect(im, 52, 3, 76, 12, (20, 14, 24))
    for x0, rows in ((55, ["###", "# #", "###", "# #", "###"]), (60, [" # ", "# #", "###", "# #", "# #"]), (66, ["## ", "# #", "## ", "# #", "# #"])):
        for yy, row in enumerate(rows):
            for xx, ch in enumerate(row):
                if ch == "#":
                    px(im, x0 + xx, 5 + yy, (255, 90, 190))
    # comptoir
    rect(im, 0, 36, 127, 63, (70, 40, 34))
    rect(im, 0, 34, 127, 43, (140, 92, 62)); rect(im, 0, 34, 127, 36, (190, 130, 86))
    rect(im, 0, 44, 127, 46, (222, 176, 64))
    for x in range(4, 124, 16):
        rect(im, x, 50, x + 11, 60, (52, 30, 28)); rect(im, x, 50, x + 11, 51, (92, 56, 46))
    # verres et seau à glace sur le comptoir
    for x in (14, 40, 70, 100):
        rect(im, x, 28, x + 4, 33, (200, 230, 240)); px(im, x + 1, 29, (255, 255, 255))
    rect(im, 84, 27, 95, 33, (120, 130, 150)); rect(im, 85, 25, 94, 27, (170, 220, 240))
    outline(im)
    im.save(OUT / "bar.png")


def stool():
    im = Image.new("RGBA", (16, 20), (0, 0, 0, 0))
    rect(im, 3, 4, 12, 8, (168, 36, 52)); rect(im, 3, 4, 12, 5, (210, 70, 84))
    rect(im, 7, 9, 8, 17, (150, 150, 160)); rect(im, 3, 17, 12, 18, (110, 110, 122))
    outline(im)
    im.save(OUT / "stool.png")


if __name__ == "__main__":
    bar_room()
    stool()
    pause_room()
    atm_sheet()
    ticket()
