"""Stage transparent WebP previews for the built-in look picker only."""

from base64 import b64encode
from html import escape
from pathlib import Path
import re
import shutil
import subprocess


# The first-use form is delivered with the HTML. Keep its six faces small
# enough to render immediately without competing with Flutter on the wire.
FIRST_LOOKS = ("m16", "f03", "m03", "f04", "m01", "f01")


def portrait_option(ffmpeg, source, name, en, zh):
    data = subprocess.check_output([
        ffmpeg, "-nostdin", "-v", "error", "-i", str(source),
        "-vf", "scale=128:128:flags=lanczos,format=yuva420p",
        "-c:v", "libwebp", "-quality", "79", "-f", "webp", "pipe:1",
    ])
    checked = " checked" if name == FIRST_LOOKS[0] else ""
    return (
        f'<label><input type="radio" name="look" value="{name}"{checked}><span>'
        f'<img alt="" width="128" height="128" src="data:image/webp;base64,{b64encode(data).decode()}">'
        f'<span class="sr-only"><span lang="zh">{escape(zh)}</span>'
        f'<span lang="en">{escape(en)}</span></span></span></label>'
    )


def prepare_web_thumbnails(web: Path):
    index = web / "index.html"
    html = re.sub(r' *<meta name="campus-thumbnails" content="[^"]*">\n?',
                  "", index.read_text(encoding="utf-8"))
    ffmpeg = shutil.which("ffmpeg")
    if not ffmpeg:
        index.write_text(html, encoding="utf-8")
        print("ffmpeg unavailable, keeping original studio portraits")
        return

    # CampusPortraitFrameSet stores the smile in the second position.
    # Advertise exact frame names so later changes fall back to original art.
    model = Path("lib/domain/models/campus_portrait_look.dart").read_text(encoding="utf-8")
    looks = re.findall(
        r"^  (\w+)\(\s*'([^']*)',\s*'([^']*)',\s*CampusPortraitFrameSet\('([a-h]{8})'\)",
        model, re.MULTILINE)
    if not looks:
        raise ValueError("Could not identify studio portrait frames")
    output = web / "assets/studio-thumbnails"
    output.mkdir(parents=True, exist_ok=True)
    stems = []
    covers = {}
    for name, en, zh, frames in looks:
        stem = f"{name}-{frames[1]}"
        source = web / f"assets/assets/ui/wataokiba/{stem}.png"
        target = output / f"{stem}.webp"
        subprocess.run([
            ffmpeg, "-nostdin", "-v", "error", "-y", "-i", str(source),
            "-vf", "scale=256:256:flags=lanczos,format=yuva420p",
            "-c:v", "libwebp", "-quality", "90", str(target),
        ], check=True)
        if 0 < target.stat().st_size < source.stat().st_size:
            stems.append(stem)
            if name in FIRST_LOOKS and "<!-- welcome-portraits -->" in html:
                covers[name] = portrait_option(ffmpeg, source, name, en, zh)
    if covers:
        html = html.replace("<!-- welcome-portraits -->",
                            "".join(covers[name] for name in FIRST_LOOKS if name in covers))
    marker = f'<meta name="campus-thumbnails" content="{" ".join(stems)}">'
    index.write_text(html.replace("</head>", f"  {marker}\n</head>"), encoding="utf-8")
    print(f"Web studio thumbnails: {len(stems)}")
