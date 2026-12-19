import os
HERE = os.path.dirname(os.path.abspath(__file__))
import random, math
from PIL import Image
from lib import *

M, WD, RD, CY, MG, YL, OR, GR, PU, BL, CR = (R['metal'], R['wood'], R['red'], R['cyan'], R['mag'], R['yel'],
                                             R['ora'], R['grn'], R['pur'], R['blu'], R['cream'])
PROPS = {}


def prop(name, w, h, origin, foot, shadow=None, glows=None, interact=None, solid=True):
    def deco(fn):
        PROPS[name] = dict(fn=fn, w=w, h=h, origin=origin, foot=foot, shadow=shadow, glows=glows or [],
                           interact=interact, solid=solid)
        return fn
    return deco


def slab(cv, x0, y0, x1, y1, base, hl=0.22, sh=0.35):
    cv.rect(x0, y0, x1, y1, base)
    cv.hl(x0, x1, y0, lite(base, hl))
    cv.hl(x0, x1, y1, dark(base, sh))
    cv.vl(x0, y0, y1, lite(base, hl * 0.5))
    cv.vl(x1, y0, y1, dark(base, sh * 0.6))


def knob(cv, x, y, base=None):
    base = base or M[6]
    cv.px(x, y, lite(base, 0.5)); cv.px(x + 1, y, base); cv.px(x, y + 1, base); cv.px(x + 1, y + 1, dark(base, 0.45))


def disc(cv, cx, cy, rx, ry, base, rim=None):
    cv.ell(cx - rx, cy - ry, cx + rx, cy + ry, dark(base, 0.45) if rim is None else rim)
    cv.ell(cx - rx + 1, cy - ry + 1, cx + rx - 1, cy + ry - 1, base)
    if rx >= 4:
        cv.hl(cx - rx + 2, cx - 1, cy - ry + 1, lite(base, 0.4))
        cv.px(cx - rx + 1, cy - 1 if ry > 2 else cy, lite(base, 0.25))


def grille(cv, x0, y0, x1, y1, a, b):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            cv.px(x, y, a if (x + y) % 2 == 0 else b)
    cv.frame(x0, y0, x1, y1, dark(b, 0.4))


def led(cv, x, y, c):
    cv.px(x, y, lite(c, 0.7)); cv.px(x + 1, y, c)


def sticker(cv, x, y, w, h, c):
    cv.rect(x, y, x + w - 1, y + h - 1, c)
    cv.hl(x, x + w - 1, y, lite(c, 0.4))
    if w > 3: cv.px(x + 1, y + 1, lite(c, 0.7))


@prop('drums', 84, 70, (42, 64), (-26, -26, 26, 0), shadow=(8, 52, 76, 68),
      interact=dict(id='drums', title='Used drum kit', desc='Jamie keeps it alive with duct tape. Still sounds great.'))
def drums(cv):
    gold, goldd = YL[4], YL[2]
    def cymbal(cx, cy, rx, ry, pole_to):
        cv.vl(cx, cy, pole_to, M[3]); cv.vl(cx + 1, cy, pole_to, M[1])
        cv.ell(cx - rx, cy - ry, cx + rx, cy + ry, goldd)
        cv.ell(cx - rx + 1, cy - ry + 1, cx + rx - 1, cy + ry - 1, gold)
        cv.hl(cx - rx + 3, cx + 1, cy - ry + 1, YL[6])
        cv.px(cx, cy, goldd); cv.px(cx + 1, cy, goldd)
        cv.hl(cx - rx + 2, cx + rx - 2, cy + 1, YL[3])
    cymbal(12, 16, 12, 4, 46)
    cymbal(70, 13, 12, 4, 48)
    cymbal(58, 28, 11, 3, 46)
    cv.vl(15, 34, 56, M[3]); cv.ell(7, 33, 23, 38, goldd); cv.ell(8, 32, 22, 36, gold); cv.hl(10, 16, 32, YL[6])
    def tom(cx, cy, rx, shell_h, shell):
        for k in range(shell_h):
            t = k / max(1, shell_h - 1)
            cv.ell(cx - rx, cy - 3 + k, cx + rx, cy + 3 + k, mix(shell, dark(shell, 0.5), t) if k else shell)
        cv.ell(cx - rx, cy - 3, cx + rx, cy + 3, M[5])
        cv.ell(cx - rx + 1, cy - 2, cx + rx - 1, cy + 2, CR[5])
        cv.hl(cx - rx + 3, cx - 1, cy - 1, CR[4]); cv.px(cx, cy, CR[3])
        cv.vl(cx - rx, cy + 1, cy + shell_h, lite(shell, 0.2))
    cx, cy, r = 42, 44, 17
    cv.ell(cx - r - 1, cy - r, cx + r + 1, cy + r - 1, RD[1])
    cv.ell(cx - r, cy - r + 1, cx + r, cy + r - 2, RD[3])
    cv.ell(cx - r + 2, cy - r + 3, cx + r - 2, cy + r - 4, RD[2])
    cv.ell(cx - r + 4, cy - r + 5, cx + r - 4, cy + r - 6, hx('#0d0a16'))
    cv.ell(cx - r + 4, cy - r + 5, cx + r - 4, cy + r - 6, hx('#0d0a16'))
    cv.poly([(cx - 3, cy - 8), (cx + 3, cy - 8), (cx, cy - 2), (cx + 4, cy - 2), (cx - 4, cy + 8), (cx - 1, cy + 1), (cx - 4, cy + 1)], YL[4])
    cv.line(cx - 2, cy - 7, cx - 3, cy - 2, YL[5])
    cv.hl(cx - r + 6, cx - 4, cy - r + 7, M[2])
    for a in range(0, 360, 45):
        lx = int(cx + math.cos(math.radians(a)) * (r - 1))
        ly = int(cy - 1 + math.sin(math.radians(a)) * (r - 2))
        cv.px(lx, ly, M[6])
    tom(32, 22, 9, 7, RD[3]); tom(52, 22, 9, 7, RD[3])
    cx2, cy2 = 70, 46
    for k in range(10):
        cv.ell(cx2 - 9, cy2 - 3 + k, cx2 + 9, cy2 + 3 + k, mix(RD[3], dark(RD[3], 0.5), k / 9))
    cv.ell(cx2 - 9, cy2 - 3, cx2 + 9, cy2 + 3, M[5]); cv.ell(cx2 - 8, cy2 - 2, cx2 + 8, cy2 + 2, CR[5])
    cv.hl(cx2 - 5, cx2 - 1, cy2 - 1, CR[4])
    cx3, cy3 = 17, 52
    for k in range(5):
        cv.ell(cx3 - 9, cy3 - 3 + k, cx3 + 9, cy3 + 3 + k, mix(M[6], M[3], k / 4))
    cv.ell(cx3 - 9, cy3 - 3, cx3 + 9, cy3 + 3, M[5]); cv.ell(cx3 - 8, cy3 - 2, cx3 + 8, cy3 + 2, CR[5])
    cv.hl(cx3 - 5, cx3 - 1, cy3 - 1, CR[4])
    for x in range(cx3 - 6, cx3 + 7, 2): cv.px(x, cy3 + 1, M[3])
    sx, sy = 42, 62
    cv.vl(sx, sy + 1, sy + 3, M[3])
    cv.ell(sx - 9, sy - 3, sx + 9, sy + 2, hx('#1b1428'))
    cv.ell(sx - 8, sy - 3, sx + 8, sy + 1, hx('#2b2240'))
    cv.hl(sx - 5, sx - 1, sy - 2, hx('#4a3d6e'))
    cv.line(sx - 6, sy + 3, sx + 6, sy + 3, M[2])
    cv.rect(40, 61, 44, 62, M[5])


@prop('amp_stack', 44, 66, (22, 62), (-19, -16, 19, 0), shadow=(2, 54, 42, 64))
def amp_stack(cv):
    top_c, front = hx('#241f30'), hx('#16121f')
    slab(cv, 3, 6, 40, 11, hx('#2c2638'))
    cv.rect(3, 12, 40, 26, front); cv.frame(3, 12, 40, 26, hx('#0d0a16'))
    cv.hl(4, 39, 12, hx('#322b44'))
    cv.rect(5, 14, 38, 24, YL[2]); cv.rect(5, 14, 38, 15, YL[3]); cv.hl(5, 38, 14, YL[5])
    cv.hl(5, 38, 24, YL[1])
    for i in range(8):
        kx = 8 + i * 4
        cv.rect(kx, 17, kx + 2, 19, hx('#0e0b18')); cv.px(kx, 17, M[6])
    cv.px(34, 21, RD[5]); cv.px(35, 21, RD[4])
    cv.hl(8, 20, 22, hx('#fff2b0'))
    cv.px(10, 21, hx('#fff2b0')); cv.px(13, 21, hx('#fff2b0')); cv.px(17, 21, hx('#fff2b0'))
    cv.rect(18, 3, 25, 5, hx('#0f0c19')); cv.hl(18, 25, 3, M[3])
    cv.rect(1, 28, 42, 60, front)
    cv.frame(1, 28, 42, 60, hx('#0d0a16'))
    cv.hl(2, 41, 28, hx('#3a3250')); cv.vl(2, 29, 59, hx('#2a2340'))
    grille(cv, 5, 31, 38, 56, hx('#9a7a3a'), hx('#6a5226'))
    cv.hl(5, 38, 31, hx('#d9b866')); cv.vl(5, 32, 55, hx('#b8944a'))
    cv.hl(5, 38, 56, hx('#3d2d12')); cv.vl(38, 32, 55, hx('#3d2d12'))
    cv.hl(5, 38, 43, WD[1])
    cv.frame(4, 30, 39, 57, CR[4])
    cv.rect(16, 45, 27, 47, hx('#0d0a16')); cv.hl(17, 26, 46, CR[5])
    cv.rect(3, 61, 7, 63, hx('#0d0a16')); cv.rect(36, 61, 40, 63, hx('#0d0a16'))
    cv.rect(3, 61, 40, 61, hx('#0d0a16'))


@prop('combo_amp', 34, 36, (17, 33), (-14, -9, 14, 0), shadow=(1, 28, 33, 35))
def combo_amp(cv):
    slab(cv, 2, 8, 31, 13, hx('#8a1a2a'))
    cv.hl(2, 31, 8, RD[5])
    cv.rect(2, 14, 31, 31, hx('#a8192f')); cv.frame(2, 14, 31, 31, RD[0])
    cv.hl(3, 30, 14, RD[5]); cv.vl(3, 15, 30, RD[4])
    cv.rect(4, 15, 29, 19, hx('#0e0b18'))
    for i in range(7): knob(cv, 6 + i * 3, 16, M[6])
    led(cv, 26, 17, RD[5])
    grille(cv, 5, 21, 28, 29, hx('#d2c7a8'), hx('#a89c80'))
    cv.hl(5, 28, 21, CR[5]); cv.frame(4, 20, 29, 30, CR[5])
    cv.rect(13, 3, 20, 6, hx('#0e0b18')); cv.hl(13, 20, 3, M[3])
    cv.hl(2, 31, 31, RD[0])
    cv.rect(4, 32, 6, 33, hx('#0d0a16')); cv.rect(27, 32, 29, 33, hx('#0d0a16'))


@prop('bass_amp', 40, 50, (20, 47), (-17, -10, 17, 0), shadow=(1, 40, 39, 49))
def bass_amp(cv):
    slab(cv, 2, 4, 37, 9, hx('#241f30'))
    cv.rect(2, 10, 37, 20, hx('#1a1526')); cv.frame(2, 10, 37, 20, hx('#0d0a16'))
    for i in range(6): knob(cv, 5 + i * 5, 12, M[5])
    cv.hl(5, 32, 17, OR[3]); cv.hl(5, 32, 18, OR[2])
    led(cv, 33, 12, GR[5])
    cv.rect(2, 21, 37, 44, hx('#15101f')); cv.frame(2, 21, 37, 44, hx('#0d0a16'))
    cv.hl(3, 36, 21, hx('#332b48'))
    cv.rect(6, 24, 33, 41, hx('#0b0812'))
    cv.ell(10, 25, 29, 40, hx('#1e1830'))
    cv.ell(13, 28, 26, 37, hx('#0b0812'))
    cv.ello(10, 25, 29, 40, M[4])
    cv.hl(13, 18, 26, M[3])
    cv.frame(5, 23, 34, 42, OR[3])
    cv.rect(16, 46, 23, 46, hx('#0d0a16'))
    cv.rect(4, 45, 8, 47, hx('#0d0a16')); cv.rect(31, 45, 35, 47, hx('#0d0a16'))


@prop('guitar_rack', 44, 56, (22, 52), (-14, -5, 14, 0), shadow=(5, 44, 40, 54),
      interact=dict(id='instruments', title='Instrument corner', desc='Check the instruments you own.'))
def guitar_rack(cv):
    def guitar(cx, top, body_c, guard, kind):
        cv.vl(cx, top + 4, top + 26, WD[3]); cv.vl(cx + 1, top + 4, top + 26, WD[5])
        for f in range(top + 8, top + 26, 3): cv.px(cx, f, M[6])
        cv.rect(cx - 1, top, cx + 2, top + 4, WD[1]); cv.px(cx + 2, top, WD[3])
        cv.px(cx - 1, top + 1, M[6]); cv.px(cx - 1, top + 3, M[6]); cv.px(cx + 2, top + 2, M[6])
        by = top + 26
        if kind == 'strat':
            cv.ell(cx - 6, by - 2, cx + 7, by + 14, dark(body_c, 0.4))
            cv.ell(cx - 5, by - 2, cx + 6, by + 13, body_c)
            cv.hl(cx - 3, cx, by, lite(body_c, 0.5)); cv.px(cx - 4, by + 3, lite(body_c, 0.35))
            cv.rect(cx - 2, by + 3, cx + 3, by + 11, guard)
            cv.hl(cx - 2, cx + 3, by + 5, M[6]); cv.hl(cx - 2, cx + 3, by + 8, M[6])
        else:
            cv.ell(cx - 6, by - 3, cx + 7, by + 13, dark(body_c, 0.5))
            cv.ell(cx - 5, by - 3, cx + 6, by + 12, body_c)
            cv.ell(cx - 3, by - 1, cx + 4, by + 8, lite(body_c, 0.25))
            cv.rect(cx - 2, by + 4, cx + 3, by + 6, M[1]); cv.rect(cx - 2, by + 8, cx + 3, by + 9, M[1])
        cv.rect(cx - 1, by + 10, cx + 2, by + 11, M[6])
    cv.rect(5, 19, 39, 20, M[2]); cv.hl(5, 39, 19, M[5])
    guitar(10, 4, RD[4], CR[5], 'strat')
    guitar(21, 2, hx('#c26a1c'), CR[3], 'bass')
    guitar(32, 5, CY[3], MG[4], 'strat')
    cv.rect(4, 44, 40, 46, M[3]); cv.hl(4, 40, 44, M[7]); cv.hl(4, 40, 46, M[0])
    cv.vl(4, 41, 46, M[5]); cv.vl(40, 41, 46, M[1])
    cv.rect(21, 47, 23, 49, M[2])
    cv.line(22, 49, 8, 53, M[3]); cv.line(22, 49, 36, 53, M[3]); cv.hl(8, 36, 53, M[1])
    cv.px(8, 53, M[6]); cv.px(36, 53, M[6])


@prop('mic_stand', 24, 56, (12, 52), (-4, -3, 4, 0), shadow=(2, 48, 22, 54))
def mic_stand(cv):
    cv.vl(12, 12, 48, M[3]); cv.vl(13, 12, 48, M[1])
    cv.hl(10, 15, 20, M[5])
    cv.line(12, 12, 6, 6, M[3])
    cv.ell(3, 2, 9, 8, M[4]); cv.ell(4, 3, 8, 7, M[6])
    cv.px(5, 4, M[7]); cv.rect(5, 8, 7, 12, hx('#14101c')); cv.hl(5, 7, 8, M[3])
    for x in range(3, 10):
        for y in range(2, 9):
            if (x + y) % 2 == 0 and cv.get(x, y)[3]: cv.px(x, y, M[4])
    cv.line(12, 48, 3, 52, M[3]); cv.line(13, 48, 21, 52, M[3]); cv.line(12, 48, 12, 53, M[3])
    cv.px(3, 52, M[6]); cv.px(21, 52, M[6])
    for a in range(0, 300, 20):
        cv.px(int(12 + math.cos(math.radians(a)) * 6), int(52 + math.sin(math.radians(a)) * 1.6), INK)


@prop('synth', 72, 46, (36, 42), (-26, -5, 26, 0), shadow=(6, 32, 66, 45),
      glows=[(36, 14, CY[3], 22, 9, 0.7)], interact=dict(id='synth', title='Synthesizer', desc='A secondhand analog synth. Riley refuses to let anyone move it.'))
def synth(cv):
    cv.line(14, 28, 34, 42, M[3]); cv.line(58, 28, 38, 42, M[3]); cv.line(14, 42, 34, 28, M[3]); cv.line(58, 42, 38, 28, M[3])
    cv.hl(10, 18, 42, M[4]); cv.hl(54, 62, 42, M[4])
    body = hx('#1b1630')
    slab(cv, 4, 4, 67, 17, body)
    cv.hl(4, 67, 4, hx('#4a3d78'))
    cv.rect(4, 4, 7, 27, WD[3]); cv.rect(64, 4, 67, 27, WD[3]); cv.vl(4, 4, 27, WD[5]); cv.vl(67, 4, 27, WD[1])
    for i in range(8): knob(cv, 10 + i * 3, 6, [M[6], RD[4], CY[4], YL[4]][i % 4])
    for i in range(5):
        sx = 12 + i * 4
        cv.vl(sx, 10, 15, M[0]); cv.px(sx, 11 + (i * 2) % 4, M[7])
    cv.rect(38, 6, 56, 14, hx('#031418')); cv.frame(38, 6, 56, 14, M[3])
    cv.hl(39, 55, 8, CY[4]); cv.hl(39, 50, 10, CY[3]); cv.hl(39, 53, 12, CY[2])
    cv.px(55, 7, MG[4])
    cv.rect(59, 6, 62, 8, RD[3]); cv.rect(59, 10, 62, 12, GR[3])
    cv.rect(8, 18, 63, 26, CR[5])
    for x in range(8, 64, 3):
        cv.vl(x, 18, 26, CR[2])
    cv.hl(8, 63, 26, CR[2])
    for i, x in enumerate(range(10, 62, 3)):
        if i % 7 in (2, 6): continue
        cv.rect(x, 18, x + 1, 23, hx('#0c0814'))
        cv.px(x, 18, M[3])
    cv.rect(4, 27, 67, 29, hx('#120e22')); cv.hl(4, 67, 27, M[3])
    sticker(cv, 20, 28, 3, 1, MG[4])


@prop('desk', 104, 72, (52, 66), (-46, -16, 46, 0), shadow=(2, 56, 102, 70),
      glows=[(40, 22, CY[3], 28, 14, 0.8), (62, 24, MG[3], 16, 10, 0.5)],
      interact=dict(id='workbench', title='Songwriting desk', desc='Open your songwriting workspace.'))
def desk(cv):
    for sx in (4, 82):
        slab(cv, sx, 12, sx + 17, 40, hx('#1b1626'))
        cv.rect(sx + 1, 13, sx + 16, 14, hx('#332b48'))
        cv.ell(sx + 4, 17, sx + 13, 28, hx('#0b0812')); cv.ell(sx + 5, 18, sx + 12, 27, hx('#241d38'))
        cv.ell(sx + 7, 20, sx + 10, 25, hx('#0b0812')); cv.px(sx + 6, 19, M[4])
        cv.ell(sx + 6, 31, sx + 11, 35, hx('#0b0812')); cv.px(sx + 7, 32, M[5])
        led(cv, sx + 12, 38, GR[4])
    mx, my = 28, 2
    slab(cv, mx, my, mx + 41, my + 29, hx('#0f0b1a'))
    cv.rect(mx + 2, my + 2, mx + 39, my + 26, hx('#07101c'))
    cv.rect(mx + 2, my + 2, mx + 39, my + 4, hx('#17213a'))
    cv.px(mx + 4, my + 3, RD[4]); cv.px(mx + 6, my + 3, YL[4]); cv.px(mx + 8, my + 3, GR[4])
    rows = [(MG[3], [(4, 12), (16, 26)]), (CY[3], [(2, 9), (11, 20), (24, 34)]), (YL[3], [(8, 18), (22, 32)]), (GR[3], [(2, 14), (18, 24)]),
            (PU[4], [(6, 16), (20, 36)])]
    for r_, (c, segs) in enumerate(rows):
        yy = my + 6 + r_ * 4
        cv.hl(mx + 2, mx + 39, yy + 3, hx('#122036'))
        for (a, b) in segs:
            cv.rect(mx + 2 + a, yy, mx + 2 + b, yy + 2, c)
            cv.hl(mx + 2 + a, mx + 2 + b, yy, lite(c, 0.4))
            for q in range(a + 1, b, 3): cv.px(mx + 2 + q, yy + 1, dark(c, 0.5))
    cv.vl(mx + 20, my + 5, my + 25, R['red'][5])
    cv.rect(mx + 14, my + 30, mx + 27, my + 31, hx('#0f0b1a'))
    cv.rect(mx + 10, my + 32, mx + 31, my + 33, M[2])
    slab(cv, 0, 41, 103, 48, WD[4], 0.25, 0.3)
    cv.hl(0, 103, 41, WD[6])
    for x in range(6, 100, 11): cv.px(x, 44, WD[3])
    for x in range(3, 100, 17): cv.px(x, 46, WD[5])
    slab(cv, 0, 49, 103, 53, WD[2])
    cv.hl(0, 103, 49, WD[3])
    for lx in (3, 95):
        cv.rect(lx, 54, lx + 5, 65, WD[2]); cv.vl(lx, 54, 65, WD[3]); cv.vl(lx + 5, 54, 65, WD[0]); cv.hl(lx, lx + 5, 65, WD[0])
    cv.rect(10, 55, 90, 63, WD[1])
    cv.hl(10, 90, 55, WD[0])
    slab(cv, 22, 36, 44, 41, hx('#1e1a2c'))
    for i in range(7):
        cv.vl(24 + i * 3, 37, 40, M[2]); cv.px(24 + i * 3, 37 + (i * 2) % 3, [RD[4], YL[4], CY[4]][i % 3])
    slab(cv, 46, 36, 66, 41, CR[3], 0.2, 0.3)
    for x in range(48, 66, 2):
        cv.px(x, 38, CR[1]); cv.px(x + 1, 40, CR[1])
    cv.rect(69, 38, 71, 40, M[5]); cv.px(70, 38, M[7])
    cv.line(76, 40, 78, 30, M[3]); cv.line(78, 30, 84, 26, M[3])
    cv.ell(82, 24, 88, 29, hx('#2b2440')); cv.rect(83, 28, 87, 29, YL[5])
    cv.hl(74, 80, 41, M[1])
    cv.rect(18, 37, 20, 40, CR[5]); cv.px(21, 38, CR[4]); cv.hl(18, 20, 37, OR[4])
    cv.rect(10, 38, 15, 41, CR[4]); cv.hl(11, 14, 39, M[3])
    cv.ello(91, 36, 96, 41, hx('#161024')); cv.px(91, 38, RD[4]); cv.px(96, 38, RD[4])


@prop('chair', 22, 34, (11, 31), (-5, -4, 5, 0), shadow=(2, 26, 20, 33))
def chair(cv):
    cv.rect(3, 2, 18, 15, hx('#1b1628')); cv.frame(3, 2, 18, 15, hx('#0d0a16'))
    for y in range(4, 14, 2):
        for x in range(5, 17, 2): cv.px(x + (y // 2) % 2, y, hx('#2e2646'))
    cv.hl(4, 17, 3, hx('#4a3d6e'))
    cv.rect(7, 16, 14, 17, M[1])
    cv.rect(1, 17, 20, 23, hx('#231c36')); cv.hl(1, 20, 17, hx('#3a2f55')); cv.hl(1, 20, 23, hx('#0d0a16'))
    cv.rect(0, 12, 2, 19, M[2]); cv.rect(19, 12, 21, 19, M[2])
    cv.vl(10, 24, 28, M[3]); cv.vl(11, 24, 28, M[1])
    cv.line(11, 28, 2, 31, M[3]); cv.line(11, 28, 20, 31, M[3]); cv.line(11, 28, 11, 32, M[3])
    for (x, y) in ((2, 31), (20, 31), (11, 32), (5, 30), (17, 30)): cv.px(x, y, M[6])


@prop('sofa', 84, 46, (42, 42), (-38, -14, 38, 0), shadow=(2, 34, 82, 45), interact=dict(id='sofa', title='Old sofa', desc='The springs squeak. Perfect for brainstorming.'))
def sofa(cv):
    base = hx('#1f6a73'); bl = lite(base, 0.25); bd = dark(base, 0.4)
    slab(cv, 6, 2, 77, 9, lite(base, 0.08))
    cv.hl(6, 77, 2, lite(base, 0.45))
    cv.rect(6, 10, 77, 24, base)
    cv.hl(6, 77, 10, bl)
    for i in range(4):
        x0 = 8 + i * 17
        cv.rect(x0, 11, x0 + 15, 23, lite(base, 0.06)); cv.hl(x0, x0 + 15, 11, bl); cv.hl(x0, x0 + 15, 23, bd)
        cv.vl(x0 + 15, 12, 23, bd)
        cv.px(x0 + 7, 17, bd); cv.px(x0 + 8, 17, lite(base, 0.3))
        cv.px(x0 + 3, 14, bd); cv.px(x0 + 12, 14, bd)
    for i in range(3):
        x0 = 12 + i * 20
        slab(cv, x0, 25, x0 + 19, 30, lite(base, 0.12))
        cv.rect(x0, 31, x0 + 19, 36, base)
        cv.hl(x0, x0 + 19, 31, bl); cv.hl(x0, x0 + 19, 36, bd); cv.vl(x0 + 19, 31, 36, bd)
        cv.vl(x0, 25, 36, dark(base, 0.15))
    for (ax0, ax1) in ((0, 9), (74, 83)):
        slab(cv, ax0, 12, ax1, 20, lite(base, 0.1)); cv.hl(ax0, ax1, 12, lite(base, 0.5))
        cv.rect(ax0, 21, ax1, 37, base); cv.hl(ax0, ax1, 21, bl); cv.hl(ax0, ax1, 37, bd)
        cv.vl(ax1 if ax0 == 0 else ax0, 21, 37, bd)
    cv.rect(20, 33, 27, 34, M[5]); cv.hl(20, 27, 33, M[7])
    cv.hl(46, 56, 28, dark(base, 0.3))
    cv.poly([(60, 22), (73, 24), (71, 36), (59, 34)], MG[3]); cv.line(60, 22, 73, 24, MG[5]); cv.line(59, 34, 71, 36, MG[1])
    cv.px(66, 29, MG[1]); cv.px(65, 28, MG[5])
    for x in (3, 78): cv.rect(x, 38, x + 3, 41, hx('#0d0a16'))
    for x in (14, 66): cv.rect(x, 38, x + 3, 41, hx('#0d0a16'))


@prop('coffee_table', 54, 30, (27, 27), (-22, -8, 22, 0), shadow=(2, 20, 52, 29))
def coffee_table(cv):
    slab(cv, 3, 6, 50, 17, WD[3], 0.22, 0.3)
    cv.hl(3, 50, 6, WD[6])
    cv.rect(3, 18, 50, 20, WD[1]); cv.hl(3, 50, 18, WD[2])
    for x in (5, 46): cv.rect(x, 21, x + 2, 26, WD[1])
    cv.rect(8, 7, 26, 14, hx('#caa46c')); cv.frame(8, 7, 26, 14, hx('#7a5a30'))
    cv.ell(10, 8, 24, 13, hx('#e6b04a')); cv.ell(11, 9, 23, 12, hx('#f0c768'))
    for (px_, py_) in ((13, 10), (17, 11), (21, 10), (15, 9), (19, 12)):
        cv.px(px_, py_, RD[3]); cv.px(px_ + 1, py_, RD[4])
    cv.line(10, 8, 24, 8, hx('#a07a42'))
    cv.hl(8, 26, 6, hx('#e2c48c'))
    for (cx, c) in ((32, RD[4]), (38, GR[4]), (44, CY[4])):
        cv.rect(cx, 7, cx + 3, 14, c); cv.vl(cx, 7, 14, lite(c, 0.4)); cv.vl(cx + 3, 7, 14, dark(c, 0.4))
        cv.hl(cx, cx + 3, 7, M[6]); cv.hl(cx, cx + 3, 14, M[3])
    cv.px(35, 14, M[6])
    cv.rect(30, 14, 40, 16, M[2]); cv.px(31, 14, RD[4]); cv.px(39, 14, GR[4])


@prop('vending', 36, 62, (18, 58), (-15, -9, 15, 0), shadow=(1, 52, 35, 60),
      glows=[(18, 26, CY[3], 26, 30, 0.8)], interact=dict(id='vending', title='Vending machine', desc='It eats quarters, but the sodas are cold.'))
def vending(cv):
    body = hx('#17205a')
    slab(cv, 1, 2, 34, 56, body, 0.3, 0.4)
    cv.vl(1, 3, 55, BL[4]); cv.vl(2, 3, 55, BL[3])
    cv.rect(4, 4, 31, 12, hx('#06111e')); cv.frame(4, 4, 31, 12, CY[3])
    m = text_mask('SODA', 1, 1)
    draw_mask(cv, m, 7, 5, CY[5])
    cv.rect(4, 15, 27, 42, hx('#06111e')); cv.frame(4, 15, 27, 42, M[3])
    cans = [RD[4], YL[4], CY[4], GR[4], MG[4], OR[4]]
    for r_ in range(4):
        cv.hl(5, 26, 17 + r_ * 6 + 5, M[2])
        for c_ in range(6):
            cx = 6 + c_ * 3.5
            col = cans[(r_ * 2 + c_) % len(cans)]
            cv.rect(int(cx), 17 + r_ * 6, int(cx) + 2, 17 + r_ * 6 + 4, col)
            cv.px(int(cx), 17 + r_ * 6 + 1, lite(col, 0.5))
            cv.hl(int(cx), int(cx) + 2, 17 + r_ * 6, M[6])
    for k in range(5): cv.px(7 + k * 2, 17 + k * 2, alpha(hx('#d8f6ff'), 255))
    cv.rect(29, 15, 32, 28, hx('#0b0f2a'))
    for r_ in range(4): cv.rect(30, 17 + r_ * 3, 31, 18 + r_ * 3, M[5])
    cv.px(30, 30, RD[4]); cv.rect(29, 33, 32, 34, YL[4])
    cv.rect(6, 46, 26, 53, hx('#05091a')); cv.frame(6, 46, 26, 53, M[3])
    cv.hl(7, 25, 47, M[1])
    cv.rect(29, 46, 32, 53, hx('#0b0f2a'))
    cv.hl(1, 34, 56, hx('#06091c'))
    cv.rect(3, 57, 8, 58, hx('#06091c')); cv.rect(27, 57, 32, 58, hx('#06091c'))
    cv.vl(34, 3, 55, CY[2])


@prop('toolchest', 36, 42, (18, 38), (-15, -8, 15, 0), shadow=(1, 32, 35, 40))
def toolchest(cv):
    cv.rect(4, 2, 18, 8, hx('#e8a020')); cv.frame(4, 2, 18, 8, hx('#7a4a08')); cv.hl(5, 17, 3, YL[5])
    cv.rect(7, 0, 15, 1, M[5])
    cv.rect(21, 3, 31, 8, hx('#2a2440')); cv.frame(21, 3, 31, 8, hx('#0d0a16'))
    cv.ell(22, 4, 25, 7, M[3]); cv.hl(27, 30, 5, CY[4]); cv.px(29, 7, RD[4])
    slab(cv, 1, 9, 34, 14, RD[4])
    cv.rect(1, 15, 34, 35, RD[3]); cv.frame(1, 15, 34, 35, RD[1])
    cv.hl(2, 33, 15, RD[5])
    for i in range(4):
        y0 = 17 + i * 5
        cv.rect(3, y0, 32, y0 + 3, RD[3]); cv.hl(3, 32, y0, RD[5]); cv.hl(3, 32, y0 + 3, RD[1])
        cv.rect(13, y0 + 1, 22, y0 + 2, M[6]); cv.hl(13, 22, y0 + 1, M[7])
    sticker(cv, 4, 18, 3, 2, YL[4]); sticker(cv, 27, 28, 4, 2, CY[4])
    cv.rect(2, 36, 6, 39, hx('#0d0a16')); cv.rect(29, 36, 33, 39, hx('#0d0a16'))


def _case(cv, x0, y0, x1, y1, top_h, seed):
    rnd = random.Random(seed)
    body = hx('#1b1626')
    slab(cv, x0, y0, x1, y0 + top_h - 1, hx('#2a2340'))
    cv.hl(x0, x1, y0, hx('#5a4c88'))
    cv.rect(x0, y0 + top_h, x1, y1, body); cv.frame(x0, y0 + top_h, x1, y1, hx('#0d0a16'))
    cv.hl(x0 + 1, x1 - 1, y0 + top_h, hx('#3d3358'))
    cv.rect(x0, y0 + top_h, x0 + 1, y1, M[5]); cv.rect(x1 - 1, y0 + top_h, x1, y1, M[3])
    cv.hl(x0, x1, y1, M[4]); cv.hl(x0, x1, y0 + top_h + 0, M[5])
    for y in range(y0 + top_h + 3, y1 - 1, 5):
        cv.px(x0, y, M[7]); cv.px(x1, y, M[2])
    for lx in (x0 + 6, x1 - 9):
        cv.rect(lx, y0 + top_h + 2, lx + 3, y0 + top_h + 5, M[6]); cv.hl(lx, lx + 3, y0 + top_h + 2, M[7]); cv.px(lx + 1, y0 + top_h + 4, M[1])
    for _ in range(3):
        sx = rnd.randint(x0 + 6, x1 - 8); sy = rnd.randint(y0 + top_h + 6, max(y0 + top_h + 6, y1 - 5))
        sticker(cv, sx, sy, rnd.randint(3, 5), rnd.randint(2, 3), rnd.choice([MG[4], CY[4], YL[4], RD[4], GR[4]]))


@prop('cases', 56, 56, (28, 52), (-24, -10, 24, 0), shadow=(1, 46, 55, 54))
def cases(cv):
    _case(cv, 3, 24, 52, 47, 7, 1)
    _case(cv, 10, 2, 38, 22, 6, 2)
    for x in (6, 46): cv.rect(x, 48, x + 2, 50, hx('#0d0a16')); cv.px(x + 1, 50, M[5])
    cv.rect(41, 9, 46, 12, YL[3]); cv.rect(41, 9, 46, 9, YL[5])
    cv.px(42, 11, INK); cv.px(44, 11, INK)


@prop('amp_case', 36, 34, (18, 30), (-15, -8, 15, 0), shadow=(1, 24, 35, 32))
def amp_case(cv):
    _case(cv, 3, 5, 32, 26, 7, 4)
    cv.rect(5, 27, 8, 29, hx('#0d0a16')); cv.rect(27, 27, 30, 29, hx('#0d0a16'))


@prop('pedalboard', 40, 18, (20, 14), (0, 0, 0, 0), shadow=(1, 8, 38, 16), solid=False)
def pedalboard(cv):
    cv.rect(2, 3, 37, 12, hx('#141020')); cv.frame(2, 3, 37, 12, hx('#0a0714'))
    cv.hl(3, 36, 3, hx('#2c2548'))
    cols = [RD[4], YL[4], CY[4], GR[4], MG[4]]
    for i, c in enumerate(cols):
        x0 = 4 + i * 7
        cv.rect(x0, 4, x0 + 5, 11, dark(c, 0.15)); cv.frame(x0, 4, x0 + 5, 11, dark(c, 0.55))
        cv.hl(x0 + 1, x0 + 4, 5, lite(c, 0.35))
        cv.rect(x0 + 1, 7, x0 + 4, 9, hx('#14101e')); cv.px(x0 + 2, 8, M[6])
        led(cv, x0 + 2, 5, lite(c, 0.4)) if False else cv.px(x0 + 4, 6, lite(c, 0.7))
    cv.line(37, 8, 39, 14, INK); cv.line(2, 6, 0, 12, INK)


@prop('par_stand', 36, 66, (18, 62), (-3, -3, 3, 0), shadow=(6, 58, 30, 65),
      glows=[(8, 10, RD[4], 18, 14, 0.9), (28, 10, BL[4], 18, 14, 0.9)])
def par_stand(cv):
    cv.vl(18, 12, 58, M[3]); cv.vl(19, 12, 58, M[1])
    cv.rect(4, 8, 32, 10, M[2]); cv.hl(4, 32, 8, M[5])
    for (cx, c) in ((8, RD[4]), (28, BL[4])):
        cv.rect(cx - 4, 2, cx + 4, 9, hx('#1b1626')); cv.frame(cx - 4, 2, cx + 4, 9, hx('#0d0a16'))
        cv.hl(cx - 3, cx + 3, 3, hx('#4a4068'))
        cv.ell(cx - 3, 4, cx + 3, 8, lite(c, 0.4)); cv.ell(cx - 2, 5, cx + 2, 7, lite(c, 0.8))
        cv.px(cx, 6, hx('#ffffff'))
        cv.rect(cx - 1, 0, cx + 1, 1, M[3])
    cv.line(18, 58, 4, 63, M[3]); cv.line(19, 58, 33, 63, M[3]); cv.line(18, 58, 18, 64, M[3])
    cv.px(4, 63, M[6]); cv.px(33, 63, M[6])


@prop('pa_speaker', 30, 64, (15, 60), (-11, -8, 11, 0), shadow=(2, 52, 28, 62))
def pa_speaker(cv):
    slab(cv, 3, 2, 26, 8, hx('#262036'))
    cv.hl(3, 26, 2, hx('#5a4c88'))
    cv.rect(3, 9, 26, 46, hx('#16121f')); cv.frame(3, 9, 26, 46, hx('#0a0714'))
    cv.hl(4, 25, 9, hx('#3a3250')); cv.vl(4, 10, 45, hx('#2a2340'))
    grille(cv, 6, 12, 23, 24, hx('#2c2640'), hx('#1c1730'))
    cv.ell(8, 25, 21, 40, hx('#0b0812')); cv.ell(10, 27, 19, 38, hx('#241d38')); cv.ell(12, 29, 17, 36, hx('#0b0812'))
    cv.ello(8, 25, 21, 40, M[3]); cv.px(10, 27, M[5]); cv.hl(11, 14, 27, M[4])
    cv.rect(11, 43, 18, 44, M[4]); cv.px(14, 43, CR[5])
    led(cv, 21, 11, GR[4])
    cv.rect(3, 47, 26, 49, hx('#0d0a16'))
    cv.vl(14, 50, 58, M[3]); cv.vl(15, 50, 58, M[1])
    cv.line(14, 58, 5, 61, M[3]); cv.line(15, 58, 24, 61, M[3]); cv.px(5, 61, M[6]); cv.px(24, 61, M[6])


@prop('plant', 30, 46, (15, 42), (-6, -4, 6, 0), shadow=(4, 36, 26, 44))
def plant(cv):
    cv.poly([(8, 30), (22, 30), (20, 41), (10, 41)], OR[2])
    cv.hl(8, 22, 30, OR[4]); cv.hl(9, 21, 31, OR[3])
    cv.vl(10, 32, 40, OR[3]); cv.vl(20, 32, 40, OR[1]); cv.hl(10, 20, 41, OR[0])
    cv.hl(9, 21, 34, OR[1])
    cv.hl(8, 22, 29, hx('#2a1d14'))
    cv.vl(15, 14, 30, WD[3]); cv.vl(14, 20, 30, WD[2]); cv.vl(16, 18, 30, WD[1])
    rnd = random.Random(3)
    fr = [GR[2], GR[3], GR[4], GR[1]]
    tips = [(2, 8), (6, 2), (14, -1), (23, 2), (28, 8), (4, 18), (26, 17)]
    for (tx, ty) in tips:
        pts = []
        for t in range(0, 21):
            u = t / 20.0
            x = 15 + (tx - 15) * u
            y = 14 + (ty - 14) * u - math.sin(u * math.pi) * 4 + u * u * 5
            pts.append((int(x), int(y)))
        for i, (x, y) in enumerate(pts):
            cv.px(x, y, GR[5] if i % 7 == 0 else GR[3])
            cv.px(x, y + 1, GR[2]); cv.px(x, y + 2, GR[1]) if i % 2 == 0 else None
            if i % 2 == 0 and i > 3:
                cv.px(x + (1 if tx > 15 else -1), y + 1, GR[4])
    cv.ell(12, 11, 18, 17, GR[2]); cv.hl(13, 16, 12, GR[5])


@prop('bin', 24, 34, (12, 30), (-7, -5, 7, 0), shadow=(2, 24, 22, 32))
def bin_(cv):
    cv.rect(3, 8, 20, 28, M[3]); cv.frame(3, 8, 20, 28, M[0])
    cv.vl(4, 9, 27, M[5]); cv.vl(19, 9, 27, M[1])
    for y in range(11, 27, 4): cv.hl(4, 19, y, M[2])
    cv.hl(3, 20, 7, M[1]); cv.ell(2, 4, 21, 9, M[4]); cv.ell(4, 5, 19, 8, hx('#0c0914'))
    cv.rect(7, 0, 12, 6, CR[5]); cv.hl(8, 11, 2, RD[4]); cv.hl(8, 10, 4, M[3])
    cv.line(15, 6, 18, 0, WD[5])
    sticker(cv, 8, 15, 6, 4, YL[4]); cv.px(10, 16, INK)
    cv.hl(3, 20, 28, M[0])


@prop('boxes', 44, 38, (22, 34), (-18, -7, 18, 0), shadow=(1, 26, 42, 36))
def boxes(cv):
    def box(x0, y0, x1, y1, th):
        cc = hx('#b07a3c')
        slab(cv, x0, y0, x1, y0 + th - 1, hx('#d29a58'), 0.2, 0.2)
        cv.hl(x0, x1, y0 + th // 2, hx('#c08a48'))
        cv.rect(x0, y0 + th, x1, y1, cc)
        cv.frame(x0, y0 + th, x1, y1, hx('#5e3a14'))
        cv.vl(x0 + 1, y0 + th + 1, y1 - 1, hx('#c8924c'))
        cv.rect((x0 + x1) // 2 - 2, y0, (x0 + x1) // 2 + 2, y0 + th, hx('#d8c8a0'))
        cv.rect(x0 + 3, y1 - 6, x0 + 10, y1 - 3, CR[5]); cv.hl(x0 + 4, x0 + 9, y1 - 5, M[3])
    box(2, 18, 24, 32, 5)
    box(14, 3, 38, 18, 5)
    box(26, 20, 42, 33, 4)


def render(name):
    p = PROPS[name]
    cv = Cv(p['w'], p['h'])
    p['fn'](cv)
    im = cv.im
    if p['shadow']:
        im = shadow_under(im, *p['shadow'], a=105)
    im = outline(im, strength=0.55)
    return im


def meta(name):
    p = PROPS[name]
    ox, oy = p['origin']
    return dict(name=name, w=p['w'] + 2, h=p['h'] + 2, ox=ox + 1, oy=oy + 1, foot=p['foot'], glows=p['glows'],
                interact=p['interact'], solid=p['solid'])


if __name__ == '__main__':
    names = list(PROPS)
    cols = 6
    cell = 130
    rows = (len(names) + cols - 1) // cols
    sheet = Image.new('RGBA', (cols * cell, rows * cell), hx('#1a1330'))
    for i, n in enumerate(names):
        im = render(n)
        sheet.alpha_composite(im, ((i % cols) * cell + 6, (i // cols) * cell + 6))
    sheet = sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST)
    sheet.save(HERE + '/out_props.png')
    print(sheet.size)
