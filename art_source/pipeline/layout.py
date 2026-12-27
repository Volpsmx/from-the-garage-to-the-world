import os
HERE = os.path.dirname(os.path.abspath(__file__))
import os, json, shutil
import numpy as np
from PIL import Image
import bg
from lib import *
import props as P

PLACEMENTS = [
    ('toolchest', 84, 150),
    ('desk', 158, 138),
    ('chair', 158, 172),
    ('vending', 90, 214),
    ('sofa', 132, 278),
    ('coffee_table', 132, 310),
    ('plant', 192, 284),
    ('plant', 322, 150),
    ('bin', 294, 142),
    ('guitar_rack', 330, 198),
    ('amp_stack', 430, 150),
    ('drums', 496, 186),
    ('combo_amp', 430, 194),
    ('mic_stand', 462, 200),
    ('pa_speaker', 404, 206),
    ('pa_speaker', 528, 238),
    ('bass_amp', 302, 262),
    ('synth', 360, 262),
    ('pedalboard', 424, 262),
    ('cases', 508, 300),
    ('amp_case', 456, 306),
    ('boxes', 204, 310),
]

EXTRA_INTERACT = [
    ('mic', 'Microphone', 'Grab the mic and sing.', 462, 204),
    ('bandboard', 'Band noticeboard', 'Manage musicians and look for new members.', 374, 140),
    ('exit', 'Garage door', 'Head out into the neighborhood.', 253, 138),
]

NPCS = [('jamie', 470, 218), ('morgan', 300, 280), ('riley', 362, 229)]
PLAYER_SPAWN = (250, 238)

CH_FW, CH_FH = 32, 42


def char_frame(name, row, col):
    sh = Image.open(f'{HERE}/chars_out/{name}.png')
    return sh.crop((col * CH_FW, row * CH_FH, (col + 1) * CH_FW, (row + 1) * CH_FH))


def build_scene(out_preview=None):
    cv = bg.build()
    prop_glow = []
    for (name, fx, fy) in PLACEMENTS:
        p = P.PROPS[name]
        ox, oy = p['origin']
        for (gx, gy, col, rx, ry, it) in p['glows']:
            wx, wy = fx + (gx - ox), fy + (gy - oy)
            bg.light_spots.append(dict(x=wx, y=wy + 10, rx=rx * 2.0, ry=ry * 2.2, color=col, i=it * 0.30, p=1.8))
            prop_glow.append(dict(x=wx, y=wy, rx=rx, ry=ry, color=col, i=it, p=1.6))
    bg.glow_spots.setdefault('static', []).extend(prop_glow)
    lit = bg.lighting(cv)
    return lit


def compose_preview(lit, path, zoom_k=2, with_overlays=True):
    scene = lit.copy()
    items = []
    for (name, fx, fy) in PLACEMENTS:
        items.append((fy, 'prop', name, fx))
    for (n, fx, fy) in NPCS:
        items.append((fy, 'npc', n, fx))
    items.append((PLAYER_SPAWN[1], 'npc', 'alex', PLAYER_SPAWN[0]))
    items.sort(key=lambda t: t[0])
    for (fy, kind, name, fx) in items:
        if kind == 'prop':
            im = P.render(name)
            m = P.meta(name)
            scene.alpha_composite(im, (fx - m['ox'], fy - m['oy']))
        else:
            fr = char_frame(name, 0, 4)
            scene.alpha_composite(fr, (fx - CH_FW // 2, fy - 38))
    if with_overlays:
        base = np.array(scene.convert('RGB'), dtype=np.float32)
        g = np.array(bg.glow_image(['static', 'sign_garage', 'sign_live', 'string']), dtype=np.float32) * 0.9
        base = np.clip(base + g, 0, 255)
        v = np.array(bg.vignette(), dtype=np.float32) / 255.0
        base = base * v
        scene = Image.fromarray(base.astype(np.uint8), 'RGB').convert('RGBA')
    scene.save(path)
    if zoom_k > 1:
        scene.resize((scene.width * zoom_k, scene.height * zoom_k), Image.NEAREST).save(path.replace('.png', '_x%d.png' % zoom_k))
    return scene


def export(project_dir):
    art = os.path.join(project_dir, 'art')
    for sub in ('environment', 'props', 'characters', 'fx'):
        os.makedirs(os.path.join(art, sub), exist_ok=True)
    lit = build_scene()
    lit.convert('RGB').save(os.path.join(art, 'environment', 'room_bg.png'))
    bg.glow_image(['static']).save(os.path.join(art, 'fx', 'glow_static.png'))
    bg.glow_image(['sign_garage']).save(os.path.join(art, 'fx', 'glow_sign_garage.png'))
    bg.glow_image(['sign_live']).save(os.path.join(art, 'fx', 'glow_sign_live.png'))
    bg.glow_image(['string']).save(os.path.join(art, 'fx', 'glow_string.png'))
    bg.vignette().save(os.path.join(art, 'fx', 'vignette.png'))
    metas = {}
    for n in P.PROPS:
        im = P.render(n)
        im.save(os.path.join(art, 'props', n + '.png'))
        metas[n] = P.meta(n)
    for n in ('alex', 'jamie', 'morgan', 'riley'):
        shutil.copy(f'{HERE}/chars_out/{n}.png', os.path.join(art, 'characters', n + '.png'))
        shutil.copy(f'{HERE}/chars_out/{n}_extras.png', os.path.join(art, 'characters', n + '_extras.png'))
    shutil.copy(f'{HERE}/chars_out/chuy.png', os.path.join(art, 'characters', 'chuy.png'))
    import barrio
    barrio.export(project_dir)

    L = []
    L.append('class_name WorldLayout')
    L.append('extends RefCounted')
    L.append('')
    L.append('const ROOM_SIZE := Vector2(640, 360)')
    L.append('const WALK_RECT := Rect2(72, 128, 463, 186)  # feet may roam inside this rectangle')
    L.append(f'const PLAYER_SPAWN := Vector2({PLAYER_SPAWN[0]}, {PLAYER_SPAWN[1]})')
    L.append('')
    L.append('const PROPS := {')
    for n, m in metas.items():
        x0, y0, x1, y1 = m['foot']
        L.append(f'\t"{n}": {{"size": Vector2({m["w"]}, {m["h"]}), "origin": Vector2({m["ox"]}, {m["oy"]}), '
                 f'"foot": Rect2({x0}, {y0}, {x1 - x0}, {y1 - y0}), "solid": {"true" if m["solid"] else "false"}}},')
    L.append('}')
    L.append('')
    L.append('const PLACEMENTS := [')
    for (n, x, y) in PLACEMENTS:
        L.append(f'\t["{n}", {x}, {y}],')
    L.append(']')
    L.append('')
    L.append('const INTERACTABLES := [')
    for (n, x, y) in PLACEMENTS:
        it = P.PROPS[n]['interact']
        if it:
            L.append(f'\t["{it["id"]}", "{it["title"]}", "{it.get("desc", it["title"])}", {x}, {y - 12}],')
    for (i, t, d, x, y) in EXTRA_INTERACT:
        L.append(f'\t["{i}", "{t}", "{d}", {x}, {y}],')
    L.append(']')
    L.append('')
    L.append('const BAND_NPCS := [')
    for (n, x, y) in NPCS:
        L.append(f'\t["{n}", {x}, {y}],')
    L.append(']')
    L.append('')
    with open(os.path.join(project_dir, 'scripts', 'world', 'world_layout.gd'), 'w') as f:
        f.write('\n'.join(L))
    return lit


if __name__ == '__main__':
    lit = build_scene()
    compose_preview(lit, HERE + '/out_scene.png')
    print('scene ok')
