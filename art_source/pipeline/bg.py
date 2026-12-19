import os
HERE = os.path.dirname(os.path.abspath(__file__))
import random, math
import numpy as np
from PIL import Image
from lib import *

W, H = 640, 360
RX0, RX1 = 64, 543
WALL_TOP, FLOOR_TOP = 50, 122
RY1 = 319

ST_X0, ST_X1, ST_Y0, ST_Y1 = 410, 543, 122, 200
DOOR_X0, DOOR_X1 = 222, 285

light_spots = []
glow_spots = {}


def pick(rnd, seq):
    return seq[rnd.randrange(len(seq))]


def draw_void(cv):
    rnd = random.Random(7)
    dgrad(cv, 0, 0, W - 1, H - 1, R['void'][1], R['void'][0], 'v')
    speckle(cv, 0, 0, W - 1, H - 1, [R['void'][2], R['void'][3]], 0.05, seed=11)
    speckle(cv, 0, 0, W - 1, H - 1, [R['void'][0]], 0.08, seed=12)


def draw_wall(cv):
    rnd = random.Random(21)
    blk = R['block']
    cv.rect(RX0, WALL_TOP, RX1, FLOOR_TOP - 1, blk[0])
    bw, bh = 16, 8
    for j in range(0, (FLOOR_TOP - WALL_TOP) // bh + 1):
        y = WALL_TOP + j * bh
        off = 0 if j % 2 == 0 else bw // 2
        for i in range(-1, (RX1 - RX0) // bw + 2):
            x = RX0 + i * bw + off
            base = pick(rnd, [blk[2], blk[2], blk[3], blk[3], blk[3], blk[4]])
            x0, x1 = max(x + 1, RX0), min(x + bw - 1, RX1)
            y0, y1 = y + 1, min(y + bh - 1, FLOOR_TOP - 1)
            if x1 < x0 or y1 < y0:
                continue
            cv.rect(x0, y0, x1, y1, base)
            cv.hl(x0, x1, y0, lite(base, 0.16))
            cv.hl(x0, x1, y1, dark(base, 0.28))
            if rnd.random() < 0.35:
                cx, cy = rnd.randint(x0, x1), rnd.randint(y0, y1)
                cv.px(cx, cy, dark(base, 0.4))
                cv.px(cx + 1, cy, dark(base, 0.25))
    for _ in range(26):
        x = rnd.randint(RX0 + 2, RX1 - 2)
        y = rnd.randint(WALL_TOP + 14, FLOOR_TOP - 8)
        L = rnd.randint(3, 9)
        for k in range(L):
            cv.px(x, y + k, dark(cv.get(x, y + k), 0.35))
    px = cv.im.load()
    for y in range(WALL_TOP, FLOOR_TOP):
        for x in range(RX0, RX1 + 1):
            t_top = max(0.0, 1 - (y - WALL_TOP) / 20.0)
            t_bot = max(0.0, 1 - (FLOOR_TOP - 1 - y) / 8.0) * 0.6
            t = max(t_top, t_bot)
            if t > BAYER[y % 4, x % 4]:
                px[x, y] = dark(px[x, y], 0.45)
    cv.rect(RX0, FLOOR_TOP - 4, RX1, FLOOR_TOP - 1, R['metal'][1])
    cv.hl(RX0, RX1, FLOOR_TOP - 4, R['metal'][3])
    cv.hl(RX0, RX1, FLOOR_TOP - 1, R['metal'][0])
    cv.rect(RX0 - 8, 40, RX1 + 8, WALL_TOP - 1, R['metal'][2])
    cv.hl(RX0 - 8, RX1 + 8, 40, R['metal'][5])
    cv.hl(RX0 - 8, RX1 + 8, 41, R['metal'][4])
    cv.hl(RX0 - 8, RX1 + 8, WALL_TOP - 1, R['metal'][0])
    cv.hl(RX0 - 8, RX1 + 8, WALL_TOP - 2, R['metal'][1])
    for x in range(RX0 - 4, RX1 + 8, 24):
        cv.px(x, 45, R['metal'][5])
        cv.px(x, 46, R['metal'][1])


def draw_floor(cv):
    rnd = random.Random(33)
    fl = R['floor']
    for y in range(FLOOR_TOP, RY1 + 1):
        for x in range(RX0, RX1 + 1):
            cx = (x - (RX0 + RX1) / 2) / 240.0
            cy = (y - (FLOOR_TOP + RY1) / 2) / 100.0
            t = 1 - min(1.0, math.hypot(cx, cy))
            level = 1.0 + t * 2.4
            f = level + (BAYER[y % 4, x % 4] - 0.5)
            cv.px(x, y, fl[max(1, min(4, int(f)))])
    for gx in range(RX0 + 96, RX1, 96):
        cv.vl(gx, FLOOR_TOP, RY1, fl[0])
        cv.vl(gx + 1, FLOOR_TOP, RY1, fl[2])
    for gy in (FLOOR_TOP + 66, FLOOR_TOP + 132):
        cv.hl(RX0, RX1, gy, fl[0])
        cv.hl(RX0, RX1, gy + 1, fl[3])
    for _ in range(60):
        x = rnd.randint(RX0, RX1)
        y = rnd.choice([FLOOR_TOP + 66, FLOOR_TOP + 132])
        cv.px(x, y, fl[1])
    speckle(cv, RX0, FLOOR_TOP, RX1, RY1, [fl[0], fl[1]], 0.05, seed=41)
    speckle(cv, RX0, FLOOR_TOP, RX1, RY1, [fl[3]], 0.02, seed=42)
    for s in range(7):
        x, y = rnd.randint(RX0 + 20, RX1 - 20), rnd.randint(FLOOR_TOP + 20, RY1 - 10)
        for k in range(rnd.randint(18, 42)):
            cv.px(x, y, fl[0])
            cv.px(x + 1, y + 1, fl[3]) if rnd.random() < 0.4 else None
            x += rnd.choice((-1, 0, 1, 1))
            y += rnd.choice((0, 1, 1, -1))
    for (sx, sy, rr) in ((330, 190, 14), (440, 250, 9), (210, 200, 11)):
        for y in range(sy - rr, sy + rr):
            for x in range(sx - rr * 2, sx + rr * 2):
                d = math.hypot((x - sx) / 2.0, (y - sy)) / rr
                if d < 1 and d + (rnd.random() - 0.5) * 0.35 < 0.85:
                    c = cv.get(x, y)
                    cv.px(x, y, dark(c, 0.55 if d < 0.55 else 0.35))
        cv.px(sx - 4, sy - 3, R['cyan'][1]); cv.px(sx + 3, sy - 2, R['mag'][1])
    for k in range(2):
        x0 = DOOR_X0 + 12 + k * 30
        for y in range(FLOOR_TOP + 2, FLOOR_TOP + 56):
            x = int(x0 + math.sin(y * 0.09) * 3 + (y - FLOOR_TOP) * 0.18)
            for w_ in range(3):
                if rnd.random() < 0.85:
                    cv.px(x + w_, y, dark(cv.get(x + w_, y), 0.45))
    for x in range(DOOR_X0 - 6, DOOR_X1 + 8):
        for y in (FLOOR_TOP + 8, FLOOR_TOP + 9):
            on = ((x // 6) % 2 == 0)
            cv.px(x, y, R['yel'][2] if on else R['metal'][0])
    px = cv.im.load()
    for y in range(FLOOR_TOP, RY1 + 1):
        for x in range(RX0, RX1 + 1):
            t = max(0.0, 1 - (y - FLOOR_TOP) / 14.0) * 0.9
            t = max(t, max(0.0, 1 - (x - RX0) / 10.0) * 0.7, max(0.0, 1 - (RX1 - x) / 10.0) * 0.7,
                    max(0.0, 1 - (RY1 - y) / 9.0) * 0.8)
            if t > BAYER[y % 4, x % 4]:
                px[x, y] = dark(px[x, y], 0.42)
    for (x0, x1) in ((RX0 - 8, RX0 - 1), (RX1 + 1, RX1 + 8)):
        cv.rect(x0, 40, x1, RY1 + 8, R['metal'][2])
        cv.vl(x0 if x0 < RX0 else x1, 40, RY1 + 8, R['metal'][0])
        cv.vl(x1 if x0 < RX0 else x0, 50, RY1 + 8, R['metal'][4])
        cv.vl(x0 + 3, 50, RY1 + 7, R['metal'][3])
    cv.rect(RX0 - 8, RY1 + 1, RX1 + 8, RY1 + 8, R['metal'][2])
    cv.hl(RX0 - 8, RX1 + 8, RY1 + 1, R['metal'][5])
    cv.hl(RX0 - 8, RX1 + 8, RY1 + 2, R['metal'][4])
    cv.hl(RX0 - 8, RX1 + 8, RY1 + 8, R['metal'][0])
    cv.hl(RX0 - 8, RX1 + 8, RY1 + 6, R['metal'][1])
    for y in range(RY1 - 2, RY1 + 1):
        for x in range(RX0, RX1 + 1):
            cv.px(x, y, dark(cv.get(x, y), 0.3 if y == RY1 else 0.15))


def draw_rug(cv, x0, y0, x1, y1, pal, seed=5, medallion=True):
    rnd = random.Random(seed)
    bd, fd, a1, a2, a3 = pal
    w, h = x1 - x0 + 1, y1 - y0 + 1
    for y in range(y0 + 3, y1 - 2, 2):
        cv.px(x0 - 1, y, a3); cv.px(x0 - 2, y, dark(a3, 0.2))
        cv.px(x1 + 1, y, a3); cv.px(x1 + 2, y, dark(a3, 0.2))
    cv.rect(x0, y0, x1, y1, bd)
    cv.frame(x0, y0, x1, y1, dark(bd, 0.4))
    cv.frame(x0 + 1, y0 + 1, x1 - 1, y1 - 1, a3)
    cv.frame(x0 + 4, y0 + 4, x1 - 4, y1 - 4, dark(a1, 0.2))
    cv.rect(x0 + 5, y0 + 5, x1 - 5, y1 - 5, fd)
    for x in range(x0 + 3, x1 - 2, 4):
        cv.px(x, y0 + 2, a2); cv.px(x, y1 - 2, a2)
    for y in range(y0 + 3, y1 - 2, 4):
        cv.px(x0 + 2, y, a2); cv.px(x1 - 2, y, a2)
    for y in range(y0 + 6, y1 - 5):
        for x in range(x0 + 6, x1 - 5):
            u = ((x - x0) % 12) - 6
            v = ((y - y0) % 10) - 5
            dm = abs(u) / 6.0 + abs(v) / 5.0
            if abs(dm - 1.0) < 0.16:
                cv.px(x, y, a1)
            elif dm < 0.28:
                cv.px(x, y, a2)
    if medallion:
        cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
        rx, ry = min(26, w // 3), min(12, h // 3)
        for y in range(cy - ry, cy + ry + 1):
            for x in range(cx - rx, cx + rx + 1):
                d = abs((x - cx) / rx) + abs((y - cy) / ry)
                if d <= 1.0:
                    c = dark(fd, 0.25)
                    if d > 0.88: c = a3
                    elif d > 0.74: c = dark(a1, 0.1)
                    elif d > 0.5 and (x + y) % 2 == 0: c = a2
                    elif d < 0.22: c = a2
                    cv.px(x, y, c)
    speckle(cv, x0, y0, x1, y1, [dark(bd, 0.2), dark(fd, 0.25)], 0.05, seed + 3)
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if (x * 7 + y * 13) % 29 == 0:
                cv.px(x, y, lite(cv.get(x, y), 0.16))


def draw_stage(cv):
    rnd = random.Random(55)
    wd = R['wood']
    py = ST_Y0
    k = 0
    while py <= ST_Y1:
        ph = 6
        base = [wd[1], wd[2], wd[2], wd[3]][ (k * 5 + 1) % 4 ]
        base = mix(dark(base, 0.18), (60, 30, 80, 255), 0.18)
        cv.rect(ST_X0, py, ST_X1, min(py + ph - 1, ST_Y1), base)
        cv.hl(ST_X0, ST_X1, py, dark(base, 0.4))
        if py + 1 <= ST_Y1:
            cv.hl(ST_X0, ST_X1, py + 1, lite(base, 0.10))
        sx = ST_X0 + rnd.randint(10, 60)
        while sx < ST_X1:
            cv.vl(sx, py, min(py + ph - 1, ST_Y1), dark(base, 0.45))
            sx += rnd.randint(90, 170)
        k += 1
        py += ph
    speckle(cv, ST_X0, ST_Y0, ST_X1, ST_Y1, [wd[0], wd[1]], 0.05, seed=56)
    speckle(cv, ST_X0, ST_Y0, ST_X1, ST_Y1, [wd[4]], 0.02, seed=57)
    for (mx, my, col) in ((452, 172, R['cyan'][4]), (512, 164, R['mag'][4]), (428, 156, R['yel'][4])):
        for d in range(-2, 3):
            cv.px(mx + d, my + d, col); cv.px(mx + d, my - d, col)
    x, y = ST_X0 + 4, 190
    while x < ST_X1 - 4:
        cv.px(x, y, INK); cv.px(x, y + 1, R['metal'][1]); x += 1
        y += rnd.choice((0, 0, 0, 1, -1)) if x % 3 == 0 else 0
        y = max(184, min(196, y))
    cv.vl(ST_X0, ST_Y0, ST_Y1, wd[5]); cv.vl(ST_X0 + 1, ST_Y0, ST_Y1, wd[4])
    fy0 = ST_Y1 + 1
    cv.rect(ST_X0, fy0, ST_X1, fy0 + 10, R['metal'][1])
    cv.hl(ST_X0, ST_X1, fy0, R['metal'][5])
    cv.hl(ST_X0, ST_X1, fy0 + 1, R['mag'][5])
    cv.hl(ST_X0, ST_X1, fy0 + 2, R['mag'][3])
    cv.hl(ST_X0, ST_X1, fy0 + 3, R['mag'][1])
    for x in range(ST_X0 + 3, ST_X1, 18):
        cv.px(x, fy0 + 7, R['metal'][4]); cv.px(x, fy0 + 8, R['metal'][0])
    cv.hl(ST_X0, ST_X1, fy0 + 10, R['metal'][0])
    cv.vl(ST_X0, fy0, fy0 + 10, R['metal'][4])
    for y in range(fy0 + 11, fy0 + 17):
        t = 1 - (y - (fy0 + 11)) / 6.0
        for x in range(ST_X0 - 2, ST_X1 + 1):
            if t * 0.9 > BAYER[y % 4, x % 4]:
                cv.px(x, y, dark(cv.get(x, y), 0.55))
    light_spots.append(dict(x=(ST_X0 + ST_X1) / 2, y=fy0 + 9, rx=96, ry=22, color=R['mag'][3], i=0.5, p=1.6))
    glow_spots.setdefault('static', []).append(dict(x=(ST_X0 + ST_X1) / 2, y=fy0 + 3, rx=80, ry=12, color=R['mag'][3], i=0.55, p=1.4))


def draw_door(cv):
    rnd = random.Random(61)
    m = R['metal']
    x0, x1 = DOOR_X0, DOOR_X1
    cv.rect(x0 - 4, 66, x1 + 4, FLOOR_TOP - 1, m[1])
    cv.vl(x0 - 4, 66, FLOOR_TOP - 1, m[5]); cv.vl(x0 - 3, 66, FLOOR_TOP - 1, m[3])
    cv.vl(x1 + 4, 66, FLOOR_TOP - 1, m[0]); cv.vl(x1 + 3, 66, FLOOR_TOP - 1, m[2])
    cv.rect(x0 - 4, 63, x1 + 4, 71, m[2])
    cv.hl(x0 - 4, x1 + 4, 63, m[5]); cv.hl(x0 - 4, x1 + 4, 64, m[4])
    cv.hl(x0 - 4, x1 + 4, 71, m[0]); cv.hl(x0 - 4, x1 + 4, 70, m[1])
    for x in range(x0, x1, 10):
        cv.px(x, 67, m[5]); cv.px(x, 68, m[0])
    bottom = 92
    cv.rect(x0, 72, x1, bottom, m[3])
    y = 72
    pi = 0
    while y <= bottom:
        ph = 8
        base = [m[3], m[4], m[3]][pi % 3]
        cv.rect(x0, y, x1, min(y + ph - 2, bottom), base)
        cv.hl(x0, x1, y, lite(base, 0.2))
        cv.hl(x0, x1, min(y + ph - 1, bottom), m[0])
        for x in range(x0 + 5, x1, 16):
            cv.vl(x, y + 1, min(y + ph - 3, bottom), dark(base, 0.22))
            cv.vl(x + 1, y + 1, min(y + ph - 3, bottom), lite(base, 0.12))
        pi += 1
        y += ph
    for i in range(4):
        wx = x0 + 4 + i * 15
        cv.rect(wx, 78, wx + 8, 82, R['blu'][0])
        cv.hl(wx, wx + 8, 78, m[0]); cv.hl(wx, wx + 8, 82, m[5])
        cv.px(wx + 1, 80, R['blu'][2]); cv.px(wx + 2, 81, R['blu'][1])
    tag = R['mag'][4]
    for (a, b) in ((0, 0), (1, -1), (2, -2), (3, -1), (4, 0), (5, -1), (6, -2)):
        cv.px(x0 + 8 + a, 87 + b, tag)
    for x in range(x0, x1 + 1):
        on = ((x + 1) // 4) % 2 == 0
        cv.px(x, bottom - 1, R['yel'][3] if on else INK)
        cv.px(x, bottom, INK)
    cv.hl(x0, x1, bottom + 1, dark(m[0], 0.2))
    cv.rect(x0 + 28, 85, x0 + 34, 86, m[6]); cv.hl(x0 + 28, x0 + 34, 87, m[0])
    oy0, oy1 = bottom + 2, FLOOR_TOP - 5
    ramp_fill(cv, x0, oy0, x1, oy1, [hx('#0e1648'), hx('#232a7a'), hx('#5a3f9a'), hx('#b0559a'), hx('#ff8a70')], 'v')
    sky = hx('#14123a')
    xx = x0
    while xx < x1:
        bw = rnd.randint(7, 15)
        bh = rnd.randint(3, 9)
        cv.rect(xx, oy1 - bh - 2, min(xx + bw, x1), oy1, sky)
        for wy in range(oy1 - bh, oy1 - 1, 2):
            for wx in range(xx + 1, min(xx + bw - 1, x1), 3):
                if rnd.random() < 0.28:
                    cv.px(wx, wy, rnd.choice([R['yel'][3], R['cyan'][3], R['mag'][4], R['ora'][4]]))
        xx += bw
    cv.rect(x0, oy1 - 2, x1, oy1, hx('#0e0a1e'))
    cv.hl(x0, x1, oy1 - 3, hx('#2a2150'))
    for x in range(x0 + 4, x1, 14):
        cv.hl(x, x + 6, oy1 - 1, R['yel'][2])
    cv.vl(x0 + 10, oy0 + 1, oy1 - 3, hx('#07091c'))
    cv.hl(x0 + 10, x0 + 14, oy0 + 1, hx('#07091c'))
    cv.rect(x0 + 13, oy0 + 1, x0 + 15, oy0 + 2, R['ora'][5])
    for (bx, by, c) in ((x0 + 38, oy0 + 6, R['mag'][4]), (x0 + 50, oy0 + 9, R['cyan'][4]), (x0 + 28, oy0 + 11, R['yel'][4]),
                        (x0 + 58, oy0 + 5, R['ora'][4])):
        cv.px(bx, by, c); cv.px(bx + 1, by, alpha(c, 255))
    cv.rect(x0 - 4, FLOOR_TOP - 4, x1 + 4, FLOOR_TOP - 1, m[1])
    cv.hl(x0 - 4, x1 + 4, FLOOR_TOP - 4, m[4])
    DCX = (DOOR_X0 + DOOR_X1) / 2
    light_spots.append(dict(x=DCX, y=FLOOR_TOP + 22, rx=64, ry=46, color=R['ora'][3], i=0.55, p=1.8))
    light_spots.append(dict(x=DOOR_X0 + 10, y=FLOOR_TOP + 4, rx=30, ry=20, color=R['ora'][4], i=0.5, p=2))
    glow_spots.setdefault('static', []).append(dict(x=DCX, y=FLOOR_TOP - 12, rx=44, ry=14, color=hx('#5a58ff'), i=0.18, p=1.2))


def neon_sign(cv, text, x, y, scale, col, tube_dark, spots_key, backing=True, pad=3):
    m = text_mask(text, scale=scale, gap=1)
    h, w = m.shape
    if backing:
        cv.rect(x - pad, y - pad, x + w + pad - 1, y + h + pad - 1, hx('#0b0817'))
        cv.frame(x - pad, y - pad, x + w + pad - 1, y + h + pad - 1, R['metal'][2])
        cv.px(x - pad, y - pad, R['metal'][5]); cv.px(x + w + pad - 1, y - pad, R['metal'][5])
    for j in range(h):
        for i in range(w):
            if m[j, i]:
                cv.px(x + i, y + j, col)
    for j in range(1, h - 1):
        for i in range(1, w - 1):
            if m[j, i] and m[j - 1, i] and m[j + 1, i] and m[j, i - 1] and m[j, i + 1]:
                cv.px(x + i, y + j, lite(col, 0.6))
    cx, cy = x + w / 2, y + h / 2
    return cx, cy, w, h


def draw_signs(cv):
    cx, cy, w, h = neon_sign(cv, 'GARAGE', DOOR_X0 - 4, 52, 2, R['mag'][4], R['mag'][1], 'sign_garage', pad=3)
    glow_spots.setdefault('sign_garage', []).append(dict(x=cx, y=cy, rx=w * 0.9, ry=22, color=R['mag'][3], i=0.9, p=1.6))
    light_spots.append(dict(x=cx, y=cy + 8, rx=60, ry=44, color=R['mag'][3], i=0.30, p=1.8))
    cx, cy, w, h = neon_sign(cv, 'LIVE', 454, 62, 2, R['cyan'][5], R['cyan'][1], 'sign_live', pad=4)
    glow_spots.setdefault('sign_live', []).append(dict(x=cx, y=cy, rx=w * 1.0, ry=26, color=R['cyan'][3], i=0.9, p=1.6))
    light_spots.append(dict(x=cx, y=cy + 16, rx=70, ry=40, color=R['cyan'][3], i=0.30, p=1.8))
    bolt = [(424, 60), (434, 60), (429, 70), (437, 70), (422, 90), (426, 76), (418, 76)]
    cv.poly(bolt, R['yel'][4])
    cv.line(424, 62, 420, 75, R['yel'][2])
    glow_spots.setdefault('sign_live', []).append(dict(x=428, y=74, rx=20, ry=22, color=R['yel'][3], i=0.6, p=1.6))


def draw_window(cv):
    m = R['metal']
    x0, y0, x1, y1 = 296, 70, 333, 101
    cv.rect(x0 - 3, y0 - 3, x1 + 3, y1 + 6, R['wood'][1])
    cv.frame(x0 - 3, y0 - 3, x1 + 3, y1 + 6, R['wood'][0])
    cv.hl(x0 - 3, x1 + 3, y0 - 3, R['wood'][4])
    cv.rect(x0 - 2, y1 + 2, x1 + 2, y1 + 5, R['wood'][3])
    cv.hl(x0 - 2, x1 + 2, y1 + 2, R['wood'][6])
    ramp_fill(cv, x0, y0, x1, y1, [hx('#0d1850'), hx('#1c2e82'), hx('#3d58b8')], 'v')
    rnd = random.Random(9)
    for _ in range(14):
        cv.px(rnd.randint(x0 + 1, x1 - 1), rnd.randint(y0 + 8, y1 - 4), hx('#c8d8ff'))
    cv.ell(x1 - 14, y0 + 10, x1 - 5, y0 + 19, hx('#fff6cf'))
    cv.ell(x1 - 12, y0 + 9, x1 - 4, y0 + 17, hx('#1c2e82'))
    cv.ell(x1 - 14, y0 + 10, x1 - 5, y0 + 19, hx('#fff6cf'))
    cv.ell(x1 - 11, y0 + 9, x1 - 4, y0 + 17, hx('#223694'))
    cv.rect(x0, y1 - 3, x1, y1, hx('#0a0e30'))
    for x in range(x0, x1, 9):
        cv.rect(x, y1 - rnd.randint(4, 7), x + rnd.randint(5, 9), y1, hx('#0a0e30'))
    cv.vl((x0 + x1) // 2, y0, y1, R['wood'][1]); cv.vl((x0 + x1) // 2 + 1, y0, y1, R['wood'][3])
    cv.hl(x0, x1, y0 + 15, R['wood'][1]); cv.hl(x0, x1, y0 + 16, R['wood'][3])
    for y in range(y0, y0 + 9, 3):
        cv.hl(x0, x1, y, R['cream'][3]); cv.hl(x0, x1, y + 1, R['cream'][1])
    cv.hl(x0, x1, y0 + 9, R['cream'][0])
    for x in range(x0 + 6, x1, 12):
        cv.vl(x, y0 + 9, y0 + 12, R['cream'][1]); cv.px(x, y0 + 13, R['cream'][4])
    cv.line(x0 + 4, y1 - 3, x0 + 9, y0 + 18, alpha(hx('#9fb0ff'), 255))
    patch = Image.new('F', (W, H), 0)
    pm = np.zeros((H, W), dtype=np.float32)
    for y in range(FLOOR_TOP, FLOOR_TOP + 72):
        sh = int((y - FLOOR_TOP) * 0.55)
        for x in range(x0 + 4 + sh, x1 - 4 + sh):
            tt = 1 - (y - FLOOR_TOP) / 72.0
            pm[y, x] = max(0, tt) ** 0.7
    light_spots.append(dict(x=0, y=0, rx=1e9, ry=1e9, color=hx('#7f9cff'), i=0.34, p=0, mask=pm))
    light_spots.append(dict(x=(x0 + x1) / 2, y=96, rx=40, ry=34, color=hx('#6a86ff'), i=0.25, p=2))


def draw_corkboard_raw(cv):
    rnd = random.Random(81)
    x0, y0, x1, y1 = 330, 72, 392, 108
    cv.rect(x0 - 3, y0 - 3, x1 + 3, y1 + 3, R['wood'][2])
    cv.frame(x0 - 3, y0 - 3, x1 + 3, y1 + 3, R['wood'][0])
    cv.hl(x0 - 3, x1 + 3, y0 - 3, R['wood'][5]); cv.vl(x0 - 3, y0 - 3, y1 + 3, R['wood'][4])
    cork = [hx('#6b4a2e'), hx('#80593a'), hx('#946a44'), hx('#a97a4e')]
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            cv.px(x, y, rnd.choice(cork))
    def paper(x, y, w, h, c=None, lines=True):
        c = c or R['cream'][4]
        cv.rect(x + 1, y + 1, x + w, y + h, dark(hx('#6b4a2e'), 0.4))
        cv.rect(x, y, x + w - 1, y + h - 1, c)
        cv.hl(x, x + w - 1, y, lite(c, 0.4)); cv.hl(x, x + w - 1, y + h - 1, dark(c, 0.15))
        if lines:
            for ly in range(y + 2, y + h - 2, 2):
                cv.hl(x + 1, x + w - 2 - rnd.randint(0, 3), ly, dark(c, 0.55))
    def pin(x, y, c):
        cv.px(x, y, lite(c, 0.4)); cv.px(x + 1, y, c); cv.px(x, y + 1, dark(c, 0.3))
    paper(334, 76, 13, 17)
    pin(339, 77, R['red'][4])
    paper(350, 75, 15, 11, R['yel'][5])
    pin(356, 76, R['cyan'][4])
    cv.rect(368, 76, 381, 93, R['pur'][1]); cv.frame(368, 76, 381, 93, R['pur'][0])
    cv.rect(370, 78, 379, 84, R['mag'][3]); cv.ell(372, 79, 377, 83, R['yel'][4])
    cv.hl(370, 379, 87, R['cyan'][4]); cv.hl(370, 377, 89, R['cyan'][3]); cv.hl(370, 375, 91, R['mag'][5])
    pin(374, 77, R['yel'][3])
    for (px_, py_, c) in ((336, 96, R['blu'][3]), (350, 94, R['mag'][3]), (376, 97, R['grn'][3])):
        cv.rect(px_, py_, px_ + 7, py_ + 8, R['cream'][5])
        cv.rect(px_ + 1, py_ + 1, px_ + 6, py_ + 5, c)
        cv.px(px_ + 3, py_ + 3, lite(c, 0.5))
    paper(358, 90, 10, 14, R['cream'][3])
    pin(362, 91, R['red'][4])
    cv.line(339, 77, 356, 76, R['red'][3]); cv.line(356, 76, 374, 77, R['red'][3]); cv.line(374, 77, 362, 91, R['red'][3])
    cv.rect(x0 - 3, y1 + 4, x1 + 3, y1 + 5, R['wood'][3]); cv.hl(x0 - 3, x1 + 3, y1 + 4, R['wood'][5])


def draw_corkboard(cv, dx=10):
    tmp = Cv(W, H)
    draw_corkboard_raw(tmp)
    region = tmp.im.crop((326, 66, 398, 116))
    cv.paste(region, 326 + dx, 66)


def draw_foam(cv):
    rnd = random.Random(91)
    x0, y0 = ST_X0, 52
    cols = [R['pur'][2], R['pur'][1], hx('#1e1830'), R['blu'][1], hx('#2a2244')]
    size = 17
    for j in range(4):
        for i in range(8):
            px0, py0 = x0 + i * size, y0 + j * size
            if px0 + size - 1 > RX1:
                size_w = RX1 - px0 + 1
            else:
                size_w = size
            base = cols[(i * 3 + j * 2 + (i // 2)) % len(cols)] if rnd.random() < 0.7 else rnd.choice(cols)
            cx, cy = px0 + size / 2.0, py0 + size / 2.0
            for y in range(py0, min(py0 + size, FLOOR_TOP)):
                for x in range(px0, px0 + size_w):
                    dx, dy = x - cx + 0.5, y - cy + 0.5
                    if abs(dx) > abs(dy):
                        f = lite(base, 0.22) if dx < 0 else dark(base, 0.38)
                    else:
                        f = lite(base, 0.34) if dy < 0 else dark(base, 0.52)
                    cv.px(x, y, f)
            cv.frame(px0, py0, min(px0 + size_w - 1, RX1), min(py0 + size - 1, FLOOR_TOP - 1), dark(base, 0.6))
    cv.hl(ST_X0, RX1, FLOOR_TOP - 4, R['metal'][3])


def draw_pegboard(cv):
    x0, y0, x1, y1 = 66, 72, 98, 108
    peg = hx('#3a2b3e')
    cv.rect(x0, y0, x1, y1, peg)
    cv.frame(x0, y0, x1, y1, R['metal'][1])
    for y in range(y0 + 2, y1, 4):
        for x in range(x0 + 2, x1, 4):
            cv.px(x, y, hx('#14091a'))
    cv.vl(72, 78, 92, R['wood'][4]); cv.vl(73, 78, 92, R['wood'][3])
    cv.rect(69, 76, 76, 79, R['metal'][5]); cv.hl(69, 76, 76, R['metal'][7]); cv.hl(69, 76, 79, R['metal'][2])
    cv.vl(82, 80, 96, R['metal'][5]); cv.vl(83, 80, 96, R['metal'][3])
    cv.rect(80, 76, 85, 80, R['metal'][5]); cv.rect(82, 76, 83, 78, peg)
    cv.vl(90, 86, 92, R['metal'][6]); cv.rect(89, 92, 91, 99, R['red'][4]); cv.vl(91, 92, 99, R['red'][2])
    cv.poly([(86, 84), (96, 84), (96, 103), (93, 103)], R['metal'][6])
    for y in range(86, 102, 2): cv.px(94, y, R['metal'][2])
    cv.rect(95, 100, 97, 104, R['wood'][4])
    cv.rect(x0 - 1, y1 + 1, x1 + 1, y1 + 3, R['wood'][3]); cv.hl(x0 - 1, x1 + 1, y1 + 1, R['wood'][5])
    for i, c in enumerate((R['red'][3], R['cyan'][3], R['yel'][3])):
        bx = 70 + i * 9
        cv.rect(bx, y1 - 5, bx + 6, y1, R['metal'][4]); cv.rect(bx, y1 - 3, bx + 6, y1 - 2, c)
        cv.hl(bx, bx + 6, y1 - 5, R['metal'][7])
    light_spots.append(dict(x=82, y=96, rx=34, ry=26, color=R['yel'][3], i=0.18, p=2))


def draw_posters(cv):
    x0, y0, x1, y1 = 284, 74, 303, 101
    cv.rect(x0, y0, x1, y1, R['pur'][0])
    ramp_fill(cv, x0 + 1, y0 + 1, x1 - 1, y0 + 17, [R['pur'][2], R['mag'][3], R['ora'][3], R['yel'][4]], 'v')
    cv.ell(x0 + 5, y0 + 6, x1 - 5, y0 + 18, R['yel'][5])
    cv.ell(x0 + 6, y0 + 9, x1 - 6, y0 + 18, R['ora'][4])
    cv.poly([(x0 + 1, y0 + 19), (x0 + 6, y0 + 12), (x0 + 10, y0 + 18), (x0 + 15, y0 + 11), (x1 - 1, y0 + 19)], R['pur'][0])
    cv.rect(x0 + 1, y0 + 19, x1 - 1, y1 - 1, R['pur'][0])
    cv.hl(x0 + 3, x1 - 3, y0 + 21, R['cyan'][4]); cv.hl(x0 + 4, x1 - 5, y0 + 23, R['mag'][4])
    cv.frame(x0, y0, x1, y1, R['cream'][2])
    for (tx, ty) in ((x0, y0), (x1, y0)):
        cv.rect(tx - 1, ty - 1, tx + 1, ty + 1, R['yel'][5])
    x0, y0, x1, y1 = 308, 78, 322, 99
    cv.rect(x0, y0, x1, y1, R['cyan'][1])
    cv.rect(x0 + 1, y0 + 1, x1 - 1, y1 - 1, R['cyan'][0])
    cv.ell(x0 + 3, y0 + 3, x1 - 3, y0 + 11, R['cream'][4])
    cv.rect(x0 + 5, y0 + 10, x1 - 5, y0 + 13, R['cream'][4])
    cv.rect(x0 + 5, y0 + 7, x0 + 6, y0 + 8, INK); cv.rect(x1 - 6, y0 + 7, x1 - 5, y0 + 8, INK)
    cv.px(x0 + 7, y0 + 10, INK)
    cv.hl(x0 + 2, x1 - 2, y0 + 16, R['mag'][4]); cv.hl(x0 + 3, x1 - 3, y0 + 18, R['mag'][3])
    cv.frame(x0, y0, x1, y1, R['cream'][3])
    cv.rect(266, 80, 279, 98, R['metal'][3]); cv.frame(266, 80, 279, 98, R['metal'][0])
    cv.hl(266, 279, 80, R['metal'][5])
    cv.rect(269, 84, 276, 94, R['metal'][2])
    cv.poly([(272, 85), (275, 91), (269, 91)], R['yel'][4]); cv.px(272, 88, INK); cv.px(272, 90, INK)
    cv.px(268, 82, R['red'][4]); cv.px(277, 82, R['grn'][4])
    cv.vl(278, 99, 117, INK); cv.vl(279, 99, 117, R['metal'][1])


def draw_shelf(cv):
    y = 64
    cv.rect(108, y, 208, y + 1, R['wood'][3]); cv.hl(108, 208, y, R['wood'][5]); cv.hl(108, 208, y + 2, R['wood'][0])
    for bx in (116, 160, 200): cv.rect(bx, y + 2, bx + 1, y + 5, R['metal'][2])
    rnd = random.Random(14)
    cols = [R['red'][3], R['cyan'][3], R['yel'][3], R['mag'][3], R['pur'][3], R['grn'][3], R['cream'][4], R['ora'][3]]
    x = 111
    while x < 138:
        hgt = rnd.randint(8, 11)
        c = rnd.choice(cols)
        cv.rect(x, y - hgt, x + 1, y - 1, c); cv.px(x, y - hgt, lite(c, 0.5)); cv.vl(x + 1, y - hgt, y - 1, dark(c, 0.3))
        x += rnd.choice((2, 2, 3))
    cv.rect(144, y - 9, 172, y - 1, hx('#2a2440')); cv.frame(144, y - 9, 172, y - 1, hx('#0d0a16'))
    cv.hl(145, 171, y - 9, hx('#5a4c88'))
    for sx in (148, 164):
        cv.ell(sx, y - 7, sx + 5, y - 2, hx('#0b0812')); cv.ell(sx + 1, y - 6, sx + 4, y - 3, hx('#2c2640')); cv.px(sx + 2, y - 5, R['metal'][5])
    cv.rect(155, y - 7, 161, y - 5, hx('#031418')); cv.hl(156, 160, y - 6, R['cyan'][4])
    cv.hl(153, 163, y - 10, R['metal'][4]); cv.px(170, y - 10, R['metal'][6])
    cv.rect(178, y - 8, 185, y - 1, R['cream'][4]); cv.hl(178, 185, y - 8, R['cream'][5]); cv.vl(185, y - 7, y - 1, R['cream'][2])
    cv.px(180, y - 5, INK); cv.px(183, y - 5, INK); cv.px(181, y - 3, INK); cv.px(182, y - 3, INK)
    cv.px(181, y - 10, R['yel'][5]); cv.px(181, y - 9, R['ora'][4]); cv.px(182, y - 9, R['ora'][3])
    light_spots.append(dict(x=181, y=y - 8, rx=16, ry=12, color=R['ora'][3], i=0.3, p=2))
    cv.rect(193, y - 5, 200, y - 1, R['ora'][2]); cv.hl(193, 200, y - 5, R['ora'][4])
    cv.rect(195, y - 11, 197, y - 6, R['grn'][3]); cv.vl(195, y - 11, y - 6, R['grn'][4]); cv.px(198, y - 8, R['grn'][3]); cv.px(198, y - 9, R['grn'][3])
    cv.px(196, y - 12, R['mag'][4]) if False else None

def draw_pipes_and_lights(cv):
    m = R['metal']
    cv.rect(294, 61, 410, 62, m[4]); cv.hl(294, 410, 61, m[6]); cv.hl(294, 410, 63, m[0])
    for x in range(300, 410, 40):
        cv.rect(x, 59, x + 2, 64, m[2]); cv.px(x + 1, 60, m[6])
    cols = [R['yel'][4], R['ora'][4], R['mag'][4], R['cyan'][4], R['yel'][4], R['grn'][4]]
    pts = []
    x0, x1 = 296, 543
    seg = 7
    for s in range(seg):
        sx0 = x0 + (x1 - x0) * s / seg
        sx1 = x0 + (x1 - x0) * (s + 1) / seg
        for x in range(int(sx0), int(sx1) + 1):
            t = (x - sx0) / (sx1 - sx0)
            y = 58 + 6 * math.sin(math.pi * t)
            cv.px(x, int(round(y)), INK)
            pts.append((x, int(round(y))))
    bulbs = []
    for k in range(0, len(pts), 11):
        bx, by = pts[k]
        c = cols[(k // 11) % len(cols)]
        cv.px(bx, by + 1, INK)
        cv.rect(bx - 1, by + 2, bx, by + 3, c)
        cv.px(bx - 1, by + 2, lite(c, 0.7))
        bulbs.append((bx, by + 3, c))
    for (bx, by, c) in bulbs:
        light_spots.append(dict(x=bx, y=by + 6, rx=14, ry=11, color=c, i=0.25, p=2))
        glow_spots.setdefault('string', []).append(dict(x=bx - 0.5, y=by - 0.5, rx=7, ry=6, color=c, i=0.9, p=1.6))


def build():
    cv = Cv(W, H)
    draw_void(cv)
    draw_wall(cv)
    draw_floor(cv)
    draw_rug(cv, 280, 216, 470, 298, (R['red'][1], hx('#2a0a1e'), R['red'][3], R['ora'][2], R['cream'][2]), seed=5)
    draw_rug(cv, 84, 266, 178, 316, (R['blu'][1], R['blu'][0], R['cyan'][2], R['mag'][2], R['cream'][2]), seed=9, medallion=False)
    draw_stage(cv)
    draw_door(cv)
    draw_window(cv)
    draw_foam(cv)
    draw_corkboard(cv)
    draw_pegboard(cv)
    draw_shelf(cv)
    draw_signs(cv)
    draw_pipes_and_lights(cv)
    return cv


def lighting(cv):
    acc = light_layer(W, H, light_spots)
    room = np.zeros((H, W, 1), dtype=np.float32)
    room[40:RY1 + 9, RX0 - 8:RX1 + 9] = 1.0
    acc *= room
    return add_light(cv.im, acc, levels=7)


def vignette():
    yy, xx = np.mgrid[0:H, 0:W]
    dx = (xx - W / 2) / (W / 2)
    dy = (yy - H / 2) / (H / 2)
    d = np.sqrt(dx * dx * 0.9 + dy * dy * 1.1)
    f = np.clip(1.0 - (d - 0.55) * 0.9, 0.25, 1.0)
    b = np.tile(BAYER, (H // 4 + 1, W // 4 + 1))[:H, :W]
    q = np.floor(f * 6 + b) / 6
    q = np.clip(q, 0.22, 1.0)
    rgb = np.stack([q * 255, q * 245, q * 255], axis=-1).astype(np.uint8)
    return Image.fromarray(rgb, 'RGB')


def glow_image(keys):
    spots = []
    for k in keys:
        spots += glow_spots.get(k, [])
    acc = light_layer(W, H, spots)
    out = np.clip(acc, 0, 255).astype(np.uint8)
    return Image.fromarray(out, 'RGB')


if __name__ == '__main__':
    cv = build()
    im = lighting(cv)
    im.save(HERE + '/out_bg.png')
    zoom(HERE + '/out_bg.png', HERE + '/out_bg_x2.png', 2)
    print('ok')
