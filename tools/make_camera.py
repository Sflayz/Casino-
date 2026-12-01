"""Caméra de surveillance (32x32) et poste de vidéosurveillance (32x32)."""
from pathlib import Path
from PIL import Image
OUT = Path(__file__).resolve().parent.parent / "assets"
DARK = (30, 20, 28, 255)
def outline(im):
    px = im.load(); W, H = im.size
    for y in range(H):
        for x in range(W):
            if px[x, y][3] == 0: continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < W and 0 <= ny < H and px[nx, ny][3] == 0:
                    px[nx, ny] = DARK
def rect(px, x, y, w, h, c):
    for i in range(w):
        for j in range(h):
            px[x + i, y + j] = c + (255,)
# camera : support au sol + dôme orienté
im = Image.new("RGBA", (32, 32), (0, 0, 0, 0)); px = im.load()
rect(px, 13, 26, 6, 4, (70, 70, 84)); rect(px, 15, 14, 2, 12, (110, 110, 128))
rect(px, 8, 8, 16, 8, (200, 200, 212)); rect(px, 8, 8, 16, 2, (236, 236, 244)); rect(px, 20, 10, 4, 4, (30, 40, 70))
rect(px, 21, 11, 2, 2, (90, 200, 255)); rect(px, 10, 12, 2, 2, (230, 50, 50))
outline(im); im.save(OUT / "camera.png")
# poste : bureau + 4 moniteurs
im = Image.new("RGBA", (32, 32), (0, 0, 0, 0)); px = im.load()
rect(px, 2, 22, 28, 8, (90, 62, 46)); rect(px, 2, 22, 28, 2, (130, 92, 68))
for i in range(3):
    rect(px, 4 + i * 9, 8, 8, 12, (50, 54, 70)); rect(px, 5 + i * 9, 9, 6, 8, (30, 120, 90) if i != 1 else (30, 100, 150))
    rect(px, 7 + i * 9, 20, 2, 2, (120, 120, 130))
rect(px, 12, 25, 8, 3, (40, 40, 50))
outline(im); im.save(OUT / "poste.png")
print("camera ok")
