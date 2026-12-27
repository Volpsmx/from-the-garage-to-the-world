from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
PLAYING = ROOT / "art" / "playing"

SHEETS = {
    "drums": (["drums_alex.png", "drums_jamie.png"], 5),
}

SYNTH_W, SYNTH_H = 70, 56
BODY_CUT = 29
SHOULDERS = ((27, 26), (43, 26))
SYNTH_POSES = [
    ((33, 42), (38, 42), 0),
    ((29, 42), (36, 42), -1),
    ((36, 42), (43, 42), -1),
    ((33, 42), (49, 42), 0),
    ((33, 42), (54, 42), 0),
    ((22, 42), (38, 42), -1),
    ((31, 41), (40, 41), 0),
]


def keep_drums(x, y):
    if y < 24:
        return True
    if y < 34:
        return 29 <= x <= 46
    return False


def keep_synth(x, y):
    return y <= 40


RULES = {"drums": keep_drums, "synth": keep_synth}


def cut(path, frames, rule):
    im = Image.open(path).convert("RGBA")
    fw = im.width // frames
    px = im.load()
    for f in range(frames):
        for y in range(im.height):
            for x in range(fw):
                if not rule(x, y):
                    px[f * fw + x, y] = (0, 0, 0, 0)
    im.save(path)


def build_synth(who):
    from PIL import ImageDraw
    chars = Image.open(ROOT / "art" / "characters" / (who + ".png")).convert("RGBA")
    idle = chars.crop((4 * 32, 0, 5 * 32, 42))
    body = idle.crop((0, 0, 32, BODY_CUT))
    from collections import Counter
    region = [idle.getpixel((x, y)) for x in range(11, 23) for y in range(19, 27) if idle.getpixel((x, y))[3] > 200]
    jacket = Counter(region).most_common(1)[0][0]
    skin = (232, 176, 149, 255)
    jacket = (jacket[0], jacket[1], jacket[2], 255)
    outline = (max(0, jacket[0] // 3), max(0, jacket[1] // 3), max(0, jacket[2] // 3), 255)
    skin = (skin[0], skin[1], skin[2], 255)
    sheet = Image.new("RGBA", (SYNTH_W * len(SYNTH_POSES), SYNTH_H), (0, 0, 0, 0))
    for i, (left, right, bob) in enumerate(SYNTH_POSES):
        frame = Image.new("RGBA", (SYNTH_W, SYNTH_H), (0, 0, 0, 0))
        frame.alpha_composite(body, (19, bob))
        d = ImageDraw.Draw(frame)
        arms = []
        for side, (shoulder, hand) in enumerate(((SHOULDERS[0], left), (SHOULDERS[1], right))):
            sx, sy = shoulder[0], shoulder[1] + bob
            arms.append([(sx, sy), hand])
        for pts in arms:
            d.line(pts, fill=outline, width=6)
        for pts in arms:
            d.line(pts, fill=jacket, width=4)
        for hand in (left, right):
            d.rectangle([hand[0] - 3, hand[1] - 1, hand[0] + 3, hand[1] + 3], fill=outline)
            d.rectangle([hand[0] - 2, hand[1], hand[0] + 2, hand[1] + 2], fill=skin)
        sheet.alpha_composite(frame, (i * SYNTH_W, 0))
    sheet.save(PLAYING / ("synth_" + who + ".png"))


def main():
    build_synth("alex")
    build_synth("riley")
    print("built synth_alex.png synth_riley.png")
    for kind, (names, frames) in SHEETS.items():
        for name in names:
            cut(PLAYING / name, frames, RULES[kind])
            print("cut", name)


if __name__ == "__main__":
    main()
