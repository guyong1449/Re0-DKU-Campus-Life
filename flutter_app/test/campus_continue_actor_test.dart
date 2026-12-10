import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog_content.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_view.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Continue resumes the same activity actor and scroll', (tester) async {
    final scene = CampusDashboardActiveScene.action(
      task: const CampusTask('rest', ('Rest', '休息'), ('', ''), 'life', 0, 0),
      dialogue: DialogueScene(
        sceneId: 'rest',
        speakerNameZh: '',
        expressionTag: '',
      ),
      actionId: 'life',
      occurrence: 1,
    );
    CampusDashboardActiveScene? active;
    const actorKey = ValueKey('activity-actor');
    const listKey = ValueKey('activities-list');
    late StateSetter update;
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: StatefulBuilder(builder: (context, setState) {
        update = setState;
        return buildCampusDashboardCampusPage(
          context,
          activeScene: active,
          showWeeklyRoutine: () => false,
          buildWeeklyRoutine: () => const SizedBox.shrink(),
          courseSelectionRequired: () => false,
          onOpenCourses: () {},
          buildActiveEvent: (_) => Center(child: TextButton(
            onPressed: () => setState(() => active = null),
            child: const Text('Continue'),
          )),
          buildActivities: () => const SingleChildScrollView(
            key: listKey,
            child: Column(children: [
              SizedBox(height: 85),
              CampusMiniWalk(key: actorKey, appearance: CampusAppearance(), cue: 131),
              SizedBox(height: 900),
            ]),
          ),
        );
      }),
    )));
    await tester.drag(find.byKey(listKey), const Offset(0, -55));
    await tester.pump(const Duration(milliseconds: 800));
    final actor = tester.state(find.byKey(actorKey));
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    final offset = scroll.position.pixels;
    expect(offset, greaterThan(0));

    update(() => active = scene);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(find.byKey(actorKey), findsNothing);
    expect(actor.mounted, isTrue);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(tester.state(find.byKey(actorKey)), same(actor));
    expect(tester.state<ScrollableState>(find.byType(Scrollable)), same(scroll));
    expect(scroll.position.pixels, offset);
  });
}
