"""Render Chinese & International NPC roster cards + live campus scenes into Downloads.

Outputs PNGs + an interactive index.html viewer to:
  ~/Downloads/Campus_NPC_Palette_Preview/
"""
from __future__ import annotations

import json
import os
from pathlib import Path
import subprocess
import sys

FLUTTER_APP = Path(__file__).resolve().parent.parent
FLUTTER_BAT = Path(r"E:\flutter\bin\flutter.bat")
OUT_DIR = Path.home() / "Downloads" / "Campus_NPC_Palette_Preview"
TMP_TEST = FLUTTER_APP / "test" / "_tmp_render_npc_palette_preview_test.dart"

DART_RENDERER = r'''import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

String _slotLabel(String slot) => switch (slot) {
      'che' => 'Peer · CS',
      'maya' => 'Peer · Media',
      'he' => 'Peer · EnvSci',
      'yan' => 'Peer · Visual',
      'zhou' => 'Peer · Econ',
      'roommate' => 'Roommate',
      'study_partner' => 'Study Buddy',
      'rival' => 'Research Buddy',
      'senior' => 'Senior',
      'mentor_club' => 'Club Friend',
      'crush' => 'Crush',
      _ => slot,
    };

String _heritageLabel(CampusNpcHeritage h) => switch (h) {
      CampusNpcHeritage.eastAsian => 'Chinese',
      CampusNpcHeritage.nordicBlonde => 'Nordic Blonde',
      CampusNpcHeritage.warmChestnut => 'Warm Chestnut',
      CampusNpcHeritage.auburnCopper => 'Auburn Copper',
      CampusNpcHeritage.oliveBrunette => 'Olive Brunette',
      CampusNpcHeritage.southAsian => 'South Asian',
      CampusNpcHeritage.afroDeep => 'Afro Deep',
    };

Widget _swatch(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xff354840), width: 0.8),
          ),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            color: Color(0xff4c5b54),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

Widget _npcCard({
  required String nameEn,
  required String nameZh,
  required String subtitle,
  required String badge,
  required bool isIntl,
  required CampusNpcStyle style,
  CampusBond bond = CampusBond.friendship,
}) {
  return Container(
    width: 176,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xfffcf9f2),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: isIntl ? const Color(0xff3c6b66) : const Color(0xffc9c0ae),
        width: isIntl ? 1.5 : 1.0,
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isIntl
                    ? const Color(0xffdfeeea)
                    : const Color(0xffefe8d8),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: isIntl
                      ? const Color(0xff23514b)
                      : const Color(0xff6b563c),
                ),
              ),
            ),
            Text(
              style.isWoman ? 'F' : 'M',
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: Color(0xff52635b),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: isIntl
                ? const Color(0xffe8f0ec)
                : const Color(0xfff1ece0),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: CampusContactAvatar(
            bond,
            size: 84,
            npc: style,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          nameEn,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: Color(0xff24332d),
          ),
        ),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 9.5,
            color: Color(0xff5d6b64),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 3,
          alignment: WrapAlignment.center,
          children: [
            _swatch(style.skin, 'Skin'),
            _swatch(style.hair, 'Hair'),
            _swatch(style.shirt, 'Top'),
          ],
        ),
      ],
    ),
  );
}

Future<void> _captureWidget(
  WidgetTester tester,
  Widget child,
  Size surfaceSize,
  File outFile, {
  double pixelRatio = 2.0,
}) async {
  final key = GlobalKey();
  await tester.binding.setSurfaceSize(surfaceSize);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xfff4efe4),
        body: Center(
          child: RepaintBoundary(
            key: key,
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 180));
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: pixelRatio));
  final data = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  image!.dispose();
  outFile.writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  testWidgets('render npc roster & scene previews', (tester) async {
    final outDir = Directory(Platform.environment['NPC_PREVIEW_OUT_DIR']!);
    outDir.createSync(recursive: true);
    final manifest = <String, dynamic>{'seeds': <String, dynamic>{}, 'palettes': <dynamic>[]};

    // 1. Render full 11-classmate roster sheets for Seed 42 and Seed 108.
    for (final seed in [42, 108]) {
      final run = CampusRun.fresh(seed);
      final cards = <Widget>[];
      final seedRows = <Map<String, dynamic>>[];
      for (final slot in CampusClassmateRoster.canonicalSlots) {
        final identity = run.classmateIdentity(slot);
        final styleKey = slot == 'crush'
            ? 'contact-crush'
            : campusRecurringContacts.containsKey(slot)
                ? 'contact-$slot'
                : 'peer:$slot';
        final style = campusPersonStyle(run, styleKey);
        seedRows.add({
          'slot': slot,
          'en': identity.en,
          'zh': identity.zh,
          'gender': style.isWoman ? 'F' : 'M',
          'heritage': identity.heritage.name,
          'skin': _hex(style.skin),
          'hair': _hex(style.hair),
          'shirt': _hex(style.shirt),
        });
        cards.add(_npcCard(
          nameEn: identity.en,
          nameZh: identity.zh,
          subtitle: _slotLabel(slot),
          badge: _heritageLabel(identity.heritage),
          isIntl: identity.heritage.isInternational,
          style: style,
          bond: slot == 'crush' ? CampusBond.romance : CampusBond.friendship,
        ));
      }
      manifest['seeds']['$seed'] = seedRows;

      final sheet = Container(
        width: 1120,
        padding: const EdgeInsets.all(20),
        color: const Color(0xfff4efe4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DKU Classmate Roster Preview · Seed $seed (11 Unique Chinese + International NPCs)',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xff23332d),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: cards,
            ),
          ],
        ),
      );
      await _captureWidget(
        tester,
        sheet,
        const Size(1160, 760),
        File('${outDir.path}${Platform.pathSeparator}npc_roster_seed$seed.png'),
      );
    }

    // 2. Render all 6 International Heritage Palettes (1F + 1M each = 12 students).
    final paletteCards = <Widget>[];
    final intlHeritages = [
      CampusNpcHeritage.nordicBlonde,
      CampusNpcHeritage.warmChestnut,
      CampusNpcHeritage.auburnCopper,
      CampusNpcHeritage.oliveBrunette,
      CampusNpcHeritage.southAsian,
      CampusNpcHeritage.afroDeep,
    ];
    var idx = 0;
    for (final h in intlHeritages) {
      final woman = CampusClassmateRoster.internationalStudents
          .firstWhere((s) => s.heritage == h && s.isWoman == true);
      final man = CampusClassmateRoster.internationalStudents
          .firstWhere((s) => s.heritage == h && s.isWoman == false);
      for (final student in [woman, man]) {
        final style = CampusNpcStyle(
          1200 + idx * 19742 + (student.isWoman == true ? 1 : 0),
          false,
          heritage: h,
          classmateShirt: CampusClassmateShirt.forName(student.en),
        );
        idx++;
        manifest['palettes'].add({
          'en': student.en,
          'zh': student.zh,
          'heritage': h.name,
          'gender': style.isWoman ? 'F' : 'M',
          'skin': _hex(style.skin),
          'hair': _hex(style.hair),
          'iris': style.iris != null ? _hex(style.iris!) : '',
          'shirt': _hex(style.shirt),
        });
        paletteCards.add(_npcCard(
          nameEn: student.en,
          nameZh: student.zh,
          subtitle: '${_hex(style.skin)} · ${_hex(style.hair)}',
          badge: _heritageLabel(h),
          isIntl: true,
          style: style,
        ));
      }
    }

    final paletteSheet = Container(
      width: 1120,
      padding: const EdgeInsets.all(20),
      color: const Color(0xfff4efe4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'International Classmate Palettes (All 6 Heritage Groups · F & M Pair)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xff23332d),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: paletteCards,
          ),
        ],
      ),
    );
    await _captureWidget(
      tester,
      paletteSheet,
      const Size(1160, 760),
      File('${outDir.path}${Platform.pathSeparator}international_palettes_all6.png'),
    );

    // 3. Render 4 live campus scenes with international classmates & professor.
    final run42 = CampusRun.fresh(42);
    const appearance = CampusAppearance();
    final intlWomanSlot = CampusClassmateRoster.canonicalSlots.firstWhere(
      (s) => run42.classmateHeritage(s).isInternational && run42.classmateIsWoman(s) == true,
    );
    final intlManSlot = CampusClassmateRoster.canonicalSlots.firstWhere(
      (s) => run42.classmateHeritage(s).isInternational && run42.classmateIsWoman(s) == false,
    );

    final scenes = <(String, String, CampusTask, CampusNpcStyle)>[
      (
        'scene_canteen_intl_woman',
        'Canteen with ${run42.classmateName(intlWomanSlot).$1}',
        const CampusTask('peerMeal', ('Lunch Together', '一起吃午饭'), ('', ''), 'social', 1, 0),
        campusPersonStyle(
          run42,
          campusRecurringContacts.containsKey(intlWomanSlot)
              ? 'contact-$intlWomanSlot'
              : 'peer:$intlWomanSlot',
        ),
      ),
      (
        'scene_lab_intl_man',
        'IB Lab with ${run42.classmateName(intlManSlot).$1}',
        const CampusTask('lab', ('IB Lab', 'IB 实验室'), ('', ''), 'research', 1, 0),
        campusPersonStyle(
          run42,
          campusRecurringContacts.containsKey(intlManSlot)
              ? 'contact-$intlManSlot'
              : 'peer:$intlManSlot',
        ),
      ),
      (
        'scene_dorm_roommate',
        'Dorm with Roommate ${run42.classmateName('roommate').$1}',
        const CampusTask('dormCoop', ('Dorm Co-op', '宿舍联机'), ('', ''), 'social', 1, 0),
        campusPersonStyle(run42, 'contact-roommate'),
      ),
      (
        'scene_classroom_intl_prof',
        'Classroom · Prof. Eleanor Bennett',
        const CampusTask('classroom:COMPSCI306', ('COMPSCI306', 'COMPSCI306'), ('', ''), 'academic', 1, 0, course: 'COMPSCI306'),
        campusPersonStyle(run42, 'professor:Eleanor Bennett'),
      ),
    ];

    for (final (id, title, task, npc) in scenes) {
      final sceneWidget = Container(
        width: 340,
        padding: const EdgeInsets.all(12),
        color: const Color(0xfff4efe4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xff24332d),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 316,
              height: 136,
              child: CampusLiveEventViewport(
                task: task,
                appearance: appearance,
                npc: npc,
                solo: false,
                active: true,
                reduced: false,
              ),
            ),
          ],
        ),
      );
      await _captureWidget(
        tester,
        sceneWidget,
        const Size(360, 220),
        File('${outDir.path}${Platform.pathSeparator}$id.png'),
        pixelRatio: 2.5,
      );
    }

    File('${outDir.path}${Platform.pathSeparator}manifest.json')
        .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(manifest));
  });
}
'''


def build_html(out_dir: Path) -> None:
    manifest = json.loads((out_dir / "manifest.json").read_text(encoding="utf-8"))

    def seed_table(seed: str) -> str:
        rows = manifest["seeds"][seed]
        trs = []
        for r in rows:
            tag = "外籍" if r["heritage"] != "eastAsian" else "中国(小+姓)"
            trs.append(
                f"<tr><td>{r['slot']}</td><td><b>{r['zh']}</b> / {r['en']}</td>"
                f"<td>{r['gender']}</td><td>{tag} ({r['heritage']})</td>"
                f"<td><span class='dot' style='background:{r['skin']}'></span>{r['skin']}</td>"
                f"<td><span class='dot' style='background:{r['hair']}'></span>{r['hair']}</td>"
                f"<td><span class='dot' style='background:{r['shirt']}'></span>{r['shirt']}</td></tr>"
            )
        return (
            "<table><thead><tr><th>槽位</th><th>双语名</th><th>性别</th>"
            "<th>出身/配色组</th><th>肤色</th><th>发色</th><th>上衣</th></tr></thead>"
            f"<tbody>{''.join(trs)}</tbody></table>"
        )

    html = f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<title>DKU 中外同学与外籍配色预览</title>
<style>
  body {{ font-family: "Microsoft YaHei", system-ui, sans-serif; background:#f4efe4; color:#23332d; max-width:1200px; margin:24px auto; padding:0 16px; }}
  h1 {{ margin-bottom:4px; }}
  p.sub {{ color:#52635b; margin-top:0; }}
  section {{ background:#fcf9f2; border:1px solid #d4cab8; border-radius:16px; padding:18px; margin:18px 0; }}
  img.sheet {{ width:100%; border-radius:12px; border:1px solid #ddd3c2; }}
  .scenes {{ display:grid; grid-template-columns:repeat(2, minmax(0, 1fr)); gap:14px; }}
  .scenes img {{ width:100%; border-radius:12px; border:1px solid #ddd3c2; }}
  table {{ width:100%; border-collapse:collapse; margin-top:12px; font-size:13px; }}
  th, td {{ border-bottom:1px solid #e6decb; padding:6px 8px; text-align:left; }}
  th {{ color:#4b5c55; font-weight:700; }}
  .dot {{ display:inline-block; width:11px; height:11px; border-radius:50%; border:1px solid #354840; margin-right:5px; vertical-align:middle; }}
</style>
</head>
<body>
  <h1>DKU 中外同学名录 &amp; 外籍配色预览</h1>
  <p class="sub">自动渲染自当前 flutter_app 实机小人绘制脚本（CampusContactAvatar + CampusLiveEventViewport）</p>

  <section>
    <h2>1. 全部 6 组外籍同学配色（每组 1 女 1 男）</h2>
    <img class="sheet" src="international_palettes_all6.png" alt="International Palettes">
  </section>

  <section>
    <h2>2. 实景同框效果（外籍同学 / 室友 / 外籍教授）</h2>
    <div class="scenes">
      <img src="scene_canteen_intl_woman.png" alt="Canteen International Woman">
      <img src="scene_lab_intl_man.png" alt="Lab International Man">
      <img src="scene_dorm_roommate.png" alt="Dorm Roommate">
      <img src="scene_classroom_intl_prof.png" alt="Classroom International Prof">
    </div>
  </section>

  <section>
    <h2>3. 存档 Seed 42 · 11 位中外同学（中英对照 + 配色明细）</h2>
    <img class="sheet" src="npc_roster_seed42.png" alt="Seed 42">
    {seed_table("42")}
  </section>

  <section>
    <h2>4. 存档 Seed 108 · 11 位中外同学（跨档随机对比）</h2>
    <img class="sheet" src="npc_roster_seed108.png" alt="Seed 108">
    {seed_table("108")}
  </section>
</body>
</html>
"""
    (out_dir / "index.html").write_text(html, encoding="utf-8")


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    TMP_TEST.write_text(DART_RENDERER, encoding="utf-8")
    env = os.environ.copy()
    env["NPC_PREVIEW_OUT_DIR"] = str(OUT_DIR)
    try:
        cmd = [str(FLUTTER_BAT), "test", str(TMP_TEST.relative_to(FLUTTER_APP))]
        proc = subprocess.run(cmd, cwd=str(FLUTTER_APP), env=env, capture_output=True, text=True)
        print(proc.stdout)
        if proc.returncode != 0:
            print(proc.stderr, file=sys.stderr)
            sys.exit(proc.returncode)
    finally:
        if TMP_TEST.exists():
            TMP_TEST.unlink()
    build_html(OUT_DIR)
    print(f"RENDERED_OK -> {OUT_DIR}")


if __name__ == "__main__":
    main()
