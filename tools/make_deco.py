from PIL import Image
import pathlib
OUT = pathlib.Path(__file__).resolve().parent.parent / "assets"
def new():
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0)); return im, im.load()
def rect(px, x, y, w, h, c):
    for i in range(w):
        for j in range(h):
            px[x + i, y + j] = c
# Plante en pot
im, px = new()
rect(px, 11, 22, 10, 8, (150, 70, 45, 255)); rect(px, 10, 21, 12, 2, (180, 90, 55, 255)); rect(px, 12, 29, 8, 1, (90, 40, 30, 255))
for (x, y, w, h) in [(14, 8, 4, 13), (9, 12, 5, 5), (18, 11, 6, 5), (11, 7, 4, 4), (17, 6, 4, 4), (7, 16, 4, 4), (21, 15, 4, 4)]:
    rect(px, x, y, w, h, (60, 140, 70, 255)); rect(px, x, y, w, 1, (95, 180, 95, 255))
im.save(OUT / "plante.png")
# Statue (buste sur socle)
im, px = new()
rect(px, 9, 24, 14, 6, (170, 165, 155, 255)); rect(px, 9, 24, 14, 1, (210, 205, 195, 255)); rect(px, 11, 20, 10, 4, (150, 145, 135, 255))
rect(px, 12, 10, 8, 10, (225, 205, 120, 255)); rect(px, 13, 4, 6, 6, (240, 220, 140, 255)); rect(px, 12, 10, 1, 10, (255, 240, 170, 255)); rect(px, 19, 10, 1, 10, (170, 145, 70, 255))
im.save(OUT / "statue.png")
print("deco ok")
