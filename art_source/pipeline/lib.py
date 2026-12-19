import math, random
import numpy as np
from PIL import Image, ImageDraw

BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 + 1 / 32.0


def hx(s, a=255):
    s = s.lstrip('#')
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)


def mix(c1, c2, t):
    return tuple(int(round(c1[i] + (c2[i] - c1[i]) * t)) for i in range(3)) + (255,)


def dark(c, t=0.35):
    return mix(c, (14, 6, 34, 255), t)


def lite(c, t=0.3):
    return mix(c, (255, 238, 214, 255), t)


def alpha(c, a):
    return (c[0], c[1], c[2], a)


R = {
    'void':   [hx(x) for x in ('#07050d', '#0c0914', '#130e21', '#1a132d')],
    'floor':  [hx(x) for x in ('#171128', '#1f1735', '#281e44', '#322655', '#3e3068', '#4d3d7d')],
    'block':  [hx(x) for x in ('#0f1226', '#171b38', '#20264b', '#2b3361', '#38427a', '#4a5694')],
    'brick':  [hx(x) for x in ('#1d0f26', '#2c1636', '#40204a', '#592b5c', '#773b6c', '#9a5081')],
    'metal':  [hx(x) for x in ('#0d101c', '#161b2c', '#222a40', '#333e5c', '#4b5a80', '#6d7fa8', '#9fb0d4', '#d2dcf2')],
    'wood':   [hx(x) for x in ('#1f0f0d', '#361c14', '#512a1b', '#6f3d24', '#8f5630', '#b27640', '#d79b5e')],
    'red':    [hx(x) for x in ('#240715', '#4a0e22', '#7a1630', '#b01f3c', '#e0384f', '#ff6f78', '#ffb0b0')],
    'cyan':   [hx(x) for x in ('#04202f', '#0a4560', '#0f7b99', '#1cb8d6', '#48e6f5', '#9af7ff', '#e4ffff')],
    'mag':    [hx(x) for x in ('#27082b', '#590f5e', '#9a1788', '#ea2aa8', '#ff6cc9', '#ffb4e6', '#ffe6f6')],
    'yel':    [hx(x) for x in ('#2e1f05', '#6b4b0a', '#b88414', '#f5c52e', '#ffe066', '#fff2a8', '#fffbe0')],
    'ora':    [hx(x) for x in ('#2f1004', '#6f230a', '#b83f12', '#f26a1f', '#ff9a4d', '#ffc88f', '#ffe9cc')],
    'grn':    [hx(x) for x in ('#05200f', '#0b4a21', '#137a35', '#22b04a', '#5ee07a', '#a6f5b0', '#e0ffe4')],
    'pur':    [hx(x) for x in ('#150a2e', '#2b1457', '#4a2490', '#6e3ccc', '#9a6bff', '#c4a4ff', '#ece0ff')],
    'blu':    [hx(x) for x in ('#07122e', '#0e2557', '#17428f', '#2466d0', '#4a96ff', '#8cc4ff', '#d4ecff')],
    'skinL':  [hx(x) for x in ('#5a2f2a', '#8a4a3a', '#c07a55', '#e8a67c', '#ffcfa6')],
    'skinM':  [hx(x) for x in ('#4a2418', '#74391f', '#a45a30', '#cf8248', '#eeaa72')],
    'skinD':  [hx(x) for x in ('#1f0f12', '#3b1d1c', '#5f3226', '#85492f', '#a86442')],
    'cream':  [hx(x) for x in ('#3a3050', '#6a5f78', '#a39aa0', '#d8cdbd', '#f4ead4', '#fffaf0')],
}
INK = hx('#0a0614')


class Cv:
    def __init__(self, w, h, fill=(0, 0, 0, 0)):
        self.im = Image.new('RGBA', (w, h), fill)
        self.d = ImageDraw.Draw(self.im)
        self.w, self.h = w, h

    def px(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.im.putpixel((int(x), int(y)), c)

    def get(self, x, y):
        return self.im.getpixel((int(x), int(y)))

    def rect(self, x0, y0, x1, y1, c):
        if x1 >= x0 and y1 >= y0:
            self.d.rectangle([x0, y0, x1, y1], fill=c)

    def frame(self, x0, y0, x1, y1, c):
        self.d.rectangle([x0, y0, x1, y1], outline=c)

    def hl(self, x0, x1, y, c):
        self.d.line([x0, y, x1, y], fill=c)

    def vl(self, x, y0, y1, c):
        self.d.line([x, y0, x, y1], fill=c)

    def line(self, x0, y0, x1, y1, c):
        self.d.line([x0, y0, x1, y1], fill=c)

    def ell(self, x0, y0, x1, y1, c):
        self.d.ellipse([x0, y0, x1, y1], fill=c)

    def ello(self, x0, y0, x1, y1, c):
        self.d.ellipse([x0, y0, x1, y1], outline=c)

    def poly(self, pts, c):
        self.d.polygon(pts, fill=c)

    def paste(self, im, x, y):
        sx0, sy0 = max(0, -x), max(0, -y)
        sx1, sy1 = min(im.width, self.w - x), min(im.height, self.h - y)
        if sx1 <= sx0 or sy1 <= sy0:
            return
        crop = im.crop((sx0, sy0, sx1, sy1))
        self.im.alpha_composite(crop, (x + sx0, y + sy0))

    def save(self, path, scale=1):
        im = self.im if scale == 1 else self.im.resize((self.w * scale, self.h * scale), Image.NEAREST)
        im.save(path)


def dgrad(cv, x0, y0, x1, y1, c_top, c_bot, axis='v', steps=None):
    px = cv.im.load()
    w, h = x1 - x0 + 1, y1 - y0 + 1
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if not (0 <= x < cv.w and 0 <= y < cv.h):
                continue
            t = (y - y0) / max(1, h - 1) if axis == 'v' else (x - x0) / max(1, w - 1)
            if steps:
                t = round(t * steps) / steps
            b = BAYER[y % 4, x % 4]
            px[x, y] = c_bot if t > b else c_top


def ramp_fill(cv, x0, y0, x1, y1, cols, axis='v'):
    n = len(cols) - 1
    px = cv.im.load()
    w, h = x1 - x0 + 1, y1 - y0 + 1
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if not (0 <= x < cv.w and 0 <= y < cv.h):
                continue
            t = (y - y0) / max(1, h - 1) if axis == 'v' else (x - x0) / max(1, w - 1)
            f = t * n
            i = min(int(f), n - 1)
            fr = f - i
            px[x, y] = cols[i + 1] if fr > BAYER[y % 4, x % 4] else cols[i]


def speckle(cv, x0, y0, x1, y1, cols, density, seed=1):
    rnd = random.Random(seed)
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if rnd.random() < density:
                cv.px(x, y, rnd.choice(cols))


def noise_tint(cv, x0, y0, x1, y1, amount, seed=3):
    rnd = random.Random(seed)
    px = cv.im.load()
    for y in range(max(0, y0), min(cv.h - 1, y1) + 1):
        for x in range(max(0, x0), min(cv.w - 1, x1) + 1):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            k = rnd.choice((-1, 0, 0, 0, 1)) * amount
            px[x, y] = (max(0, min(255, r + k)), max(0, min(255, g + k)), max(0, min(255, b + k * 1.2)), a)


def outline(im, mode='sel', strength=0.55, only_full=True):
    w, h = im.size
    src = im.load()
    out = Image.new('RGBA', (w + 2, h + 2), (0, 0, 0, 0))
    big = Image.new('RGBA', (w + 2, h + 2), (0, 0, 0, 0))
    big.paste(im, (1, 1))
    bp = big.load()
    op = out.load()
    for y in range(h + 2):
        for x in range(w + 2):
            if bp[x, y][3] >= 200:
                op[x, y] = bp[x, y]
                continue
            best = None
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w + 2 and 0 <= ny < h + 2 and bp[nx, ny][3] >= 200:
                    c = bp[nx, ny]
                    if best is None or sum(c[:3]) < sum(best[:3]):
                        best = c
            if best is not None:
                op[x, y] = dark(best, strength)
            elif bp[x, y][3] > 0:
                op[x, y] = bp[x, y]
    return out


def tint_rim(cv, x0, y0, x1, y1, color, a=90):
    pass


def box34(cv, x, y, w, top_h, front_h, top, front, side=None, edge=None):
    side = side or dark(front, 0.25)
    cv.rect(x, y, x + w - 1, y + top_h - 1, top)
    cv.rect(x, y + top_h, x + w - 1, y + top_h + front_h - 1, front)
    cv.hl(x, x + w - 1, y + top_h - 1, lite(top, 0.35) if edge is None else edge)
    cv.hl(x, x + w - 1, y + top_h + front_h - 1, dark(front, 0.35))
    cv.vl(x + w - 1, y + top_h, y + top_h + front_h - 1, side)


def contact_shadow(cv, x0, y0, x1, y1, a=110):
    layer = Image.new('RGBA', (cv.w, cv.h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse([x0, y0, x1, y1], fill=(8, 4, 20, a))
    cv.im.alpha_composite(layer)


def shadow_under(im, x0, y0, x1, y1, a=110):
    layer = Image.new('RGBA', im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse([x0, y0, x1, y1], fill=(8, 4, 20, a))
    layer.alpha_composite(im)
    return layer


def light_layer(w, h, spots, levels=6):
    acc = np.zeros((h, w, 3), dtype=np.float32)
    yy, xx = np.mgrid[0:h, 0:w]
    for s in spots:
        dx = (xx - s['x']) / s['rx']
        dy = (yy - s['y']) / s['ry']
        d = np.sqrt(dx * dx + dy * dy)
        f = np.clip(1 - d, 0, 1) ** s.get('p', 2.0)
        if 'mask' in s:
            f = f * s['mask']
        col = np.array(s['color'][:3], dtype=np.float32) * s['i']
        acc += f[..., None] * col
    return acc


def quant_dither(acc, levels=6):
    h, w, _ = acc.shape
    b = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
    s = acc.max(axis=2)
    s_safe = np.maximum(s, 1e-3)
    hue = acc / s_safe[..., None]
    v = s / 255.0 * levels
    q = np.floor(v + b) / levels * 255.0
    return np.clip(hue * q[..., None], 0, 255)


def add_light(im, acc, levels=6, dither=True):
    base = np.array(im.convert('RGB'), dtype=np.float32)
    lit = quant_dither(acc, levels) if dither else acc
    out = np.clip(base + lit, 0, 255).astype(np.uint8)
    res = Image.fromarray(out, 'RGB').convert('RGBA')
    res.putalpha(im.getchannel('A'))
    return res


FONT5x7 = {
    'A': '01110 10001 10001 11111 10001 10001 10001',
    'B': '11110 10001 10001 11110 10001 10001 11110',
    'C': '01110 10001 10000 10000 10000 10001 01110',
    'D': '11110 10001 10001 10001 10001 10001 11110',
    'E': '11111 10000 10000 11110 10000 10000 11111',
    'F': '11111 10000 10000 11110 10000 10000 10000',
    'G': '01110 10001 10000 10111 10001 10001 01111',
    'H': '10001 10001 10001 11111 10001 10001 10001',
    'I': '01110 00100 00100 00100 00100 00100 01110',
    'K': '10001 10010 10100 11000 10100 10010 10001',
    'L': '10000 10000 10000 10000 10000 10000 11111',
    'M': '10001 11011 10101 10101 10001 10001 10001',
    'N': '10001 11001 10101 10011 10001 10001 10001',
    'O': '01110 10001 10001 10001 10001 10001 01110',
    'P': '11110 10001 10001 11110 10000 10000 10000',
    'R': '11110 10001 10001 11110 10100 10010 10001',
    'S': '01111 10000 10000 01110 00001 00001 11110',
    'T': '11111 00100 00100 00100 00100 00100 00100',
    'U': '10001 10001 10001 10001 10001 10001 01110',
    'V': '10001 10001 10001 10001 10001 01010 00100',
    'W': '10001 10001 10001 10101 10101 11011 10001',
    'Y': '10001 10001 01010 00100 00100 00100 00100',
    '0': '01110 10001 10011 10101 11001 10001 01110',
    '4': '00010 00110 01010 10010 11111 00010 00010',
    ' ': '00000 00000 00000 00000 00000 00000 00000',
}


def text_mask(s, scale=1, gap=1):
    cols = []
    for ch in s:
        g = FONT5x7[ch].split()
        cols.append(g)
    wch = 5 * scale
    W = len(s) * wch + (len(s) - 1) * gap * scale
    H = 7 * scale
    m = np.zeros((H, W), dtype=bool)
    for i, g in enumerate(cols):
        ox = i * (wch + gap * scale)
        for r, row in enumerate(g):
            for c, v in enumerate(row):
                if v == '1':
                    m[r * scale:(r + 1) * scale, ox + c * scale:ox + (c + 1) * scale] = True
    return m


def draw_mask(cv, m, x, y, c):
    h, w = m.shape
    for j in range(h):
        for i in range(w):
            if m[j, i]:
                cv.px(x + i, y + j, c)


def zoom(path_in, path_out, k=4):
    im = Image.open(path_in)
    im.resize((im.width * k, im.height * k), Image.NEAREST).save(path_out)
