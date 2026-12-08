"""Render key Campus animations to GIFs + interactive HTML viewer + palette audit.

Uses an isolated temporary copy of flutter_app so unrelated work-in-progress
edits in the active worktree (e.g., shop engine) do not block rendering.
Outputs both an unzipped folder and a .zip archive into the user's Downloads.
"""
from __future__ import annotations

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import campus_palette_audit as audit  # noqa: E402


FLUTTER_APP = Path(__file__).resolve().parent.parent
FLUTTER_BAT = Path(r"E:\flutter\bin\flutter.bat")
OUT_DIR = Path.home() / "Downloads" / "Campus_Morandi_Preview"
OUT_ZIP = Path.home() / "Downloads" / "Campus_Morandi_Preview.zip"

SCENES = [
    {
        "id": "biol110_professor",
        "title": "BIOL110 课堂（教授雾蓝开衫 #7896AD + 象牙白内搭）",
        "task_id": "classroom:BIOL110",
        "course": "BIOL110",
        "faculty": True,
        "mode": "day",
        "note": "教授按立绘固定雾蓝开衫与象牙白内搭，移除灰衣强制变土发逻辑。",
    },
    {
        "id": "late_night_dm",
        "title": "Late-Night DM（浅暖石色墙 #BDB6AB + 深蓝青地板）",
        "task_id": "ev_midnight_dm",
        "faculty": False,
        "mode": "auto",
        "note": "保留浅暖石色墙 #BDB6AB，加深地板与木床明度对比，外框去死灰。",
    },
    {
        "id": "roommate_late_lamp",
        "title": "深夜宿舍回寝（深青夜色阶对比）",
        "task_id": "roommate_late_lamp",
        "faculty": False,
        "mode": "night",
        "note": "深夜墙面与地板压出偏青蓝暗部色阶，与台灯暖光拉开对比。",
    },
    {
        "id": "canteen_dining",
        "title": "食堂大厅（对比度增强 + 莫兰迪红菜品）",
        "task_id": "dining:noodles",
        "faculty": False,
        "mode": "day",
        "note": "拉开暖米墙与石青地明度差，加深绿砖与底线，压低过饱和红。",
    },
    {
        "id": "canteen_tray_return",
        "title": "食堂还餐盘（Tray Return 对比度增强）",
        "task_id": "dining_tray_preview",
        "setting_override": "CampusSetting.trayReturn",
        "activity_override": "CampusSceneActivity.pickup",
        "act_override": "EventAct.walk",
        "faculty": False,
        "mode": "day",
        "note": "加深窗框、沙发底座、回收台与投影暗部锚点，前景更清晰。",
    },
    {
        "id": "track_jogging",
        "title": "400米跑道（参考基准色盘）",
        "task_id": "trackLaps",
        "setting_override": "CampusSetting.track",
        "activity_override": "CampusSceneActivity.jog",
        "act_override": "EventAct.walk",
        "faculty": False,
        "mode": "day",
        "note": "作为本轮莫兰迪色感与明度跨度的参考基准场景。",
    },
    {
        "id": "drink_neck_check",
        "title": "抬头喝咖啡（伸脖子头颈衔接核对）",
        "task_id": "extra_iced_coffee",
        "faculty": True,
        "mode": "day",
        "note": "CampusSceneActivity.drink 触发抬头动作，验证新增颈部桥接无空隙脱节。",
    },
    {
        "id": "prof_lunch_check",
        "title": "教授食堂共餐（教授配色 + 食堂背景联合核对）",
        "task_id": "profLunch",
        "faculty": True,
        "mode": "day",
        "note": "核对教授在食堂背景下的明度分离度与莫兰迪配色一致性。",
    },
]

DART_EXPORT_TEST = r'''import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('export morandi preview frames', (tester) async {
    final outRoot = Directory(Platform.environment['MORANDI_FRAMES_DIR']!);
    outRoot.createSync(recursive: true);

    final run = CampusRun.fresh(306);
    const appearance = CampusAppearance();
    const frameCount = 28;
    const stepMs = 110;

    final entries = <(String, CampusTask, CampusSceneSpec?, CampusNpcStyle?)>[
      (
        'biol110_professor',
        const CampusTask('classroom:BIOL110', ('BIOL110', 'BIOL110 课堂'),
            ('', ''), 'academic', 1, 0, course: 'BIOL110'),
        null,
        const CampusNpcStyle(101, true, namedPortrait: CampusPortraitLook.f04),
      ),
      (
        'late_night_dm',
        const CampusTask('ev_midnight_dm', ('Late-Night DM', '深夜私信'),
            ('Late at night on the phone.', '深夜收到一条消息'), 'life', 1, 0),
        null,
        null,
      ),
      (
        'roommate_late_lamp',
        const CampusTask('roommate_late_lamp', ('Late Lamp', '深夜台灯'),
            ('Late at night in dorm.', '深夜宿舍台灯'), 'life', 1, 0),
        null,
        campusPersonStyle(run, 'contact-roommate'),
      ),
      (
        'canteen_dining',
        const CampusTask('dining:noodles', ('Canteen', '食堂面档'),
            ('', ''), 'life', 1, 0),
        null,
        null,
      ),
      (
        'canteen_tray_return',
        const CampusTask('dining_tray_preview', ('Tray Return', '食堂还餐盘'),
            ('', ''), 'life', 1, 0),
        const CampusSceneSpec(
          CampusSetting.trayReturn,
          CampusSceneActivity.pickup,
          EventAct.walk,
          ambientLoop: CampusAmbientLoop.breathing,
          isSolo: true,
        ),
        null,
      ),
      (
        'track_jogging',
        const CampusTask('trackLaps', ('Track Laps', '400米跑道'),
            ('', ''), 'life', 1, 0),
        const CampusSceneSpec(
          CampusSetting.track,
          CampusSceneActivity.jog,
          EventAct.walk,
          ambientLoop: CampusAmbientLoop.breathing,
          isSolo: true,
        ),
        null,
      ),
      (
        'drink_neck_check',
        const CampusTask('extra_iced_coffee', ('Iced Coffee', '抬头喝咖啡'),
            ('', ''), 'social', 1, 0),
        null,
        const CampusNpcStyle(202, true, namedPortrait: CampusPortraitLook.m15),
      ),
      (
        'prof_lunch_check',
        const CampusTask('profLunch', ('Prof Lunch', '教授食堂共餐'),
            ('', ''), 'social', 1, 0),
        null,
        const CampusNpcStyle(303, true, namedPortrait: CampusPortraitLook.m16),
      ),
    ];

    for (final (id, task, overrideSpec, npc) in entries) {
      final dir = Directory('${outRoot.path}${Platform.pathSeparator}$id');
      dir.createSync(recursive: true);
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xfff5f1e6),
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: SizedBox(
                  width: 300,
                  height: 128,
                  child: CampusLiveEventViewport(
                    task: task,
                    appearance: appearance,
                    npc: npc,
                    spec: overrideSpec,
                    solo: npc == null,
                    active: true,
                    reduced: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 220));
      for (var i = 0; i < frameCount; i++) {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
        final data = await tester.runAsync(
          () => image!.toByteData(format: ui.ImageByteFormat.png),
        );
        image!.dispose();
        final file = File(
          '${dir.path}${Platform.pathSeparator}${i.toString().padLeft(3, '0')}.png',
        );
        file.writeAsBytesSync(data!.buffer.asUint8List());
        await tester.pump(const Duration(milliseconds: stepMs));
      }
    }
  });
}
'''


def copy_sandbox(sandbox: Path) -> None:
    for name in ("lib", "assets", ".dart_tool"):
        src = FLUTTER_APP / name
        if src.exists():
            shutil.copytree(src, sandbox / name, dirs_exist_ok=True)
    for fname in ("pubspec.yaml", "pubspec.lock", "analysis_options.yaml"):
        src = FLUTTER_APP / fname
        if src.exists():
            shutil.copy2(src, sandbox / fname)
    (sandbox / "test").mkdir(exist_ok=True)

    # Patch unrelated work-in-progress shop compile error in temp copy only.
    shop_file = sandbox / "lib" / "domain" / "engine" / "campus_shop_engine.dart"
    if shop_file.exists():
        txt = shop_file.read_text(encoding="utf-8")
        target = "    run.weeklyShopOfferIds = [for (final item in offers) item.id];\n    return List.unmodifiable(offers);\n  }\n}\n"
        # Comment out only inside _legacyOffersTail
        marker = "static List<CampusItem> _legacyOffersTail("
        idx = txt.find(marker)
        if idx != -1:
            tail = txt[idx:].replace(
                "run.weeklyShopOfferIds = [for (final item in offers) item.id];",
                "// patched in render sandbox only",
                1,
            )
            shop_file.write_text(txt[:idx] + tail, encoding="utf-8")

    (sandbox / "test" / "_export_morandi_frames_test.dart").write_text(
        DART_EXPORT_TEST, encoding="utf-8"
    )


def build_gifs_and_audit(frames_root: Path) -> dict:
    if OUT_DIR.exists():
        shutil.rmtree(OUT_DIR)
    gifs_dir = OUT_DIR / "gifs"
    gifs_dir.mkdir(parents=True, exist_ok=True)

    report = {
        "dart_scan": audit.scan_dart_colors(FLUTTER_APP / "lib" / "ui" / "widgets"),
        "scenes": [],
    }

    for meta in SCENES:
        sid = meta["id"]
        scene_frames = sorted((frames_root / sid).glob("*.png"))
        if not scene_frames:
            raise RuntimeError(f"No rendered frames for {sid}")
        imgs = [Image.open(p).convert("P", palette=Image.Palette.ADAPTIVE) for p in scene_frames]
        gif_path = gifs_dir / f"{sid}.gif"
        imgs[0].save(
            gif_path,
            save_all=True,
            append_images=imgs[1:],
            duration=110,
            loop=0,
            optimize=True,
        )
        mid_frame = scene_frames[len(scene_frames) // 2]
        frame_audit = audit.analyze(mid_frame, (0.0, 0.0, 1.0, 1.0), mode=meta["mode"])
        report["scenes"].append({
            **meta,
            "gif": f"gifs/{sid}.gif",
            "frames": len(scene_frames),
            "audit": frame_audit,
        })

    (OUT_DIR / "audit_report.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    return report


def build_html(report: dict) -> None:
    scenes_json = json.dumps(report["scenes"], ensure_ascii=False)
    dart_summary = report["dart_scan"]["summary"]
    html = f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<title>DKU 校园动画 · 莫兰迪色阶与头颈修复预览</title>
<style>
  :root {{
    --bg: #f3efe4; --card: #faf8f1; --ink: #2c3e38; --muted: #5f706a;
    --line: #d4cebe; --accent: #487860; --pass: #3d755a; --warn: #a67438; --fail: #a85350;
  }}
  * {{ box-sizing: border-box; }}
  body {{ margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "Microsoft YaHei", sans-serif;
         background: var(--bg); color: var(--ink); padding: 20px; }}
  .wrap {{ max-width: 980px; margin: 0 auto; }}
  h1 {{ font-size: 20px; margin: 0 0 6px; }}
  .sub {{ color: var(--muted); font-size: 13px; margin-bottom: 14px; }}
  .pills {{ display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 16px; }}
  .pill {{ border: 1px solid var(--line); background: var(--card); color: var(--ink);
           padding: 6px 12px; border-radius: 999px; cursor: pointer; font-size: 13px; }}
  .pill.active {{ background: var(--accent); color: #fff; border-color: var(--accent); }}
  .stage {{ background: var(--card); border: 1px solid var(--line); border-radius: 14px; padding: 18px; }}
  .bar {{ display: flex; justify-content: space-between; align-items: center; gap: 12px; margin-bottom: 12px; }}
  .title {{ font-size: 16px; font-weight: 700; }}
  .btns button {{ border: 1px solid var(--line); background: #fff; color: var(--ink);
                  padding: 6px 12px; border-radius: 8px; cursor: pointer; margin-left: 6px; }}
  .img-box {{ text-align: center; background: #e8e3d5; border-radius: 10px; padding: 14px; overflow: auto; }}
  .img-box img {{ width: 600px; max-width: 100%; height: auto; border-radius: 6px; image-rendering: auto; }}
  .img-box.zoom img {{ width: 900px; max-width: none; }}
  .note {{ margin: 12px 0; font-size: 13.5px; color: var(--muted); }}
  .metrics {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 10px; margin-top: 12px; }}
  .m {{ background: #f2eee3; border-radius: 8px; padding: 10px; font-size: 12.5px; }}
  .m b {{ display: block; font-size: 15px; margin-top: 2px; }}
  .badge {{ display: inline-block; padding: 2px 8px; border-radius: 999px; color: #fff; font-size: 12px; font-weight: 700; }}
  .PASS {{ background: var(--pass); }} .WARN {{ background: var(--warn); }} .FAIL {{ background: var(--fail); }}
  .hist {{ display: flex; height: 14px; border-radius: 7px; overflow: hidden; margin-top: 12px; border: 1px solid var(--line); }}
  .hist-legend {{ display: flex; justify-content: space-between; font-size: 11.5px; color: var(--muted); margin-top: 4px; }}
  .issues {{ margin-top: 10px; font-size: 12.5px; color: var(--fail); }}
</style>
</head>
<body>
<div class="wrap">
  <h1>DKU 校园动画 · 莫兰迪色阶与头颈修复预览</h1>
  <div class="sub">使用键盘 <b>← / →</b> 翻页查看，GIF 自动循环播放。Dart 静态色表汇总：过饱和红 {dart_summary["over_sat_red"]} 处 · 纯中性死灰 {dart_summary["pure_neutral"]} 处 · 土橄榄灰 {dart_summary["muddy_olive_brown"]} 处。</div>
  <div class="pills" id="pills"></div>
  <div class="stage">
    <div class="bar">
      <div class="title" id="title"></div>
      <div class="btns">
        <button onclick="step(-1)">← 上一个</button>
        <button onclick="toggleZoom()">放大 / 还原</button>
        <button onclick="step(1)">下一个 →</button>
      </div>
    </div>
    <div class="img-box" id="imgBox"><img id="gif" alt="preview"></div>
    <div class="note" id="note"></div>
    <div id="verdictRow"></div>
    <div class="metrics" id="metrics"></div>
    <div class="hist" id="hist"></div>
    <div class="hist-legend" id="histLegend"></div>
    <div class="issues" id="issues"></div>
  </div>
</div>
<script>
const SCENES = {scenes_json};
let idx = 0;
function render() {{
  const s = SCENES[idx];
  document.getElementById('title').textContent = `${{idx + 1}}/${{SCENES.length}} · ${{s.title}}`;
  document.getElementById('gif').src = s.gif;
  document.getElementById('note').textContent = s.note;
  const v = s.audit.verdict;
  const sc = s.audit.scene;
  document.getElementById('verdictRow').innerHTML =
    `<span class="badge ${{v.status}}">${{v.status}}</span> <span style="font-size:12.5px;color:#5f706a;margin-left:6px">模式：${{v.mode}} · 有色灰倾向：${{(sc.tinted_gray_top_hues || []).join(' / ') || '无'}}</span>`;
  document.getElementById('metrics').innerHTML = [
    ['亮度跨度 (p90-p10)', sc.luma_span_p90_p10],
    ['暗部占比 (<0.40)', sc.dark_total_pct + '%'],
    ['纯死灰占比', sc.pure_neutral_pct + '%'],
    ['莫兰迪有色灰', sc.tinted_morandi_gray_pct + '%'],
    ['过饱和红占比', sc.over_sat_red_pct + '%'],
  ].map(([k, val]) => `<div class="m">${{k}}<b>${{val}}</b></div>`).join('');
  const b = sc.luma_bins_pct;
  const parts = [
    ['深暗', b.deep_dark_0_22, '#22323e'],
    ['暗调', b.dark_22_40, '#465d63'],
    ['中灰', b.midtone_40_65, '#82968e'],
    ['亮调', b.light_65_85, '#c8cbbd'],
    ['高光', b.highlight_85_100, '#f3efe4'],
  ];
  document.getElementById('hist').innerHTML = parts
    .map(([label, pct, col]) => `<div title="${{label}} ${{pct}}%" style="width:${{pct}}%;background:${{col}}"></div>`)
    .join('');
  document.getElementById('histLegend').innerHTML = parts
    .map(([label, pct]) => `<span>${{label}} ${{pct}}%</span>`).join('');
  const msgs = [...(v.issues || []), ...(v.warnings || [])];
  document.getElementById('issues').textContent = msgs.length ? '提示：' + msgs.join('；') : '';
  document.querySelectorAll('.pill').forEach((el, i) => el.classList.toggle('active', i === idx));
}}
function step(d) {{ idx = (idx + d + SCENES.length) % SCENES.length; render(); }}
function toggleZoom() {{ document.getElementById('imgBox').classList.toggle('zoom'); }}
document.getElementById('pills').innerHTML = SCENES.map((s, i) =>
  `<button class="pill" onclick="idx=${{i}};render()">${{i + 1}}. ${{s.title.split('（')[0]}}</button>`
).join('');
window.addEventListener('keydown', e => {{
  if (e.key === 'ArrowLeft') step(-1);
  if (e.key === 'ArrowRight') step(1);
}});
render();
</script>
</body>
</html>
"""
    (OUT_DIR / "index.html").write_text(html, encoding="utf-8")


def build_zip() -> None:
    if OUT_ZIP.exists():
        OUT_ZIP.unlink()
    with zipfile.ZipFile(OUT_ZIP, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for path in sorted(OUT_DIR.rglob("*")):
            if path.is_file():
                zf.write(path, path.relative_to(OUT_DIR))


def main() -> None:
    with tempfile.TemporaryDirectory(prefix="campus_morandi_render_") as tmp:
        tmp_path = Path(tmp)
        sandbox = tmp_path / "app"
        frames_root = tmp_path / "frames"
        sandbox.mkdir()
        copy_sandbox(sandbox)
        env = os.environ.copy()
        env["MORANDI_FRAMES_DIR"] = str(frames_root)
        cmd = [str(FLUTTER_BAT), "test", "test/_export_morandi_frames_test.dart"]
        proc = subprocess.run(cmd, cwd=sandbox, env=env, capture_output=True, text=True)
        if proc.returncode != 0:
            print(proc.stdout)
            print(proc.stderr, file=sys.stderr)
            raise SystemExit(proc.returncode)
        report = build_gifs_and_audit(frames_root)
        build_html(report)
        build_zip()
        summary = [
            {
                "id": s["id"],
                "status": s["audit"]["verdict"]["status"],
                "mode": s["audit"]["verdict"]["mode"],
                "span": s["audit"]["scene"]["luma_span_p90_p10"],
                "dark_pct": s["audit"]["scene"]["dark_total_pct"],
                "pure_gray_pct": s["audit"]["scene"]["pure_neutral_pct"],
                "over_red_pct": s["audit"]["scene"]["over_sat_red_pct"],
                "issues": s["audit"]["verdict"]["issues"],
                "warnings": s["audit"]["verdict"]["warnings"],
            }
            for s in report["scenes"]
        ]
        print(json.dumps({
            "folder": str(OUT_DIR),
            "zip": str(OUT_ZIP),
            "scenes": summary,
        }, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
