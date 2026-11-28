"""Checks the screenshots in tool/screenshots/raw against the art direction.

Run it after `flutter test tool/screenshots_test.dart --update-goldens`:

    python tool/check_shots.py

It measures what the rules in CLAUDE.md actually forbid or require, so a
breach is caught without anyone having to eyeball 18 pictures:

  * no purple or magenta anywhere (the rule that kills "AI-made" looks)
  * every screen stays inside the ash/ember palette
  * nothing is a blank or near-blank screen
  * no two screens are the same picture (a screen that failed to build)
  * no Flutter overflow stripes (black-and-yellow hazard bands)
  * enough contrast between the darkest and lightest areas to read text

Exits non-zero if any check fails, so it can be wired into a check script.
"""

import colorsys
import pathlib
import sys

import numpy as np
from PIL import Image

RAW = pathlib.Path(__file__).parent / "screenshots" / "raw"

# The palette from lib/theme.dart. Anything far from all of these is a colour
# that was never chosen on purpose.
PALETTE = [
    (0x23, 0x1E, 0x1C),  # night
    (0x2B, 0x25, 0x22),  # deep
    (0x4A, 0x40, 0x3A),  # cell
    (0x34, 0x2D, 0x29),  # cellOpen
    (0x5C, 0x50, 0x49),  # grain
    (0x9D, 0x90, 0x89),  # smoke
    (0xED, 0xE4, 0xDC),  # text
    (0xE8, 0x89, 0x2B),  # ember
    (0xFF, 0xC0, 0x6B),  # emberBright
    (0xB4, 0x44, 0x1A),  # coal
    (0xD9, 0x9A, 0x8A),  # dawn
    (0x33, 0x2A, 0x26),  # gradient floor
    (0x2A, 0x23, 0x20),  # far bank
    (0xFF, 0xF0, 0xD2),  # ember core highlight
    (0x00, 0x00, 0x00),  # antialiasing against black
    (0xFF, 0xFF, 0xFF),  # antialiasing against white
]

# Flutter draws overflow as a black and yellow striped band.
OVERFLOW_YELLOW = (0xFF, 0xFF, 0x00)


def hue_fractions(rgb: np.ndarray) -> dict[str, float]:
    """Fraction of coloured pixels falling in each named hue band."""
    flat = rgb.reshape(-1, 3).astype(np.float32) / 255.0
    mx = flat.max(axis=1)
    mn = flat.min(axis=1)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    # Only pixels with real colour in them have a meaningful hue.
    coloured = (sat > 0.18) & (mx > 0.12)
    if coloured.sum() == 0:
        return {"purple": 0.0, "green": 0.0, "blue": 0.0, "warm": 0.0}

    sub = flat[coloured]
    hues = np.array(
        [colorsys.rgb_to_hsv(*px)[0] * 360 for px in sub[:: max(1, len(sub) // 20000)]]
    )
    n = len(hues)
    # The bands cover the whole colour wheel with no gaps. An earlier version
    # left 160 to 190 degrees unclaimed, so a teal accent belonged to no band
    # and was only caught by the broader warmth check.
    return {
        # Violet through magenta. This is the band the art direction bans.
        "purple": float(((hues >= 255) & (hues < 335)).sum() / n),
        "green": float(((hues >= 65) & (hues < 170)).sum() / n),
        # Cyan and teal count as blue: nearer the cold side than to green.
        "blue": float(((hues >= 170) & (hues < 255)).sum() / n),
        # Ash, ember, coal and dawn all live here.
        "warm": float(((hues < 65) | (hues >= 335)).sum() / n),
    }


def off_palette(rgb: np.ndarray) -> float:
    """Fraction of pixels more than 42 units from every palette colour."""
    # float32, not int16: a squared channel difference reaches 65025, which
    # overflows int16 and turns the distances into NaN. NaN compares false, so
    # the check would silently pass everything.
    sample = rgb.reshape(-1, 3)[::97].astype(np.float32)
    pal = np.array(PALETTE, dtype=np.float32)
    # Distance from each sampled pixel to each palette entry.
    d = np.sqrt(((sample[:, None, :] - pal[None, :, :]) ** 2).sum(axis=2))
    assert not np.isnan(d).any(), "distance overflowed"
    return float((d.min(axis=1) > 42).sum() / len(sample))


def check(path: pathlib.Path) -> list[str]:
    img = Image.open(path).convert("RGB")
    rgb = np.asarray(img)
    problems = []

    # 1. Size must match what App Store Connect accepts.
    want = (2064, 2752) if path.name.startswith("ipad-") else (1290, 2796)
    if img.size != want:
        problems.append(f"size {img.size}, expected {want}")

    # 2. No purple, and no stray green or blue either.
    h = hue_fractions(rgb)
    if h["purple"] > 0.005:
        problems.append(f"purple pixels {h['purple']:.1%}")
    if h["green"] > 0.02:
        problems.append(f"green pixels {h['green']:.1%}")
    if h["blue"] > 0.02:
        problems.append(f"blue pixels {h['blue']:.1%}")
    if h["warm"] < 0.90:
        problems.append(f"only {h['warm']:.1%} of colour is warm")

    # 3. Inside the palette.
    off = off_palette(rgb)
    if off > 0.06:
        problems.append(f"{off:.1%} of pixels off-palette")

    # 4. Not a blank screen: a flat picture has almost no variation.
    if float(rgb.std()) < 12:
        problems.append(f"looks blank (std {rgb.std():.1f})")

    # 5. No overflow stripes.
    near_yellow = (
        np.abs(rgb.astype(np.int16) - np.array(OVERFLOW_YELLOW, dtype=np.int16))
        .sum(axis=2)
        < 90
    )
    if near_yellow.mean() > 0.0004:
        problems.append(f"overflow stripes {near_yellow.mean():.2%}")

    # 6. Readable: there must be both dark ground and light text.
    #
    # Measured at the 99.9th percentile, not the 99th. A quiet screen like
    # Practice is four rows of text on a wide dark field, so bright pixels are
    # well under 1% of it and the 99th percentile is still ash. That says
    # nothing about whether the text can be read.
    grey = rgb.mean(axis=2)
    bright = float((grey > 150).mean())
    if np.percentile(grey, 99.9) - np.percentile(grey, 5) < 90:
        problems.append("not enough contrast for text")
    if bright < 0.001:
        problems.append(f"almost nothing light on screen ({bright:.3%})")

    return problems


def main() -> int:
    shots = sorted(RAW.glob("*.png"))
    if not shots:
        print(f"no pictures in {RAW}")
        return 1

    failed = 0
    # Downscaled copies, for finding a screen that did not build and so came
    # out as a copy of another one.
    seen: list[tuple[str, np.ndarray]] = []
    for p in shots:
        problems = check(p)

        # 7. Two screens being the same picture means one did not build.
        #
        # Compared pixel by pixel on a 128-wide copy, not by a coarse
        # fingerprint: the Vietnamese and English versions of a screen differ
        # only in the words, which is about 2% of the pixels, and a 16×16
        # thumbnail flattens that away and calls them identical.
        small = np.asarray(
            Image.open(p).convert("L").resize((128, 277)), dtype=np.int16
        )
        for name, other in seen:
            same = float((np.abs(small - other) <= 6).mean())
            if same > 0.999:
                problems.append(f"same picture as {name} ({same:.2%} identical)")
        seen.append((p.name, small))

        if problems:
            failed += 1
            print(f"FAIL {p.name}")
            for problem in problems:
                print(f"       {problem}")
        else:
            print(f"ok   {p.name}")

    print(f"\n{len(shots) - failed}/{len(shots)} pictures pass")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
