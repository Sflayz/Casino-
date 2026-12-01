"""Machines T1/T2 : corps recoloré (décalage de teinte) + planche de 6 symboles 8x8 par modèle."""
import colorsys, pathlib
from PIL import Image
OUT = pathlib.Path(__file__).resolve().parent.parent / "assets"
# id : (décalage de teinte 0-1, saturation x, luminosité x, palette des symboles faible→fort)
MODELES = {
    "clover":  (0.30, 1.0, 1.05, [(230, 200, 70), (160, 160, 170), (220, 70, 60), (70, 170, 80), (40, 140, 60), (60, 210, 90)]),
    "bandit":  (0.08, 0.9, 1.0,  [(230, 210, 90), (150, 100, 60), (170, 170, 180), (240, 190, 60), (230, 230, 230), (230, 70, 60)]),
    "neon":    (0.85, 1.2, 1.15, [(230, 60, 70), (240, 150, 50), (90, 200, 90), (150, 90, 210), (250, 230, 90), (255, 80, 200)]),
    "pharaon": (0.12, 0.8, 1.1,  [(60, 160, 170), (230, 200, 90), (240, 150, 40), (200, 170, 100), (90, 90, 200), (255, 215, 60)]),
    "saloon":  (0.05, 1.1, 0.9,  [(240, 240, 230), (160, 160, 170), (150, 100, 60), (200, 150, 90), (230, 200, 70), (230, 60, 50)]),
    "ocean":   (0.55, 1.1, 1.0,  [(240, 140, 150), (230, 200, 160), (70, 180, 180), (80, 140, 230), (245, 245, 255), (250, 210, 90)]),
    "cyber":   (0.52, 1.3, 1.2,  [(60, 220, 230), (230, 70, 200), (120, 120, 230), (80, 240, 200), (200, 240, 250), (255, 60, 220)]),
    "dragon":  (0.99, 1.2, 1.05, [(230, 60, 50), (240, 200, 70), (240, 240, 230), (240, 140, 50), (60, 180, 90), (255, 215, 60)]),
    "royal":   (0.03, 1.4, 0.95, [(240, 240, 235), (230, 190, 70), (200, 60, 70), (140, 60, 150), (255, 215, 60), (240, 240, 120)]),
    "jukebox": (0.60, 0.7, 1.25, [(240, 240, 240), (200, 200, 215), (230, 150, 60), (30, 30, 40), (255, 215, 60), (80, 200, 240)]),
}
def shape(px, k, cx, cy, c):
    d = tuple(int(v * 0.55) for v in c)
    for i in range(8):
        for j in range(8):
            x, y = i - 3.5, j - 3.5
            r = (x * x + y * y) ** 0.5
            on = False
            if k == 0: on = r < 3.2                       # pièce
            elif k == 1: on = abs(x) + abs(y) < 3.8       # losange
            elif k == 2: on = max(abs(x), abs(y)) < 3.0   # carré
            elif k == 3: on = (y > -3 and abs(x) < (y + 3.5) * 0.6)   # triangle
            elif k == 4: on = r < 3.5 and not (r < 1.2)   # anneau
            elif k == 5: on = (abs(x) < 1.2 or abs(y) < 1.2) and r < 3.8 or abs(abs(x) - abs(y)) < 0.9 and r < 3.8  # étoile
            if on:
                px[cx + i, cy + j] = (c if (i + j) % 5 else tuple(min(255, v + 40) for v in c)) + (255,)
            elif r < 4.3 and k != 4 and False:
                pass
for mid, (h, s, v, pal) in MODELES.items():
    body = Image.open(OUT / "machine_777.png").convert("RGBA")
    px = body.load()
    for y in range(body.height):
        for x in range(body.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            hh, ss, vv = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if ss > 0.25:          # on ne touche pas aux gris/blancs (écran, chrome)
                hh = (hh + h) % 1.0
                ss = min(1.0, ss * s)
            vv = min(1.0, vv * v)
            nr, ng, nb = colorsys.hsv_to_rgb(hh, ss, vv)
            px[x, y] = (int(nr * 255), int(ng * 255), int(nb * 255), a)
    body.save(OUT / f"machine_{mid}.png")
    sheet = Image.new("RGBA", (48, 8), (0, 0, 0, 0))
    sp = sheet.load()
    for k in range(6):
        shape(sp, k, k * 8, 0, pal[k])
    sheet.save(OUT / f"symbols_{mid}.png")
print("modeles ok")
