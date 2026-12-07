import 'package:flutter/material.dart';
import '../../domain/engine/campus_catalog.dart';
import '../language.dart';
import 'campus_event_scene.dart';

IconData campusActivityIcon(CampusTask task) {
  if (identical(task, conTask)) return Icons.confirmation_number_outlined;
  final id = task.id;
  return switch (id) {
    'algoRelay' => Icons.code,
    'mathModel' => Icons.functions,
    'fridayRun' => Icons.directions_run,
    'parkRun' => Icons.flag_outlined,
    'visitorDay' => Icons.map_outlined,
    'nyuChallenge' => Icons.lightbulb_outline,
    'xjtluCup' => Icons.sports_soccer,
    'shanghaiDay' => Icons.train_outlined,
    'hangzhouDay' => Icons.landscape_outlined,
    'wuhanVisit' => Icons.local_florist_outlined,
    'courseShowcase' => Icons.co_present,
    'gradPhoto' => Icons.photo_camera_outlined,
    'countdown' => Icons.celebration_outlined,
    'pumpkinCarve' => Icons.flashlight_on,
    'couplets' => Icons.edit_outlined,
    'moonCake' => Icons.restaurant,
    'thanksKitchen' => Icons.soup_kitchen,
    'boothShift' => Icons.storefront,
    'soundCheck' => Icons.mic_external_on,
    'speakerQuestion' => Icons.question_answer_outlined,
    'hangPrints' => Icons.photo_library_outlined,
    'demoRehearsal' => Icons.slideshow,
    'swapNotes' => Icons.note_alt_outlined,
    'projectInterview' => Icons.record_voice_over_outlined,
    'shareTable' => Icons.table_restaurant,
    'makeupReview' => Icons.assignment_late_outlined,
    'lessonOffline' => Icons.wifi_off,
    'cloudHold' => Icons.cloud_queue,
    'expo' => Icons.casino_outlined,
    'peer' => Icons.rate_review_outlined,
    'teammate' => Icons.edit_document,
    'group' => Icons.forum_outlined,
    'innovation' => Icons.lightbulb_outline,
    'volunteer' => Icons.volunteer_activism,
    'boardLost' => Icons.skateboarding,
    'takeout' => Icons.takeout_dining,
    'mock' => Icons.record_voice_over,
    'cc3' => Icons.balance,
    'mentor' => Icons.psychology_outlined,
    'poster' => Icons.insert_chart_outlined,
    'gpuAuction' => Icons.developer_board,
    'farewell' => Icons.waving_hand_outlined,
    'online' => Icons.sports_esports_outlined,
    'dateMeet' when task.sceneSource == null => Icons.person_add_alt,
    'clubShowcase' => Icons.campaign_outlined,
    'pitch' => Icons.lightbulb_outline,
    'labUpdate' => Icons.fact_check_outlined,
    'srs' => Icons.biotech,
    'intern' => Icons.work_outline,
    'personal' => Icons.weekend_outlined,
    'rest' => Icons.bedtime_outlined,
    'cat' => Icons.pets,
    'work' => Icons.folder_off_outlined,
    'posterBlank' => Icons.print,
    'ac' => Icons.ac_unit,
    'travel' || 'shuttle' => Icons.directions_bus,
    'rain' => Icons.umbrella,
    'swim' => Icons.pool,
    'data' => Icons.dataset_outlined,
    'archive' => Icons.inventory_2_outlined,
    'family' => Icons.call_outlined,
    'desk' => Icons.desktop_windows,
    'contact' => Icons.mail_outline,
    'referral' => Icons.people_outline,
    'paperDraft' => Icons.edit_note,
    'paperSubmit' => Icons.outbox_outlined,
    'paperReply' => Icons.mark_chat_read_outlined,
    'paperDecision' => Icons.task_alt,
    'compare' => Icons.compare_arrows,
    'pilot' || 'topicExperiment' => Icons.science_outlined,
    'mentorJunior' => Icons.school_outlined,
    'hackTeam' || 'hackSprint' => Icons.code,
    'studyBuddy' => Icons.group_outlined,
    'teachBack' => Icons.co_present,
    'mayDay' => Icons.directions_bike,
    'earthDay' => Icons.public,
    'winterBreak' => Icons.mail_outline,
    'newYearTable' => Icons.rice_bowl,
    'halloween' => Icons.flashlight_on,
    'dragonBoat' => Icons.sailing,
    'readingCircle' => Icons.menu_book_outlined,
    'dateTogether' => Icons.favorite_outline,
    'peerChat' => Icons.forum_outlined,
    'sortRush' || 'commonsMaze' => Icons.key,
    'arcadeSnake' => Icons.restaurant,
    final s when s.startsWith('facultyCustom:') => Icons.school_outlined,
    final s when s.startsWith('relationCustom:') => Icons.edit_calendar,
    final s when s.startsWith('relationship:') =>
      s.endsWith(':dating') ? Icons.favorite_outline : Icons.handshake_outlined,
    final s when s.startsWith('makeup:') => Icons.assignment_return_outlined,
    final s when s.startsWith('outing:') && s.endsWith(':2') =>
      Icons.directions_bike,
    _ => switch (eventSetting(task)) {
        CampusSetting.pianoRoom => Icons.piano_rounded,
        CampusSetting.kitchen => Icons.restaurant_rounded,
        CampusSetting.workshop => Icons.brush_rounded,
        CampusSetting.wuhanCherryLane => Icons.local_florist_outlined,
        CampusSetting.nyuQiantan => Icons.lightbulb_outline,
        CampusSetting.xjtluCentral => Icons.sports_soccer,
        CampusSetting.track => Icons.directions_run,
        CampusSetting.shanghai => Icons.train_outlined,
        CampusSetting.hangzhou => Icons.landscape_outlined,
        CampusSetting.theatre => Icons.theater_comedy_outlined,
        CampusSetting.gallery => Icons.photo_camera_outlined,
        CampusSetting.pizzeria => Icons.local_pizza_outlined,
        CampusSetting.chicken => Icons.fastfood_outlined,
        CampusSetting.bayBistro => Icons.restaurant_outlined,
        CampusSetting.market ||
        CampusSetting.foodCart =>
          Icons.storefront_outlined,
        CampusSetting.lake => Icons.water,
        CampusSetting.pool => Icons.pool,
        CampusSetting.lanterns => Icons.nightlight_round,
        CampusSetting.garden => Icons.eco_outlined,
        CampusSetting.haunted => Icons.flashlight_on,
        CampusSetting.lab => Icons.science_outlined,
        CampusSetting.hackathon => Icons.laptop_mac,
        CampusSetting.lecture => Icons.co_present,
        CampusSetting.cafe => Icons.local_cafe_outlined,
        CampusSetting.laundry => Icons.local_laundry_service_outlined,
        CampusSetting.arcade => Icons.sports_esports_outlined,
        CampusSetting.dining || CampusSetting.trayReturn => Icons.restaurant,
        CampusSetting.convenienceStore => Icons.storefront_outlined,
        CampusSetting.academicFront || CampusSetting.academicWaterCourt => Icons.account_balance_outlined,
        CampusSetting.corporateOffice => Icons.business_center_outlined,
        CampusSetting.dorm => Icons.weekend_outlined,
        CampusSetting.library => Icons.menu_book_outlined,
        CampusSetting.clubroom => Icons.casino_outlined,
        CampusSetting.dormGaming => Icons.sports_esports_outlined,
        CampusSetting.groupGaming => Icons.videogame_asset_outlined,
        CampusSetting.dormLounge => Icons.weekend_outlined,
        CampusSetting.stadiumStand => Icons.stadium_outlined,
        CampusSetting.parcelDesk => Icons.inventory_2_outlined,
        CampusSetting.deliveryLocker => Icons.takeout_dining_outlined,
        CampusSetting.tieredCinema => Icons.theaters_outlined,
        CampusSetting.quietCarrels => Icons.menu_book_outlined,
        CampusSetting.avLounge => Icons.headphones_outlined,
        CampusSetting.facultyMapOffice => Icons.meeting_room_outlined,
        CampusSetting.bayBalcony => Icons.photo_camera_outlined,
        CampusSetting.bayRoundRoom => Icons.casino_outlined,
        CampusSetting.bayBikePath => Icons.directions_bike_outlined,
        CampusSetting.projectionStudio => Icons.slideshow_outlined,
        CampusSetting.teachingLab ||
        CampusSetting.biologyLab ||
        CampusSetting.physicsLab ||
        CampusSetting.materialsLab => Icons.science_outlined,
        CampusSetting.fieldwork => Icons.record_voice_over_outlined,
        CampusSetting.badmintonHall => Icons.sports_tennis_outlined,
        CampusSetting.computerClass || CampusSetting.mediaClass => Icons.desktop_windows_outlined,
        CampusSetting.hybridForum => Icons.video_call_outlined,
        CampusSetting.screeningRoom => Icons.movie_outlined,
        CampusSetting.tieredHall => Icons.co_present,
        CampusSetting.seminarRoom => Icons.groups_outlined,
        CampusSetting.facultyOffice => Icons.meeting_room_outlined,
        CampusSetting.cubicles => Icons.desktop_windows_outlined,
        CampusSetting.atrium => Icons.museum_outlined,
        CampusSetting.readingWindows => Icons.menu_book_outlined,
        CampusSetting.teamStudy => Icons.groups_outlined,
        CampusSetting.digitalHub => Icons.desktop_windows_outlined,
        CampusSetting.printCorner => Icons.print_outlined,
        CampusSetting.mediaBooth => Icons.headphones_outlined,
        CampusSetting.coveredWalk => Icons.roofing_outlined,
        CampusSetting.catLane => Icons.pets_outlined,
        CampusSetting.treeAvenue => Icons.park_outlined,
        CampusSetting.roofGarden => Icons.yard_outlined,
        CampusSetting.posterHall => Icons.photo_library_outlined,
        CampusSetting.innovationStudio => Icons.build_outlined,
        CampusSetting.backstage => Icons.theater_comedy_outlined,
        CampusSetting.sportsLawn => Icons.sports_outlined,
        CampusSetting.campusGate => Icons.flag_outlined,
        CampusSetting.readingSteps => Icons.stairs_outlined,
        CampusSetting.teaRoom => Icons.local_cafe_outlined,
        CampusSetting.courtyard => Icons.park_outlined
      }
  };
}

void showCampusActivityIndex(BuildContext context) {
  final groups = <CampusCopy, List<CampusTask>>{};
  for (final (group, task) in campusActivityIndex()) {
    groups.putIfAbsent(group, () => []).add(task);
  }
  showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => FractionallySizedBox(
          heightFactor: .82,
          child: Column(children: [
            Text(sheet.choose('Activity icons', '活动图鉴'),
                style: Theme.of(sheet).textTheme.titleLarge),
            Expanded(
                child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                  for (final group in groups.entries) ...[
                    Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(sheet.choose(group.key.$1, group.key.$2),
                            style: Theme.of(sheet).textTheme.titleMedium)),
                    for (final task in group.value)
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(children: [
                            Icon(campusActivityIcon(task),
                                size: 20, color: const Color(0xff536f62)),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(
                                    sheet.choose(task.title.$1, task.title.$2)))
                          ]))
                  ]
                ]))
          ])));
}
