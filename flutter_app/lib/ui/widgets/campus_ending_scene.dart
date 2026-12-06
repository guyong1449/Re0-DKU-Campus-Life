import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import 'campus_event_scene.dart';

/// Each ending is staged on its own campus set using the player's actual look.
const campusEndingSceneSources = <String, String>{
  'meeting_you': 'dateMeet',
  'this_war_of_mine': 'gcc',
  'dream_within_dream': 'lab',
  'trade_time_for_world': 'poster',
  'dance_hall': 'micEncore',
  'unresolvable': 'tieredShorts',
  'college_daily_life': 'canteen',
  'campus_tycoon': 'lawson_professor',
  'broke_survivor': 'noodlePickup',
  'if_pride': 'guestLecture',
  'if_greed': 'libraryCheckNotes',
  'if_sloth': 'dormReplay',
  'if_vainglory': 'gradPhoto',
  'if_gluttony': 'encrypted_usb',
  'if_lust': 'bayBoardGame',
  'if_wrath': 'cloudHold',
  'if_envy': 'courseShowcase',
  'if_advent': 'demoProjection',
  'if_galaxy_railway': 'travel',
  'if_streamer': 'podcastLive',
  'if_wanderer': 'shuttle',
  'advent': 'demoProjection',
  'galaxy_railway': 'travel',
  'esports': 'studyRoomCoop',
  'wanderer': 'shuttle',
  'sprint_unfinished': 'fridayRun',
};

class CampusEndingScene extends StatelessWidget {
  const CampusEndingScene({
    super.key,
    required this.endingId,
    required this.run,
    required this.appearance,
  });

  final String endingId;
  final CampusRun run;
  final CampusAppearance appearance;

  @override
  Widget build(BuildContext context) {
    final source = campusEndingSceneSources[endingId] ?? 'fridayRun';
    final task = CampusTask(
      'ending:$endingId',
      ('', ''),
      ('', ''),
      'life',
      0,
      0,
      sceneSource: source,
    );
    return ClipRRect(
      key: ValueKey('ending-scene-$endingId'),
      borderRadius: BorderRadius.circular(13),
      child: CampusSceneStill(
        task: task,
        run: run,
        appearance: appearance,
      ),
    );
  }
}
