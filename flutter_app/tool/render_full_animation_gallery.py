"""Render full animation gallery (scenes, synced portrait+chibi expressions,
mini-walk actions, NPC/faculty bindings, and redesigned cards) into
C:\\Users\\27538\\Downloads\\Campus_Full_Animation_Reviewed\\ + .zip.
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
OUT_DIR = Path.home() / "Downloads" / "Campus_Full_Animation_Reviewed"
OUT_ZIP = Path.home() / "Downloads" / "Campus_Full_Animation_Reviewed.zip"

ITEMS = [
    # 1. Core Scene Animations
    {"id": "scene_biol110", "cat": "scenes", "title": "BIOL110 课堂（教授雾蓝开衫 #7896AD）", "mode": "day", "note": "教学实验室 + 教授 f04 雾蓝开衫与象牙白内搭。"},
    {"id": "scene_late_night_dm", "cat": "scenes", "title": "Late-Night DM（浅暖石墙 #BDB6AB）", "mode": "auto", "note": "深夜私信场景，保留浅暖石墙 #BDB6AB + 深蓝青地板与木床。"},
    {"id": "scene_roommate_lamp", "cat": "scenes", "title": "深夜宿舍台灯（深青夜色阶）", "mode": "night", "note": "标准深夜宿舍灯光，压出深青蓝暗部与暖黄台灯对比。"},
    {"id": "scene_canteen_dining", "cat": "scenes", "title": "食堂大厅（对比度增强 + 莫兰迪红）", "mode": "day", "note": "暖米白墙 + 石青地 + 深绿瓷砖 + 莫兰迪豆沙红菜品。"},
    {"id": "scene_tray_return", "cat": "scenes", "title": "食堂还餐盘（Tray Return）", "mode": "day", "note": "强化窗框、沙发底座、回收台与投影暗部锚点。"},
    {"id": "scene_microwave", "cat": "scenes", "title": "食堂台面微波炉", "mode": "night", "note": "独立场景，台面上的小微波炉和转盘，不与还餐盘共用道具。"},
    {"id": "scene_takeout", "cat": "scenes", "title": "外卖柜取餐", "mode": "day", "note": "只有外卖柜事件才会出现这个设备；右侧是柜格放大画面。"},
    {"id": "scene_track_laps", "cat": "scenes", "title": "400米跑道（参考基准色盘）", "mode": "day", "note": "跑完屏幕全宽并出画，下一圈从另一端重新进入。"},
    {"id": "scene_library", "cat": "scenes", "title": "图书馆自习（Library）", "mode": "day", "note": "参考图书馆落地窗、拼色吊灯与阅览区长桌。"},
    {"id": "scene_reading_windows", "cat": "scenes", "title": "落地窗阅览区（Reading Windows）", "mode": "day", "note": "大面积采光落地窗与自习场景。"},
    {"id": "scene_tiered_hall", "cat": "scenes", "title": "阶梯大教室（Tiered Hall）", "mode": "day", "note": "讲授与听课场景，绑定课程教授。"},
    {"id": "scene_computer_class", "cat": "scenes", "title": "计算机机房（Computer Class）", "mode": "day", "note": "写代码/实验机房场景。"},
    {"id": "scene_faculty_office", "cat": "scenes", "title": "教授办公室（Faculty Office）", "mode": "day", "note": "教授答疑/科研面谈场景。"},
    {"id": "scene_cafe", "cat": "scenes", "title": "学术咖啡吧（Cafe）", "mode": "day", "note": "咖啡社交/约谈场景。"},
    {"id": "scene_drink_neck", "cat": "scenes", "title": "抬头喝咖啡（头颈衔接验证）", "mode": "day", "note": "CampusSceneActivity.drink 触发抬头伸脖子，验证新增颈部无空隙。"},
    {"id": "scene_dorm_day", "cat": "scenes", "title": "日间宿舍（Dorm Daylight）", "mode": "day", "note": "日间宿舍环境光。"},
    {"id": "scene_laundry", "cat": "scenes", "title": "洗衣房（Laundry）", "mode": "day", "note": "三台滚筒转动 + 晾衣台。"},
    {"id": "scene_lake", "cat": "scenes", "title": "学术楼前广场（Academic Building）", "mode": "day", "note": "白色连体楼、中央玻璃门、阶梯与两侧水池。"},
    {"id": "scene_cat_lane", "cat": "scenes", "title": "猫道撸猫（Cat Lane）", "mode": "day", "note": "校园猫互动与绿化步道。"},
    {"id": "scene_theatre", "cat": "scenes", "title": "剧院舞台（Theatre）", "mode": "night", "note": "先走进座位。随后只循环坐着转头、哼歌与浅色音符。"},
    {"id": "scene_lanterns", "cat": "scenes", "title": "中秋灯市（Lanterns）", "mode": "night", "note": "节日灯笼夜景。"},

    # 2. Synced Portrait + Chibi Expressions (8 moods)
    {"id": "expr_neutral", "cat": "expressions", "title": "表情同步 · 平静 (neutral → calm)", "mode": "day", "note": "立绘平静 + 轻盈星点特效 + Q版小人平静步态。"},
    {"id": "expr_smile", "cat": "expressions", "title": "表情同步 · 微笑 (smile → smile)", "mode": "day", "note": "立绘微笑 + Q版小人同步微笑、轻跳挥手与头顶小星芒。"},
    {"id": "expr_happy", "cat": "expressions", "title": "表情同步 · 大笑 (happyLaugh → grin)", "mode": "day", "note": "立绘大笑 + Q版小人同步开怀笑 + 轻跳星芒。"},
    {"id": "expr_triumphant", "cat": "expressions", "title": "表情同步 · 得意 (triumphant → bright)", "mode": "day", "note": "立绘得意闪亮 + Q版小人同步亮眼表情与庆祝动作。"},
    {"id": "expr_surprised", "cat": "expressions", "title": "表情同步 · 惊讶 (surprised → surprise)", "mode": "day", "note": "立绘惊讶 + Q版小人同步惊讶眼 + 头顶感叹号。"},
    {"id": "expr_tired", "cat": "expressions", "title": "表情同步 · 疲惫 (tired → tired)", "mode": "day", "note": "立绘疲惫 + Q版小人同步疲惫脸 + 头顶蓝色小汗滴。"},
    {"id": "expr_sad", "cat": "expressions", "title": "表情同步 · 失落 (sad → sad)", "mode": "day", "note": "立绘失落 + 柔和冷蓝特效 + Q版小人同步失落与汗滴。"},
    {"id": "expr_angry", "cat": "expressions", "title": "表情同步 · 生气 (angry → stern)", "mode": "day", "note": "立绘生气/严肃 + Q版小人同步严肃脸。"},

    # 3. Chibi MiniWalk Auto-Triggered Actions
    {"id": "miniwalk_f07", "cat": "miniwalk", "title": "Q版小人自动巡游（f07 · 绿系）", "mode": "day", "note": "CampusMiniWalk 自带随机动作（挥手/抬头/思考/轻跳）与专属小特效，已修复抬头颈部脱节。"},
    {"id": "miniwalk_f01", "cat": "miniwalk", "title": "Q版小人自动巡游（f01 · 暖珊瑚系）", "mode": "day", "note": "不同立绘外观自动同步到 Q版小人发色/瞳色/衣着。"},
    {"id": "miniwalk_m01", "cat": "miniwalk", "title": "Q版小人自动巡游（m01 · 钴蓝系）", "mode": "day", "note": "男主立绘对应的 Q版小人漫步与动作。"},

    # 4. NPC / Faculty / TA / Peer Bindings
    {"id": "npc_prof_f04", "cat": "npc", "title": "教授绑定 · f04（雾蓝开衫 + 象牙白内搭）", "mode": "day", "note": "固定绑定 _facultyOutfits[f04]，立绘与小人始终一致。"},
    {"id": "npc_prof_m15", "cat": "npc", "title": "教授绑定 · m15（深青蓝西装 + 米白内搭）", "mode": "day", "note": "固定绑定 _facultyOutfits[m15]，食堂/办公室/课堂通用。"},
    {"id": "npc_prof_m16", "cat": "npc", "title": "教授绑定 · m16（松青绿开衫 + 暖白内搭）", "mode": "day", "note": "固定绑定 _facultyOutfits[m16]，与食堂背景明度清晰分离。"},
    {"id": "npc_ta_help", "cat": "npc", "title": "助教 TA 绑定（ta:help）", "mode": "day", "note": "走年轻自然发色池与 _taOutfitIndices，不触发教授放大与灰发。"},
    {"id": "npc_peer_maya", "cat": "npc", "title": "具名同学绑定（peer:maya）", "mode": "day", "note": "featuredPeer=true，直接复用立绘原生 spritePalette 与 wardrobe。"},

    # 5. Redesigned UI Cards (Settlement & Alex Status Card)
    {"id": "card_settlement_success", "cat": "cards", "title": "新版结算卡 · Success（排版 + 同步表情）", "mode": "day", "note": "无恐怖大绿圈、无溢出、小人居中不撞肩、表情与立绘 100% 同步。"},
    {"id": "card_settlement_miss", "cat": "cards", "title": "新版结算卡 · Miss（冷蓝情绪 + 同步失落）", "mode": "day", "note": "失败态切换柔和冷蓝粒子，小人同步失落表情与头顶汗滴。"},
    {"id": "card_status_emerald", "cat": "cards", "title": "新版 Alex 档案卡（绿系角色主色调）", "mode": "day", "note": "文字重心居中抬正、更干净象牙白底 #FDFCF8、角色主题色花纹与竖条。"},
    {"id": "card_status_azure", "cat": "cards", "title": "新版 Alex 档案卡（钴蓝系角色主色调）", "mode": "day", "note": "切换不同主角立绘时，面板左条/双弧/点阵自动跟随角色主色调切换。"},
]

DART_EXPORT_TEST = r'''import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_portrait_reactions.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_character_fx_palette.dart';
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
  int frames = 18,
  int stepMs = 120,
  double pixelRatio = 2.0,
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
  await tester.pump(const Duration(milliseconds: 220));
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
                    duration: const Duration(milliseconds: 2200),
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

void main() {
  testWidgets('export full animation gallery', (tester) async {
    final outRoot = Directory(Platform.environment['GALLERY_FRAMES_DIR']!);
    outRoot.createSync(recursive: true);

    await tester.runAsync(() async {
      for (final (family, path) in [
        ('MaterialIcons', Platform.environment['GALLERY_MATERIAL_FONT']!),
        ('CampusTitle', 'assets/fonts/CampusTitle-Black.ttf'),
      ]) {
        final loader = FontLoader(family)
          ..addFont(File(path).readAsBytes().then(ByteData.sublistView));
        await loader.load();
      }
    });
    final run = CampusRun.fresh(306);
    const appGreen = CampusAppearance(portraitLook: CampusPortraitLook.f07);
    const appCoral = CampusAppearance(portraitLook: CampusPortraitLook.f01);
    const appBlue = CampusAppearance(portraitLook: CampusPortraitLook.m01);

    final scenes = <(String, CampusTask, CampusSceneSpec?, CampusNpcStyle?)>[
      ('scene_biol110', const CampusTask('classroom:BIOL110', ('BIOL110', 'BIOL110'), ('', ''), 'academic', 1, 0, course: 'BIOL110'), null, const CampusNpcStyle(101, true, namedPortrait: CampusPortraitLook.f04)),
      ('scene_late_night_dm', const CampusTask('ev_midnight_dm', ('Late-Night DM', '深夜私信'), ('Late at night.', ''), 'life', 1, 0), null, null),
      ('scene_roommate_lamp', const CampusTask('roommate_late_lamp', ('Late Lamp', '深夜台灯'), ('Late at night.', ''), 'life', 1, 0), null, campusPersonStyle(run, 'contact-roommate')),
      ('scene_canteen_dining', const CampusTask('dining:noodles', ('Canteen', '食堂面档'), ('', ''), 'life', 1, 0), null, null),
      ('scene_tray_return', const CampusTask('arcadeSnake', ('Tray Return', '还餐盘'), ('', ''), 'life', 1, 0), null, null),
      ('scene_microwave', const CampusTask('canteen_microwave_rewind', ('Microwave', '食堂微波炉'), ('', ''), 'life', 1, 0), null, null),
      ('scene_takeout', const CampusTask('takeout', ('Takeout', '外卖柜取餐'), ('', ''), 'life', 1, 0), null, null),
      ('scene_track_laps', const CampusTask('trackLaps', ('Track', '跑道'), ('', ''), 'life', 1, 0), null, null),
      ('scene_library', const CampusTask('makeupReview', ('Library', '图书馆'), ('', ''), 'academic', 1, 0), null, null),
      ('scene_reading_windows', const CampusTask('rw_preview', ('Reading', '落地窗'), ('', ''), 'academic', 1, 0), const CampusSceneSpec(CampusSetting.readingWindows, CampusSceneActivity.write, EventAct.homework, ambientLoop: CampusAmbientLoop.breathing, isSolo: true), null),
      ('scene_tiered_hall', const CampusTask('classroom:CS101', ('CS101', '阶梯教室'), ('', ''), 'academic', 1, 0, course: 'CS101'), const CampusSceneSpec(CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk, ambientLoop: CampusAmbientLoop.breathing, isSolo: false), const CampusNpcStyle(202, true, namedPortrait: CampusPortraitLook.m15)),
      ('scene_computer_class', const CampusTask('comp_preview', ('Lab', '机房'), ('', ''), 'academic', 1, 0), const CampusSceneSpec(CampusSetting.computerClass, CampusSceneActivity.compute, EventAct.lab, ambientLoop: CampusAmbientLoop.breathing, isSolo: true), null),
      ('scene_faculty_office', const CampusTask('contact', ('Office', '教授办公室'), ('', ''), 'academic', 1, 0), const CampusSceneSpec(CampusSetting.facultyOffice, CampusSceneActivity.mentor, EventAct.chat, ambientLoop: CampusAmbientLoop.breathing, isSolo: false), const CampusNpcStyle(303, true, namedPortrait: CampusPortraitLook.m16)),
      ('scene_cafe', const CampusTask('profCoffee', ('Cafe', '咖啡吧'), ('', ''), 'social', 1, 0), const CampusSceneSpec(CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat, ambientLoop: CampusAmbientLoop.breathing, isSolo: false), const CampusNpcStyle(202, true, namedPortrait: CampusPortraitLook.m15)),
      ('scene_drink_neck', const CampusTask('extra_iced_coffee', ('Drink', '抬头喝咖啡'), ('', ''), 'social', 1, 0), null, campusPersonStyle(run, 'contact-crush')),
      ('scene_dorm_day', const CampusTask('dorm_day', ('Dorm', '日间宿舍'), ('', ''), 'life', 1, 0), const CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework, ambientLoop: CampusAmbientLoop.breathing, isSolo: true), null),
      ('scene_laundry', const CampusTask('washer', ('Laundry', '洗衣房'), ('', ''), 'life', 1, 0), null, null),
      ('scene_lake', const CampusTask('dateWalk', ('AB plaza', '学术楼前广场'), ('', ''), 'social', 1, 0), null, campusPersonStyle(run, 'peer:maya')),
      ('scene_cat_lane', const CampusTask('cat', ('Cat', '猫道'), ('', ''), 'life', 1, 0), null, null),
      ('scene_theatre', const CampusTask('clubMusical', ('Theatre', '剧院'), ('', ''), 'social', 1, 0), null, campusPersonStyle(run, 'peer:maya')),
      ('scene_lanterns', const CampusTask('midAutumn', ('Lanterns', '灯市'), ('', ''), 'social', 1, 0), null, campusPersonStyle(run, 'peer:zhou')),
    ];

    for (final (id, task, spec, npc) in scenes) {
      await _captureWidget(
        tester,
        outRoot,
        id,
        CampusLiveEventViewport(
          task: task,
          appearance: appGreen,
          npc: npc,
          spec: spec,
          solo: npc == null,
          active: true,
          reduced: false,
        ),
        const Size(300, 128),
        stepMs: 100,
        frames: switch (id) {
          'scene_track_laps' => 46,
          'scene_theatre' => 72,
          'scene_tray_return' => 65,
          _ => 54,
        },
      );
    }

    // 2. Synced portrait + chibi expressions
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
      );
    }

    // 3. MiniWalk chibi animations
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
        frames: 24,
        stepMs: 140,
      );
    }

    // 4. NPC & Faculty showcase
    final npcs = <(String, CampusTask, CampusSceneSpec, CampusNpcStyle)>[
      ('npc_prof_f04', const CampusTask('classroom:BIOL110', ('Prof f04', ''), ('', ''), 'academic', 1, 0, course: 'BIOL110'), const CampusSceneSpec(CampusSetting.teachingLab, CampusSceneActivity.listen, EventAct.talk, ambientLoop: CampusAmbientLoop.breathing, isSolo: false), const CampusNpcStyle(101, true, namedPortrait: CampusPortraitLook.f04)),
      ('npc_prof_m15', const CampusTask('profCoffee', ('Prof m15', ''), ('', ''), 'social', 1, 0), const CampusSceneSpec(CampusSetting.facultyOffice, CampusSceneActivity.mentor, EventAct.chat, ambientLoop: CampusAmbientLoop.breathing, isSolo: false), const CampusNpcStyle(202, true, namedPortrait: CampusPortraitLook.m15)),
      ('npc_prof_m16', const CampusTask('profLunch', ('Prof m16', ''), ('', ''), 'social', 1, 0), const CampusSceneSpec(CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal, ambientLoop: CampusAmbientLoop.breathing, isSolo: false), const CampusNpcStyle(303, true, namedPortrait: CampusPortraitLook.m16)),
      ('npc_ta_help', const CampusTask('help', ('TA', ''), ('', ''), 'academic', 1, 0), const CampusSceneSpec(CampusSetting.seminarRoom, CampusSceneActivity.mentor, EventAct.chat, ambientLoop: CampusAmbientLoop.breathing, isSolo: false), campusPersonStyle(run, 'ta:help')),
      ('npc_peer_maya', const CampusTask('peerInvite:1:maya:cafe', ('Maya', ''), ('', ''), 'social', 1, 0), const CampusSceneSpec(CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat, ambientLoop: CampusAmbientLoop.breathing, isSolo: false), campusPersonStyle(run, 'peer:maya')),
    ];
    for (final (id, task, spec, npc) in npcs) {
      await _captureWidget(
        tester,
        outRoot,
        id,
        CampusLiveEventViewport(
          task: task,
          appearance: appGreen,
          npc: npc,
          spec: spec,
          active: true,
          reduced: false,
        ),
        const Size(300, 128),
        frames: 14,
      );
    }

    // 5. Redesigned UI cards
    await _captureWidget(
      tester,
      outRoot,
      'card_settlement_success',
      _exprShowcase(appGreen, CampusExpression.smile, label: 'Success · 表情与特效同步'),
      const Size(340, 160),
      frames: 16,
    );
    await _captureWidget(
      tester,
      outRoot,
      'card_settlement_miss',
      _exprShowcase(appGreen, CampusExpression.sad, mutedBlue: true, label: 'Miss · 冷蓝特效 + 同步失落'),
      const Size(340, 160),
      frames: 16,
    );
    await _captureWidget(
      tester,
      outRoot,
      'card_status_emerald',
      _statusCardPreview(appGreen, 'Applied Mathematics and\nComputational Sciences'),
      const Size(400, 196),
      frames: 16,
    );
    await _captureWidget(
      tester,
      outRoot,
      'card_status_azure',
      _statusCardPreview(appBlue, 'Applied Mathematics and\nComputational Sciences'),
      const Size(400, 196),
      frames: 16,
    );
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

    (sandbox / "test" / "_export_full_gallery_test.dart").write_text(
        DART_EXPORT_TEST, encoding="utf-8"
    )


def build_gifs_and_audit(frames_root: Path) -> dict:
    gifs_dir = OUT_DIR / "gifs"
    gifs_dir.mkdir(parents=True, exist_ok=True)

    report = {
        "dart_scan": audit.scan_dart_colors(FLUTTER_APP / "lib" / "ui" / "widgets"),
        "items": [],
    }
    for meta in ITEMS:
        sid = meta["id"]
        scene_frames = sorted((frames_root / sid).glob("*.png"))
        if not scene_frames:
            raise RuntimeError(f"Missing frames for {sid}")
        imgs = [Image.open(p).convert("P", palette=Image.Palette.ADAPTIVE) for p in scene_frames]
        gif_path = gifs_dir / f"{sid}.gif"
        imgs[0].save(
            gif_path,
            save_all=True,
            append_images=imgs[1:],
            duration=(100 if meta['cat'] == 'scenes' else
                      140 if meta['cat'] == 'miniwalk' else 120),
            loop=0,
            disposal=2,
            optimize=False,
        )
        if sid == 'scene_theatre':
            # GIF cannot repeat only its tail. The HTML plays the entrance
            # once, then switches to the separately encoded seated loop.
            intro = gifs_dir / 'scene_theatre_intro.gif'
            imgs[0].save(intro, save_all=True, append_images=imgs[1:18],
                         duration=100, disposal=2, optimize=False)
            seated = imgs[18:72]
            seated[0].save(gif_path, save_all=True, append_images=seated[1:],
                           duration=100, loop=0, disposal=2, optimize=False)
        mid = scene_frames[len(scene_frames) // 2]
        frame_audit = audit.analyze(mid, (0.0, 0.0, 1.0, 1.0), mode=meta["mode"])
        report["items"].append({
            **meta,
            "gif": f"gifs/{sid}.gif",
            "frames": len(scene_frames),
            "intro": "gifs/scene_theatre_intro.gif" if sid == "scene_theatre" else None,
            "audit": frame_audit,
        })

    (OUT_DIR / "audit_report.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    return report


def build_html(report: dict) -> None:
    items_json = json.dumps(report["items"], ensure_ascii=False)
    dart_summary = report["dart_scan"]["summary"]
    html = f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<title>DKU 校园动画全集 · 场景 / 表情同步 / 小人 / NPC / 卡片预览</title>
<style>
  :root {{
    --bg: #f3efe4; --card: #fdfcf8; --ink: #253630; --muted: #5f706a;
    --line: #d4cebe; --accent: #44745d; --pass: #3d755a; --warn: #a67438; --fail: #a85350;
  }}
  * {{ box-sizing: border-box; }}
  body {{ margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "Microsoft YaHei", sans-serif;
         background: var(--bg); color: var(--ink); padding: 18px; }}
  .wrap {{ max-width: 1020px; margin: 0 auto; }}
  h1 {{ font-size: 20px; margin: 0 0 6px; }}
  .sub {{ color: var(--muted); font-size: 13px; margin-bottom: 12px; }}
  .tabs {{ display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 12px; }}
  .tab {{ border: 1px solid var(--line); background: var(--card); color: var(--ink);
          padding: 7px 14px; border-radius: 10px; cursor: pointer; font-size: 13px; font-weight: 600; }}
  .tab.active {{ background: var(--accent); color: #fff; border-color: var(--accent); }}
  .pills {{ display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 14px; max-height: 112px; overflow: auto; }}
  .pill {{ border: 1px solid var(--line); background: #fff; color: var(--ink);
           padding: 4px 10px; border-radius: 999px; cursor: pointer; font-size: 12px; }}
  .pill.active {{ background: var(--ink); color: #fff; border-color: var(--ink); }}
  .stage {{ background: var(--card); border: 1px solid var(--line); border-radius: 14px; padding: 18px; }}
  .bar {{ display: flex; justify-content: space-between; align-items: center; gap: 12px; margin-bottom: 12px; flex-wrap: wrap; }}
  .title {{ font-size: 16px; font-weight: 700; }}
  .btns button {{ border: 1px solid var(--line); background: #fff; color: var(--ink);
                  padding: 7px 14px; border-radius: 8px; cursor: pointer; margin-left: 6px; font-size: 13px; font-weight: 600; }}
  .btns button:hover {{ background: #eef2ec; }}
  .img-box {{ text-align: center; background: #e8e3d5; border-radius: 10px; padding: 16px; overflow: auto; min-height: 220px; display: flex; align-items: center; justify-content: center; }}
  .img-box img {{ max-width: 100%; width: 620px; height: auto; border-radius: 8px; }}
  .img-box.zoom img {{ width: 920px; max-width: none; }}
  .note {{ margin: 12px 0; font-size: 13.5px; color: var(--muted); }}
  .metrics {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(145px, 1fr)); gap: 10px; margin-top: 12px; }}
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
  <h1>DKU 校园动画全集预览（共 {len(report["items"])} 组动图）</h1>
  <div class="sub">可直接点击「← 上一个 / 下一个 →」按钮或按键盘 <b>← / →</b> 切换；Dart 静态色表：过饱和红 {dart_summary["over_sat_red"]} 处 · 纯死灰 {dart_summary["pure_neutral"]} 处 · 土橄榄灰 {dart_summary["muddy_olive_brown"]} 处。</div>
  <div class="tabs" id="tabs"></div>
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
  </div>
</div>
<script>
const ALL_ITEMS = {items_json};
const CATS = [
  ['all', '全部'],
  ['scenes', '场景动画'],
  ['expressions', '立绘+小人表情同步'],
  ['miniwalk', 'Q版小人巡游'],
  ['npc', '教授/TA/NPC绑定'],
  ['cards', '新版卡片排版'],
];
let currentCat = 'all';
let filtered = ALL_ITEMS;
let idx = 0;
let introTimer;

function setCat(cat) {{
  currentCat = cat;
  filtered = cat === 'all' ? ALL_ITEMS : ALL_ITEMS.filter(x => x.cat === cat);
  idx = 0;
  renderTabs();
  renderPills();
  renderStage();
}}

function renderTabs() {{
  document.getElementById('tabs').innerHTML = CATS.map(([k, label]) => {{
    const count = k === 'all' ? ALL_ITEMS.length : ALL_ITEMS.filter(x => x.cat === k).length;
    return `<button class="tab ${{k === currentCat ? 'active' : ''}}" onclick="setCat('${{k}}')">${{label}} (${{count}})</button>`;
  }}).join('');
}}

function renderPills() {{
  document.getElementById('pills').innerHTML = filtered.map((s, i) =>
    `<button class="pill ${{i === idx ? 'active' : ''}}" onclick="idx=${{i}};renderPills();renderStage()">${{i + 1}}. ${{s.title.split('（')[0]}}</button>`
  ).join('');
}}

function renderStage() {{
  const s = filtered[idx];
  document.getElementById('title').textContent = `${{idx + 1}}/${{filtered.length}} · ${{s.title}}`;
  clearTimeout(introTimer);
  const image = document.getElementById('gif');
  image.src = s.intro || s.gif;
  if (s.intro) {{
    image.onload = () => {{
      image.onload = null;
      introTimer = setTimeout(() => {{ image.src = s.gif; }}, 1800);
    }};
  }} else {{
    image.onload = null;
  }}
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
    .map(([label, pct, col]) => `<div title="${{label}} ${{pct}}%" style="width:${{pct}}%;background:${{col}}"></div>`).join('');
  document.getElementById('histLegend').innerHTML = parts
    .map(([label, pct]) => `<span>${{label}} ${{pct}}%</span>`).join('');
}}

function step(d) {{
  idx = (idx + d + filtered.length) % filtered.length;
  renderPills();
  renderStage();
}}
function toggleZoom() {{ document.getElementById('imgBox').classList.toggle('zoom'); }}
window.addEventListener('keydown', e => {{
  if (e.key === 'ArrowLeft') step(-1);
  if (e.key === 'ArrowRight') step(1);
}});
setCat('all');
</script>
</body>
</html>
"""
    (OUT_DIR / "index.html").write_text(html, encoding="utf-8")


def build_zip() -> None:
    with zipfile.ZipFile(OUT_ZIP, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for path in sorted(OUT_DIR.rglob("*")):
            if path.is_file():
                zf.write(path, path.relative_to(OUT_DIR))


def main() -> None:
    with tempfile.TemporaryDirectory(prefix="campus_full_gallery_") as tmp:
        tmp_path = Path(tmp)
        sandbox = tmp_path / "app"
        frames_root = tmp_path / "frames"
        sandbox.mkdir()
        copy_sandbox(sandbox)
        env = os.environ.copy()
        env["GALLERY_FRAMES_DIR"] = str(frames_root)
        env["GALLERY_MATERIAL_FONT"] = str(FLUTTER_BAT.parent / "cache" /
            "artifacts" / "material_fonts" / "materialicons-regular.otf")
        cmd = [str(FLUTTER_BAT), "test", "--no-pub", "test/_export_full_gallery_test.dart"]
        proc = subprocess.run(cmd, cwd=sandbox, env=env, capture_output=True, text=True)
        if proc.returncode != 0:
            print(proc.stdout)
            print(proc.stderr, file=sys.stderr)
            raise SystemExit(proc.returncode)
        report = build_gifs_and_audit(frames_root)
        build_html(report)
        build_zip()
        print(json.dumps({
            "folder": str(OUT_DIR),
            "zip": str(OUT_ZIP),
            "total_gifs": len(report["items"]),
        }, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
