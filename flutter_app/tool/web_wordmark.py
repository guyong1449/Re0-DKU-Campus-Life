"""Build the inline title face from the same strings as the Flutter home."""

from base64 import b64encode
from io import BytesIO
from pathlib import Path
import re

from fontTools import subset
from fontTools.ttLib import TTFont


_ROOT = Path(__file__).resolve().parents[1]


def _wordmark_text() -> str:
    ui = _ROOT / "lib/ui"
    language = (ui / "language.dart").read_text(encoding="utf-8")
    mark = (ui / "widgets/campus_title_mark.dart").read_text(encoding="utf-8")
    phrases = language.split("get gameTitlePhrases", 1)[1].split(";", 1)[0]
    titles = re.findall(r"""['"]([^'"]+)['"]""", phrases)
    labels = re.findall(r"""(?:Text\s*\(|text:)\s*['"]([^'"]+)['"]""", mark)
    if not titles or not labels:
        raise ValueError("Cannot extract Flutter title phrases or wordmark")
    return " ".join(titles + labels)


def wordmark_url() -> str:
    text = _wordmark_text()
    options = subset.Options()
    options.hinting = False
    options.name_IDs += [13, 14]
    options.layout_features = ["kern", "liga"]
    options.drop_tables += ["vhea", "vmtx", "VORG"]
    with TTFont(_ROOT / "assets/fonts/CampusTitle-Black.otf", recalcTimestamp=False) as font:
        subsetter = subset.Subsetter(options=options)
        subsetter.populate(text=text)
        subsetter.subset(font)
        missing = set(map(ord, text)) - font.getBestCmap().keys()
        if missing:
            raise ValueError(f"Missing wordmark code points: {sorted(missing)}")
        font.flavor = "woff2"
        output = BytesIO()
        font.save(output)
    return "data:font/woff2;base64," + b64encode(output.getvalue()).decode("ascii")
