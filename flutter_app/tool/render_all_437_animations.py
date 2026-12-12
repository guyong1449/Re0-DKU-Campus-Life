"""Batch-render ALL 437 registered campus animations from manifest.json PLUS
20 synced expression / mini-walk / NPC / redesigned UI card showcases into:
  C:\\Users\\27538\\Downloads\\Campus_All_Animations_Full\\
  C:\\Users\\27538\\Downloads\\Campus_All_Animations_Full.zip
"""
from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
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
MANIFEST_PATH = FLUTTER_APP.parent.parent.parent / "deliverables" / "校园动画-当前版" / "manifest.json"
FLUTTER_BAT = Path(r"E:\flutter\bin\flutter.bat")
OUT_DIR = Path.home() / "Downloads" / "Campus_All_Animations_Full"
OUT_ZIP = Path.home() / "Downloads" / "Campus_All_Animations_Full.zip"

EXTRA_SHOWCASES = [
    {"id": "expr_neutral", "group": "立绘+小人表情同步", "title": "平静 (neutral → calm)", "mode": "day", "note": "眼睛直径3.0稳定不变大 + 丝滑消散背景特效。"},
    {"id": "expr_smile", "group": "立绘+小人表情同步", "title": "微笑 (smile → smile)", "mode": "day", "note": "立绘微笑 + Q版小人同步微笑轻跳星芒。"},
    {"id": "expr_happy", "group": "立绘+小人表情同步", "title": "大笑 (happyLaugh → grin)", "mode": "day", "note": "立绘大笑 + Q版小人同步开怀笑。"},
    {"id": "expr_triumphant", "group": "立绘+小人表情同步", "title": "得意 (triumphant → bright)", "mode": "day", "note": "立绘得意 + Q版小人亮眼庆祝。"},
    {"id": "expr_surprised", "group": "立绘+小人表情同步", "title": "惊讶 (surprised → surprise)", "mode": "day", "note": "已删除眼睛突然变大动作，保持 3.0 稳定圆眼 + 感叹号。"},
    {"id": "expr_tired", "group": "立绘+小人表情同步", "title": "疲惫 (tired → tired)", "mode": "day", "note": "立绘疲惫 + Q版小人疲惫与汗滴。"},
    {"id": "expr_sad", "group": "立绘+小人表情同步", "title": "失落 (sad → sad)", "mode": "day", "note": "立绘失落 + 柔和冷蓝丝滑特效 + Q版小人失落。"},
    {"id": "expr_angry", "group": "立绘+小人表情同步", "title": "生气 (angry → stern)", "mode": "day", "note": "立绘严肃生气 + Q版小人同步严肃脸。"},
    {"id": "miniwalk_f07", "group": "Q版小人巡游", "title": "小人自动巡游（f07 · 绿系）", "mode": "day", "note": "CampusMiniWalk 全部自带小动作 + 无头颈空隙 + 3.0 圆眼。"},
    {"id": "miniwalk_f01", "group": "Q版小人巡游", "title": "小人自动巡游（f01 · 暖珊瑚系）", "mode": "day", "note": "立绘外观同步到 Q版小人。"},
    {"id": "miniwalk_m01", "group": "Q版小人巡游", "title": "小人自动巡游（m01 · 钴蓝系）", "mode": "day", "note": "男主立绘同步到 Q版小人。"},
    {"id": "card_settlement_success", "group": "新版卡片排版", "title": "新版结算卡 · Success", "mode": "day", "note": "无闪烁、丝滑背景消散、小人居中、表情 100% 同步。"},
    {"id": "card_settlement_miss", "group": "新版卡片排版", "title": "新版结算卡 · Miss", "mode": "day", "note": "冷蓝情绪丝滑消散 + 同步失落。"},
    {"id": "card_status_emerald", "group": "新版卡片排版", "title": "新版 Alex 档案卡（绿系主题）", "mode": "day", "note": "重心抬正、象牙白底 #FDFCF8、角色主题色花纹。"},
    {"id": "card_status_azure", "group": "新版卡片排版", "title": "新版 Alex 档案卡（钴蓝主题）", "mode": "day", "note": "切换角色立绘时，面板主题色花纹自动跟随。"},
]

DART_EXPORT_TEST = r'''import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_fallback_policy.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_portrait_reactions.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_character_fx_palette.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _captureWidget(
  WidgetTester tester,
  Directory outRoot,
  String id,
  Widget child,
  Size logicalSize, {
  int frames = 12,
  int stepMs = 150,
  double pixelRatio = 1.5,
}) async {
  final dir = Directory('${outRoot.path}${Platform.pathSeparator}$id');
  dir.createSync(recursive: true);
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xfff3efe4),
        body: Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: logicalSize.width,
              height: logicalSize.height,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 180));
  for (var i = 0; i < frames; i++) {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await tester.runAsync(() => boundary.toImage(pixelRatio: pixelRatio));
    final data = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.png),
    );
    image!.dispose();
    final file = File(
      '${dir.path}${Platform.pathSeparator}${i.toString().padLeft(3, '0')}.png',
    );
    file.writeAsBytesSync(data!.buffer.asUint8List());
    await tester.pump(Duration(milliseconds: stepMs));
  }
}

Widget _exprShowcase(
  CampusAppearance appearance,
  CampusExpression expr, {
  bool mutedBlue = false,
  String label = '',
}) {
  return Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
    decoration: BoxDecoration(
      color: const Color(0xfffdfcf8),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xffd4cebe)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xff2c3e38),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              CampusSettlementSprite(
                appearance: appearance,
                expression: expr,
                size: const Size(54, 58),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        ClipRect(
          child: SizedBox(
            width: 126,
            height: 126,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: CampusCharacterFxLayer(
                    look: appearance.look,
                    seed: expr.index * 31 + appearance.look.index,
                    mutedBlue: mutedBlue,
                    foreground: true,
                    duration: const Duration(milliseconds: 2400),
                  ),
                ),
                CampusPortrait(
                  size: 124,
                  appearance: appearance,
                  expression: expr,
                  frame: campusReactionFrame(appearance.look, expr),
                  resultFraming: true,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _statusCardPreview(CampusAppearance appearance, String majorName) {
  final accent = campusCharacterFxTriad(appearance.look).first;
  return Container(
    decoration: BoxDecoration(
      color: const Color(0xfffdfcf8),
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xffd4cebe)),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _PreviewStatusBackdrop(accent)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 6, 4, 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Alex',
                          style: TextStyle(
                            color: Color(0xff23362f),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          majorName,
                          style: const TextStyle(
                            color: Color(0xff23362f),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            height: 1.28,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Route · Tech exploration',
                          style: TextStyle(
                            color: Color(0xff5f706a),
                            fontSize: 10.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'MATH 105 · EAP 101A · WRITING 101',
                          style: TextStyle(
                            color: Color(0xff5f706a),
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: 128,
                  height: 132,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Positioned.fill(
                        child: CampusCharacterFxLayer(
                          look: appearance.look,
                          seed: appearance.look.index * 19,
                          scale: 0.90,
                          foreground: true,
                          duration: const Duration(milliseconds: 2400),
                        ),
                      ),
                      CampusPortrait(
                        size: 126,
                        appearance: appearance,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _PreviewStatusBackdrop extends CustomPainter {
  const _PreviewStatusBackdrop(this.accent);
  final Color accent;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width - 36, size.height * 0.48),
      size.height * 0.62,
      Paint()..color = accent.withValues(alpha: .06),
    );
    final arcPaint = Paint()
      ..color = accent.withValues(alpha: .13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width - 14, 14), radius: 34),
      1.6,
      1.55,
      false,
      arcPaint,
    );
    final linePaint = Paint()
      ..color = accent.withValues(alpha: .11)
      ..strokeWidth = 0.85;
    final rightEdge = size.width * 0.60;
    for (double y = 32; y < size.height - 12; y += 26) {
      canvas.drawLine(Offset(15, y), Offset(rightEdge, y), linePaint);
    }
    canvas.drawLine(
      Offset(6, 14),
      Offset(6, size.height - 14),
      Paint()
        ..color = accent.withValues(alpha: .42)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    final dotPaint = Paint()..color = accent.withValues(alpha: .22);
    for (var col = 0; col < 3; col++) {
      for (var row = 0; row < 2; row++) {
        canvas.drawCircle(
          Offset(rightEdge - 14 + col * 6.5, 14 + row * 6.5),
          1.25,
          dotPaint,
        );
      }
    }
  }
  @override
  bool shouldRepaint(covariant _PreviewStatusBackdrop old) => old.accent != accent;
}

CampusSetting _findSetting(String? name) {
  if (name == null) return CampusSetting.library;
  for (final s in CampusSetting.values) {
    if (s.name == name) return s;
  }
  return CampusSetting.library;
}

CampusSceneActivity _findActivity(String id, String? name) {
  for (final a in CampusSceneActivity.values) {
    if (a.name == name) return a;
  }
  throw StateError('Unknown export activity "$name" for scene "$id"');
}

void main() {
  testWidgets(
    'export all manifest animations + showcases',
    (tester) async {
      final outRoot = Directory(Platform.environment['GALLERY_FRAMES_DIR']!);
      outRoot.createSync(recursive: true);
      final manifestFile = File(Platform.environment['GALLERY_MANIFEST']!);
      final rows = (jsonDecode(manifestFile.readAsStringSync()) as List)
          .cast<Map<String, dynamic>>();

      final run = CampusRun.fresh(306);
      const appDefault = CampusAppearance();
      const appGreen = CampusAppearance(portraitLook: CampusPortraitLook.f07);
      const appCoral = CampusAppearance(portraitLook: CampusPortraitLook.f01);
      const appBlue = CampusAppearance(portraitLook: CampusPortraitLook.m01);

      CampusNpcStyle? resolveExportNpc(CampusTask task, CampusSceneSpec spec) {
        if (spec.isSolo) return null;
        final roommateIsWoman = appDefault.look.isWoman;
        final visualId = spec.visualContactId?.trim();
        if (visualId != null && visualId.isNotEmpty) {
          final contact =
              campusContactById(run, visualId, fallbackName: spec.speaker);
          return campusPersonStyle(run, contact.styleKey,
              roommateIsWoman: roommateIsWoman);
        }
        if (task.id.startsWith('if_')) {
          CampusFallbackPolicy.failMissingConfig(
            'export_npc',
            'Non-solo IF scene "${task.id}" requires spec.visualContactId.',
          );
        }
        final entry = campusEventRegistry.byId[task.id];
        if (entry != null) {
          final dialogue = entry.dialogueFor(run);
          final contact = campusResolveStoryCast(run, dialogue, entry.cast,
              isSolo: spec.isSolo);
          if (contact != null) {
            return campusPersonStyle(run, contact.styleKey,
                roommateIsWoman: roommateIsWoman);
          }
        }
        final dialogue = campusRegularDialogueScene(task.id);
        if (dialogue != null) {
          final contact = campusEventContact(run, dialogue) ??
              campusAuthoredEventContact(run, dialogue, spec.speaker);
          if (contact != null) {
            return campusPersonStyle(run, contact.styleKey,
                roommateIsWoman: roommateIsWoman);
          }
        }
        return campusSceneNpc(run, task);
      }

      for (final row in rows) {
        final n = row['n'] as String;
        final id = row['id'] as String;
        final titleZh = (row['title'] as String?) ?? id;
        final titleEn = (row['titleEn'] as String?) ?? id;
        final src = row['source'] as String?;
        final lighting = row['lighting'] as String?;
        final course = id.startsWith('classroom:') ? id.substring(10) : null;
        final descEn = lighting == 'midnight'
            ? 'Late at night.'
            : (lighting == 'evening' ? 'At 9:30 p.m.' : '');
        final task = CampusTask(
          id,
          (titleEn, titleZh),
          (descEn, ''),
          'academic',
          1,
          0,
          course: course,
          sceneSource: src,
        );

        CampusSceneSpec spec;
        try {
          spec = campusSceneSpec(task);
        } catch (_) {
          spec = CampusSceneSpec(
            _findSetting(row['setting'] as String?),
            _findActivity(id, row['activity'] as String?),
            EventAct.talk,
            ambientLoop: CampusAmbientLoop.breathing,
            isSolo: (row['solo'] as bool?) ?? true,
          );
        }
        final isSolo = spec.isSolo;
        final npc = resolveExportNpc(task, spec);

        await _captureWidget(
          tester,
          outRoot,
          'scene_$n',
          CampusLiveEventViewport(
            task: task,
            appearance: appDefault,
            npc: npc,
            spec: spec,
            solo: isSolo,
            active: true,
          ),
          const Size(300, 128),
          frames: 10,
          stepMs: 160,
          pixelRatio: 1.5,
        );
      }

      // Synced portrait + chibi expressions
      final exprs = <(String, CampusExpression, bool, String)>[
        ('expr_neutral', CampusExpression.neutral, false, 'neutral → calm'),
        ('expr_smile', CampusExpression.smile, false, 'smile → smile'),
        ('expr_happy', CampusExpression.happyLaugh, false, 'happyLaugh → grin'),
        ('expr_triumphant', CampusExpression.triumphant, false, 'triumphant → bright'),
        ('expr_surprised', CampusExpression.surprised, false, 'surprised → surprise'),
        ('expr_tired', CampusExpression.tired, true, 'tired → tired'),
        ('expr_sad', CampusExpression.sad, true, 'sad → sad'),
        ('expr_angry', CampusExpression.angry, true, 'angry → stern'),
      ];
      for (final (id, expr, muted, label) in exprs) {
        await _captureWidget(
          tester,
          outRoot,
          id,
          _exprShowcase(appGreen, expr, mutedBlue: muted, label: label),
          const Size(320, 152),
          frames: 16,
          stepMs: 140,
          pixelRatio: 1.8,
        );
      }

      // MiniWalk chibi animations
      for (final (id, app) in [
        ('miniwalk_f07', appGreen),
        ('miniwalk_f01', appCoral),
        ('miniwalk_m01', appBlue),
      ]) {
        await _captureWidget(
          tester,
          outRoot,
          id,
          Container(
            color: const Color(0xfffdfcf8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: CampusMiniWalk(
              appearance: app,
              cue: 1,
              roamWidth: 240,
            ),
          ),
          const Size(264, 66),
          frames: 20,
          stepMs: 140,
          pixelRatio: 1.8,
        );
      }

      // Redesigned UI cards
      await _captureWidget(
        tester,
        outRoot,
        'card_settlement_success',
        _exprShowcase(appGreen, CampusExpression.smile, label: 'Success · 丝滑特效与同步表情'),
        const Size(340, 160),
        frames: 16,
        stepMs: 140,
        pixelRatio: 1.8,
      );
      await _captureWidget(
        tester,
        outRoot,
        'card_settlement_miss',
        _exprShowcase(appGreen, CampusExpression.sad, mutedBlue: true, label: 'Miss · 冷蓝丝滑消散'),
        const Size(340, 160),
        frames: 16,
        stepMs: 140,
        pixelRatio: 1.8,
      );
      await _captureWidget(
        tester,
        outRoot,
        'card_status_emerald',
        _statusCardPreview(appGreen, 'Applied Mathematics and\nComputational Sciences'),
        const Size(400, 196),
        frames: 16,
        stepMs: 140,
        pixelRatio: 1.8,
      );
      await _captureWidget(
        tester,
        outRoot,
        'card_status_azure',
        _statusCardPreview(appBlue, 'Applied Mathematics and\nComputational Sciences'),
        const Size(400, 196),
        frames: 16,
        stepMs: 140,
        pixelRatio: 1.8,
      );
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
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

    shop_file = sandbox / "lib" / "domain" / "engine" / "campus_shop_engine.dart"
    if shop_file.exists():
        txt = shop_file.read_text(encoding="utf-8")
        marker = "static List<CampusItem> _legacyOffersTail("
        idx = txt.find(marker)
        if idx != -1:
            tail = txt[idx:].replace(
                "run.weeklyShopOfferIds = [for (final item in offers) item.id];",
                "// patched in render sandbox only",
                1,
            )
            shop_file.write_text(txt[:idx] + tail, encoding="utf-8")

    (sandbox / "test" / "_export_all_437_test.dart").write_text(
        DART_EXPORT_TEST, encoding="utf-8"
    )


def _stitch_one(args):
    meta, frames_dir, gifs_dir = args
    sid = meta["key"]
    scene_frames = sorted((frames_dir / sid).glob("*.png"))
    if not scene_frames:
        return None
    imgs = [Image.open(p).convert("P", palette=Image.Palette.ADAPTIVE) for p in scene_frames]
    gif_path = gifs_dir / f"{sid}.gif"
    imgs[0].save(
        gif_path,
        save_all=True,
        append_images=imgs[1:],
        duration=meta.get("duration", 150),
        loop=0,
        optimize=True,
    )
    mid = scene_frames[len(scene_frames) // 2]
    frame_audit = audit.analyze(mid, (0.0, 0.0, 1.0, 1.0), mode=meta["mode"])
    return {
        "id": meta["id"],
        "key": sid,
        "group": meta["group"],
        "title": meta["title"],
        "setting": meta.get("setting", ""),
        "activity": meta.get("activity", ""),
        "lighting": meta.get("lighting", "daylight"),
        "note": meta.get("note", ""),
        "gif": f"gifs/{sid}.gif",
        "audit": {
            "verdict": frame_audit["verdict"],
            "scene": frame_audit["scene"],
        },
    }


def build_gifs_and_html(manifest_rows: list[dict], frames_root: Path) -> dict:
    if OUT_DIR.exists():
        shutil.rmtree(OUT_DIR)
    gifs_dir = OUT_DIR / "gifs"
    gifs_dir.mkdir(parents=True, exist_ok=True)

    tasks = []
    for row in manifest_rows:
        n = row["n"]
        lighting = row.get("lighting", "daylight")
        mode = "night" if lighting == "midnight" else ("auto" if lighting == "evening" else "day")
        tasks.append(({
            "key": f"scene_{n}",
            "id": row["id"],
            "group": row.get("group", "校园场景"),
            "title": f"#{n} {row.get('title', row['id'])} ({row['id']})",
            "setting": row.get("setting", ""),
            "activity": row.get("activity", ""),
            "lighting": lighting,
            "mode": mode,
            "duration": 160,
            "note": f"场景：{row.get('setting', '')} · 动作：{row.get('activity', '')} · 光照：{lighting}",
        }, frames_root, gifs_dir))

    for ex in EXTRA_SHOWCASES:
        tasks.append(({
            "key": ex["id"],
            "id": ex["id"],
            "group": ex["group"],
            "title": ex["title"],
            "setting": ex["group"],
            "activity": "",
            "lighting": "daylight",
            "mode": ex["mode"],
            "duration": 140,
            "note": ex["note"],
        }, frames_root, gifs_dir))

    with ThreadPoolExecutor(max_workers=os.cpu_count() or 8) as pool:
        results = [r for r in pool.map(_stitch_one, tasks) if r is not None]

    dart_scan = audit.scan_dart_colors(FLUTTER_APP / "lib" / "ui" / "widgets")
    report = {
        "total_gifs": len(results),
        "dart_scan_summary": dart_scan["summary"],
        "items": results,
    }
    (OUT_DIR / "audit_report.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )

    items_json = json.dumps(results, ensure_ascii=False)
    ds = dart_scan["summary"]
    html = f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<title>DKU 校园动画全量总集（共 {len(results)} 组）</title>
<style>
  :root {{
    --bg: #f3efe4; --card: #fdfcf8; --ink: #253630; --muted: #5f706a;
    --line: #d4cebe; --accent: #44745d; --pass: #3d755a; --warn: #a67438; --fail: #a85350;
  }}
  * {{ box-sizing: border-box; }}
  body {{ margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "Microsoft YaHei", sans-serif;
         background: var(--bg); color: var(--ink); padding: 16px; }}
  .wrap {{ max-width: 1080px; margin: 0 auto; }}
  h1 {{ font-size: 20px; margin: 0 0 6px; }}
  .sub {{ color: var(--muted); font-size: 13px; margin-bottom: 12px; }}
  .controls {{ display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 12px; align-items: center; }}
  .controls input, .controls select {{
    padding: 7px 11px; border-radius: 8px; border: 1px solid var(--line); background: #fff; font-size: 13px; color: var(--ink);
  }}
  .controls input {{ min-width: 240px; flex: 1; }}
  .stage {{ background: var(--card); border: 1px solid var(--line); border-radius: 14px; padding: 18px; }}
  .bar {{ display: flex; justify-content: space-between; align-items: center; gap: 12px; margin-bottom: 12px; flex-wrap: wrap; }}
  .title {{ font-size: 16px; font-weight: 700; }}
  .btns button {{ border: 1px solid var(--line); background: #fff; color: var(--ink);
                  padding: 7px 14px; border-radius: 8px; cursor: pointer; margin-left: 6px; font-size: 13px; font-weight: 600; }}
  .btns button:hover {{ background: #eef2ec; }}
  .img-box {{ text-align: center; background: #e8e3d5; border-radius: 10px; padding: 16px; overflow: auto; min-height: 220px; display: flex; align-items: center; justify-content: center; }}
  .img-box img {{ max-width: 100%; width: 600px; height: auto; border-radius: 8px; }}
  .img-box.zoom img {{ width: 900px; max-width: none; }}
  .note {{ margin: 12px 0; font-size: 13.5px; color: var(--muted); }}
  .metrics {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(145px, 1fr)); gap: 10px; margin-top: 10px; }}
  .m {{ background: #f2eee3; border-radius: 8px; padding: 9px; font-size: 12px; }}
  .m b {{ display: block; font-size: 15px; margin-top: 2px; }}
  .badge {{ display: inline-block; padding: 2px 8px; border-radius: 999px; color: #fff; font-size: 12px; font-weight: 700; }}
  .PASS {{ background: var(--pass); }} .WARN {{ background: var(--warn); }} .FAIL {{ background: var(--fail); }}
  .hist {{ display: flex; height: 13px; border-radius: 7px; overflow: hidden; margin-top: 10px; border: 1px solid var(--line); }}
  .hist-legend {{ display: flex; justify-content: space-between; font-size: 11.5px; color: var(--muted); margin-top: 4px; }}
</style>
</head>
<body>
<div class="wrap">
  <h1>DKU 校园动画全量总集（共 {len(results)} 组 GIF：437 全场景 + 15 表情/小人/卡片）</h1>
  <div class="sub">可直接点击「← 上一个 / 下一个 →」按钮或按键盘 <b>← / →</b> 切换；Dart 静态扫表：过饱和红 {ds["over_sat_red"]} 处 · 纯死灰 {ds["pure_neutral"]} 处 · 土橄榄灰 {ds["muddy_olive_brown"]} 处。</div>
  <div class="controls">
    <select id="groupSel" onchange="applyFilter()"></select>
    <select id="statusSel" onchange="applyFilter()">
      <option value="all">全部质检状态</option>
      <option value="PASS">仅 PASS</option>
      <option value="WARN">仅 WARN</option>
      <option value="FAIL">仅 FAIL</option>
    </select>
    <input id="searchBox" type="text" placeholder="搜索编号 / 事件ID / 标题 / 场景..." oninput="applyFilter()">
    <span id="countInfo" style="font-size:13px;color:#5f706a"></span>
  </div>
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
  </div>
</div>
<script>
const ALL_ITEMS = {items_json};
let filtered = ALL_ITEMS;
let idx = 0;

const groups = ['全部', ...Array.from(new Set(ALL_ITEMS.map(x => x.group)))];
document.getElementById('groupSel').innerHTML = groups.map(g => {{
  const c = g === '全部' ? ALL_ITEMS.length : ALL_ITEMS.filter(x => x.group === g).length;
  return `<option value="${{g}}">${{g}} (${{c}})</option>`;
}}).join('');

function applyFilter() {{
  const g = document.getElementById('groupSel').value;
  const st = document.getElementById('statusSel').value;
  const q = document.getElementById('searchBox').value.trim().toLowerCase();
  filtered = ALL_ITEMS.filter(x => {{
    if (g !== '全部' && x.group !== g) return false;
    if (st !== 'all' && x.audit.verdict.status !== st) return false;
    if (q && !(x.title + ' ' + x.id + ' ' + x.setting + ' ' + x.group).toLowerCase().includes(q)) return false;
    return true;
  }});
  idx = 0;
  document.getElementById('countInfo').textContent = `当前筛选：${{filtered.length}} 项`;
  renderStage();
}}

function renderStage() {{
  if (!filtered.length) {{
    document.getElementById('title').textContent = '无匹配项';
    document.getElementById('gif').src = '';
    return;
  }}
  const s = filtered[idx];
  document.getElementById('title').textContent = `${{idx + 1}}/${{filtered.length}} · ${{s.title}}`;
  document.getElementById('gif').src = s.gif;
  document.getElementById('note').textContent = s.note;
  const v = s.audit.verdict;
  const sc = s.audit.scene;
  document.getElementById('verdictRow').innerHTML =
    `<span class="badge ${{v.status}}">${{v.status}}</span> <span style="font-size:12.5px;color:#5f706a;margin-left:6px">分组：${{s.group}} · 模式：${{v.mode}} · 有色灰倾向：${{(sc.tinted_gray_top_hues || []).join(' / ') || '无'}}</span>`;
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
    .map(([label, pct, col]) => `<div title="${{label}} ${{pct}}%" style="width:${{pct}}%;background:${{col}}"></div>`).join('');
  document.getElementById('histLegend').innerHTML = parts
    .map(([label, pct]) => `<span>${{label}} ${{pct}}%</span>`).join('');
}}

function step(d) {{
  if (!filtered.length) return;
  idx = (idx + d + filtered.length) % filtered.length;
  renderStage();
}}
function toggleZoom() {{ document.getElementById('imgBox').classList.toggle('zoom'); }}
window.addEventListener('keydown', e => {{
  if (document.activeElement && document.activeElement.tagName === 'INPUT') return;
  if (e.key === 'ArrowLeft') step(-1);
  if (e.key === 'ArrowRight') step(1);
}});
applyFilter();
</script>
</body>
</html>
"""
    (OUT_DIR / "index.html").write_text(html, encoding="utf-8")
    return report


def build_zip() -> None:
    if OUT_ZIP.exists():
        OUT_ZIP.unlink()
    with zipfile.ZipFile(OUT_ZIP, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for path in sorted(OUT_DIR.rglob("*")):
            if path.is_file():
                zf.write(path, path.relative_to(OUT_DIR))


def main() -> None:
    manifest_rows = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    with tempfile.TemporaryDirectory(prefix="campus_all_437_") as tmp:
        tmp_path = Path(tmp)
        sandbox = tmp_path / "app"
        frames_root = tmp_path / "frames"
        sandbox.mkdir()
        copy_sandbox(sandbox)
        env = os.environ.copy()
        env["GALLERY_FRAMES_DIR"] = str(frames_root)
        env["GALLERY_MANIFEST"] = str(MANIFEST_PATH)
        cmd = [str(FLUTTER_BAT), "test", "test/_export_all_437_test.dart"]
        proc = subprocess.run(cmd, cwd=sandbox, env=env, capture_output=True, text=True)
        if proc.returncode != 0:
            print(proc.stdout)
            print(proc.stderr, file=sys.stderr)
            raise SystemExit(proc.returncode)
        report = build_gifs_and_html(manifest_rows, frames_root)
        build_zip()
        pass_cnt = sum(1 for x in report["items"] if x["audit"]["verdict"]["status"] == "PASS")
        warn_cnt = sum(1 for x in report["items"] if x["audit"]["verdict"]["status"] == "WARN")
        fail_cnt = sum(1 for x in report["items"] if x["audit"]["verdict"]["status"] == "FAIL")
        print(json.dumps({
            "folder": str(OUT_DIR),
            "zip": str(OUT_ZIP),
            "total_gifs": report["total_gifs"],
            "pass": pass_cnt,
            "warn": warn_cnt,
            "fail": fail_cnt,
        }, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
