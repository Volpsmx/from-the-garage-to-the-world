import colorsys, os, random
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
FW, FH = 32, 42

HAIRS = [(30, 24, 36), (90, 52, 30), (200, 170, 70), (150, 40, 60), (40, 90, 150), (20, 20, 24),
         (170, 90, 40), (60, 140, 90), (210, 210, 220), (110, 60, 140), (30, 24, 36), (70, 40, 30)]
SHIRTS = [(190, 50, 70), (50, 110, 190), (230, 190, 60), (70, 160, 100), (140, 70, 170), (230, 230, 235),
          (40, 40, 52), (235, 120, 40), (60, 170, 180), (200, 70, 140), (90, 90, 110), (180, 40, 40)]
JEANS = [(40, 50, 90), (30, 30, 38), (70, 70, 90), (90, 60, 50)]
SKIN = [(235, 190, 150), (200, 150, 110), (150, 100, 70), (110, 70, 50)]


def lum(p):
    return (0.3 * p[0] + 0.59 * p[1] + 0.11 * p[2]) / 255.0


def tint(frame, hair, shirt, jeans):
    out = frame.copy()
    px = out.load()
    for y in range(FH):
        for x in range(FW):
            r, g, b, a = px[x, y]
            if a < 20:
                continue
            rim = b > r + 55 and b > 120
            L = lum((r, g, b))
            base = hair if y < 17 else (shirt if y < 31 else jeans)
            if rim:
                L = 0.55
            k = 0.35 + 1.25 * min(L * 2.0, 1.0) * 0.6 + 0.25
            if y >= 17 and y < 31 and L > 0.55:
                continue
            px[x, y] = (min(255, int(base[0] * k)), min(255, int(base[1] * k)), min(255, int(base[2] * k)), a)
    return out


def arms_up(frame, shirt, skin):
    out = frame.copy()
    px = out.load()
    for side in (0, 1):
        x0 = 8 if side == 0 else 22
        for y in range(19, 31):
            for x in ((7, 8, 9) if side == 0 else (23, 24, 25)):
                px[x, y] = (0, 0, 0, 0)
        for y in range(7, 20):
            for dx in range(2):
                x = x0 + dx + (0 if side == 0 else 0)
                col = skin if y < 11 else shirt
                shade = 0.8 if dx == (0 if side == 0 else 1) else 1.0
                px[x, y] = (int(col[0] * shade), int(col[1] * shade), int(col[2] * shade), 255)
        for dx in range(-1, 3):
            xx = x0 + dx
            if 0 <= xx < FW:
                px[xx, 6] = (*skin, 255)
    return out


def build():
    src = Image.open(os.path.join(ROOT, 'art/characters/alex.png')).convert('RGBA')
    back = src.crop((4 * FW, 3 * FH, 5 * FW, 4 * FH))
    rnd = random.Random(7)
    sheet = Image.new('RGBA', (FW * 2 * len(HAIRS), FH), (0, 0, 0, 0))
    for i in range(len(HAIRS)):
        hair, shirt = HAIRS[i], SHIRTS[(i * 5 + 3) % len(SHIRTS)]
        jeans, skin = rnd.choice(JEANS), rnd.choice(SKIN)
        a = tint(back, hair, shirt, jeans)
        b = arms_up(a, shirt, skin)
        sheet.alpha_composite(a, (i * 2 * FW, 0))
        sheet.alpha_composite(b, ((i * 2 + 1) * FW, 0))
    sheet.save(os.path.join(ROOT, 'art/crowd.png'))
    prev = sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST)
    bg = Image.new('RGBA', prev.size, (50, 34, 70, 255))
    bg.alpha_composite(prev)
    bg.save('/tmp/crowd_prev.png')
    print(sheet.size)

if __name__ == '__main__':
    build()
