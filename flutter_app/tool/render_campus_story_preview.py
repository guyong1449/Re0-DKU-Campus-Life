"""Render today's source-bound story animations with collapsible original copy."""

from __future__ import annotations

import argparse
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from html import escape
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import webbrowser

from PIL import Image


APP = Path(__file__).resolve().parent.parent


def copy_panel(row: dict, language: str) -> str:
    copy = row["copy"]
    detail = row["detail"][1 if language == "Zh" else 0]
    lines = [line for line in (copy or {}).get(f"lines{language}", []) if line.strip()]
    if not lines and detail.strip():
        lines = [detail]
    body = "".join(f"<p>{escape(line)}</p>" for line in lines if line)
    if not copy or not copy["choices"]:
        return body
    choices = []
    for choice in copy["choices"]:
        if row["choice"] and choice["choiceId"] != row["choice"]:
            continue
        label = escape(choice[f"label{language}"])
        results = dict.fromkeys(
            choice.get(f"{kind}Text{language}")
            for kind in ("result", "riskNear", "riskMiss")
        )
        outcomes = "".join(
            f"<p>{escape(text)}</p>"
            for text in results
            if text
        )
        active = ' class="selected"' if choice["choiceId"] == row["choice"] else ""
        choices.append(f"<li{active}><strong>{label}</strong>{outcomes}</li>")
    return body + "<ol>" + "".join(choices) + "</ol>"


def thumbnail_groups(rows: list[dict]) -> list[list[dict]]:
    # Choice outcomes remain independently playable, but never create a
    # second main thumbnail for a scene already represented in this export.
    parents = {row["parentKey"]: row["mediaId"] for row in rows if not row["choice"]}
    groups = defaultdict(list)
    for row in rows:
        groups[parents.get(row["parentKey"], row["mediaId"])].append(row)
    return [sorted(group, key=lambda row: bool(row["choice"])) for group in groups.values()]


def consolidate_identical_gifs(rows: list[dict], animations: Path) -> list[dict]:
    # Distinct authored keys are conservatively recorded separately. If their
    # actual exported playback is byte-for-byte identical, store it once.
    by_digest = {}
    canonical = {}
    for key in dict.fromkeys(row["mediaId"] for row in rows):
        if not re.fullmatch(r"[a-zA-Z0-9_-]+", key):
            raise ValueError(f"Invalid GIF ID: {key}")
        gif = animations / f"{key}.gif"
        digest = sha256(gif.read_bytes()).digest()
        canonical[key] = by_digest.setdefault(digest, key)
        if canonical[key] != key:
            gif.unlink()
    return [dict(row, mediaId=canonical[row["mediaId"]]) for row in rows]


def _play_attrs(row):
    mode = escape(row["playback"], quote=True)
    hold = row.get("holdMediaId")
    return (f'data-mode="{mode}"' +
            (f' data-hold="animations/{escape(hold, quote=True)}.gif" '
             f'data-intro-ms="{int(row["introMs"])}"' if hold else ''))


def make_page(rows: list[dict]) -> str:
    by_group = defaultdict(list)
    thumbnails = thumbnail_groups(rows)
    for group in thumbnails:
        by_group[group[0]["group"]].append(group)
    nav, sections = [], []
    for index, (group, items) in enumerate(by_group.items()):
        anchor = f"group-{index}"
        nav.append(f'<a href="#{anchor}">{escape(group)} · {len(items)}</a>')
        cards = []
        for aliases in items:
            row = aliases[0]
            name = escape(row["title"])
            if row["template"] == "classroom":
                name = "课堂模板 · " + escape(row["setting"])
            media = f'animations/{escape(row["mediaId"], quote=True)}.gif'
            source_panels = []
            choices = {}
            copy_seen = set()
            for ref in aliases:
                if ref["choice"]:
                    choices.setdefault((ref["mediaId"], ref.get("holdMediaId")), ref)
                    continue
                zh, en = copy_panel(ref, "Zh"), copy_panel(ref, "En")
                if (zh or en) and (zh, en) not in copy_seen:
                    copy_seen.add((zh, en))
                    heading = f'<h4>{escape(ref["title"])}</h4>' if len(aliases) > 1 else ""
                    english = (
                        f'<details class="english"><summary>English</summary>{en}</details>'
                        if en else ""
                    )
                    source_panels.append(heading + zh + english)
            copies = (
                '<details class="event-copy" open><summary>事件原文</summary>'
                '<div class="copy-body">' + "".join(source_panels) + '</div></details>'
                if source_panels else
                '<p class="copy-body">纯场景素材，没有独立剧情文案。</p>'
                if all(ref.get("copyStatus") == "visualOnly" for ref in aliases)
                else '<p class="copy-body">已索引动画；没有可导出的独立正文。</p>'
            )
            links = [
                f'<li>{escape(ref["title"])} · <code>{escape(ref["key"])}</code>'
                f' <small>{escape(ref["group"])}</small></li>'
                for ref in aliases if not ref["choice"]
            ]
            references = (
                f'<details class="aliases"><summary>引用此演出：{len(links)} 项</summary>'
                f'<ul>{"".join(links)}</ul></details>' if len(links) > 1 else ""
            )
            action_buttons = (
                f'<button type="button" data-play="{media}" {_play_attrs(row)}>原演出</button>' +
                "".join(
                    f'<button type="button" data-play="animations/{escape(key, quote=True)}.gif" '
                    f'{_play_attrs(ref)}>'
                    f'{escape(ref["title"].rsplit(" · ", 1)[-1])}</button>'
                    for (key, _hold), ref in choices.items()
                ) if choices else ""
            )
            scene_id = escape(row["mediaId"], quote=True)
            tags = escape(" ".join(str(ref.get(k) or "") for ref in aliases
                                   for k in ("title", "key", "eventId", "source", "choice", "group")), quote=True)
            once = row["playback"] == "forward"
            mode = ("单次演出 · 末态持续" if row.get("holdMediaId") else "单次演出") if once else "循环"
            restart = '<button type="button" data-replay' + ('' if once else ' hidden') + '>重播</button>'
            cards.append(
                f'<article id="scene-{scene_id}" data-search="{tags}" data-original="{media}" {_play_attrs(row)}><h3>{name}</h3>'
                f'<small class="mode">{mode}</small>{restart}<a class="scene-media" href="{media}" aria-label="打开{name}动画">'
                f'<img src="{media}" alt="{name}" width="375" height="160" loading="lazy"></a>'
                + (f'<div class="choice-links">{action_buttons}</div>' if action_buttons else "")
                + references + copies + '</article>'
            )
        sections.append(
            f'<section id="{anchor}"><h2>{escape(group)}</h2>'
            f'<div class="grid">{"".join(cards)}</div></section>'
        )
    clip_count = len({r[k] for r in rows for k in ("mediaId", "holdMediaId") if r.get(k)})
    count = f'<p>{len(thumbnails)} 张主缩略图 · {clip_count} 份 GIF（含结果分支） · {len(rows)} 条目录引用</p>'
    return """<!doctype html>
<html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>校园剧情动画预览</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#f3f0e8;color:#25363a;font:16px/1.55 "Microsoft YaHei",sans-serif}
main{max-width:1400px;margin:auto;padding:26px}
h1{margin:0 0 14px;font-size:28px}h2{font-size:21px;margin:28px 0 12px}h3{font-size:16px;margin:0;padding:11px 13px;font-weight:650}
nav{display:flex;gap:10px;flex-wrap:wrap;align-items:center}nav a,button{font:inherit;color:#294f63;background:#fffdf7;border:1px solid #c6c8be;border-radius:6px;padding:5px 11px}
button,summary{cursor:pointer}[hidden]{display:none!important}input{font:inherit;padding:5px 9px;border:1px solid #c6c8be;border-radius:6px}a:focus-visible,button:focus-visible,summary:focus-visible{outline:2px solid #426e83;outline-offset:2px}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,315px),1fr));gap:13px;align-items:start}
article{background:#fffdf7;border:1px solid #d0cfc5;border-radius:9px;overflow:hidden}img{display:block;width:100%;height:auto}
#group-0 article:only-child{max-width:660px}article a{display:block}
summary{padding:9px 13px;color:#294f63}.event-copy{border-top:1px solid #dad8cd}.copy-body{padding:0 13px 12px}
p{margin:6px 0 9px;overflow-wrap:anywhere}ol{padding-left:24px}li+li{margin-top:10px}.selected{border-left:2px solid #668d9d;padding-left:8px}
.mode{display:inline-block;margin:0 10px 6px 13px;color:#585f5b}.english{border-top:1px solid #dad8cd}.english summary{padding-inline:0}
</style><body><main><h1>校园剧情动画预览</h1><label>查找场景 <input id="scene-search" type="search" placeholder="名称或场景 ID"></label>""" + count + """<nav aria-label="场景分组">
""" + "".join(nav) + """
<button type="button" data-copy="open">展开所有事件原文</button><button type="button" data-copy="close">收起所有事件原文</button>
</nav>""" + "".join(sections) + """
</main><script>
let replayRun = 0;
const timers = new WeakMap();
const activePlays = new WeakMap();
function play(card, data) {
  clearTimeout(timers.get(card));
  activePlays.set(card, data);
  const link = card.querySelector('.scene-media');
  const img = link.querySelector('img');
  link.href = data.play;
  const tick = ++replayRun;
  const once = data.mode === 'forward';
  card.querySelector('.mode').textContent = once ?
      (data.hold ? '单次演出 · 末态持续' : '单次演出') : '循环';
  card.querySelector('[data-replay]').hidden = !once;
  img.onload = data.hold ? () => {
    img.onload = null;
    const tail = new Image();
    tail.src = data.hold;
    timers.set(card, setTimeout(() => {
      if (activePlays.get(card) !== data || tick !== Number(img.dataset.replay)) return;
      img.src = tail.src;
      link.href = tail.src;
    }, Number(data.introMs)));
  } : null;
  img.dataset.replay = tick;
  img.src = data.play + '?replay=' + tick;
}
for (const button of document.querySelectorAll('[data-play]')) {
  button.addEventListener('click', () => play(button.closest('article'), button.dataset));
}
for (const button of document.querySelectorAll('[data-replay]')) {
  button.addEventListener('click', () => {
    const card = button.closest('article');
    play(card, activePlays.get(card) || { ...card.dataset, play: card.dataset.original });
  });
}
const pending = new IntersectionObserver(entries => {
  for (const { target, isIntersecting } of entries) {
    if (!isIntersecting) continue;
    pending.unobserve(target);
    if (!activePlays.has(target)) play(target,
        { ...target.dataset, play: target.dataset.original });
  }
});
for (const card of document.querySelectorAll('article[data-hold]')) pending.observe(card);
const search = document.querySelector('#scene-search');
search.addEventListener('input', () => {
  const terms = search.value.trim().toLocaleLowerCase().split(/\\s+/).filter(Boolean);
  for (const item of document.querySelectorAll('article[data-search]')) {
    const label = item.dataset.search.toLocaleLowerCase();
    item.hidden = !terms.every(term => label.includes(term));
  }
  for (const section of document.querySelectorAll('main section')) {
    section.hidden = !section.querySelector('article:not([hidden])');
  }
});
for(const button of document.querySelectorAll('button[data-copy]')){
  button.addEventListener('click',()=>{
    for(const block of document.querySelectorAll('.event-copy')) block.open=button.dataset.copy==='open';
  });
}
</script></body></html>
"""


def render_from_frames(work: Path, output: Path, *, manifest_only: bool) -> None:
    animations = output / "animations"
    rows = json.loads((work / "manifest.json").read_text(encoding="utf-8"))
    ids = [row["id"] for row in rows]
    if len(ids) != len(set(ids)):
        raise RuntimeError("Duplicate animation reference")
    media = {}
    for row in rows:
        media.setdefault(row["mediaId"], row)
    print(f"{len(rows)} references, {len(thumbnail_groups(rows))} thumbnails, {len(media)} GIFs")
    if manifest_only:
        (output / "manifest.json").write_text(
            json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        return

    def encode(entry):
        media_id, row = entry
        if not re.fullmatch(r"[a-zA-Z0-9_-]+", media_id):
            raise ValueError(f"Invalid GIF ID: {media_id}")
        frames = []
        for path in sorted((work / media_id).glob("*.png")):
            with Image.open(path) as frame:
                # RGBA adaptive conversion uses an octree that can merge flat
                # character colors into the background palette. The scene
                # viewport paints an opaque backdrop; use RGB median cut.
                frames.append(frame.convert("RGB").quantize(
                    colors=128, method=Image.Quantize.MEDIANCUT,
                    dither=Image.Dither.NONE,
                ))
        if not frames:
            raise FileNotFoundError(f"No frames for recorded performance {media_id}")
        at = row["introFrames"]
        intro, hold = frames[:at], frames[at:]
        animation_options = {} if row["playback"] == "forward" else {"loop": 0}

        # Spread centisecond rounding across the clip to keep the route clock.
        def delays(duration, count):
            ms = [round(duration * i / (10 * count)) * 10
                  for i in range(count + 1)]
            return [b - a for a, b in zip(ms, ms[1:])]

        intro_delays = delays(row["duration"], len(intro))
        intro[0].save(
            animations / f"{media_id}.gif", save_all=True,
            append_images=intro[1:], duration=intro_delays,
            optimize=True, **animation_options,
        )
        if not hold:
            return media_id, None
        if all(frame.getpalette() == hold[0].getpalette() and
               frame.tobytes() == hold[0].tobytes() for frame in hold[1:]):
            return media_id, None
        tail_id = f"{media_id}--hold"
        hold[0].save(animations / f"{tail_id}.gif", save_all=True,
                     append_images=hold[1:],
                     duration=delays(row["holdDuration"], len(hold)),
                     loop=0, optimize=True)
        return media_id, (tail_id, sum(intro_delays))

    # A few workers avoid spending minutes encoding independently captured
    # performances one at a time, without opening external tools or windows.
    with ThreadPoolExecutor(max_workers=min(6, os.cpu_count() or 1)) as pool:
        tails = dict(pool.map(encode, media.items()))
    tails_by_digest = {}
    for key, asset in tails.items():
        if asset is None:
            continue
        tail, duration = asset
        path = animations / f"{tail}.gif"
        canonical = tails_by_digest.setdefault(sha256(path.read_bytes()).digest(), tail)
        if canonical != tail:
            path.unlink()
        tails[key] = canonical, duration
    for row in rows:
        if tail := tails[row["mediaId"]]:
            row["holdMediaId"], row["introMs"] = tail
    rows = consolidate_identical_gifs(rows, animations)
    (output / "manifest.json").write_text(
        json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(f"Verified export: {len(thumbnail_groups(rows))} thumbnails, "
          f"{len({row['mediaId'] for row in rows})} unique GIF files")
    (output / "index.html").write_text(make_page(rows), encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--only", help="only render scene keys matching this regular expression")
    parser.add_argument("--manifest-only", action="store_true")
    parser.add_argument("--frames-dir", type=Path, help="encode an already captured preview")
    parser.add_argument("--open", action="store_true")
    args = parser.parse_args()
    if args.only:
        re.compile(args.only)
    if args.frames_dir and args.only:
        parser.error("--frames-dir reuses an existing selection; cannot combine with --only")
    output = args.output.resolve()
    animations = output / "animations"
    animations.mkdir(parents=True, exist_ok=True)
    if not args.manifest_only and any(animations.glob("*.gif")):
        parser.error("Use a new output folder (existing GIFs would mix with this export).")
    if args.frames_dir:
        render_from_frames(args.frames_dir.resolve(), output, manifest_only=args.manifest_only)
    else:
        flutter = shutil.which("flutter")
        if flutter is None:
            parser.error("Flutter must be available on PATH.")
        with tempfile.TemporaryDirectory(prefix="campus-story-frames-") as tmp:
            env = {**os.environ, "CAMPUS_PREVIEW_FRAMES": tmp}
            env.pop("CAMPUS_PREVIEW_ONLY", None)
            env.pop("CAMPUS_PREVIEW_MANIFEST_ONLY", None)
            if args.manifest_only:
                env["CAMPUS_PREVIEW_MANIFEST_ONLY"] = "1"
            if args.only:
                env["CAMPUS_PREVIEW_ONLY"] = args.only
            subprocess.run(
                [flutter, "test", "--no-pub", "tool/campus_story_preview_test.dart", "--reporter", "expanded"],
                cwd=APP, env=env, check=True,
            )
            render_from_frames(Path(tmp), output, manifest_only=args.manifest_only)
    if not args.manifest_only:
        index = output / "index.html"
        print(index)
        if args.open:
            if os.name == "nt":
                os.startfile(index)
            else:
                webbrowser.open(index.as_uri())


if __name__ == "__main__":
    main()
