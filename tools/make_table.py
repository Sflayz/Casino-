"""Table de Blackjack 3x2 tuiles (96x64) : tapis vert, rebord en bois, jetons, cartes."""
from pathlib import Path
from PIL import Image
OUT = Path(__file__).resolve().parent.parent / "assets"
DARK = (30, 20, 28, 255)
im = Image.new("RGBA", (96, 64), (0, 0, 0, 0))
px = im.load()
def rect(x, y, w, h, c):
    for i in range(w):
        for j in range(h):
            if 0 <= x + i < 96 and 0 <= y + j < 64:
                px[x + i, y + j] = c + (255,)
rect(4, 58, 88, 4, (34, 24, 32))                      # ombre
rect(2, 10, 92, 46, (110, 72, 50)); rect(2, 10, 92, 3, (150, 104, 70))     # bois
rect(6, 14, 84, 36, (28, 112, 72))                    # tapis
rect(6, 14, 84, 2, (20, 84, 56))
for i in range(5):                                    # cercles de mise
    cx = 14 + i * 17
    for dx in range(-4, 5):
        for dy in range(-3, 4):
            if 14 <= dx * dx + dy * dy * 1.6 <= 20:
                px[cx + dx, 36 + dy] = (230, 210, 150, 255)
rect(34, 18, 28, 3, (230, 210, 150))                  # ligne croupier
rect(40, 22, 4, 6, (240, 240, 240)); rect(46, 22, 4, 6, (240, 240, 240)); rect(41, 23, 2, 2, (200, 40, 50))
rect(60, 24, 3, 3, (200, 50, 60)); rect(63, 24, 3, 3, (60, 90, 190)); rect(61, 22, 3, 3, (230, 190, 60))
rect(2, 52, 92, 4, (86, 56, 42)); rect(2, 56, 92, 2, (60, 38, 30))
for y in range(64):
    for x in range(96):
        if px[x, y][3] == 0:
            continue
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < 96 and 0 <= ny < 64 and px[nx, ny][3] == 0:
                px[nx, ny] = DARK
im.save(OUT / "table_bj.png")
print("table ok")
