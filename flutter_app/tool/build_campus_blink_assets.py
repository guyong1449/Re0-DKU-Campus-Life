"""Prepare whole, lossless portrait frames. Run from flutter_app with Pillow installed.
Nothing here runs inside Flutter. All crop coordinates are audited source pixels.
"""
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets/ui/wataokiba"
CONFIG = json.loads((ROOT / "tool/campus_blink_crops.json").read_text())
LETTERS = "abcdefgh"


def load(path):
    with Image.open(path) as image:
        return image.convert("RGBA")


def compose(base, donor, bounds):
    result = base.copy()
    for rect in bounds:
        left, top, right, bottom = rect
        assert 0 <= left < right <= base.width and 0 <= top < bottom <= base.height, rect
        patch = donor.crop(rect)
        w, h = patch.size
        feather = max(2, round(min(w, h) * .11))
        opacity = Image.new("L", (w, h))
        opacity.putdata([
            min(255, round(255 * min(x, w - 1 - x, y, h - 1 - y) / feather))
            for y in range(h) for x in range(w)
        ])
        opacity = ImageChops.multiply(opacity, patch.getchannel("A"))
        result.paste(patch, rect, opacity)
    # Keep the original silhouette, including semi-transparent outer pixels.
    result.putalpha(base.getchannel("A"))
    return result


def render(spec):
    name, variant, framing, data = spec
    closed = variant in data["closed"]
    target = data["open"] if closed else data["closed_for"].get(variant, data["closed"][0])
    marker = "open" if closed else "blink"
    folder = ASSETS if framing == "head" else ASSETS / framing
    base_path = folder / f"{name}-{variant}.png"
    if not base_path.is_file():
        return None
    output = folder / f"{name}-{marker}-{variant}.webp"
    if framing == "full" and variant in data.get("silhouette", ""):
        if output.exists():
            assert output.resolve().is_relative_to((ASSETS / "full").resolve())
            output.unlink()
        return None
    base = load(base_path)
    bounds = data[framing]
    if framing == "full":
        scale, dx, dy = bounds
        donor = load(ASSETS / f"{name}-{target}.png")
        donor = donor.resize((round(donor.width * scale), round(donor.height * scale)),
                             Image.Resampling.LANCZOS)
        registered = Image.new("RGBA", base.size)
        registered.paste(donor, (round(dx), round(dy)))
        donor = registered
        bounds = [
            (round(l * scale + dx), round(t * scale + dy),
             round(r * scale + dx), round(b * scale + dy))
            for l, t, r, b in data["head"]
        ]
    else:
        donor = load(folder / f"{name}-{target}.png")
        assert donor.size == base.size, base_path
    result = compose(base, donor, bounds)
    result.save(output, format="WEBP", lossless=True, exact=True, method=2)
    # No eyes outside the crop are touched; the artwork's alpha always matches.
    assert ImageChops.difference(result.getchannel("A"), base.getchannel("A")).getbbox() is None
    assert ImageChops.difference(result.convert("RGB"), base.convert("RGB")).getbbox(), output
    return (name, variant, framing, marker, base_path, output)


def make_review(outputs, review_dir):
    review_dir.mkdir(exist_ok=True, parents=True)
    for framing in ("head", "result", "full"):
        rows = [r for r in outputs if r[2] == framing]
        for group in range(0, len(rows), 24):
            subset = rows[group:group + 24]
            sheet = Image.new("RGB", (1200, ((len(subset) + 3) // 4) * 140), "#f5eee2")
            label = ImageDraw.Draw(sheet)
            for i, (name, variant, _, marker, source, result) in enumerate(subset):
                x, y = (i % 4) * 300, (i // 4) * 140
                for j, image in enumerate((load(source), load(result))):
                    if framing == "full":
                        image = image.crop((0, 0, image.width, min(340, image.height)))
                    image.thumbnail((145, 115), Image.Resampling.LANCZOS)
                    sheet.paste(image, (x + j * 150 + (145 - image.width) // 2, y + 17), image)
                label.text((x + 8, y + 1), f"{name} {variant}: original / {marker}", fill="black")
            sheet.save(review_dir / f"{framing}-{group // 24 + 1:02d}.png")


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--review-dir", type=Path)
    args = parser.parse_args()
    jobs = [(name, letter, framing, data)
            for name, data in CONFIG.items() for letter in LETTERS
            for framing in ("head", "result", "full") if data[framing] is not None]
    with ThreadPoolExecutor(max_workers=6) as pool:
        outputs = [x for x in pool.map(render, jobs) if x]
    if args.review_dir:
        make_review(outputs, args.review_dir)
    print(f"{len(outputs)} whole portrait assets generated")
