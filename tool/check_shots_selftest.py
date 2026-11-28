"""Proves tool/check_shots.py still catches the things it claims to catch.

A checker that passes everything is worse than no checker, and the thresholds
in check_shots.py were loosened once to stop it failing good pictures. This
script takes a real screenshot, breaks it on purpose in each of the ways the
checker is supposed to notice, and fails if any breakage slips through.

    python tool/check_shots_selftest.py

Run it whenever a threshold in check_shots.py changes.
"""

import pathlib
import sys
import tempfile

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import check_shots  # noqa: E402

RAW = pathlib.Path(__file__).parent / "screenshots" / "raw"
SIZE = (1290, 2796)


def tinted(base: np.ndarray, rgb: tuple[int, int, int], area: float) -> np.ndarray:
    """Paints a block of a colour over the top-left of the picture."""
    out = base.copy()
    rows = int(out.shape[0] * area)
    out[:rows, :] = rgb
    return out


def main() -> int:
    good = sorted(RAW.glob("vi-*.png"))
    if not good:
        print("no pictures to work from; run the screenshot tool first")
        return 1

    base = np.asarray(Image.open(good[0]).convert("RGB"))
    cases: list[tuple[str, np.ndarray, str]] = [
        # The rule that matters most: a purple screen must never pass.
        ("purple wash", tinted(base, (0x8B, 0x5C, 0xF6), 0.25), "purple"),
        ("magenta accent", tinted(base, (0xD9, 0x3C, 0xB8), 0.04), "purple"),
        ("teal accent", tinted(base, (0x14, 0xB8, 0xA6), 0.10), "blue"),
        ("green accent", tinted(base, (0x4A, 0xDE, 0x80), 0.10), "green"),
        # A screen that failed to draw.
        ("blank screen", np.full((*SIZE[::-1], 3), 0x2B, dtype=np.uint8), "blank"),
        # Flutter's overflow warning stripes.
        ("overflow stripes", tinted(base, (0xFF, 0xFF, 0x00), 0.02), "overflow"),
        # Text the player cannot read.
        (
            "no light text",
            (base.astype(np.float32) * 0.22).astype(np.uint8),
            "contrast",
        ),
        # Wrong size for App Store Connect.
        (
            "wrong size",
            np.asarray(
                Image.fromarray(base).resize((1170, 2532)),
                dtype=np.uint8,
            ),
            "size",
        ),
    ]

    failures = 0
    with tempfile.TemporaryDirectory() as tmp:
        for name, pixels, expect in cases:
            path = pathlib.Path(tmp) / "vi-broken.png"
            Image.fromarray(pixels).save(path)
            problems = check_shots.check(path)
            hit = any(expect in p for p in problems)
            if hit:
                print(f"ok   caught {name:<18} -> {problems[0]}")
            else:
                failures += 1
                print(f"FAIL missed {name:<18} (problems: {problems or 'none'})")

        # And the control: an untouched picture must still pass.
        for p in good:
            problems = check_shots.check(p)
            if problems:
                failures += 1
                print(f"FAIL good picture rejected: {p.name} -> {problems}")
        print(f"ok   {len(good)} real pictures still pass")

        # Two different languages of one screen must not be called duplicates.
        a = np.asarray(Image.open(RAW / "vi-settings.png").convert("L").resize((128, 277)), dtype=np.int16)
        b = np.asarray(Image.open(RAW / "en-settings.png").convert("L").resize((128, 277)), dtype=np.int16)
        same = float((np.abs(a - b) <= 6).mean())
        if same > 0.999:
            failures += 1
            print(f"FAIL vi/en settings treated as the same picture ({same:.3%})")
        else:
            print(f"ok   vi/en settings told apart ({same:.2%} identical)")

    print(f"\n{'FAILED' if failures else 'passed'}: {failures} problem(s)")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
