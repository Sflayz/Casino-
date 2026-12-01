"""Table de Roulette 4x2 tuiles (128x64) : tapis vert, cylindre central, numeros rouge/noir."""
from pathlib import Path
from PIL import Image
OUT = Path(__file__).resolve().parent.parent / "assets"
DARK = (30, 20, 28, 255)
W, H = 128, 64
im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
px = im.load()
def rect(x, y, w, h, c):
    for i in range(w):
        for j in range(h):
            if 0 <= x + i < W and 0 <= y + j < H:
                px[x + i, y + j] = c + (255,)
rect(4, 58, 120, 4, (34, 24, 32))
rect(2, 10, 124, 46, (110, 72, 50)); rect(2, 10, 124, 3, (150, 104, 70))
rect(6, 14, 116, 36, (28, 112, 72)); rect(6, 14, 116, 2, (20, 84, 56))
# cylindre (roue) a gauche
cx, cy = 28, 32
for dx in range(-14, 15):
    for dy in range(-14, 15):
        r2 = dx * dx + dy * dy
        if r2 <= 196:
            col = (60, 40, 30) if r2 > 150 else ((200, 40, 50) if ((dx + 20) // 4 + (dy + 20) // 4) % 2 == 0 else (24, 24, 30))
            if r2 < 30: col = (230, 190, 70)
            if r2 < 6: col = (250, 240, 200)
            px[cx + dx, cy + dy] = col + (255,)
# grille de numeros
for i in range(12):
    for j in range(3):
        x = 52 + i * 5
        y = 20 + j * 8
        col = (200, 40, 50) if (i + j) % 2 == 0 else (24, 24, 30)
        rect(x, y, 4, 7, col)
rect(52, 46, 60, 2, (230, 210, 150))
rect(104, 18, 3, 3, (230, 190, 60)); rect(108, 18, 3, 3, (200, 50, 60))
rect(2, 52, 124, 4, (86, 56, 42)); rect(2, 56, 124, 2, (60, 38, 30))
for y in range(H):
    for x in range(W):
        if px[x, y][3] == 0:
            continue
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < W and 0 <= ny < H and px[nx, ny][3] == 0:
                px[nx, ny] = DARK
im.save(OUT / "table_roul.png")
print("roulette ok")
