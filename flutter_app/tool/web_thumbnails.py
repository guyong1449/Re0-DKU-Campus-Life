"""Stage transparent WebP previews for the built-in look picker only."""

from pathlib import Path
import re
import shutil
import subprocess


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
        r"^  (\w+)\(\s*'[^']*',\s*'[^']*',\s*CampusPortraitFrameSet\('([a-h]{8})'\)",
        model, re.MULTILINE)
    if not looks:
        raise ValueError("Could not identify studio portrait frames")
    output = web / "assets/studio-thumbnails"
    output.mkdir(parents=True, exist_ok=True)
    stems = []
    for name, frames in looks:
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
    marker = f'<meta name="campus-thumbnails" content="{" ".join(stems)}">'
    index.write_text(html.replace("</head>", f"  {marker}\n</head>"), encoding="utf-8")
    print(f"Web studio thumbnails: {len(stems)}")
