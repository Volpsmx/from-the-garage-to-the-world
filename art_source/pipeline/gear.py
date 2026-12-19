import colorsys, os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
OUT = os.path.join(ROOT, 'art', 'gear')
os.makedirs(OUT, exist_ok=True)

def img(w, h):
    return Image.new('RGBA', (w, h), (0, 0, 0, 0))

def save(im, name):
    im.save(os.path.join(OUT, name))

def shadow(d, x0, x1, y):
    d.ellipse([x0, y - 2, x1, y + 2], fill=(0, 0, 0, 90))

def foam():
    im = img(34, 54); d = ImageDraw.Draw(im)
    shadow(d, 3, 31, 51)
    d.rectangle([2, 49, 7, 51], fill=(40, 30, 28, 255)); d.rectangle([26, 49, 31, 51], fill=(40, 30, 28, 255))
    d.rectangle([1, 2, 32, 48], fill=(30, 26, 34, 255))
    for ty in range(4, 47, 6):
        for tx in range(3, 31, 6):
            d.polygon([(tx, ty + 5), (tx + 3, ty), (tx + 6, ty + 5)], fill=(72, 70, 88, 255))
            d.polygon([(tx + 3, ty), (tx + 6, ty + 5), (tx + 3, ty + 5)], fill=(52, 50, 66, 255))
            d.line([(tx, ty + 5), (tx + 3, ty)], fill=(110, 108, 130, 255))
    d.rectangle([1, 2, 32, 3], fill=(120, 100, 80, 255))
    d.rectangle([0, 2, 0, 48], fill=(20, 16, 22, 255)); d.rectangle([33, 2, 33, 48], fill=(20, 16, 22, 255))
    save(im, 'foam.png')

FONT = {
 'R': ["1110", "1001", "1110", "1010", "1001"],
 'O': ["0110", "1001", "1001", "1001", "0110"],
 'C': ["0111", "1000", "1000", "1000", "0111"],
 'K': ["1001", "1010", "1100", "1010", "1001"],
}
def neon():
    w, h = 64, 28
    base = img(w, h); d = ImageDraw.Draw(base)
    x = 5
    cols = [(255, 70, 190), (120, 235, 255), (255, 70, 190), (255, 210, 70)]
    for i, ch in enumerate("ROCK"):
        for ry, row in enumerate(FONT[ch]):
            for rx, bit in enumerate(row):
                if bit == '1':
                    d.rectangle([x + rx * 3, 6 + ry * 3, x + rx * 3 + 2, 6 + ry * 3 + 2], fill=cols[i] + (255,))
        x += 15
    glow = base.filter(ImageFilter.GaussianBlur(2.2))
    out = img(w, h)
    out.alpha_composite(glow); out.alpha_composite(glow)
    core = Image.new('RGBA', (w, h), (0, 0, 0, 0)); cd = ImageDraw.Draw(core)
    px = base.load(); cp = core.load()
    for yy in range(h):
        for xx in range(w):
            if px[xx, yy][3] and px[min(w - 1, xx + 1), yy][3] and px[xx, min(h - 1, yy + 1)][3]:
                cp[xx, yy] = (255, 245, 250, 255)
    out.alpha_composite(base); out.alpha_composite(core)
    save(out, 'neon.png')

def tube_amp():
    im = img(38, 46); d = ImageDraw.Draw(im)
    shadow(d, 3, 35, 43)
    d.rectangle([3, 21, 34, 42], fill=(20, 18, 22, 255)); d.rectangle([3, 21, 34, 22], fill=(60, 56, 64, 255))
    for gy in range(25, 41, 2):
        d.line([(6, gy), (31, gy)], fill=(94, 72, 40, 255))
    d.rectangle([5, 24, 32, 40], outline=(150, 120, 60, 255))
    d.rectangle([2, 4, 35, 20], fill=(34, 30, 38, 255)); d.rectangle([2, 4, 35, 5], fill=(90, 84, 100, 255))
    d.rectangle([4, 7, 33, 11], fill=(10, 8, 12, 255))
    for tx in (8, 15, 22, 29):
        d.rectangle([tx, 7, tx + 2, 11], fill=(255, 150, 40, 255)); d.point((tx + 1, 8), fill=(255, 240, 160, 255))
    d.rectangle([4, 14, 33, 18], fill=(210, 190, 140, 255))
    for kx in range(7, 32, 5):
        d.rectangle([kx, 15, kx + 2, 17], fill=(30, 26, 30, 255))
    d.rectangle([29, 15, 31, 17], fill=(230, 60, 40, 255))
    save(im, 'tube_amp.png')

def monitors():
    im = img(58, 18); d = ImageDraw.Draw(im)
    for ox in (0, 46):
        d.rectangle([ox, 1, ox + 11, 16], fill=(20, 18, 24, 255)); d.rectangle([ox, 1, ox + 11, 2], fill=(70, 68, 80, 255))
        d.ellipse([ox + 2, 3, ox + 9, 10], fill=(40, 38, 52, 255)); d.ellipse([ox + 4, 5, ox + 7, 8], fill=(14, 12, 18, 255))
        d.ellipse([ox + 4, 11, ox + 7, 14], fill=(34, 32, 44, 255))
    d.rectangle([14, 6, 43, 16], fill=(30, 28, 36, 255)); d.rectangle([14, 6, 43, 7], fill=(90, 86, 104, 255))
    for i, c in enumerate([(60, 220, 120)] * 5 + [(240, 210, 70)] * 2 + [(240, 70, 60)]):
        d.rectangle([16 + i * 3, 9, 17 + i * 3, 10], fill=c + (255,))
    for k in range(5):
        d.ellipse([18 + k * 5, 12, 21 + k * 5, 15], fill=(190, 186, 200, 255))
    save(im, 'monitors.png')

def rack():
    im = img(28, 50); d = ImageDraw.Draw(im)
    shadow(d, 3, 25, 47)
    d.rectangle([2, 2, 25, 46], fill=(24, 22, 28, 255)); d.rectangle([2, 2, 25, 3], fill=(80, 76, 90, 255))
    d.rectangle([4, 46, 7, 48], fill=(14, 12, 16, 255)); d.rectangle([20, 46, 23, 48], fill=(14, 12, 16, 255))
    cols = [(255, 120, 60), (90, 220, 255), (255, 70, 190), (255, 210, 70)]
    for u in range(4):
        y = 5 + u * 10
        d.rectangle([4, y, 23, y + 8], fill=(46, 42, 54, 255)); d.rectangle([4, y, 23, y], fill=(100, 96, 112, 255))
        for k in range(3):
            d.ellipse([6 + k * 5, y + 3, 9 + k * 5, y + 6], fill=(190, 186, 200, 255))
        d.rectangle([21, y + 2, 22, y + 3], fill=cols[u] + (255,)); d.rectangle([21, y + 5, 22, y + 6], fill=cols[(u + 1) % 4] + (255,))
        d.point((5, y + 8), fill=(20, 18, 22, 255))
    save(im, 'rack.png')

def sofa():
    src = Image.open(os.path.join(ROOT, 'art/props/sofa.png')).convert('RGBA')
    px = src.load()
    for y in range(src.height):
        for x in range(src.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if 0.38 < h < 0.62 and s > 0.2:
                nr, ng, nb = colorsys.hsv_to_rgb(0.025, min(1.0, s * 0.95 + 0.1), min(1.0, v * 0.95))
                px[x, y] = (int(nr * 255), int(ng * 255), int(nb * 255), a)
    d = ImageDraw.Draw(src)
    for bx in range(14, 74, 8):
        for by in (14, 20):
            d.point((bx, by), fill=(230, 190, 120, 255))
    src.save(os.path.join(OUT, 'sofa_chester.png'))

for f in (foam, neon, tube_amp, monitors, rack, sofa):
    f()
print(sorted(os.listdir(OUT)))
