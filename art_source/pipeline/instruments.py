import os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = os.path.join(HERE, '..', 'instrument_sheet.png')
SYNTH = [(32, 16, 264, 196), (340, 18, 575, 196), (650, 16, 888, 196), (962, 17, 1195, 196), (1272, 16, 1503, 196)]
DRUMS = [(24, 459, 270, 691), (335, 460, 581, 690), (646, 460, 892, 690), (956, 459, 1201, 690), (1267, 461, 1511, 691)]
SPEC = {'synth': (SYNTH, 54, 44), 'drums': (DRUMS, 58, 92)}
BAND = {'alex': None, 'jamie': (18, 122), 'riley': (135, 30)}
CW, CH = 300, 250


def load():
    x = np.array(Image.open(SHEET).convert('RGBA'))
    rgb = x[..., :3].astype(int)
    bg = (rgb.min(axis=2) > 212) & (rgb.max(axis=2) - rgb.min(axis=2) < 16)
    lab, _ = ndi.label(bg)
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    x[np.isin(lab, list(edge)), 3] = 0
    return x


def aligned(x, box, name):
    l, t, r, b = box
    c = x[t:b, l:r].copy()
    solid = c[..., 3] > 128
    if name == 'synth':
        ax = np.where(solid[-30:])[1].min() + 116
    else:
        rgb = c[..., :3].astype(int)
        bolt = solid & (rgb[..., 0] > 210) & (rgb[..., 1] > 150) & (rgb[..., 2] < 90)
        bolt[:int(c.shape[0] * 0.65)] = False
        ax = int(round(np.where(bolt)[1].mean()))
    out = np.zeros((CH, CW, 4), np.uint8)
    ox, oy = CW // 2 - ax, CH - c.shape[0]
    out[oy:, ox:ox + c.shape[1]] = c
    rgb = out[..., :3].astype(int)
    pocket = (out[..., 3] > 0) & (rgb.min(axis=2) > 222) & (rgb.max(axis=2) - rgb.min(axis=2) < 12)
    pocket[CH - c.shape[0] + (106 if name == 'synth' else 122):] = False
    lab, n = ndi.label(pocket)
    size = ndi.sum(pocket, lab, range(1, n + 1))
    out[np.isin(lab, [i + 1 for i, s in enumerate(size) if s > 40]), 3] = 0
    return out


def press(frame, side):
    top = CH - 180
    x0, x1 = (CW // 2 - 48, CW // 2 - 8) if side < 0 else (CW // 2 + 8, CW // 2 + 48)
    y0, y1 = top + 100, top + 134
    out = frame.copy()
    part = frame[y0:y1, x0:x1]
    dst = out[y0 + 7:y1 + 7, x0 + side * 9:x1 + side * 9]
    dst[part[..., 3] > 0] = part[part[..., 3] > 0]
    return out


def recolour(frame, name, who):
    if who is None:
        return frame
    hair_h, coat_h = who
    hsv = np.array(Image.fromarray(frame[..., :3]).convert('HSV')).astype(int)
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    yy, xx = np.mgrid[0:CH, 0:CW]
    top = CH - (180 if name == 'synth' else 232)
    if name == 'synth':
        body = (yy < top + 112) & (abs(xx - CW // 2) < 75)
    else:
        body = (yy < top + 120) & (abs(xx - CW // 2) < 58)
    skin = (h < 28) & (s > 45) & (v > 135)
    gold = (h > 18) & (h < 45) & (s > 120) & (v > 120)
    cloth = body & (frame[..., 3] > 0) & ~skin & ~gold & (v < 205)
    hair = cloth & (yy < top + 68)
    coat = cloth & ~hair & (v > 22)
    for mask, hue, gain, lift in ((hair, hair_h, 2.4, 45), (coat, coat_h, 2.0, 35)):
        h[mask] = hue
        s[mask] = 200
        v[mask] = np.clip(v[mask] * gain + lift, 0, 235)
    rgb = np.array(Image.fromarray(np.dstack([h, s, v]).astype(np.uint8), 'HSV').convert('RGB'))
    out = frame.copy()
    out[..., :3] = rgb
    return out


def build_all(outdir):
    x = load()
    for name, (boxes, width, static) in SPEC.items():
        frames = [aligned(x, bx, name) for bx in boxes]
        for f in frames[1:]:
            f[CH - static:] = frames[0][CH - static:]
        if name == 'synth':
            frames += [press(frames[0], -1), press(frames[0], 1)]
        k = width / (boxes[0][2] - boxes[0][0])
        size = (round(CW * k), round(CH * k))
        for who, colours in BAND.items():
            if who != 'alex' and (who == 'jamie') != (name == 'drums'):
                continue
            strip = Image.new('RGBA', (size[0] * len(frames), size[1]))
            for i, f in enumerate(frames):
                small = np.array(Image.fromarray(recolour(f, name, colours)).resize(size, Image.BOX))
                small[..., 3] = np.where(small[..., 3] > 120, 255, 0)
                strip.paste(Image.fromarray(small), (i * size[0], 0))
            alpha = strip.getchannel('A')
            strip = strip.convert('RGB').quantize(48, dither=Image.Dither.NONE).convert('RGBA')
            strip.putalpha(alpha)
            strip.save(os.path.join(outdir, '%s_%s.png' % (name, who)))


if __name__ == '__main__':
    out = os.path.join(HERE, '..', '..', 'art', 'playing')
    os.makedirs(out, exist_ok=True)
    build_all(out)
