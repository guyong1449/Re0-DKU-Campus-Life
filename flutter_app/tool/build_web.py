"""Build self-contained Flutter Web assets using fontTools and Noto Sans SC."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont


def write_subset(source, destination, characters, weight=None):
    font = TTFont(source)
    options = subset.Options()
    options.hinting = False
    options.name_IDs += [13, 14]
    subsetter = subset.Subsetter(options=options)
    subsetter.populate(text=characters)
    subsetter.subset(font)
    if weight and "fvar" in font:
        instantiateVariableFont(font, {"wght": weight}, inplace=True)
    font.save(destination)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sans", type=Path, default=Path("C:/Windows/Fonts/NotoSansSC-VF.ttf"))
    parser.add_argument("--assets-only", action="store_true")
    args = parser.parse_args()
    if not args.sans.exists():
        parser.error("Pass --sans with the path to NotoSansSC-VF.ttf")
    args.sans = args.sans.resolve()
    os.chdir(Path(__file__).resolve().parents[1])
    if not args.assets_only:
        subprocess.run([shutil.which("flutter"), "build", "web", "--release",
                        "--no-web-resources-cdn", "--pwa-strategy=none"], check=True)
    assets = Path("build/web/assets")
    fonts = assets / "assets/fonts"
    fonts.mkdir(parents=True, exist_ok=True)
    # Include authored dialogue, courses, interface strings and Latin input.
    chars = set(map(chr, range(32, 256)))
    for file in [*Path("lib").rglob("*.dart"), *Path("assets").glob("*.json")]:
        chars.update(file.read_text(encoding="utf-8"))
    chars = "".join(sorted(chars))
    write_subset("assets/fonts/CampusTitle-Black.otf", fonts / "CampusTitle-Black.otf", chars)
    # Also cover common names entered by players (GB 2312 level one).
    common = bytes(b for hi in range(0xb0, 0xd8) for lo in range(0xa1, 0xff)
                   for b in (hi, lo)).decode("gb2312", errors="ignore")
    write_subset(args.sans, fonts / "CampusSans.ttf", chars + common, 450)
    license_text = Path("assets/fonts/CampusTitle-OFL.txt").read_text(encoding="utf-8")
    copyright_line = TTFont(args.sans)["name"].getDebugName(0)
    (fonts / "CampusSans-OFL.txt").write_text(
        "Noto Sans SC (subset)\n" + copyright_line + "\n\n" +
        license_text[license_text.index("This Font Software"):], encoding="utf-8")
    # CanvasKit asks for the Roboto family at startup. Give it a local
    # default with Chinese coverage, including text painted outside widgets.
    manifest = assets / "FontManifest.json"
    families = [item for item in json.loads(manifest.read_text(encoding="utf-8"))
                if item["family"] != "Roboto"]
    families.append({"family": "Roboto", "fonts": [{"asset": "assets/fonts/CampusSans.ttf"}]})
    manifest.write_text(json.dumps(families), encoding="utf-8")
    index = assets.parent / "index.html"
    html = index.read_text(encoding="utf-8")
    if "CampusSans.ttf" not in html:
        preload = '<link rel="preload" href="assets/assets/fonts/CampusSans.ttf" as="fetch" crossorigin>'
        index.write_text(html.replace("</head>", "  " + preload + "\n</head>"), encoding="utf-8")
    for symbols in Path("build/web/canvaskit").rglob("*.symbols"):
        symbols.unlink()
    print(f"Web font coverage: {len(chars)} characters")


if __name__ == "__main__":
    main()
