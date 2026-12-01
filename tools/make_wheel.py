"""Roue de la fortune : disque 48x48 (12 segments, tourne en jeu) + support 64x64 (pied, axe, flèche)."""
import math
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parent.parent / "assets"
COLS = [(196, 52, 70), (240, 214, 150), (60, 120, 170), (240, 214, 150), (196, 52, 70), (240, 214, 150),
        (60, 120, 170), (240, 214, 150), (196, 52, 70), (240, 214, 150), (60, 120, 170), (240, 190, 70)]
DARK = (30, 20, 28, 255)

def disc():
    S = 48
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    px = im.load()
    c = (S - 1) / 2.0
    for y in range(S):
        for x in range(S):
            dx, dy = x - c, y - c
            r = math.hypot(dx, dy)
            if r > 23.5:
                continue
            if r > 21.5:
                px[x, y] = (200, 150, 60, 255)      # jante dorée
                continue
            ang = (math.degrees(math.atan2(dy, dx)) + 90) % 360
            seg = int(ang // 30) % 12
            col = COLS[seg]
            if abs((ang % 30) - 0) < 2.2 or abs((ang % 30) - 30) < 2.2:
                col = (70, 40, 40)                    # séparations
            px[x, y] = col + (255,)
    for y in range(S):
        for x in range(S):
            dx, dy = x - c, y - c
            r = math.hypot(dx, dy)
            if r <= 4.5:
                px[x, y] = (230, 190, 90, 255) if r > 2.5 else (255, 240, 200, 255)
            elif 23.5 < r <= 24.5:
                px[x, y] = DARK
    im.save(OUT / "wheel_disc.png")

def stand():
    W, H = 64, 64
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    def rect(x, y, w, h, col):
        for i in range(w):
            for j in range(h):
                if 0 <= x + i < W and 0 <= y + j < H:
                    px[x + i, y + j] = col + (255,)
    rect(10, 58, 44, 4, (36, 26, 34))                 # ombre
    rect(12, 52, 40, 8, (96, 62, 44)); rect(12, 52, 40, 2, (140, 96, 64))    # socle
    rect(26, 40, 12, 12, (120, 80, 54)); rect(26, 40, 3, 12, (150, 104, 70))  # pied
    rect(10, 4, 44, 4, (200, 150, 60))                # bandeau haut
    rect(8, 8, 4, 40, (110, 72, 50)); rect(52, 8, 4, 40, (110, 72, 50))      # montants
    rect(9, 8, 1, 40, (150, 104, 70)); rect(53, 8, 1, 40, (150, 104, 70))
    # flèche (pointe vers le disque) en haut au centre
    for i in range(6):
        rect(32 - (5 - i), 5 + i, 2 * (5 - i) + 1, 1, (232, 60, 70))
    for y in range(64):
        for x in range(64):
            if px[x, y][3] == 0:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < W and 0 <= ny < H and px[nx, ny][3] == 0:
                    px[nx, ny] = DARK
    im.save(OUT / "wheel_stand.png")

if __name__ == "__main__":
    disc()
    stand()
    print("wheel ok")
