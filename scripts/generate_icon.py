#!/usr/bin/env python3
"""Generate the Panenka app icon asset. Requires Pillow for development only."""

from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "PanenkaTimer" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon.png"
SIZE = 1024
SCALE = 3


def p(value: float) -> int:
    return round(value * SCALE)


def polygon(draw: ImageDraw.ImageDraw, points: list[tuple[float, float]], fill: tuple[int, ...], outline=None, width=1) -> None:
    draw.polygon([(p(x), p(y)) for x, y in points], fill=fill)
    if outline:
        draw.line([(p(x), p(y)) for x, y in points + [points[0]]], fill=outline, width=p(width), joint="curve")


def build_icon() -> Image.Image:
    canvas = Image.new("RGB", (SIZE * SCALE, SIZE * SCALE))
    pixels = canvas.load()
    top = (37, 19, 17)
    bottom = (13, 14, 14)
    for y in range(SIZE * SCALE):
        t = y / (SIZE * SCALE - 1)
        color = tuple(round(top[i] * (1 - t) + bottom[i] * t) for i in range(3))
        ImageDraw.Draw(canvas).line((0, y, SIZE * SCALE, y), fill=color)

    glow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    glow_draw.ellipse((p(155), p(95), p(870), p(790)), fill=(237, 82, 50, 75))
    glow = glow.filter(ImageFilter.GaussianBlur(p(145)))
    canvas = Image.alpha_composite(canvas.convert("RGBA"), glow)
    draw = ImageDraw.Draw(canvas)

    # A quiet, warm progress arc behind the skillet.
    draw.arc((p(142), p(165), p(882), p(905)), start=205, end=335, fill=(255, 139, 66, 190), width=p(8))
    draw.ellipse((p(800), p(317), p(825), p(342)), fill=(255, 185, 112, 255))

    # Handle, then the pan bowl and its rolled copper rim.
    handle = Image.new("RGBA", (p(370), p(150)), (0, 0, 0, 0))
    handle_draw = ImageDraw.Draw(handle)
    handle_draw.rounded_rectangle((p(12), p(35), p(354), p(116)), radius=p(40), fill=(31, 31, 32, 255), outline=(104, 66, 51, 255), width=p(5))
    handle_draw.rounded_rectangle((p(228), p(54), p(327), p(97)), radius=p(20), fill=(45, 43, 42, 255))
    rotated = handle.rotate(18, resample=Image.Resampling.BICUBIC, expand=True)
    canvas.alpha_composite(rotated, (p(628), p(500)))
    draw = ImageDraw.Draw(canvas)

    draw.ellipse((p(86), p(350), p(870), p(902)), fill=(97, 49, 37, 255))
    draw.ellipse((p(101), p(356), p(856), p(883)), fill=(205, 119, 68, 255))
    draw.ellipse((p(119), p(375), p(839), p(865)), fill=(45, 39, 36, 255))
    draw.ellipse((p(133), p(386), p(825), p(848)), outline=(255, 205, 145, 90), width=p(3))

    # Soft reflected heat in the pan.
    pan_glow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    pan_draw = ImageDraw.Draw(pan_glow)
    pan_draw.ellipse((p(232), p(478), p(733), p(792)), fill=(197, 77, 42, 52))
    pan_glow = pan_glow.filter(ImageFilter.GaussianBlur(p(70)))
    canvas = Image.alpha_composite(canvas, pan_glow)
    draw = ImageDraw.Draw(canvas)

    # Steam curls above the pan.
    for offset, color in [(0, (255, 197, 133, 195)), (82, (255, 139, 82, 165)), (164, (255, 197, 133, 130))]:
        draw.arc((p(252 + offset), p(188), p(374 + offset), p(385)), start=210, end=30, fill=color, width=p(10))

    # A whole, lightly tapered tenderloin with caramelized edges.
    silhouette = [
        (238, 634), (258, 589), (303, 551), (372, 520), (456, 491), (548, 470),
        (637, 454), (707, 451), (754, 464), (781, 485), (782, 508), (759, 531),
        (704, 548), (630, 566), (551, 587), (466, 610), (390, 630), (320, 642), (270, 640)
    ]
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_points = [(x + 5, y + 18) for x, y in silhouette]
    polygon(shadow_draw, shadow_points, (0, 0, 0, 160))
    shadow = shadow.filter(ImageFilter.GaussianBlur(p(14)))
    canvas = Image.alpha_composite(canvas, shadow)
    draw = ImageDraw.Draw(canvas)
    polygon(draw, silhouette, (117, 47, 38, 255), outline=(231, 137, 82, 255), width=3)

    inner = [
        (258, 615), (280, 584), (325, 557), (391, 530), (470, 506), (553, 488),
        (641, 472), (704, 469), (744, 478), (758, 491), (748, 504), (704, 519),
        (635, 538), (557, 558), (476, 580), (398, 600), (328, 617), (282, 622)
    ]
    polygon(draw, inner, (208, 112, 77, 255))
    polygon(draw, [(289, 585), (328, 559), (393, 536), (467, 516), (542, 499), (612, 487), (674, 480), (716, 483), (737, 490), (708, 498), (643, 511), (566, 531), (490, 550), (413, 572), (349, 590), (305, 600)], (230, 150, 104, 210))

    # Fine sear marks and a small buttery highlight.
    for x, y, length in [(353, 557, 37), (443, 530, 45), (537, 509, 43), (632, 489, 38), (700, 486, 23)]:
        draw.line((p(x), p(y), p(x + length), p(y - 17)), fill=(101, 42, 34, 225), width=p(9))
        draw.line((p(x + 2), p(y - 3), p(x + length), p(y - 19)), fill=(255, 176, 115, 145), width=p(2))
    draw.ellipse((p(320), p(572), p(333), p(585)), fill=(255, 196, 123, 245))

    # A few restrained salt and herb flecks give the pan some life.
    for x, y, radius, color in [
        (211, 601, 4, (255, 180, 95, 220)), (724, 697, 5, (181, 190, 132, 220)),
        (292, 737, 4, (245, 163, 91, 220)), (770, 610, 3, (239, 189, 126, 200)),
        (375, 705, 3, (173, 190, 134, 220)), (661, 738, 3, (249, 159, 97, 220))
    ]:
        draw.ellipse((p(x - radius), p(y - radius), p(x + radius), p(y + radius)), fill=color)

    return canvas.convert("RGB").resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="verify the committed icon dimensions and color mode")
    args = parser.parse_args()

    if args.check:
        with Image.open(OUTPUT) as icon:
            if icon.size != (SIZE, SIZE) or icon.mode not in {"RGB", "RGBA"}:
                raise SystemExit(f"Invalid app icon: {icon.size}, {icon.mode}")
        print(f"Verified {OUTPUT.relative_to(ROOT)}: 1024 × 1024, opaque RGB")
        return

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    build_icon().save(OUTPUT, format="PNG", optimize=True)
    print(f"Generated {OUTPUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
