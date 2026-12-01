"""Ascenseur / escalier de l'hôtel (32x32) : porte dorée, flèche lumineuse."""
from pathlib import Path
from PIL import Image
OUT = Path(__file__).resolve().parent.parent / "assets"
DARK = (30, 20, 28, 255)
im = Image.new("RGBA", (32, 32), (0, 0, 0, 0)); px = im.load()
def rect(x, y, w, h, c):
    for i in range(w):
        for j in range(h):
            px[x + i, y + j] = c + (255,)
rect(3, 2, 26, 28, (96, 66, 50)); rect(3, 2, 26, 3, (140, 98, 72))
rect(6, 8, 20, 22, (190, 160, 90)); rect(7, 9, 8, 21, (222, 196, 120)); rect(17, 9, 8, 21, (222, 196, 120))
rect(15, 9, 2, 21, (110, 80, 50)); rect(12, 4, 8, 3, (30, 30, 40)); rect(14, 5, 4, 1, (250, 80, 80))
rect(12, 18, 2, 3, (70, 50, 40)); rect(18, 18, 2, 3, (70, 50, 40))
for y in range(32):
    for x in range(32):
        if px[x, y][3] == 0: continue
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < 32 and 0 <= ny < 32 and px[nx, ny][3] == 0:
                px[nx, ny] = DARK
im.save(OUT / "hotel.png"); print("hotel ok")
