import os
import random
import numpy as np
from PIL import Image
from lib import Cv, R, hx, mix, dark, lite, dgrad, ramp_fill, speckle

W, H = 880, 360
SIDEWALK_TOP, SIDEWALK_BOT = 172, 196

FONT = {
    'A': ['010', '101', '111', '101', '101'],
    'B': ['110', '101', '110', '101', '110'],
    'C': ['011', '100', '100', '100', '011'],
    'D': ['110', '101', '101', '101', '110'],
    'E': ['111', '100', '110', '100', '111'],
    'G': ['011', '100', '101', '101', '011'],
    'I': ['111', '010', '010', '010', '111'],
    'L': ['100', '100', '100', '100', '111'],
    'M': ['10001', '11011', '10101', '10001', '10001'],
    'N': ['10001', '11001', '10101', '10011', '10001'],
    'O': ['010', '101', '101', '101', '010'],
    'R': ['110', '101', '110', '101', '101'],
    'S': ['011', '100', '010', '001', '110'],
    'T': ['111', '010', '010', '010', '010'],
    'U': ['101', '101', '101', '101', '111'],
    'V': ['101', '101', '101', '101', '010'],
    ' ': ['00', '00', '00', '00', '00'],
}

signs = {}


def text_width(txt):
    return sum(len(FONT[ch][0]) + 1 for ch in txt) - 1


def draw_text(cv, x, y, txt, col, scale=1):
    cx = x
    for ch in txt:
        g = FONT[ch]
        for r, row in enumerate(g):
            for c, bit in enumerate(row):
                if bit == '1':
                    cv.rect(cx + c * scale, y + r * scale, cx + c * scale + scale - 1, y + r * scale + scale - 1, col)
        cx += (len(g[0]) + 1) * scale


def window(cv, x0, y0, x1, y1, lit_col, frame_col, seed=0):
    cv.rect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, frame_col)
    cv.rect(x0, y0, x1, y1, lit_col)
    cv.vl((x0 + x1) // 2, y0, y1, frame_col)
    cv.hl(x0, x1, (y0 + y1) // 2, frame_col)
    cv.hl(x0, x1, y0, lite(lit_col, 0.4))


def draw_sky(cv):
    dgrad(cv, 0, 0, W - 1, 130, R['void'][1], R['pur'][1], 'v')
    speckle(cv, 0, 0, W - 1, 70, [R['cream'][5], R['cyan'][5], R['mag'][5]], 0.012, seed=5)
    cx, cy = 706, 38
    cv.ell(cx - 14, cy - 14, cx + 14, cy + 14, R['cream'][4])
    cv.ell(cx - 14, cy - 14, cx + 14, cy + 14, R['cream'][4])
    cv.ell(cx - 6, cy - 8, cx + 2, cy, R['cream'][3])
    cv.ell(cx + 3, cy + 2, cx + 9, cy + 8, R['cream'][3])
    cv.ello(cx - 17, cy - 17, cx + 17, cy + 17, R['pur'][2])


def draw_skyline(cv):
    rnd = random.Random(14)
    x = 0
    while x < W:
        w = rnd.randint(18, 40)
        h = rnd.randint(40, 78)
        top = 130 - h
        cv.rect(x, top, x + w - 1, 140, R['block'][0])
        cv.hl(x, x + w - 1, top, R['block'][2])
        for wy in range(top + 5, 128, 7):
            for wx in range(x + 3, x + w - 3, 6):
                if rnd.random() < 0.22:
                    cv.rect(wx, wy, wx + 2, wy + 3, rnd.choice([R['yel'][3], R['cyan'][3], R['mag'][3]]))
        x += w + rnd.randint(0, 4)


def brick_wall(cv, x0, y0, x1, y1, pal, seed):
    rnd = random.Random(seed)
    cv.rect(x0, y0, x1, y1, pal[0])
    bw, bh = 12, 6
    for j in range(0, (y1 - y0) // bh + 1):
        y = y0 + j * bh
        off = 0 if j % 2 == 0 else bw // 2
        for i in range(-1, (x1 - x0) // bw + 2):
            x = x0 + i * bw + off
            base = rnd.choice([pal[2], pal[2], pal[3], pal[3], pal[4]])
            a0, a1 = max(x + 1, x0), min(x + bw - 1, x1)
            b0, b1 = y + 1, min(y + bh - 1, y1)
            if a1 < a0 or b1 < b0:
                continue
            cv.rect(a0, b0, a1, b1, base)
            cv.hl(a0, a1, b0, lite(base, 0.14))
            cv.hl(a0, a1, b1, dark(base, 0.3))


def stucco(cv, x0, y0, x1, y1, pal, seed):
    cv.rect(x0, y0, x1, y1, pal[2])
    ramp_fill(cv, x0, y0, x1, y1, [pal[3], pal[2], pal[1]], 'v')
    speckle(cv, x0, y0, x1, y1, [pal[1], pal[4]], 0.05, seed=seed)


def building_outline(cv, x0, y0, x1, y1):
    cv.frame(x0, y0, x1, y1, R['void'][0])
    cv.hl(x0, x1, y1, R['void'][0])


def draw_garage(cv):
    x0, x1, top = 14, 172, 70
    brick_wall(cv, x0, top, x1, SIDEWALK_TOP - 1, R['brick'], 31)
    cv.rect(x0 - 3, top - 6, x1 + 3, top - 1, R['block'][1])
    cv.hl(x0 - 3, x1 + 3, top - 6, R['block'][3])
    cv.rect(x0 - 3, top - 1, x1 + 3, top - 1, R['void'][0])
    dx0, dx1, dy0 = 52, 112, 112
    cv.rect(dx0 - 3, dy0 - 3, dx1 + 3, SIDEWALK_TOP - 1, R['metal'][1])
    for y in range(dy0, SIDEWALK_TOP, 5):
        cv.rect(dx0, y, dx1, y + 3, R['metal'][3])
        cv.hl(dx0, dx1, y, R['metal'][5])
        cv.hl(dx0, dx1, y + 3, R['metal'][1])
    cv.rect(dx0 + 26, SIDEWALK_TOP - 12, dx0 + 34, SIDEWALK_TOP - 9, R['metal'][6])
    cv.rect(x0 + 8, top + 10, x0 + 20, top + 26, R['void'][0])
    window(cv, x0 + 8, top + 10, x0 + 20, top + 26, R['yel'][2], R['void'][0])
    sw = text_width('GARAGE')
    sx = (dx0 + dx1) // 2 - sw // 2
    cv.rect(sx - 4, 96, sx + sw + 3, 106, R['void'][0])
    cv.frame(sx - 4, 96, sx + sw + 3, 106, R['mag'][3])
    draw_text(cv, sx, 99, 'GARAGE', R['mag'][5])
    signs['garage'] = (sx - 6, 94, sx + sw + 5, 108, R['mag'][4])
    cv.rect(x0 + 130, SIDEWALK_TOP - 22, x0 + 140, SIDEWALK_TOP - 1, R['metal'][1])
    cv.rect(x0 + 131, SIDEWALK_TOP - 21, x0 + 139, SIDEWALK_TOP - 2, R['metal'][2])
    px0, px1, py0, py1 = 136, 160, 100, 134
    cv.rect(px0, py0, px1, py1, R['cream'][4])
    cv.frame(px0, py0, px1, py1, R['cream'][2])
    cv.rect(px0 + 2, py0 + 2, px1 - 2, py0 + 12, R['mag'][3])
    cv.rect(px0 + 3, py0 + 16, px1 - 3, py0 + 18, R['void'][2])
    cv.rect(px0 + 3, py0 + 21, px1 - 8, py0 + 23, R['void'][2])
    cv.rect(px0 + 3, py0 + 26, px1 - 5, py0 + 28, R['cyan'][3])
    cv.rect(px0 + 9, py0 + 4, px0 + 14, py0 + 9, R['cream'][5])
    building_outline(cv, x0, top, x1, SIDEWALK_TOP - 1)


def draw_house(cv):
    x0, x1, top = 184, 322, 84
    stucco(cv, x0, top, x1, SIDEWALK_TOP - 1, R['skinM'], 41)
    cv.poly([(x0 - 6, top + 2), (x1 + 6, top + 2), (x1 - 8, top - 22), (x0 + 8, top - 22)], R['red'][2])
    for i in range(6):
        cv.hl(x0 - 6 + i * 2, x1 + 6 - i * 2, top + 2 - i * 4, R['red'][3 if i % 2 == 0 else 1])
    cv.hl(x0 - 6, x1 + 6, top + 2, R['void'][0])
    dx0, dx1, dy0 = 232, 260, 126
    cv.rect(dx0 - 2, dy0 - 2, dx1 + 2, SIDEWALK_TOP - 1, R['wood'][0])
    cv.rect(dx0, dy0, dx1, SIDEWALK_TOP - 1, R['wood'][3])
    ramp_fill(cv, dx0, dy0, dx1, SIDEWALK_TOP - 1, [R['wood'][4], R['wood'][3], R['wood'][2]], 'v')
    cv.frame(dx0 + 4, dy0 + 4, dx1 - 4, dy0 + 16, R['wood'][1])
    cv.frame(dx0 + 4, dy0 + 22, dx1 - 4, SIDEWALK_TOP - 8, R['wood'][1])
    cv.rect(dx1 - 7, SIDEWALK_TOP - 28, dx1 - 5, SIDEWALK_TOP - 26, R['yel'][4])
    window(cv, 196, 112, 218, 140, R['yel'][4], R['wood'][1])
    window(cv, 276, 112, 298, 140, R['yel'][3], R['wood'][1])
    cv.rect(194, 142, 220, 145, R['wood'][2])
    cv.rect(274, 142, 300, 145, R['wood'][2])
    for px in (198, 206, 214):
        cv.rect(px, 138, px + 3, 142, R['grn'][3])
        cv.rect(px + 1, 135, px + 2, 138, R['grn'][4])
    cv.rect(306, 108, 308, 160, R['metal'][3])
    cv.hl(306, 316, 108, R['metal'][4])
    cv.line(316, 108, 316, 112, R['metal'][4])
    cv.ell(310, 112, 322, 126, R['yel'][4])
    cv.ello(310, 112, 322, 126, R['yel'][2])
    for xx in range(311, 322, 2):
        cv.vl(xx, 113, 125, R['yel'][2])
    cv.ell(314, 118, 318, 123, R['grn'][4])
    cv.rect(316, 116, 318, 118, R['yel'][5])
    building_outline(cv, x0, top, x1, SIDEWALK_TOP - 1)
    for px in (190, 214, 268, 290):
        cv.rect(px, SIDEWALK_TOP - 12, px + 10, SIDEWALK_TOP - 1, R['ora'][2])
        cv.hl(px, px + 10, SIDEWALK_TOP - 12, R['ora'][4])
        cv.rect(px + 1, SIDEWALK_TOP - 22, px + 9, SIDEWALK_TOP - 12, R['grn'][2])
        cv.rect(px + 3, SIDEWALK_TOP - 26, px + 7, SIDEWALK_TOP - 18, R['grn'][3])
        cv.px(px + 5, SIDEWALK_TOP - 24, R['mag'][4])


def draw_shop(cv):
    x0, x1, top = 334, 466, 78
    cv.rect(x0, top, x1, SIDEWALK_TOP - 1, R['blu'][1])
    ramp_fill(cv, x0, top, x1, SIDEWALK_TOP - 1, [R['blu'][2], R['blu'][1], R['blu'][0]], 'v')
    for x in range(x0 + 3, x1, 8):
        cv.vl(x, top + 14, SIDEWALK_TOP - 1, R['blu'][0])
    cv.rect(x0 - 3, top - 5, x1 + 3, top, R['void'][1])
    cv.hl(x0 - 3, x1 + 3, top - 5, R['blu'][3])
    sw = text_width('TIENDA') * 2
    sx = (x0 + x1) // 2 - sw // 2
    cv.rect(sx - 6, top + 6, sx + sw + 5, top + 24, R['void'][0])
    cv.frame(sx - 6, top + 6, sx + sw + 5, top + 24, R['cyan'][3])
    draw_text(cv, sx, top + 10, 'TIENDA', R['cyan'][6], 2)
    signs['tienda'] = (sx - 8, top + 4, sx + sw + 7, top + 26, R['cyan'][3])
    mw = text_width('MUSICA')
    cv.rect((x0 + x1) // 2 - mw // 2 - 3, top + 28, (x0 + x1) // 2 + mw // 2 + 3, top + 38, R['void'][0])
    draw_text(cv, (x0 + x1) // 2 - mw // 2, top + 31, 'MUSICA', R['mag'][5])
    wy0, wy1 = 128, 164
    cv.rect(x0 + 6, wy0 - 1, x0 + 52, wy1 + 1, R['void'][0])
    cv.rect(x0 + 7, wy0, x0 + 51, wy1, R['pur'][1])
    ramp_fill(cv, x0 + 7, wy0, x0 + 51, wy1, [R['pur'][3], R['pur'][2], R['pur'][1]], 'v')
    for i, gx in enumerate((x0 + 14, x0 + 26, x0 + 38)):
        col = [R['red'][4], R['yel'][4], R['cyan'][4]][i]
        cv.ell(gx - 4, wy1 - 18, gx + 4, wy1 - 8, col)
        cv.rect(gx - 1, wy0 + 3, gx + 1, wy1 - 17, R['wood'][4])
        cv.rect(gx - 2, wy0 + 1, gx + 2, wy0 + 4, R['void'][0])
        cv.ell(gx - 1, wy1 - 14, gx + 1, wy1 - 12, R['void'][0])
    cv.hl(x0 + 7, x0 + 51, wy0, R['pur'][5])
    cv.rect(x1 - 52, wy0 - 1, x1 - 6, wy1 + 1, R['void'][0])
    cv.rect(x1 - 51, wy0, x1 - 7, wy1, R['pur'][1])
    ramp_fill(cv, x1 - 51, wy0, x1 - 7, wy1, [R['pur'][3], R['pur'][2], R['pur'][1]], 'v')
    cv.rect(x1 - 44, wy0 + 16, x1 - 14, wy1 - 4, R['metal'][1])
    cv.frame(x1 - 44, wy0 + 16, x1 - 14, wy1 - 4, R['metal'][4])
    for kx in range(x1 - 42, x1 - 15, 3):
        cv.rect(kx, wy0 + 24, kx + 1, wy1 - 6, R['cream'][4])
    for kx in range(x1 - 41, x1 - 15, 6):
        cv.rect(kx, wy0 + 24, kx + 1, wy0 + 33, R['void'][0])
    dx0, dx1, dy0 = 384, 416, 122
    cv.rect(dx0 - 2, dy0 - 2, dx1 + 2, SIDEWALK_TOP - 1, R['void'][0])
    cv.rect(dx0, dy0, dx1, SIDEWALK_TOP - 1, R['blu'][3])
    cv.rect(dx0 + 3, dy0 + 3, dx1 - 3, SIDEWALK_TOP - 6, R['cyan'][2])
    cv.hl(dx0 + 3, dx1 - 3, dy0 + 3, R['cyan'][5])
    cv.rect(dx1 - 7, SIDEWALK_TOP - 24, dx1 - 5, SIDEWALK_TOP - 20, R['yel'][4])
    aw0, aw1 = x0 - 2, x1 + 2
    for i, x in enumerate(range(aw0, aw1, 8)):
        col = R['mag'][3] if i % 2 == 0 else R['cream'][4]
        cv.rect(x, top + 42, min(x + 7, aw1), top + 48, col)
        cv.hl(x, min(x + 7, aw1), top + 48, dark(col, 0.4))
    building_outline(cv, x0, top, x1, SIDEWALK_TOP - 1)


def draw_bar(cv):
    x0, x1, top = 480, 626, 92
    brick_wall(cv, x0, top, x1, SIDEWALK_TOP - 1, R['red'], 77)
    cv.rect(x0 - 3, top - 7, x1 + 3, top - 1, R['void'][0])
    cv.hl(x0 - 3, x1 + 3, top - 7, R['red'][2])
    cx = 552
    cv.ell(cx - 22, 52, cx + 22, 88, R['void'][0])
    cv.ello(cx - 22, 52, cx + 22, 88, R['mag'][4])
    cr = R['mag'][5]
    cv.poly([(cx - 14, 76), (cx - 4, 62), (cx + 6, 60), (cx + 14, 66), (cx + 9, 70), (cx + 4, 72), (cx + 1, 80), (cx - 8, 82)], cr)
    cv.poly([(cx + 14, 66), (cx + 20, 68), (cx + 14, 70)], R['yel'][4])
    cv.px(cx + 8, 65, R['void'][0])
    cv.poly([(cx - 14, 76), (cx - 22, 82), (cx - 12, 80)], cr)
    cv.vl(cx - 2, 82, 85, cr)
    cv.vl(cx + 2, 80, 84, cr)
    signs['cuervo'] = (cx - 26, 48, cx + 26, 92, R['mag'][4])
    sw = text_width('EL CUERVO NEGRO')
    sx = (x0 + x1) // 2 - sw // 2
    cv.rect(sx - 4, 94, sx + sw + 3, 104, R['void'][0])
    cv.frame(sx - 4, 94, sx + sw + 3, 104, R['red'][5])
    draw_text(cv, sx, 97, 'EL CUERVO NEGRO', R['red'][6])
    signs['cuervo_text'] = (sx - 6, 92, sx + sw + 5, 106, R['red'][4])
    dx0, dx1, dy0 = 536, 568, 122
    cv.rect(dx0 - 3, dy0 - 3, dx1 + 3, SIDEWALK_TOP - 1, R['void'][0])
    cv.rect(dx0, dy0, dx1, SIDEWALK_TOP - 1, R['metal'][1])
    cv.rect(dx0 + 2, dy0 + 2, dx1 - 2, SIDEWALK_TOP - 3, R['metal'][2])
    cv.rect(dx0 + 8, dy0 + 6, dx1 - 8, dy0 + 14, R['void'][0])
    cv.rect(dx0 + 9, dy0 + 7, dx1 - 9, dy0 + 13, R['ora'][4])
    cv.rect(dx1 - 7, SIDEWALK_TOP - 26, dx1 - 5, SIDEWALK_TOP - 22, R['yel'][4])
    window(cv, 494, 124, 520, 154, R['ora'][3], R['void'][0])
    window(cv, 584, 124, 610, 154, R['ora'][3], R['void'][0])
    for bx in (506, 596):
        cv.ell(bx - 3, 138, bx + 3, 146, R['void'][0])
        cv.rect(bx - 1, 130, bx + 1, 138, R['void'][0])
    building_outline(cv, x0, top, x1, SIDEWALK_TOP - 1)


def draw_stand(cv):
    x0, x1 = 640, W - 1
    cv.rect(x0, 96, x1, SIDEWALK_TOP - 1, R['block'][1])
    ramp_fill(cv, x0, 96, x1, SIDEWALK_TOP - 1, [R['block'][2], R['block'][1], R['block'][0]], 'v')
    for y in range(104, SIDEWALK_TOP - 1, 6):
        cv.hl(x0, x1, y, R['block'][0])
    cv.rect(x0, 90, x1, 96, R['void'][0])
    cv.hl(x0, x1, 90, R['block'][3])
    for gx in (700, 760, 820):
        cv.rect(gx, 100, gx + 14, 118, R['metal'][1])
        cv.frame(gx, 100, gx + 14, 118, R['metal'][3])
    ax0, ax1, ay0, ay1 = 662, 778, 128, 138
    for i, x in enumerate(range(ax0, ax1, 8)):
        col = R['red'][4] if i % 2 == 0 else R['cream'][4]
        cv.rect(x, ay0, min(x + 7, ax1), ay1, col)
        cv.hl(x, min(x + 7, ax1), ay1, dark(col, 0.45))
    cv.rect(ax0, ay0 - 2, ax1, ay0 - 1, R['void'][0])
    cv.rect(ax0 + 2, ay1 + 1, ax0 + 3, SIDEWALK_TOP - 4, R['metal'][3])
    cv.rect(ax1 - 3, ay1 + 1, ax1 - 2, SIDEWALK_TOP - 4, R['metal'][3])
    sw = text_width('TACOS') * 2
    sx = (ax0 + ax1) // 2 - sw // 2
    cv.rect(sx - 5, 104, sx + sw + 4, 122, R['void'][0])
    cv.frame(sx - 5, 104, sx + sw + 4, 122, R['yel'][3])
    draw_text(cv, sx, 108, 'TACOS', R['yel'][5], 2)
    signs['tacos'] = (sx - 7, 102, sx + sw + 6, 124, R['yel'][4])
    cv.rect(ax0 + 6, SIDEWALK_TOP - 22, ax1 - 6, SIDEWALK_TOP - 4, R['wood'][3])
    cv.hl(ax0 + 6, ax1 - 6, SIDEWALK_TOP - 22, R['wood'][5])
    cv.rect(ax0 + 6, SIDEWALK_TOP - 4, ax1 - 6, SIDEWALK_TOP - 1, R['wood'][1])
    cv.rect(ax0 + 14, SIDEWALK_TOP - 34, ax0 + 56, SIDEWALK_TOP - 23, R['metal'][2])
    cv.frame(ax0 + 14, SIDEWALK_TOP - 34, ax0 + 56, SIDEWALK_TOP - 23, R['metal'][5])
    for gx in range(ax0 + 18, ax0 + 54, 6):
        cv.rect(gx, SIDEWALK_TOP - 33, gx + 3, SIDEWALK_TOP - 28, R['ora'][3])
        cv.px(gx + 1, SIDEWALK_TOP - 34, R['yel'][4])
    for tx in (ax0 + 66, ax0 + 82, ax0 + 98):
        cv.ell(tx, SIDEWALK_TOP - 28, tx + 9, SIDEWALK_TOP - 23, R['yel'][4])
        cv.hl(tx + 1, tx + 8, SIDEWALK_TOP - 26, R['grn'][4])
        cv.px(tx + 3, SIDEWALK_TOP - 27, R['red'][4])
    for yy in range(SIDEWALK_TOP - 44, SIDEWALK_TOP - 34, 3):
        cv.px(ax0 + 30 + (yy % 5), yy, R['cream'][3])
    cv.rect(x1 - 40, SIDEWALK_TOP - 14, x1 - 30, SIDEWALK_TOP - 1, R['metal'][2])
    cv.frame(x1 - 40, SIDEWALK_TOP - 14, x1 - 30, SIDEWALK_TOP - 1, R['void'][0])


def draw_ground(cv):
    cv.rect(0, SIDEWALK_TOP, W - 1, SIDEWALK_BOT, R['block'][3])
    ramp_fill(cv, 0, SIDEWALK_TOP, W - 1, SIDEWALK_BOT, [R['block'][4], R['block'][3], R['block'][2]], 'v')
    for x in range(0, W, 24):
        cv.vl(x, SIDEWALK_TOP, SIDEWALK_BOT, R['block'][1])
    cv.hl(0, W - 1, SIDEWALK_TOP, R['void'][0])
    cv.hl(0, W - 1, SIDEWALK_BOT, R['cream'][1])
    cv.hl(0, W - 1, SIDEWALK_BOT + 1, R['void'][0])
    dgrad(cv, 0, SIDEWALK_BOT + 2, W - 1, H - 1, R['floor'][1], R['floor'][0], 'v')
    speckle(cv, 0, SIDEWALK_BOT + 2, W - 1, H - 1, [R['floor'][2], R['floor'][3]], 0.05, seed=9)
    speckle(cv, 0, SIDEWALK_BOT + 2, W - 1, H - 1, [R['void'][0]], 0.04, seed=10)
    for x in range(10, W, 46):
        cv.rect(x, 288, x + 24, 290, R['yel'][2])
        cv.hl(x, x + 24, 288, R['yel'][3])
    cv.hl(0, W - 1, 340, R['floor'][3])
    for x in (60, 360):
        cv.rect(x, 218, x + 28, 219, R['floor'][3])


def draw_lamp(cv, x):
    cv.rect(x - 1, 108, x + 1, SIDEWALK_BOT, R['metal'][2])
    cv.vl(x - 1, 108, SIDEWALK_BOT, R['metal'][4])
    cv.rect(x - 4, SIDEWALK_BOT - 2, x + 4, SIDEWALK_BOT, R['metal'][1])
    cv.rect(x - 1, 104, x + 8, 106, R['metal'][2])
    cv.rect(x + 4, 106, x + 10, 109, R['yel'][5])
    cv.hl(x + 4, x + 10, 109, R['yel'][3])
    signs['lamp%d' % x] = (x - 4, 100, x + 16, 118, R['yel'][4])


def draw_details(cv):
    cv.rect(120, SIDEWALK_BOT - 14, 134, SIDEWALK_BOT - 1, R['metal'][2])
    cv.frame(120, SIDEWALK_BOT - 14, 134, SIDEWALK_BOT - 1, R['void'][0])
    cv.hl(120, 134, SIDEWALK_BOT - 14, R['metal'][5])
    cv.rect(122, SIDEWALK_BOT - 18, 132, SIDEWALK_BOT - 15, R['metal'][3])
    for yy in (SIDEWALK_BOT - 11, SIDEWALK_BOT - 7, SIDEWALK_BOT - 4):
        cv.hl(122, 132, yy, R['metal'][1])


def build_bg():
    cv = Cv(W, H, R['void'][0])
    draw_sky(cv)
    draw_skyline(cv)
    draw_garage(cv)
    draw_house(cv)
    draw_shop(cv)
    draw_bar(cv)
    draw_stand(cv)
    draw_ground(cv)
    draw_details(cv)
    for x in (176, 330, 470, 624, 790, 870):
        draw_lamp(cv, x)
    return cv.im.convert('RGB')


def glow_image():
    acc = np.zeros((H, W, 3), dtype=np.float32)
    alp = np.zeros((H, W), dtype=np.float32)
    yy, xx = np.mgrid[0:H, 0:W]

    def blob(x0, y0, x1, y1, col, strength, spread):
        cx, cy = (x0 + x1) / 2.0, (y0 + y1) / 2.0
        hx_, hy_ = (x1 - x0) / 2.0, (y1 - y0) / 2.0
        dx = np.maximum(np.abs(xx - cx) - hx_, 0)
        dy = np.maximum(np.abs(yy - cy) - hy_, 0)
        d = np.sqrt(dx * dx + dy * dy)
        a = np.clip(1.0 - d / spread, 0, 1) ** 2 * strength
        mask = a > alp
        for i in range(3):
            acc[..., i] = np.where(mask, col[i], acc[..., i])
        np.maximum(alp, a, out=alp)

    for key, (x0, y0, x1, y1, col) in signs.items():
        if key.startswith('lamp'):
            blob(x0 + 8, y0 + 4, x0 + 14, y0 + 12, col, 0.55, 36)
        else:
            blob(x0, y0, x1, y1, col, 0.62, 26)
    blob(196, 112, 218, 140, R['yel'][3], 0.45, 20)
    blob(276, 112, 298, 140, R['yel'][3], 0.45, 20)
    blob(494, 124, 520, 154, R['ora'][3], 0.5, 22)
    blob(584, 124, 610, 154, R['ora'][3], 0.5, 22)
    blob(384, 122, 416, 170, R['cyan'][3], 0.35, 24)
    blob(700, 128, 740, 170, R['ora'][3], 0.35, 22)
    out = np.dstack([acc, alp * 255.0]).astype(np.uint8)
    return Image.fromarray(out, 'RGBA')


def split_glow(full):
    arr = np.array(full)
    static = arr.copy()
    flick = arr.copy()
    mask = np.zeros(arr.shape[:2], dtype=bool)
    for key in ('tienda', 'cuervo', 'cuervo_text', 'garage', 'tacos'):
        x0, y0, x1, y1, _ = signs[key]
        pad = 28
        mask[max(0, y0 - pad):y1 + pad, max(0, x0 - pad):x1 + pad] = True
    static[mask, 3] = 0
    flick[~mask, 3] = 0
    return Image.fromarray(static, 'RGBA'), Image.fromarray(flick, 'RGBA')


def export(project_dir):
    art = os.path.join(project_dir, 'art')
    os.makedirs(os.path.join(art, 'environment'), exist_ok=True)
    os.makedirs(os.path.join(art, 'fx'), exist_ok=True)
    build_bg().save(os.path.join(art, 'environment', 'barrio_bg.png'))
    static, flick = split_glow(glow_image())
    static.save(os.path.join(art, 'fx', 'glow_barrio.png'))
    flick.save(os.path.join(art, 'fx', 'glow_barrio_signs.png'))


if __name__ == '__main__':
    here = os.path.dirname(os.path.abspath(__file__))
    export(os.path.abspath(os.path.join(here, '..', '..')))
