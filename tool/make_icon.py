"""Draws the app icon and the launch picture: one ember alight in the ash.

Run from the project root with the bundled Python:

    python tool/make_icon.py

Then rebuild the platform icons:

    dart run flutter_launcher_icons

Writing the pictures as code keeps them in the repository and keeps the colours
in one place, instead of carrying binaries nobody can edit. The launch images
go straight into the ios folder, because flutter_launcher_icons does not make
those.

The picture is the game itself: a 5×5 field of ash with an ember at the middle,
and the light falling off by king-move distance, which is exactly the number
the game shows. Centre is the ember, the eight cells around it are warm, the
ring beyond that is cold. Nothing here is outside the palette in
lib/theme.dart: no purple, no flames, no faces.
"""

from __future__ import annotations

import pathlib

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "icon"

SIZE = 1024
# Everything is drawn this many times too big, then shrunk, for smooth edges.
SUPER = 2

# From lib/theme.dart. Keep these in step with it.
NIGHT = (0x23, 0x1E, 0x1C)
DEEP = (0x2B, 0x25, 0x22)
CELL = (0x4A, 0x40, 0x3A)
CELL_OPEN = (0x34, 0x2D, 0x29)
GRAIN = (0x5C, 0x50, 0x49)
EMBER = (0xE8, 0x89, 0x2B)
EMBER_BRIGHT = (0xFF, 0xC0, 0x6B)
EMBER_CORE = (0xFF, 0xF0, 0xD2)
COAL = (0xB4, 0x44, 0x1A)

BOARD = 5  # cells across


def _blank(n: int) -> np.ndarray:
    return np.zeros((n, n, 3), dtype=np.float32)


def _mask(n: int) -> Image.Image:
    return Image.new("L", (n, n), 0)


def _over(base: np.ndarray, colour, mask: np.ndarray, alpha: float = 1.0) -> None:
    """Paints a colour over the base wherever the mask says, in place."""
    a = (mask * alpha)[:, :, None]
    base *= 1 - a
    base += np.array(colour, dtype=np.float32) * a


def _radial(n: int, cx: float, cy: float, radius: float) -> np.ndarray:
    """A 1-at-the-centre, 0-at-the-edge field, for glows."""
    ys, xs = np.mgrid[0:n, 0:n].astype(np.float32)
    d = np.sqrt((xs - cx) ** 2 + (ys - cy) ** 2) / max(radius, 1e-6)
    return np.clip(1 - d, 0, 1)


def _rounded(n: int, box, radius: float, blur: float = 0.0) -> np.ndarray:
    """A rounded-rectangle mask as a 0..1 array."""
    im = _mask(n)
    ImageDraw.Draw(im).rounded_rectangle(box, radius=radius, fill=255)
    if blur:
        im = im.filter(ImageFilter.GaussianBlur(blur))
    return np.asarray(im, dtype=np.float32) / 255.0


def draw(n: int, *, background: bool, scale: float) -> Image.Image:
    """Draws the picture at n pixels square.

    scale is how much of the square the field fills; the icon uses a little
    over 1 so the field bleeds past the rounded corners iOS cuts, while the
    adaptive-icon foreground uses much less so Android's mask cannot clip it.
    """
    rgb = _blank(n)
    opacity = np.zeros((n, n), dtype=np.float32)
    mid = n / 2

    if background:
        # Night overhead, warmer towards the floor, and warmer still right
        # behind the ember, so the glow looks like it is lighting the scene.
        ys = np.linspace(0, 1, n, dtype=np.float32)[:, None]
        rgb[:] = np.array(NIGHT, dtype=np.float32) * (1 - ys) + np.array(
            DEEP, dtype=np.float32
        ) * ys
        warm = _radial(n, mid, mid, n * 0.62) ** 2
        rgb += np.array((34, 16, 4), dtype=np.float32) * warm[:, :, None]
        opacity[:] = 1.0

    # The field. Cell size and gap are worked out so BOARD cells plus the gaps
    # between them exactly fill the scaled square.
    span = n * scale
    pitch = span / BOARD
    gap = pitch * 0.11
    side = pitch - gap
    left = mid - span / 2
    centre = (BOARD - 1) / 2

    for row in range(BOARD):
        for col in range(BOARD):
            # King-move distance, the number the game shows.
            steps = max(abs(row - centre), abs(col - centre))
            x0 = left + col * pitch + gap / 2
            y0 = left + row * pitch + gap / 2
            box = (x0, y0, x0 + side, y0 + side)
            cell = _rounded(n, box, radius=side * 0.2)

            if steps == 0:
                _over(rgb, CELL_OPEN, cell)
            else:
                # Ash, lit by how near the ember is: near reads warm and
                # solid, far reads cold and flat.
                t = (steps - 1) / max(centre - 1, 1)
                tone = tuple(
                    CELL[i] * (1 - t) + DEEP[i] * t + (1 - t) * 26 for i in range(3)
                )
                _over(rgb, tone, cell)
                # A thin lip of light along the top edge of each cell.
                lip = _rounded(
                    n, (x0, y0, x0 + side, y0 + side * 0.16), radius=side * 0.2
                )
                _over(rgb, GRAIN, lip, 0.30 * (1 - t) + 0.10)

            opacity = np.maximum(opacity, cell)

    # The ember: light spilling well past its own cell, then the coal itself.
    spill = _radial(n, mid, mid, pitch * 2.05) ** 1.7
    rgb += np.array(EMBER, dtype=np.float32) * (spill * 0.52)[:, :, None]

    core_r = side * 0.34
    halo = _radial(n, mid, mid, core_r * 2.4) ** 2
    _over(rgb, EMBER_BRIGHT, halo, 0.55)

    # The coal, drawn as rings so it has a hot middle and a deeper edge.
    for radius, colour, strength in (
        (core_r * 1.00, COAL, 1.0),
        (core_r * 0.82, EMBER, 1.0),
        (core_r * 0.55, EMBER_BRIGHT, 1.0),
        (core_r * 0.26, EMBER_CORE, 1.0),
    ):
        disc = _rounded(
            n,
            (mid - radius, mid - radius, mid + radius, mid + radius),
            radius=radius,
            blur=max(n * 0.004, 1),
        )
        _over(rgb, colour, disc, strength)
        opacity = np.maximum(opacity, disc)

    # Ash grain, from a fixed seed so the icon never changes between runs.
    #
    # All the specks of one colour go into a single mask and are composited
    # once. Compositing each speck on its own meant a full-canvas blend per
    # speck: at 2048 pixels square that is some 1,800 passes over a 50 MB
    # array, which took longer than ten minutes.
    rng = np.random.default_rng(20261127)
    cold = _mask(n)
    hot = _mask(n)
    cold_draw, hot_draw = ImageDraw.Draw(cold), ImageDraw.Draw(hot)
    for _ in range(int(n * 0.9)):
        x = rng.uniform(left, left + span)
        y = rng.uniform(left, left + span)
        r = rng.uniform(n * 0.0015, n * 0.0045)
        # Specks near the ember catch its light; far ones stay dull.
        lit = float(np.clip(1 - np.hypot(x - mid, y - mid) / (pitch * 2), 0, 1))
        shade = int(255 * (0.35 + 0.65 * lit))
        target = hot_draw if rng.random() < 0.5 else cold_draw
        target.ellipse((x - r, y - r, x + r, y + r), fill=shade)
    _over(rgb, GRAIN, np.asarray(cold, dtype=np.float32) / 255.0, 0.22)
    _over(rgb, EMBER_BRIGHT, np.asarray(hot, dtype=np.float32) / 255.0, 0.22)

    out = np.clip(rgb, 0, 255).astype(np.uint8)
    im = Image.fromarray(out, mode="RGB")
    if background:
        return im
    alpha = Image.fromarray(
        (np.clip(opacity, 0, 1) * 255).astype(np.uint8), mode="L"
    )
    return Image.merge("RGBA", (*im.split(), alpha))


def render(size: int, *, background: bool, scale: float) -> Image.Image:
    big = draw(size * SUPER, background=background, scale=scale)
    return big.resize((size, size), Image.LANCZOS)


def write_launch_images() -> list[pathlib.Path]:
    """The launch picture, at the sizes iOS asks for.

    The launch screen shows it on a plain dark background, so the app opens on
    something of its own instead of blank white.
    """
    written = []
    ios = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
    if not ios.is_dir():
        print(f"skipped launch images: {ios} is not there")
        return written
    for scale, name in (
        (1, "LaunchImage.png"),
        (2, "LaunchImage@2x.png"),
        (3, "LaunchImage@3x.png"),
    ):
        path = ios / name
        render(120 * scale, background=False, scale=0.86).save(path)
        written.append(path)
    return written


def verify() -> None:
    """Checks the written files, so a broken icon cannot pass unnoticed."""
    icon = Image.open(OUT / "icon.png")
    assert icon.size == (SIZE, SIZE), f"icon is {icon.size}"
    # iOS rejects an icon with see-through corners, which come out black.
    assert icon.mode == "RGB", f"icon must have no alpha, got {icon.mode}"

    fg = Image.open(OUT / "icon_foreground.png")
    assert fg.mode == "RGBA", "the adaptive foreground needs transparency"
    a = np.asarray(fg.split()[-1], dtype=np.float32) / 255
    assert 0.2 < a.mean() < 0.85, f"foreground covers {a.mean():.0%} of the square"

    px = np.asarray(icon, dtype=np.float32)
    # Not a flat square, and the ember really is the brightest thing on it.
    assert px.std() > 18, f"icon looks flat (std {px.std():.1f})"
    grey = px.mean(axis=2)
    assert grey.max() > 200, f"nothing bright in the icon (max {grey.max():.0f})"

    # The whole picture is warm: no blue or purple cast anywhere.
    r, g, b = px[:, :, 0].mean(), px[:, :, 1].mean(), px[:, :, 2].mean()
    assert r > g > b, f"colour cast is wrong (r={r:.0f} g={g:.0f} b={b:.0f})"
    blueish = (px[:, :, 2] > px[:, :, 0] + 6).mean()
    assert blueish < 0.01, f"{blueish:.1%} of pixels are cold"

    # The ember is in the middle, where it belongs.
    h = grey.shape[0]
    q = h // 4
    assert grey[q : 3 * q, q : 3 * q].mean() > grey.mean(), "middle is not lit"

    print(
        f"checked: {SIZE}x{SIZE} RGB icon, "
        f"brightest {grey.max():.0f}, mean r/g/b {r:.0f}/{g:.0f}/{b:.0f}, "
        f"foreground covers {a.mean():.0%}"
    )


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    # The main icon: a full square with no see-through corners, and the field
    # running a little past the edge so the rounding iOS applies cuts ash, not
    # empty space.
    render(SIZE, background=True, scale=1.06).save(OUT / "icon.png")
    # Android's adaptive icon: the field alone, well inside the safe area,
    # because the launcher can mask it to a circle.
    render(SIZE, background=False, scale=0.62).save(OUT / "icon_foreground.png")
    print(f"wrote {OUT / 'icon.png'}")
    print(f"wrote {OUT / 'icon_foreground.png'}")
    for path in write_launch_images():
        print(f"wrote {path}")
    verify()


if __name__ == "__main__":
    main()
