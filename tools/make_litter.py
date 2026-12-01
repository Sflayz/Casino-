from PIL import Image
import pathlib
OUT = pathlib.Path(__file__).resolve().parent.parent / "assets"
def frame(v):
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = im.load()
    def rect(x, y, w, h, c):
        for i in range(w):
            for j in range(h):
                px[x + i, y + j] = c
    # gobelet ecrase + papier froisse + mégot
    rect(10, 18, 6, 5, (196, 60, 70, 255)); rect(10, 18, 6, 1, (240, 230, 220, 255)); rect(11, 23, 4, 1, (120, 30, 40, 255))
    rect(18, 21, 5, 4, (225, 220, 205, 255)); rect(19, 20, 3, 1, (240, 236, 225, 255)); rect(18, 24, 5, 1, (170, 165, 150, 255))
    rect(14, 26, 4, 1, (230, 190, 120, 255)); rect(18, 26, 2, 1, (210, 90, 40, 255))
    if v:
        rect(20, 19, 1, 1, (255, 200, 90, 255))
    return im
sheet = Image.new("RGBA", (64, 32))
sheet.paste(frame(0), (0, 0)); sheet.paste(frame(1), (32, 0))
sheet.save(OUT / "litter.png")
print("litter ok")
