import os
HERE = os.path.dirname(os.path.abspath(__file__))
import numpy as np, colorsys
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

SRC = os.path.join(HERE, '..', 'protagonist_sheet.png')
TARGET_H = 36
FW, FH = 32, 42
FEET = 38


def segment():
    im = Image.open(SRC).convert('RGBA')
    a = np.array(im)
    m = a[..., 3] > 40
    d = ndi.binary_dilation(m, iterations=10)
    lab, n = ndi.label(d)
    boxes = []
    for i, sl in enumerate(ndi.find_objects(lab)):
        ys, xs = sl
        sub = m[sl] & (lab[sl] == i + 1)
        yy, xx = np.where(sub)
        if len(yy) < 500:
            continue
        boxes.append((ys.start + yy.min(), ys.start + yy.max() + 1, xs.start + xx.min(), xs.start + xx.max() + 1))
    boxes.sort(key=lambda b: (round(b[0] / 300), b[2]))
    return im, boxes


def shrink(im, box, k):
    y0, y1, x0, x1 = box
    spr = im.crop((x0, y0, x1, y1))
    arr = np.array(spr).astype(np.float32)
    al = arr[..., 3:4] / 255.0
    pre = arr[..., :3] * al
    w, h = max(1, round(spr.width * k)), max(1, round(spr.height * k))
    pim = Image.fromarray(pre.astype(np.uint8), 'RGB').resize((w, h), Image.BOX)
    aim = Image.fromarray(arr[..., 3].astype(np.uint8), 'L').resize((w, h), Image.BOX)
    p = np.array(pim).astype(np.float32)
    a_ = np.array(aim).astype(np.float32)[..., None] / 255.0
    rgb = np.where(a_ > 0.05, p / np.maximum(a_, 1e-3), 0)
    out = np.dstack([np.clip(rgb, 0, 255), a_ * 255]).astype(np.uint8)
    return Image.fromarray(out, 'RGBA')


def place(spr):
    a = np.array(spr)
    al = a[..., 3] > 110
    ys, xs = np.where(al)
    cx = xs.mean()
    bottom = ys.max()
    fr = Image.new('RGBA', (FW, FH), (0, 0, 0, 0))
    ox = int(round(FW / 2 - cx))
    oy = FEET - bottom
    fr.alpha_composite(spr, (max(0, ox) if ox >= 0 else 0, 0)) if False else None
    big = Image.new('RGBA', (FW + 40, FH + 40), (0, 0, 0, 0))
    big.alpha_composite(spr, (20 + ox, 20 + oy))
    return big.crop((20, 20, 20 + FW, 20 + FH))


NECK = 20
HIP = 30


def centre_x(frame, y0, y1):
    a = np.array(frame)[y0:y1, :, 3] > 110
    return np.where(a)[1].mean()


def side_cycle(src, boxes, base, k):
    stride_a = base[10]
    stride_b = base[8].transpose(Image.FLIP_LEFT_RIGHT)
    ref_h = np.mean([boxes[i][1] - boxes[i][0] for i in (8, 9, 10, 11)])
    k_idle = k * ref_h / (boxes[2][1] - boxes[2][0])
    stand = place(shrink(src, boxes[2], k_idle)).transpose(Image.FLIP_LEFT_RIGHT)
    head = stride_a.crop((0, 0, FW, NECK))
    neck_x = centre_x(stride_a, NECK, NECK + 4)

    def assemble(body, bob=0):
        dx = int(round(neck_x - centre_x(body, NECK, NECK + 4)))
        fr = Image.new('RGBA', (FW, FH), (0, 0, 0, 0))
        low = body.crop((0, NECK, FW, FH))
        fr.paste(low, (dx, NECK))
        if bob:
            torso = fr.crop((0, NECK, FW, NECK + 9))
            fr.paste(torso, (0, NECK - bob))
        fr.alpha_composite(head, (0, -bob))
        return fr

    legs = stand.crop((0, HIP, FW, FH))
    dx = int(round(centre_x(stride_a, HIP - 2, HIP) - centre_x(stand, HIP - 2, HIP)))
    closed = stride_a.copy()
    closed.paste(Image.new('RGBA', (FW, FH - HIP)), (0, HIP))
    closed.paste(legs, (dx, HIP))
    passing = assemble(closed, 1)
    return [assemble(stride_a), passing, assemble(stride_b), passing, assemble(closed)]


def lum(rgb):
    return 0.2126 * rgb[..., 0] + 0.7152 * rgb[..., 1] + 0.0722 * rgb[..., 2]


def hexrgb(h):
    h = h.lstrip('#')
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float32)


def ramp_color(t, dk, mid, lt):
    t = np.clip(t, 0, 1.6)[..., None]
    lo = dk + (mid - dk) * np.clip(t, 0, 1)
    hi = mid + (lt - mid) * np.clip(t - 1, 0, 0.6) / 0.6
    return np.where(t <= 1, lo, hi)


def recolor(frame, spec):
    a = np.array(frame).astype(np.float32)
    rgb, al = a[..., :3], a[..., 3]
    op = al > 110
    ys, xs = np.where(op)
    if len(ys) == 0:
        return frame
    y0, y1 = ys.min(), ys.max()
    h = max(1, y1 - y0)
    yy = np.arange(frame.height)[:, None] * np.ones((1, frame.width))
    rel = (yy - y0) / h
    L = lum(rgb)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    mx, mn = rgb.max(axis=2), rgb.min(axis=2)
    sat = (mx - mn) / np.maximum(mx, 1)
    magenta = op & (r > 70) & (b > 40) & (g < 0.62 * r) & (sat > 0.35)
    skin = op & (r > g) & (g > b * 0.9) & ((r - b) > 22) & (L > 46) & ~magenta
    white = op & (L > 120) & (sat < 0.3)
    dark_px = op & ~magenta & ~skin & ~white
    t = (L - 8) / 52.0
    out = rgb.copy()
    acc = spec['accent']
    t_acc = np.clip(lum(rgb) / 130.0, 0.15, 1.3)
    out[magenta] = ramp_color(t_acc, acc[0], acc[1], acc[2])[magenta]
    zones = [
        (rel < 0.36, spec['hair']),
        ((rel >= 0.36) & (rel < 0.66), spec['jacket']),
        (rel >= 0.66, spec['pants']),
    ]
    for zmask, (dk, mid, lt) in zones:
        mk = dark_px & zmask
        out[mk] = ramp_color(t, dk, mid, lt)[mk]
    if spec.get('shoes') is not None:
        mk = white & (rel > 0.86)
        out[mk] = (out[mk] * 0.35 + spec['shoes'] * 0.65)
    res = np.dstack([np.clip(out, 0, 255), al]).astype(np.uint8)
    return Image.fromarray(res, 'RGBA')


def lift(frame, gamma=0.72, tint=(0.97, 0.97, 1.10)):
    a = np.array(frame).astype(np.float32)
    rgb = (a[..., :3] / 255.0) ** gamma * 255.0 * np.array(tint)
    return Image.fromarray(np.dstack([np.clip(rgb, 0, 255), a[..., 3]]).astype(np.uint8), 'RGBA')


def rim_light(frame, color=(110, 225, 255), strength=0.42):
    a = np.array(frame)
    al = a[..., 3] > 110
    up = np.zeros_like(al); up[1:] = al[:-1]
    left = np.zeros_like(al); left[:, 1:] = al[:, :-1]
    edge = al & (~up | ~left)
    rimmask = edge
    col = np.array(color, dtype=np.float32)
    rgb = a[..., :3].astype(np.float32)
    rgb[rimmask] = rgb[rimmask] * (1 - strength) + col * strength
    a[..., :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    return Image.fromarray(a, 'RGBA')


def quantize_sheet(frames, ncol=26):
    n = len(frames)
    W = FW * n
    big = Image.new('RGBA', (W, FH))
    for i, f in enumerate(frames):
        big.alpha_composite(f, (i * FW, 0))
    arr = np.array(big)
    op = arr[..., 3] > 110
    rgb = arr[..., :3].copy()
    px = rgb[op]
    strip = Image.fromarray(px.reshape(1, -1, 3), 'RGB')
    pal = strip.quantize(ncol, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    palette = np.array(pal.getpalette()[:ncol * 3]).reshape(-1, 3).astype(np.float32)
    d = ((px[:, None, :].astype(np.float32) - palette[None, :, :]) ** 2).sum(axis=2)
    idx = d.argmin(axis=1)
    rgb[op] = palette[idx].astype(np.uint8)
    out = np.dstack([rgb, (op * 255).astype(np.uint8)])
    outim = Image.fromarray(out, 'RGBA')
    return [outim.crop((i * FW, 0, (i + 1) * FW, FH)) for i in range(n)]


def add_shadow(frame):
    sh = Image.new('RGBA', frame.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse([FW // 2 - 9, FEET - 2, FW // 2 + 9, FEET + 2], fill=(8, 4, 22, 105))
    sh.alpha_composite(frame)
    return sh


VARIANTS = {
    'alex': None,
    'jamie': dict(hair=(hexrgb('#7a2a08'), hexrgb('#ff7a1f'), hexrgb('#ffc080')),
                  jacket=(hexrgb('#0c3a40'), hexrgb('#1aa8a0'), hexrgb('#7af0e0')),
                  pants=(hexrgb('#1c2210'), hexrgb('#4a5a24'), hexrgb('#9aae58')),
                  accent=(hexrgb('#7a2a08'), hexrgb('#ff7a1f'), hexrgb('#ffd29a')), shoes=hexrgb('#f2f0ff'), rim=(255, 160, 90)),
    'morgan': dict(hair=(hexrgb('#06040f'), hexrgb('#2a2a78'), hexrgb('#6a7af0')),
                   jacket=(hexrgb('#2a1058'), hexrgb('#7a3cf0'), hexrgb('#c8a0ff')),
                   pants=(hexrgb('#07050f'), hexrgb('#22204a'), hexrgb('#4a4690')),
                   accent=(hexrgb('#0a4a66'), hexrgb('#22c8f0'), hexrgb('#b8f6ff')), shoes=None, rim=(190, 140, 255)),
    'riley': dict(hair=(hexrgb('#0a5a78'), hexrgb('#22c0e8'), hexrgb('#b8f8ff')),
                  jacket=(hexrgb('#6a4a08'), hexrgb('#f0b820'), hexrgb('#fff080')),
                  pants=(hexrgb('#102a44'), hexrgb('#2a6890'), hexrgb('#6cb8e0')),
                  accent=(hexrgb('#800a58'), hexrgb('#ff3cb8'), hexrgb('#ffc0ec')), shoes=hexrgb('#ffb0e0'), rim=(255, 140, 220)),
    'chuy': dict(hair=(hexrgb('#4a4a58'), hexrgb('#a8a8b8'), hexrgb('#f0f0f8')),
                 jacket=(hexrgb('#5a4630'), hexrgb('#d8c49a'), hexrgb('#fff4d6')),
                 pants=(hexrgb('#2a1a10'), hexrgb('#6a4424'), hexrgb('#b08050')),
                 accent=(hexrgb('#3a5a10'), hexrgb('#8fe07a'), hexrgb('#e0ffd0')), shoes=hexrgb('#c8a070'), rim=(160, 230, 140)),
}


def without_crate(frame):
    a = np.array(frame)
    a[28:FH, :9] = 0
    a[28:FH, 23:] = 0
    a[28:34, 14:18] = 0
    a[34:FH, 14:18] = 0
    return Image.fromarray(a, 'RGBA')


def build_all(outdir):
    src, boxes = segment()
    assert len(boxes) == 16, len(boxes)
    k = TARGET_H / 280.0
    base = [place(shrink(src, b, k)) for b in boxes]
    side = side_cycle(src, boxes, base, k)
    seq = {
        'down':  [base[4], base[0], base[5], base[0], base[0]],
        'left':  side,
        'right': side,
        'up':    [base[6], base[1], base[7], base[1], base[1]],
    }
    extras = [base[12], base[13], base[14], base[15]]
    results = {}
    for name, spec in VARIANTS.items():
        rimc = (110, 225, 255) if spec is None else spec['rim']
        order = ['down', 'left', 'right', 'up']
        frames = []
        for d in order:
            for f in seq[d]:
                fr = f
                if d == 'left':
                    fr = fr.transpose(Image.FLIP_LEFT_RIGHT)
                if spec is None:
                    fr = lift(fr)
                else:
                    fr = recolor(lift(fr, 0.8, (1, 1, 1)), spec)
                frames.append(fr)
        ex = []
        for e in extras:
            e2 = lift(e) if spec is None else recolor(lift(e, 0.8, (1, 1, 1)), spec)
            ex.append(e2)
        ex.append(without_crate(ex[2]))
        allf = quantize_sheet(frames + ex, ncol=30)
        frames, ex = allf[:20], allf[20:]
        frames = [add_shadow(rim_light(f, rimc)) for f in frames]
        ex = [add_shadow(rim_light(f, rimc)) for f in ex]
        sheet = Image.new('RGBA', (FW * 5, FH * 4), (0, 0, 0, 0))
        for i, f in enumerate(frames):
            sheet.alpha_composite(f, ((i % 5) * FW, (i // 5) * FH))
        exs = Image.new('RGBA', (FW * len(ex), FH), (0, 0, 0, 0))
        for i, f in enumerate(ex):
            exs.alpha_composite(f, (i * FW, 0))
        sheet.save(f'{outdir}/{name}.png')
        exs.save(f'{outdir}/{name}_extras.png')
        results[name] = (sheet, exs)
    return results


if __name__ == '__main__':
    import os
    os.makedirs(HERE + '/chars_out', exist_ok=True)
    res = build_all(HERE + '/chars_out')
    names = list(res)
    S = Image.new('RGBA', (FW * 5 * len(names) + 10 * len(names), FH * 4), (34, 24, 54, 255))
    for i, n in enumerate(names):
        S.alpha_composite(res[n][0], (i * (FW * 5 + 10), 0))
    S = S.resize((S.width * 3, S.height * 3), Image.NEAREST)
    S.save(HERE + '/out_chars2.png')
    print(S.size)
