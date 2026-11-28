"""Puts the raw screenshots into a phone frame for App Store Connect.

Run from the project root, after taking the raw pictures:

    flutter test tool/screenshots_test.dart --update-goldens
    flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
    python tool/make_store_shots.py

The finished pictures land in docs/app-store/screenshots/, at the exact sizes
App Store Connect accepts. Apple takes one iPhone set and one iPad set, and
rejects anything a pixel off.

The background is the game's own ash and ember, not a bright marketing panel:
a picture that clashes with the app looks like someone else made it.
"""

from __future__ import annotations

import pathlib
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW = ROOT / "tool" / "screenshots" / "raw"
OUT = ROOT / "docs" / "app-store" / "screenshots"

# Nunito 800 is the heaviest weight this project ships. assets/fonts has no
# 900, so do not ask for one here.
HEAD_FONT = str(ROOT / "assets" / "fonts" / "Nunito-800.ttf")
BODY_FONT = str(ROOT / "assets" / "fonts" / "Nunito-600.ttf")

# From lib/theme.dart.
NIGHT = (0x23, 0x1E, 0x1C)
DEEP = (0x2B, 0x25, 0x22)
GRAIN = (0x5C, 0x50, 0x49)
SMOKE = (0x9D, 0x90, 0x89)
TEXT = (0xED, 0xE4, 0xDC)
EMBER = (0xE8, 0x89, 0x2B)
EMBER_BRIGHT = (0xFF, 0xC0, 0x6B)
COAL = (0xB4, 0x44, 0x1A)

# iPhone sizes App Store Connect accepts. 1290x2796 is the 6.9-inch slot,
# 1206x2622 the 6.3-inch one.
PHONE_SIZES = [(1290, 2796), (1206, 2622)]
# The 13-inch iPad slot.
IPAD_SIZE = (2064, 2752)

# Which screens to show, in order. Five is what Apple shows without scrolling.
SHOTS = ["1-daily", "2-home", "3-map", "4-medals", "5-how-to"]
SOURCE = {
    "1-daily": "daily",
    "2-home": "home",
    "3-map": "map",
    "4-medals": "medals",
    "5-how-to": "how-to",
}

# Plain statements of what the screen does. No exclamation marks, no "best",
# no promises the game does not keep.
HEADLINES = {
    "vi": {
        "1-daily": "Con số là đốm gần nhất\ncách mấy bước",
        "2-home": "Ba cách chơi,\nkhông cần mạng",
        "3-map": "Mỗi ngày một đồng tro,\nsáng dần theo tháng",
        "4-medals": "Mười thành tích\ncho người kiên trì",
        "5-how-to": "Một câu là hiểu,\nchơi được ngay",
    },
    "en": {
        "1-daily": "The number is how far\nthe nearest ember is",
        "2-home": "Three ways to play,\nall offline",
        "3-map": "One field a day,\nthe month fills in",
        "4-medals": "Ten things\nto go after",
        "5-how-to": "One sentence\nand you can play",
    },
}


def background(w: int, h: int) -> Image.Image:
    """Night at the top easing to a warmer floor, with a little ember glow."""
    ys = np.linspace(0, 1, h, dtype=np.float32)[:, None, None]
    top = np.array(NIGHT, dtype=np.float32)
    bottom = np.array(DEEP, dtype=np.float32)
    field = top * (1 - ys) + bottom * ys
    field = np.repeat(field, w, axis=1)

    # A soft warm pool low down, as if the phone were lying on the ash.
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    d = np.sqrt(((xx - w / 2) / (w * 0.75)) ** 2 + ((yy - h * 0.82) / (h * 0.36)) ** 2)
    glow = np.clip(1 - d, 0, 1) ** 2
    field += np.array((40, 19, 4), dtype=np.float32) * glow[:, :, None]

    img = Image.fromarray(np.clip(field, 0, 255).astype(np.uint8), "RGB")

    # Ash specks, fixed seed so the picture never changes between runs.
    rng = np.random.default_rng(1127)
    speck = Image.new("L", (w, h), 0)
    sd = ImageDraw.Draw(speck)
    for _ in range(int(w * h / 26000)):
        x, y = rng.uniform(0, w), rng.uniform(h * 0.25, h)
        r = rng.uniform(w * 0.0008, w * 0.0022)
        sd.ellipse((x - r, y - r, x + r, y + r), fill=int(rng.uniform(70, 160)))
    return Image.composite(Image.new("RGB", (w, h), GRAIN), img, speck)


def fit_font(lines: list[str], max_w: int, start: int, path: str = HEAD_FONT):
    """The largest size at which every line fits the width."""
    size = start
    while size > 30:
        f = ImageFont.truetype(path, size)
        if all(f.getbbox(line)[2] - f.getbbox(line)[0] <= max_w for line in lines):
            return f
        size -= 2
    return ImageFont.truetype(path, size)


def with_status_bar(shot: Image.Image, *, ipad: bool = False) -> Image.Image:
    """Draws the 9:41 status bar into the strip the app leaves clear.

    The app is dark, so the status items are drawn in the light ash colour, as
    iOS does on a dark screen.
    """
    shot = shot.copy()
    d = ImageDraw.Draw(shot)
    ink = TEXT
    u = shot.width / (2064.0 if ipad else 1290.0)
    cy = (46 if ipad else 92) * u
    left = (150 if ipad else 150) * u

    d.text(
        (left, cy),
        "9:41",
        font=ImageFont.truetype(BODY_FONT, round((34 if ipad else 52) * u)),
        fill=ink,
        anchor="lm",
    )

    right = shot.width - 150 * u
    # Battery.
    bw, bh = 66 * u, 32 * u
    bx = right - bw
    d.rounded_rectangle(
        [bx, cy - bh / 2, bx + bw, cy + bh / 2], round(9 * u), outline=ink, width=max(round(4 * u), 2)
    )
    d.rounded_rectangle(
        [bx + 7 * u, cy - bh / 2 + 7 * u, bx + bw - 9 * u, cy + bh / 2 - 7 * u],
        round(5 * u),
        fill=ink,
    )
    d.rounded_rectangle([bx + bw + 4 * u, cy - 7 * u, bx + bw + 9 * u, cy + 7 * u], 2, fill=ink)
    # Wi-Fi.
    wx, wy = bx - 54 * u, cy + 14 * u
    for r in (32, 22, 12):
        d.arc([wx - r * u, wy - r * u, wx + r * u, wy + r * u], 215, 325, fill=ink, width=max(round(6 * u), 2))
    d.ellipse([wx - 5 * u, wy - 8 * u, wx + 5 * u, wy + 2 * u], fill=ink)
    # Signal bars.
    sx, base = wx - 116 * u, cy + 15 * u
    for i, hgt in enumerate((12, 20, 28, 36)):
        x = sx + i * 15 * u
        d.rounded_rectangle([x, base - hgt * u, x + 10 * u, base], 3, fill=ink)
    return shot


def compose_phone(screen: Image.Image, headline: str, w: int, h: int) -> Image.Image:
    k = w / 1290.0
    canvas = background(w, h)

    scr_w = round(840 * k)
    scr_h = round(screen.height * scr_w / screen.width)
    screen = screen.resize((scr_w, scr_h), Image.LANCZOS)
    bezel = round(26 * k)
    ph_w, ph_h = scr_w + 2 * bezel, scr_h + 2 * bezel
    ph_x = (w - ph_w) // 2
    ph_y = h - ph_h - round(120 * k)
    r_out, r_in = round(150 * k), round(126 * k)

    # Headline, centred in the band above the phone.
    lines = headline.split("\n")
    font = fit_font(lines, w - round(150 * k), round(96 * k))
    line_h = round(font.size * 1.2)
    block = line_h * len(lines)
    y = max((ph_y - block) // 2, round(60 * k))
    d = ImageDraw.Draw(canvas)
    for line in lines:
        d.text((w // 2, y), line, font=font, fill=TEXT, anchor="mt")
        y += line_h

    # Warm light under the phone, instead of a grey drop shadow.
    halo = Image.new("L", (w, h), 0)
    ImageDraw.Draw(halo).rounded_rectangle(
        [ph_x - round(24 * k), ph_y + round(30 * k), ph_x + ph_w + round(24 * k), ph_y + ph_h + round(46 * k)],
        r_out,
        fill=120,
    )
    halo = halo.filter(ImageFilter.GaussianBlur(44 * k))
    canvas = Image.composite(Image.new("RGB", (w, h), COAL), canvas, halo)
    d = ImageDraw.Draw(canvas)

    # Side buttons, metal edge, dark bezel.
    btn = (44, 38, 35)
    for top, bot in ((300, 380), (430, 560), (590, 720)):
        d.rounded_rectangle([ph_x - 9 * k, ph_y + top * k, ph_x + 4 * k, ph_y + bot * k], 5, fill=btn)
    d.rounded_rectangle([ph_x + ph_w - 4 * k, ph_y + 460 * k, ph_x + ph_w + 9 * k, ph_y + 640 * k], 5, fill=btn)
    d.rounded_rectangle(
        [ph_x - 3 * k, ph_y - 3 * k, ph_x + ph_w + 3 * k, ph_y + ph_h + 3 * k], r_out + 3, fill=(104, 94, 88)
    )
    d.rounded_rectangle([ph_x, ph_y, ph_x + ph_w, ph_y + ph_h], r_out, fill=(14, 12, 11))

    # The screen itself, corners rounded.
    mask = Image.new("L", screen.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, scr_w - 1, scr_h - 1], r_in, fill=255)
    canvas.paste(screen, (ph_x + bezel, ph_y + bezel), mask)
    d = ImageDraw.Draw(canvas)

    # Dynamic Island and home indicator.
    di_w, di_h = round(236 * k), round(70 * k)
    di_y = ph_y + bezel + round(22 * k)
    d.rounded_rectangle([w // 2 - di_w // 2, di_y, w // 2 + di_w // 2, di_y + di_h], di_h // 2, fill=(0, 0, 0))
    hi_w = round(290 * k)
    hy = ph_y + bezel + scr_h - round(24 * k)
    d.rounded_rectangle(
        [w // 2 - hi_w // 2, hy - round(9 * k), w // 2 + hi_w // 2, hy], 5, fill=(160, 150, 144)
    )
    return canvas.convert("RGB")


def compose_ipad(screen: Image.Image, headline: str) -> Image.Image:
    w, h = IPAD_SIZE
    k = w / 2064.0
    canvas = background(w, h)

    scr_w = round(1480 * k)
    scr_h = round(screen.height * scr_w / screen.width)
    screen = screen.resize((scr_w, scr_h), Image.LANCZOS)
    bezel = round(34 * k)
    ph_w, ph_h = scr_w + 2 * bezel, scr_h + 2 * bezel
    ph_x = (w - ph_w) // 2
    ph_y = h - ph_h - round(120 * k)
    r_out, r_in = round(60 * k), round(40 * k)

    lines = headline.split("\n")
    font = fit_font(lines, w - round(280 * k), round(112 * k))
    line_h = round(font.size * 1.2)
    y = max((ph_y - line_h * len(lines)) // 2, round(70 * k))
    d = ImageDraw.Draw(canvas)
    for line in lines:
        d.text((w // 2, y), line, font=font, fill=TEXT, anchor="mt")
        y += line_h

    halo = Image.new("L", (w, h), 0)
    ImageDraw.Draw(halo).rounded_rectangle(
        [ph_x - round(30 * k), ph_y + round(34 * k), ph_x + ph_w + round(30 * k), ph_y + ph_h + round(50 * k)],
        r_out,
        fill=110,
    )
    halo = halo.filter(ImageFilter.GaussianBlur(50 * k))
    canvas = Image.composite(Image.new("RGB", (w, h), COAL), canvas, halo)
    d = ImageDraw.Draw(canvas)

    d.rounded_rectangle(
        [ph_x - 4 * k, ph_y - 4 * k, ph_x + ph_w + 4 * k, ph_y + ph_h + 4 * k], r_out + 4, fill=(104, 94, 88)
    )
    d.rounded_rectangle([ph_x, ph_y, ph_x + ph_w, ph_y + ph_h], r_out, fill=(14, 12, 11))

    mask = Image.new("L", screen.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, scr_w - 1, scr_h - 1], r_in, fill=255)
    canvas.paste(screen, (ph_x + bezel, ph_y + bezel), mask)

    # Front camera, centred on the long edge the way the 13-inch iPad has it.
    d = ImageDraw.Draw(canvas)
    cam_r = round(7 * k)
    d.ellipse(
        [w // 2 - cam_r, ph_y + bezel // 2 - cam_r, w // 2 + cam_r, ph_y + bezel // 2 + cam_r],
        fill=(40, 36, 34),
    )
    return canvas.convert("RGB")


def verify(paths: list[pathlib.Path]) -> int:
    """Checks every finished picture, so a broken set cannot be uploaded."""
    problems = 0
    for p in paths:
        img = Image.open(p)
        px = np.asarray(img.convert("RGB"), dtype=np.float32)
        issues = []

        # Every picture's size is checked, iPhone ones included: App Store
        # Connect rejects a set that is a single pixel off, and the phone
        # sizes are the ones most likely to drift because they come from the
        # file name.
        if "ipad" in p.name:
            want = IPAD_SIZE
        else:
            # vi-1290x2796-1-daily.png -> (1290, 2796)
            dims = p.stem.split("-")[1]
            want = tuple(int(v) for v in dims.split("x"))
            if want not in PHONE_SIZES:
                issues.append(f"{dims} is not a size App Store Connect takes")
        if img.size != want:
            issues.append(f"size {img.size}, expected {want}")
        if img.mode != "RGB":
            issues.append(f"mode {img.mode}, App Store Connect wants RGB")
        if px.std() < 12:
            issues.append(f"looks flat (std {px.std():.1f})")
        # Warm, like the app.
        r, g, b = px[:, :, 0].mean(), px[:, :, 1].mean(), px[:, :, 2].mean()
        if not r > g > b:
            issues.append(f"colour cast wrong (r={r:.0f} g={g:.0f} b={b:.0f})")
        # The headline has to be readable against the background.
        if px.max() < 200:
            issues.append(f"nothing bright enough for text (max {px.max():.0f})")

        if issues:
            problems += 1
            print(f"FAIL {p.name}")
            for issue in issues:
                print(f"       {issue}")
    return problems


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    written: list[pathlib.Path] = []
    missing: list[str] = []

    for lang in ("vi", "en"):
        for name in SHOTS:
            src = RAW / f"{lang}-{SOURCE[name]}.png"
            if not src.is_file():
                missing.append(str(src.relative_to(ROOT)))
                continue
            shot = with_status_bar(Image.open(src).convert("RGB"))
            headline = HEADLINES[lang][name]
            for w, h in PHONE_SIZES:
                path = OUT / f"{lang}-{w}x{h}-{name}.png"
                compose_phone(shot, headline, w, h).save(path)
                written.append(path)

            ipad_src = RAW / f"ipad-{lang}-{SOURCE[name]}.png"
            if ipad_src.is_file():
                ipad_shot = with_status_bar(Image.open(ipad_src).convert("RGB"), ipad=True)
                path = OUT / f"{lang}-ipad-{name}.png"
                compose_ipad(ipad_shot, headline).save(path)
                written.append(path)
            else:
                missing.append(str(ipad_src.relative_to(ROOT)))

    for path in written:
        print(f"wrote {path.relative_to(ROOT)}")
    if missing:
        print("\nmissing raw pictures (run the screenshot tool first):")
        for m in sorted(set(missing)):
            print(f"  {m}")

    problems = verify(written)
    print(f"\n{len(written) - problems}/{len(written)} pictures pass")
    if missing and not written:
        return 1
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
