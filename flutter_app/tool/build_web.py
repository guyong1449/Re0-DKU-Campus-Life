"""Build self-contained Flutter Web assets using fonttools[woff] and Noto Sans SC."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

from web_thumbnails import prepare_web_thumbnails
from web_wordmark import wordmark_url


# Sources of heading text on the empty home, save controls, and character step.
# The body face stays complete: unthemed CanvasKit painters and editable text
# use the global Roboto fallback, even when a widget theme sets another family.
STARTUP_TITLE_SOURCES = (
    "main", "ui/language", "ui/campus_home_page", "ui/campus_onboarding_flow",
    "ui/campus_onboarding_character_step", "ui/widgets/campus_title_mark",
    "ui/widgets/campus_save_slots_card", "ui/widgets/campus_save_backup_controls",
    "ui/widgets/campus_character_studio", "ui/widgets/campus_custom_portrait_cropper",
)


def startup_characters():
    chars = set(map(chr, range(32, 256)))
    for name in STARTUP_TITLE_SOURCES:
        chars.update(Path(f"lib/{name}.dart").read_text(encoding="utf-8"))
    return "".join(sorted(chars))


def write_subset(source, destination, characters, weight=None):
    font = TTFont(source, recalcTimestamp=False)
    options = subset.Options()
    options.hinting = False
    options.name_IDs += [13, 14]
    subsetter = subset.Subsetter(options=options)
    subsetter.populate(text=characters)
    subsetter.subset(font)
    if weight and "fvar" in font:
        instantiateVariableFont(font, {"wght": weight}, inplace=True)
    # Flutter also exposes the declared title asset through AssetManifest.
    # Keep its original path usable for explicit rootBundle reads.
    if Path(source).suffix == ".otf":
        font.save(destination.with_suffix(".otf"))
    font.flavor = "woff2"
    font.save(destination)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sans", type=Path, default=Path("C:/Windows/Fonts/NotoSansSC-VF.ttf"))
    parser.add_argument("--assets-only", action="store_true")
    parser.add_argument("--output", type=Path, default=Path("build/web"),
                        help="Flutter Web output folder, relative to the Flutter project")
    args = parser.parse_args()
    if not args.sans.exists():
        parser.error("Pass --sans with the path to NotoSansSC-VF.ttf")
    args.sans = args.sans.resolve()
    os.chdir(Path(__file__).resolve().parents[1])
    web = args.output
    if not args.assets_only:
        subprocess.run([shutil.which("flutter"), "build", "web", "--release",
                        "--no-web-resources-cdn", "--pwa-strategy=none",
                        "--output", str(web)], check=True)
    prepare_web_fonts(web, args.sans)
    prepare_web_thumbnails(web)
    for symbols in (web / "canvaskit").rglob("*.symbols"):
        symbols.unlink()
    prepare_web_entrypoint(web)


def fingerprint_bundle(web, label, base, files):
    """Keep matching deferred JS siblings together at an immutable URL."""
    digest = hashlib.blake2s(digest_size=12)
    for file in files:
        digest.update(file.relative_to(base).as_posix().encode() + b"\0")
        digest.update(file.read_bytes())
    prefix = f"runtime/{label}-{digest.hexdigest()}/"
    for file in files:
        output = web / prefix / file.relative_to(base)
        output.parent.mkdir(parents=True, exist_ok=True)
        file.replace(output)
    return prefix


def prepare_web_entrypoint(web):
    index = web / "index.html"
    html = index.read_text(encoding="utf-8")
    # The stock Flutter loader handles renderer selection and streaming.
    # A single HTML response supplies its configuration and all page styles.
    for tag, asset, element in (
        ('<link rel="stylesheet" href="campus-sides.css">', "campus-sides.css", "style"),
        ('<script defer src="campus-sides.js"></script>', "campus-sides.js", "script"),
        ('<link rel="stylesheet" href="first-visit.css">', "first-visit.css", "style"),
        ('<script src="first-visit.js"></script>', "first-visit.js", "script"),
    ):
        if tag not in html:
            continue
        content = (web / asset).read_text(encoding="utf-8")
        if asset == "first-visit.css":
            content += ('@font-face{font-family:CampusWordmark;font-weight:900;'
                        f'src:url("{wordmark_url()}") format("woff2")}}')
        html = html.replace(tag, f"<{element}>\n{content}</{element}>")
    loader = '<script id="campus-loader">'
    if loader in html:
        program = sorted(web.glob("main.dart.*"))
        renderer = web / "canvaskit"
        engine = sorted(f for f in renderer.rglob("*") if f.is_file())
        if not program or not engine:
            raise RuntimeError("Flutter program or rendering engine is missing")
        app_root = fingerprint_bundle(web, "app", web, program)
        engine_root = fingerprint_bundle(web, "engine", renderer, engine)
        html = html.replace(loader,
            f'<script id="campus-loader" data-app="{app_root}" data-engine="{engine_root}">')
    index.write_text(html, encoding="utf-8")


def prepare_web_fonts(web, sans):
    assets = web / "assets"
    fonts = assets / "assets/fonts"
    fonts.mkdir(parents=True, exist_ok=True)
    # Include authored dialogue, courses, interface strings and Latin input.
    chars = set(map(chr, range(32, 256)))
    for file in [*Path("lib").rglob("*.dart"), *Path("assets").glob("*.json")]:
        chars.update(file.read_text(encoding="utf-8"))
    chars = "".join(sorted(chars))
    write_subset("assets/fonts/CampusTitle-Black.otf", fonts / "CampusTitle-Black.woff2", chars)
    # Also cover common names entered by players (GB 2312 level one).
    common = bytes(b for hi in range(0xb0, 0xd8) for lo in range(0xa1, 0xff)
                   for b in (hi, lo)).decode("gb2312", errors="ignore")
    write_subset(sans, fonts / "CampusSans.woff2", chars + common, 450)
    startup = startup_characters()
    write_subset(fonts / "CampusTitle-Black.woff2",
                 fonts / "CampusTitle-Black-start.woff2", startup)
    license_text = Path("assets/fonts/CampusTitle-OFL.txt").read_text(encoding="utf-8")
    copyright_line = TTFont(sans)["name"].getDebugName(0)
    (fonts / "CampusSans-OFL.txt").write_text(
        "Noto Sans SC (subset)\n" + copyright_line + "\n\n" +
        license_text[license_text.index("This Font Software"):], encoding="utf-8")
    # CanvasKit asks for the Roboto family at startup. Give it a local
    # default with Chinese coverage, including text painted outside widgets.
    manifest = assets / "FontManifest.json"
    families = [item for item in json.loads(manifest.read_text(encoding="utf-8"))
                if item["family"] != "Roboto"]
    # CanvasKit keeps the first of two equivalent faces in the same family.
    # Use an explicit fallback family so the full title wins once registered.
    title = next(item for item in families if item["family"] in ("CampusTitle", "CampusTitleStart"))
    title["family"] = "CampusTitleStart"
    title["fonts"][0]["asset"] = "assets/fonts/CampusTitle-Black-start.woff2"
    families.append({"family": "Roboto", "fonts": [{"asset": "assets/fonts/CampusSans.woff2"}]})
    manifest.write_text(json.dumps(families), encoding="utf-8")

    # CanvasKit fetches both faces as bytes. Preloads must match the manifest,
    # including when reprocessing an older build with --assets-only.
    index = web / "index.html"
    html = index.read_text(encoding="utf-8")
    for name, aliases in (
        ("CampusTitle-Black-start.woff2", ("CampusTitle-Black.otf", "CampusTitle-Black.woff2")),
        ("CampusSans.woff2", ("CampusSans.ttf",)),
    ):
        for previous in aliases:
            html = html.replace(f"assets/assets/fonts/{previous}", f"assets/assets/fonts/{name}")
        if f"assets/assets/fonts/{name}" not in html:
            preload = f'<link rel="preload" href="assets/assets/fonts/{name}" as="fetch" crossorigin>'
            html = html.replace("</head>", "  " + preload + "\n</head>")
    marker = '<meta name="campus-fonts" content="staged">'
    if marker not in html:
        html = html.replace("</head>", "  " + marker + "\n</head>")
    index.write_text(html, encoding="utf-8")
    (fonts / "CampusSans.ttf").unlink(missing_ok=True)
    print(f"Web font corpus: {len(startup)} startup / {len(chars)} authored characters")


if __name__ == "__main__":
    main()
