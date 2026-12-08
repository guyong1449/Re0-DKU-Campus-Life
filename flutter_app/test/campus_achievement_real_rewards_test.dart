import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_rewards.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('read achievement tiers do not light up again in the weekly recap', () {
    final run = CampusRun.fresh(809);
    AchievementUnlockToast tier(int level) => AchievementUnlockToast(
      trackId: 'academic_evergreen',
      titleZh: '',
      level: level,
      rewardDescZh: '',
    );
    recordUnreadCampusAchievements(run, [tier(1), tier(2)]);
    expect(unreadCampusAchievementCount(run), 1);
    markCampusAchievementsSeen(run);
    final restored = CampusRun.fromJson(run.toJson());
    recordUnreadCampusAchievements(restored, [tier(1), tier(2)]);
    expect(unreadCampusAchievementCount(restored), 0);
    recordUnreadCampusAchievements(restored, [tier(3)]);
    expect(unreadCampusAchievementCount(restored), 1);
  });

  test('all 30 titles have exactly one permanent reward and real tier text',
      () {
    expect(campusAchievementTracks, hasLength(30));
    expect(AchievementBonusKind.values, hasLength(9));
    final mapped =
        AchievementBonusKind.values.expand((kind) => kind.trackIds).toList();
    expect(mapped, unorderedEquals(campusAchievementTracks.map((t) => t.id)));
    for (final kind in AchievementBonusKind.values) {
      final maxLevels = kind.trackIds
          .map((id) => campusAchievementTracksById[id]!.tiers.length)
          .reduce((a, b) => a + b);
      expect(maxLevels * kind.perTier, greaterThanOrEqualTo(kind.cap));
    }
    for (final track in campusAchievementTracks) {
      final kind = AchievementBonusKind.forTrack(track.id)!;
      final (en, zh) = kind.label(kind.perTier);
      for (final tier in track.tiers) {
        expect(tier.rewardDescEn, en);
        expect(tier.rewardDescZh, zh);
      }
    }
  });

  for (final lang in ['zh', 'en']) {
    testWidgets('$lang achievement filters and starting cash use English',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        locale: Locale(lang),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: CampusAchievementPage(state: AchievementState()),
      ));
      expect(find.text('Academic'), findsOneWidget);
      expect(find.text('Wealth'), findsOneWidget);
      await tester
          .tap(find.byKey(const ValueKey('achievement-domain-academic')));
      await tester.pumpAndSettle();
      final card = find.byKey(const ValueKey('achievement-deadline_master'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(card.hitTestable(), 200,
          scrollable: find.byType(Scrollable));
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      final detail =
          find.byKey(const ValueKey('achievement-detail-deadline_master'));
      expect(
        find.descendant(
          of: detail,
          matching: find.textContaining('Starting Cash +¥25'),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
