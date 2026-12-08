"""Report local palette balance from exported scene frames; never modifies them.

Requires Pillow on the render computer only (not a Flutter dependency).
Pass the directory that contains manifest.json and frames/, or individual images.
The crop uses normalized left, top, right, bottom values to exclude preview UI.
"""
import argparse
from collections import Counter
import colorsys
import json
from pathlib import Path
import re


FAMILIES = ("red", "rust", "ochre", "olive", "green", "teal", "cyan",
            "blue", "indigo", "violet", "plum", "rose")
RED_HUE_LOW = 20.0
RED_HUE_HIGH = 340.0
COLOR_LITERAL_RE = re.compile(r"Color\(0x([0-9a-fA-F]{8})\)")


def _rgb_metrics(r_u8, g_u8, b_u8):
    r, g, b = r_u8 / 255.0, g_u8 / 255.0, b_u8 / 255.0
    h, l_val, s = colorsys.rgb_to_hls(r, g, b)
    hue_deg = (h * 360.0) % 360.0
    chroma = max(r, g, b) - min(r, g, b)
    luma = 0.2126 * r + 0.7152 * g + 0.0722 * b
    family = FAMILIES[int((h * 12.0 + 0.5) % 12)]
    is_red_hue = hue_deg <= RED_HUE_LOW or hue_deg >= RED_HUE_HIGH
    return hue_deg, l_val, s, chroma, luma, family, is_red_hue


def report_region(image):
    hue = Counter()
    hue_chroma = Counter()
    tinted_gray_hue = Counter()
    tones = []
    bins = [0, 0, 0, 0, 0]
    pure_neutral = 0
    tinted_morandi_gray = 0
    strong_chroma = 0
    over_sat_red = 0
    for r_u8, g_u8, b_u8 in image.convert("RGB").getdata():
        _, _, s, chroma, luma, family, is_red_hue = _rgb_metrics(r_u8, g_u8, b_u8)
        tones.append(luma)
        if luma < 0.22:
            bins[0] += 1
        elif luma < 0.40:
            bins[1] += 1
        elif luma < 0.65:
            bins[2] += 1
        elif luma < 0.85:
            bins[3] += 1
        else:
            bins[4] += 1
        if chroma < 0.018:
            pure_neutral += 1
        elif chroma < 0.090:
            tinted_morandi_gray += 1
            tinted_gray_hue[family] += 1
        else:
            hue[family] += 1
            hue_chroma[family] += chroma
        if s >= 0.52 and chroma >= 0.22:
            strong_chroma += 1
        if is_red_hue and s >= 0.48 and chroma >= 0.20:
            over_sat_red += 1
    tones.sort()
    n = len(tones)
    p10 = tones[int(0.10 * (n - 1))]
    p50 = tones[int(0.50 * (n - 1))]
    p90 = tones[int(0.90 * (n - 1))]
    span = p90 - p10
    return {
        "luma_p10": round(p10, 3),
        "luma_p50": round(p50, 3),
        "luma_p90": round(p90, 3),
        "luma_span_p90_p10": round(span, 3),
        "luma_bins_pct": {
            "deep_dark_0_22": round(bins[0] * 100 / n, 1),
            "dark_22_40": round(bins[1] * 100 / n, 1),
            "midtone_40_65": round(bins[2] * 100 / n, 1),
            "light_65_85": round(bins[3] * 100 / n, 1),
            "highlight_85_100": round(bins[4] * 100 / n, 1),
        },
        "dark_total_pct": round((bins[0] + bins[1]) * 100 / n, 1),
        "pure_neutral_pct": round(pure_neutral * 100 / n, 1),
        "tinted_morandi_gray_pct": round(tinted_morandi_gray * 100 / n, 1),
        "near_neutral_pct": round((pure_neutral + tinted_morandi_gray) * 100 / n, 1),
        "strong_chroma_pct": round(strong_chroma * 100 / n, 1),
        "over_sat_red_pct": round(over_sat_red * 100 / n, 1),
        "tinted_gray_top_hues": [name for name, _ in tinted_gray_hue.most_common(3)],
        "top_hues": {
            name: {
                "pct_of_region": round(count * 100 / n, 1),
                "mean_rgb_chroma": round(hue_chroma[name] / count, 3),
            }
            for name, count in hue.most_common(4)
        },
    }


def evaluate_scene(stats, mode="auto"):
    issues = []
    warnings = []
    effective_mode = ("night" if stats["luma_p50"] < 0.45 else "day") if mode == "auto" else mode
    span = stats["luma_span_p90_p10"]
    bins = stats["luma_bins_pct"]
    if effective_mode == "night":
        if stats["luma_p10"] > 0.28:
            issues.append(f"night_lifted_shadows: luma_p10={stats['luma_p10']} > 0.28")
        if stats["dark_total_pct"] < 30.0:
            issues.append(f"night_low_dark_mass: dark_total_pct={stats['dark_total_pct']}% < 30%")
        if span < 0.28:
            issues.append(f"night_flat_contrast: luma_span={span} < 0.28")
    else:
        if span < 0.32:
            issues.append(f"day_flat_contrast: luma_span={span} < 0.32")
        if stats["dark_total_pct"] < 6.0:
            warnings.append(f"day_weak_dark_anchor: dark_total_pct={stats['dark_total_pct']}% < 6%")
        if bins["midtone_40_65"] > 68.0:
            warnings.append(f"midtone_crowded: midtone={bins['midtone_40_65']}% > 68%")
    if stats["pure_neutral_pct"] > 8.0:
        issues.append(f"too_much_dead_neutral: pure_neutral_pct={stats['pure_neutral_pct']}% > 8%")
    if stats["strong_chroma_pct"] > 2.5:
        issues.append(f"high_saturation_leak: strong_chroma_pct={stats['strong_chroma_pct']}% > 2.5%")
    if stats["over_sat_red_pct"] > 0.8:
        issues.append(f"over_saturated_red: over_sat_red_pct={stats['over_sat_red_pct']}% > 0.8%")
    status = "FAIL" if issues else ("WARN" if warnings else "PASS")
    return {"mode": effective_mode, "status": status, "issues": issues, "warnings": warnings}


def analyze(path, box, mode="auto"):
    from PIL import Image
    with Image.open(path) as source:
        w, h = source.size
        l, t, r, b = box
        content = source.crop((round(w * l), round(h * t), round(w * r), round(h * b)))
        # Reduce uniformly for speed; nearest sampling does not invent blends.
        content.thumbnail((288, 144), Image.Resampling.NEAREST)
        w, h = content.size
        if w < 2 or h < 6:
            raise ValueError(f"Empty or tiny crop: {path}")
        thirds = [(0, h // 3), (h // 3, h * 2 // 3), (h * 2 // 3, h)]
        scene_stats = report_region(content)
        return {
            "verdict": evaluate_scene(scene_stats, mode=mode),
            "scene": scene_stats,
            **{
                name: report_region(content.crop((0, lo, w, hi)))
                for name, (lo, hi) in zip(("top", "middle", "bottom"), thirds)
            },
        }


def scan_dart_colors(target_path, glob_pattern="campus_*.dart"):
    target = Path(target_path)
    files = [target] if target.is_file() else sorted(target.rglob(glob_pattern))
    findings = {
        "over_sat_red": [],
        "high_sat_other": [],
        "pure_neutral": [],
        "muddy_olive_brown": [],
    }
    total_literals = 0
    for dart_file in files:
        text = dart_file.read_text(encoding="utf-8", errors="ignore")
        rel = str(dart_file.as_posix())
        for lineno, line in enumerate(text.splitlines(), start=1):
            for match in COLOR_LITERAL_RE.finditer(line):
                hex_val = match.group(1).lower()
                if int(hex_val[0:2], 16) < 0x80:
                    continue
                total_literals += 1
                hue_deg, l_val, s, chroma, luma, family, is_red_hue = _rgb_metrics(
                    int(hex_val[2:4], 16), int(hex_val[4:6], 16), int(hex_val[6:8], 16)
                )
                entry = {
                    "file": rel, "line": lineno, "hex": f"0x{hex_val}",
                    "family": family, "h": round(hue_deg, 1), "s": round(s, 3),
                    "l": round(l_val, 3), "chroma": round(chroma, 3), "luma": round(luma, 3),
                }
                if is_red_hue and s >= 0.48 and chroma >= 0.20:
                    findings["over_sat_red"].append(entry)
                elif s >= 0.68 and chroma >= 0.34 and l_val < 0.85:
                    findings["high_sat_other"].append(entry)
                elif chroma < 0.018 and 0.08 < luma < 0.94:
                    findings["pure_neutral"].append(entry)
                elif 35.0 <= hue_deg <= 70.0 and 0.04 <= s <= 0.16 and 0.30 <= l_val <= 0.50:
                    findings["muddy_olive_brown"].append(entry)
    return {
        "files_scanned": len(files),
        "opaque_color_literals": total_literals,
        "summary": {k: len(v) for k, v in findings.items()},
        "findings": findings,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", nargs="*", type=Path)
    parser.add_argument("--scene", action="append", help="restrict a manifest to these IDs")
    parser.add_argument("--crop", nargs=4, type=float, default=(0., 0., 1., 1.),
                        metavar=("LEFT", "TOP", "RIGHT", "BOTTOM"))
    parser.add_argument("--mode", choices=("auto", "day", "night"), default="auto")
    parser.add_argument("--scan-dart", type=Path, help="scan Dart files for Morandi violations")
    parser.add_argument("--glob", default="campus_*.dart")
    parser.add_argument("--output", type=Path, help="optional JSON output path")
    args = parser.parse_args()
    if not args.input and not args.scan_dart:
        parser.error("Provide image/frame input path(s) or --scan-dart <path>")
    results = {}
    if args.scan_dart:
        results["dart_scan"] = scan_dart_colors(args.scan_dart, glob_pattern=args.glob)
    if args.input:
        l, t, r, b = args.crop
        if not (0 <= l < r <= 1 and 0 <= t < b <= 1):
            parser.error("--crop must be a nonempty box inside 0..1")
        frame_results = {}
        for source in args.input:
            if source.is_dir():
                rows = json.loads((source / "manifest.json").read_text(encoding="utf-8"))
                for row in rows:
                    if args.scene and row["id"] not in args.scene:
                        continue
                    last = row["frames"] - 1
                    indices = sorted({round(last * p) for p in (.15, .50, .85)})
                    frames = source / "frames" / str(row["index"])
                    frame_results[row["id"]] = {
                        str(i): analyze(frames / f"{i:03d}.png", args.crop, mode=args.mode) for i in indices
                    }
            else:
                frame_results[source.name] = analyze(source, args.crop, mode=args.mode)
        if args.scan_dart:
            results["frames"] = frame_results
        else:
            results = frame_results
    payload = json.dumps(results, indent=2, ensure_ascii=False) + "\n"
    if args.output:
        args.output.write_text(payload, encoding="utf-8")
    else:
        print(payload)


if __name__ == "__main__":
    main()

