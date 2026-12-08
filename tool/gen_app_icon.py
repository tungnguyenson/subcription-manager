#!/usr/bin/env python3
"""Render a logo from design/logo into the iOS and Android launcher icons.

Run from the repo root:  python3 tool/gen_app_icon.py design/logo/subshield-b.svg

The SVG carries three groups by id, and this script shows or hides them to get
each layer the two platforms ask for:

  background  the tile behind everything
  glyph       the renewal ring, the shield and the S
  mono        a one-colour copy of the glyph, hidden by default

iOS takes one full square and masks it itself, so it gets background + glyph.
Android 8+ builds the icon from separate layers on a 108dp canvas of which only
the centre 72dp is ever visible, so the logo's 100-unit square is mapped onto
that 72dp window. The mono layer feeds Android 13 themed icons, which tint a
single alpha mask; the S has to be a real hole there, which is why the mono
group cuts it out with a mask instead of painting it in another colour.

Needs rsvg-convert (brew install librsvg) and Pillow. The 1024 iOS icon is
written without an alpha channel because App Store Connect rejects one that has
it, even when every pixel is opaque.
"""

import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

from PIL import Image

SVG_NS = "http://www.w3.org/2000/svg"
ET.register_namespace("", SVG_NS)

IOS_SET = Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")
ANDROID_RES = Path("android/app/src/main/res")

# Pixels per dp for each Android density bucket.
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
LEGACY_DP = 48
ADAPTIVE_DP = 108
VISIBLE_DP = 72

ADAPTIVE_XML = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
"""


def layer(source: Path, show: set[str], adaptive: bool) -> str:
    """The SVG text with only the groups in `show` visible.

    `adaptive` widens the viewBox so the 100-unit logo fills the 72dp window
    of a 108dp Android layer instead of the whole canvas.
    """
    root = ET.parse(source).getroot()
    for group in root.iter(f"{{{SVG_NS}}}g"):
        name = group.get("id")
        if name in {"background", "glyph", "mono"}:
            if name in show:
                group.attrib.pop("display", None)
            else:
                group.set("display", "none")
    if adaptive:
        side = 100 * ADAPTIVE_DP / VISIBLE_DP
        margin = (side - 100) / 2
        root.set("viewBox", f"{-margin:.3f} {-margin:.3f} {side:.3f} {side:.3f}")
    return ET.tostring(root, encoding="unicode")


def render(svg_text: str, size: int, out: Path) -> None:
    with tempfile.NamedTemporaryFile("w", suffix=".svg", delete=False) as tmp:
        tmp.write(svg_text)
    try:
        subprocess.run(
            ["rsvg-convert", "-w", str(size), "-h", str(size), "-o", str(out), tmp.name],
            check=True,
        )
    finally:
        Path(tmp.name).unlink()


def ios(source: Path) -> None:
    full = IOS_SET / "Icon-App-1024x1024@1x.png"
    render(layer(source, {"background", "glyph"}, adaptive=False), 1024, full)
    master = Image.open(full).convert("RGB")
    master.save(full)
    for png in IOS_SET.glob("Icon-App-*.png"):
        if png == full:
            continue
        # Icon-App-83.5x83.5@2x.png -> 83.5 * 2
        points, scale = png.stem.removeprefix("Icon-App-").split("@")
        pixels = round(float(points.split("x")[0]) * int(scale.rstrip("x")))
        master.resize((pixels, pixels), Image.LANCZOS).save(png)


def android(source: Path) -> None:
    full = layer(source, {"background", "glyph"}, adaptive=False)
    layers = {
        "ic_launcher_background": layer(source, {"background"}, adaptive=True),
        "ic_launcher_foreground": layer(source, {"glyph"}, adaptive=True),
        "ic_launcher_monochrome": layer(source, {"mono"}, adaptive=True),
    }
    for bucket, scale in DENSITIES.items():
        folder = ANDROID_RES / f"mipmap-{bucket}"
        folder.mkdir(exist_ok=True)
        render(full, round(LEGACY_DP * scale), folder / "ic_launcher.png")
        for name, svg_text in layers.items():
            render(svg_text, round(ADAPTIVE_DP * scale), folder / f"{name}.png")
    anydpi = ANDROID_RES / "mipmap-anydpi-v26"
    anydpi.mkdir(exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(ADAPTIVE_XML)


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit("usage: python3 tool/gen_app_icon.py design/logo/<logo>.svg")
    if shutil.which("rsvg-convert") is None:
        sys.exit("rsvg-convert not found: brew install librsvg")
    source = Path(sys.argv[1])
    ios(source)
    android(source)
    print(f"icons written from {source}")


if __name__ == "__main__":
    main()
