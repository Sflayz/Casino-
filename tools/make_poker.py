"""Table de Poker 3x2 tuiles (96x64) : tapis bordeaux, jetons, cartes."""
from pathlib import Path
from PIL import Image
OUT = Path(__file__).resolve().parent.parent / "assets"
DARK = (30, 20, 28, 255)
W, H = 96, 64
im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
px = im.load()
def rect(x, y, w, h, c):
    for i in range(w):
        for j in range(h):
            if 0 <= x + i < W and 0 <= y + j < H:
                px[x + i, y + j] = c + (255,)
rect(4, 58, 88, 4, (34, 24, 32))
rect(2, 10, 92, 46, (96, 62, 44)); rect(2, 10, 92, 3, (140, 96, 66))
rect(6, 14, 84, 36, (40, 78, 120)); rect(6, 14, 84, 2, (28, 58, 92))
for i in range(5):
    rect(16 + i * 12, 24, 9, 13, (240, 236, 224)); rect(18 + i * 12, 27, 5, 5, (200, 40, 50) if i % 2 else (30, 30, 36))
for i, col in enumerate([(220, 60, 60), (240, 200, 70), (60, 160, 90)]):
    rect(14 + i * 6, 42, 5, 3, col); rect(14 + i * 6, 40, 5, 3, col)
rect(70, 40, 12, 6, (230, 190, 70)); rect(72, 42, 8, 2, (250, 240, 200))
rect(2, 52, 92, 4, (80, 52, 40)); rect(2, 56, 92, 2, (58, 38, 30))
for y in range(H):
    for x in range(W):
        if px[x, y][3] == 0: continue
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < W and 0 <= ny < H and px[nx, ny][3] == 0:
                px[nx, ny] = DARK
im.save(OUT / "table_pok.png")
print("poker ok")
