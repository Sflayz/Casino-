"""Derby Mécanique Rétro 4x3 tuiles (128x96) : table ovale à rails, 5 couloirs, ligne d'arrivée."""
from pathlib import Path
from PIL import Image
OUT = Path(__file__).resolve().parent.parent / "assets"
DARK = (30, 20, 28, 255)
W, H = 128, 96
im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); px = im.load()
def rect(x, y, w, h, c):
    for i in range(w):
        for j in range(h):
            if 0 <= x + i < W and 0 <= y + j < H:
                px[x + i, y + j] = c + (255,)
rect(4, 88, 120, 4, (34, 24, 32))
rect(2, 10, 124, 78, (96, 62, 44)); rect(2, 10, 124, 3, (150, 104, 70))
rect(8, 18, 112, 54, (60, 40, 30))
# piste : 5 couloirs
cols = [(70, 150, 70), (80, 160, 80)]
for k in range(5):
    rect(10, 20 + k * 10, 108, 10, cols[k % 2])
    rect(10, 29 + k * 10, 108, 1, (50, 110, 50))
rect(108, 20, 3, 50, (250, 250, 250))
for k in range(0, 50, 6):
    rect(108, 20 + k, 3, 3, (30, 30, 36))
rect(10, 20, 4, 50, (240, 220, 90))
# rails et panneau de cotes
rect(8, 18, 112, 2, (210, 190, 120)); rect(8, 70, 112, 2, (210, 190, 120))
rect(30, 76, 68, 8, (30, 30, 40))
for i, c in enumerate([(230, 60, 60), (240, 150, 50), (240, 220, 80), (80, 200, 90), (90, 150, 240)]):
    rect(34 + i * 12, 78, 8, 4, c)
for y in range(H):
    for x in range(W):
        if px[x, y][3] == 0: continue
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < W and 0 <= ny < H and px[nx, ny][3] == 0:
                px[nx, ny] = DARK
im.save(OUT / "derby.png"); print("derby ok")
