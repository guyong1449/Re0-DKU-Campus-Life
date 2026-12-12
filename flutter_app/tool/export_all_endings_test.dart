import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_career.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_career_report.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_export.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _ExportTarget {
  const _ExportTarget(
    this.endingId, {
    this.routeId,
    this.variantKey,
    this.expectedSceneKey,
  });

  final String endingId;
  final String? routeId;
  final String? variantKey;
  final String? expectedSceneKey;

  String get fileSlug =>
      variantKey == null ? endingId : '${endingId}_$variantKey';
}

const _multiBranchTargets = <String, List<_ExportTarget>>{
  'if_sloth': [
    _ExportTarget(
      'if_sloth',
      routeId: 'sloth',
      variantKey: 'sloth_game',
      expectedSceneKey: 'ending:if_sloth:sloth_game',
    ),
    _ExportTarget(
      'if_sloth',
      routeId: 'sloth',
      variantKey: 'sloth_stream',
      expectedSceneKey: 'ending:if_sloth:sloth_stream',
    ),
    _ExportTarget(
      'if_sloth',
      routeId: 'sloth',
      variantKey: 'sloth_sleep',
      expectedSceneKey: 'ending:if_sloth:sloth_sleep',
    ),
  ],
  'if_vainglory': [
    _ExportTarget(
      'if_vainglory',
      routeId: 'vainglory',
      variantKey: 'vainglory_social',
      expectedSceneKey: 'ending:if_vainglory',
    ),
    _ExportTarget(
      'if_vainglory',
      routeId: 'vainglory',
      variantKey: 'vainglory_data',
      expectedSceneKey: 'ending:if_vainglory:vainglory_data',
    ),
  ],
  'galaxy_railway': [
    _ExportTarget(
      'galaxy_railway',
      routeId: 'galaxy_railway',
      variantKey: 'galaxy_listener',
      expectedSceneKey: 'ending:galaxy_railway',
    ),
    _ExportTarget(
      'galaxy_railway',
      routeId: 'galaxy_railway',
      variantKey: 'galaxy_stream',
      expectedSceneKey: 'ending:galaxy_railway:galaxy_stream',
    ),
  ],
  'wanderer': [
    _ExportTarget(
      'wanderer',
      routeId: 'wanderer',
      variantKey: 'wanderer_full',
      expectedSceneKey: 'ending:wanderer',
    ),
    _ExportTarget(
      'wanderer',
      routeId: 'wanderer',
      variantKey: 'wanderer_light',
      expectedSceneKey: 'ending:wanderer:wanderer_light',
    ),
  ],
};

Future<void> _loadFont(String family, String filePath) async {
  final file = File(filePath);
  if (!file.existsSync()) return;
  final bytes = await file.readAsBytes();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

String _safeFileName(String name) =>
    name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-').trim();

CampusRun _buildSampleRun(_ExportTarget target) {
  final endingId = target.endingId;
  final isSprint = endingId == sprintUnfinishedEnding.id;
  final run = CampusRun.fresh(306, campaignWeeks: isSprint ? 7 : 24)
    ..studentName = 'DKU 同学'
    ..gender = 'woman'
    ..phase = CampusPhase.finale
    ..totalWeekPlayed = isSprint ? 7 : 24
    ..enrolledCourseIds = ['CS101', 'MATH105', 'CS201', 'CS306']
    ..completedCourseIds = {'CS101', 'MATH105', 'CS201', 'CS306'}
    ..academic = 165
    ..tech = 140
    ..social = 128
    ..money = 420
    ..totalMoneyEarned = 960
    ..roguelikeCounters['playSeconds'] = 412
    ..roguelikeCounters['campaignComplete'] = 1
    ..memories = [
      'roguelike:lab',
      'keepsake:posterBlank',
      'keepsake:micEncore',
    ]
    ..crushIds.add('crush_1')
    ..socialNetwork['crush_1'] =
        CampusNetworkNode(level: 4, familiarityPoints: 82)
    ..studentHistory['crush_1'] = const [
      CampusRelationshipEpisode(
        id: 'relationship:crush_1:dating',
        bond: CampusBond.romance,
        contact: ('Shen', '小沈'),
        title: ('Evening walk by Dayu Bay', '大渔湾傍晚散步'),
        message: ('See you after class', '下课见'),
        action: ('Walk together', '一起走走'),
        success: ('Warm evening', '聊得很开心'),
        affinity: 4,
      ),
    ];

  if (target.routeId != null && target.variantKey != null) {
    campusLockIfVariant(run, target.routeId!, target.variantKey!);
    switch (target.variantKey) {
      case 'sloth_game':
        run.roguelikeCounters['gameCount'] = 6;
        break;
      case 'sloth_stream':
        run.roguelikeCounters['streamCount'] = 6;
        break;
      case 'sloth_sleep':
        run.roguelikeCounters['sleepCount'] = 6;
        break;
      case 'vainglory_social':
        run.roguelikeCounters['vaingloryACount'] = 5;
        break;
      case 'vainglory_data':
        run.roguelikeCounters['vaingloryBCount'] = 5;
        break;
      case 'galaxy_listener':
        run.addMemory('mem:listened_stream');
        break;
      case 'galaxy_stream':
        run.addMemory('mem:started_stream');
        break;
      case 'wanderer_full':
        run.money = 1200;
        break;
      case 'wanderer_light':
        run.money = 80;
        break;
    }
  }

  run.careerWeeks[1] = CampusCareerWeek(
    round: 1,
    rest: 1,
    switches: 0,
    actions: const [
      (
        id: 'course:CS101',
        en: 'Optional practice',
        zh: '课后加练',
        metric: 'academic',
        slots: 2,
        visual: null,
      ),
      (
        id: 'lakeWalk',
        en: 'Walk by Dayu Bay',
        zh: '去大渔湾散步',
        metric: 'life',
        slots: 1,
        visual: null,
      ),
    ],
  );
  run.careerWeeks[3] = CampusCareerWeek(
    round: 3,
    rest: 1,
    switches: 0,
    eventId: 'profCoffee',
    eventEn: 'Office hours over coffee',
    eventZh: '和教授喝杯咖啡',
    reply: 'take',
    actions: const [
      (
        id: 'profCoffee',
        en: 'Office hours over coffee',
        zh: '和教授喝杯咖啡',
        metric: 'research',
        slots: 2,
        visual: null,
      ),
      (
        id: 'hackTeam',
        en: 'Join a HackDKU team',
        zh: '和同学组队参加 HackDKU',
        metric: 'life',
        slots: 2,
        visual: null,
      ),
    ],
  );
  return run;
}

void main() {
  testWidgets('export card and full report PNGs for all endings', (tester) async {
    final outDirPath = Platform.environment['CS306_EXPORT_DIR'] ??
        '${Platform.environment['USERPROFILE']}\\Downloads\\CS306-结局导出图-粉发-2026-12-10';
    final outDir = Directory(outDirPath)..createSync(recursive: true);
    for (final entity in outDir.listSync()) {
      if (entity is File && entity.path.toLowerCase().endsWith('.png')) {
        entity.deleteSync();
      }
    }

    await tester.runAsync(() async {
      await _loadFont('CampusTitle', 'assets/fonts/CampusTitle-Black.otf');
      await _loadFont('Noto Serif SC', r'C:\Windows\Fonts\NotoSerifSC-VF.ttf');
      await _loadFont('Roboto', r'C:\Windows\Fonts\NotoSansSC-VF.ttf');
      await _loadFont(
        'MaterialIcons',
        r'E:\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
      );
    });

    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final lookName = Platform.environment['CS306_PORTRAIT_LOOK'];
    final look = lookName == null || lookName.isEmpty
        ? CampusPortraitLook.f11
        : CampusPortraitLook.values.byName(lookName);
    final appearance = CampusAppearance(
      character: CampusCharacter.bubblegum,
      portraitLook: look,
    );

    final endingIds = <String>[
      ...roguelikeEndingCatalog.keys,
      sprintUnfinishedEnding.id,
    ];
    final targets = <_ExportTarget>[
      for (final endingId in endingIds)
        ...(_multiBranchTargets[endingId] ?? [_ExportTarget(endingId)]),
    ];
    final allUnlocked = endingIds.toSet();

    const channel = MethodChannel('edu.dku.cs306/ending-export');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    var exportedCount = 0;
    String currentPrefix = '';
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments as Map;
      final rawName = args['name'] as String;
      final src = File(args['path'] as String);
      final dest = File('${outDir.path}\\${currentPrefix}_${_safeFileName(rawName)}');
      await dest.writeAsBytes(await src.readAsBytes(), flush: true);
      exportedCount++;
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (var i = 0; i < targets.length; i++) {
      final target = targets[i];
      final endingId = target.endingId;
      final run = _buildSampleRun(target);
      if (target.routeId != null && target.variantKey != null) {
        expect(
          campusResolveIfVariant(run, target.routeId!),
          target.variantKey,
          reason: 'Variant mismatch for ${target.fileSlug}',
        );
      }
      if (target.expectedSceneKey != null) {
        expect(
          campusEndingSceneKeyFor(endingId, run),
          target.expectedSceneKey,
          reason: 'Scene key mismatch for ${target.fileSlug}',
        );
      }
      final ending = r101EndingFor(endingId, run);
      final controller = CampusEndingExportController();
      currentPrefix = '${(i + 1).toString().padLeft(2, '0')}_${target.fileSlug}';

      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme,
          locale: const Locale('zh'),
          supportedLocales: const [Locale('zh'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CampusEndingExportView(
                title: ending.titleZh,
                appearance: appearance,
                controller: controller,
                showInlineExportBar: false,
                builder: (cardEnd) => CampusCareerReport(
                  run: run,
                  catalog: catalog,
                  cardEndKey: cardEnd,
                  appearance: appearance,
                  previewEndingId: endingId,
                  unlockedEndingIds: allUnlocked,
                  keepsakes: const [
                    ('One honest chart', '重印的海报'),
                    ('Encore mic', '音乐夜返场票'),
                  ],
                  keepsakeIcons: {
                    ('One honest chart', '重印的海报'):
                        CampusItemArt.keepsake('keepsake:posterBlank'),
                    ('Encore mic', '音乐夜返场票'):
                        CampusItemArt.keepsake('keepsake:micEncore'),
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      for (final isCard in const [true, false]) {
        final before = exportedCount;
        await tester.runAsync(() async {
          final future = isCard ? controller.exportCard() : controller.exportFull();
          await tester.pump();
          final deadline = DateTime.now().add(const Duration(seconds: 30));
          while (exportedCount == before && DateTime.now().isBefore(deadline)) {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            await tester.pump();
          }
          await future.timeout(const Duration(seconds: 15));
        });
        await tester.pump();
        expect(exportedCount, before + 1, reason: 'Failed export for ${target.fileSlug} (card=$isCard)');
      }

      controller.dispose();
    }

    await tester.pumpWidget(const SizedBox.shrink());
    expect(exportedCount, targets.length * 2);
  });
}
