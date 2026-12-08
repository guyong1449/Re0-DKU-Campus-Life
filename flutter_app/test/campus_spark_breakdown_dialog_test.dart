import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_spark_context.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const screenshotDir = String.fromEnvironment('CAMPUS_SPARK_SCREENSHOT_DIR');
  const titleFont =
      String.fromEnvironment('CAMPUS_SPARK_SCREENSHOT_TITLE_FONT');
  const bodyFont = String.fromEnvironment('CAMPUS_SPARK_SCREENSHOT_BODY_FONT');
  const iconsFont = String.fromEnvironment('CAMPUS_SPARK_SCREENSHOT_ICONS_FONT');
  for (final lang in ['zh', 'en']) {
    testWidgets('opens the Spark breakdown after a settled choice ($lang)',
        (tester) async {
      CampusAudio.mutedNotifier.value = true;
      addTearDown(() => CampusAudio.mutedNotifier.value = false);
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final record = GlobalKey();
      if (screenshotDir.isNotEmpty) {
        await tester.runAsync(() async {
          Future<void> load(String family, String path) async {
            final font = FontLoader(family)
              ..addFont(File(path).readAsBytes().then(ByteData.sublistView));
            await font.load();
          }

          await load('CampusTitle', titleFont);
          await load('ReviewBody', bodyFont);
          await load('MaterialIcons', iconsFont);
        });
      }
      final zh = lang == 'zh';
      final choice = DialogueChoice(
        choiceId: 'spark-fixture',
        labelZh: '整理实验数据',
        labelEn: 'Organize the experiment data',
        resultTextZh: '实验记录补齐了。',
        resultTextEn: 'The experiment log is complete.',
      );
      await tester.pumpWidget(RepaintBoundary(
        key: record,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          supportedLocales: const [Locale('zh'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: screenshotDir.isEmpty
              ? appTheme
              : appTheme.copyWith(
                  textTheme: appTheme.textTheme.apply(fontFamily: 'ReviewBody'),
                ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.3),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: Scaffold(
            backgroundColor: pageInk,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: CampusDialogueOverlay(
                  scene: DialogueScene(
                    sceneId: 'spark-fixture',
                    speakerNameZh: '',
                    speakerNameEn: '',
                    expressionTag: 'focused',
                    linesZh: const ['对着表格再核一遍。'],
                    linesEn: const ['Check the spreadsheet once more.'],
                    choices: [choice],
                  ),
                  run: CampusRun.fresh(7),
                  appearance: const CampusAppearance(),
                  onChoice: (_) async => const CampusDialogueSettlement(
                    spark: '2',
                    sparkGains: {'tech': (4, 8)},
                    sparkBreakdown: CampusSparkBreakdown(
                      base: CampusSparkAndTaskBalance.baseSparkMultiplier,
                      overflow: 0,
                      flowCombo: .15,
                      equipment: .25,
                      achievement: .10,
                      ignition: 0,
                      totalMultiplier: CampusSparkAndTaskBalance.baseSparkMultiplier + .5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final option = find.byKey(const ValueKey('spark-fixture'));
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();
      if (screenshotDir.isNotEmpty) {
        final portrait = find.byWidgetPredicate((widget) =>
            widget is Image && widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith('wata-result:'));
        if (portrait.evaluate().isNotEmpty) {
          final context = tester.element(portrait.first);
          final provider = tester.widget<Image>(portrait.first).image;
          await tester.runAsync(() => precacheImage(provider, context));
          await tester.pump();
        }
      }
      final badge = find.byKey(const ValueKey('campus-inspired-result'));
      expect(badge, findsOneWidget);
      expect(find.byKey(const ValueKey('dialogue-delta-tech')), findsOneWidget);
      await tester.ensureVisible(badge);
      await tester.tap(badge);
      await tester.pumpAndSettle();
      final dialog =
          find.byKey(const ValueKey('campus-spark-breakdown-dialog'));
      expect(dialog, findsOneWidget);
      Finder textInside(String value) =>
          find.descendant(of: dialog, matching: find.text(value));
      for (final name in zh
          ? ['基础', 'Hit', '装备', '成就', '最终倍率']
          : [
              'Base',
              'Hit',
              'Equipment',
              'Achievement',
              'Final multiplier'
            ]) {
        expect(textInside(name), findsOneWidget);
      }
      expect(textInside('×2'), findsOneWidget);
      for (final name
          in zh ? ['概率溢出', '点燃'] : ['Chance overflow', 'Ignition']) {
        expect(textInside(name), findsNothing);
      }
      expect(tester.takeException(), isNull);
      if (screenshotDir.isNotEmpty) {
        await tester.runAsync(() async {
          final boundary = record.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          try {
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            await File('$screenshotDir/phase3-spark-$lang.png')
                .writeAsBytes(png!.buffer.asUint8List());
          } finally {
            image.dispose();
          }
        });
      }
    });
  }
}
