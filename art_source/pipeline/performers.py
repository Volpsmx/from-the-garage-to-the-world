from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
PLAYING = ROOT / "art" / "playing"

SHEETS = {
    "drums": (["drums_alex.png", "drums_jamie.png"], 5),
    "synth": (["synth_alex.png", "synth_riley.png"], 7),
}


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


def main():
    for kind, (names, frames) in SHEETS.items():
        for name in names:
            cut(PLAYING / name, frames, RULES[kind])
            print("cut", name)


if __name__ == "__main__":
    main()
