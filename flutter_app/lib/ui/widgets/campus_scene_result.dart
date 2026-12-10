import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart' show CampusTask;
import '../../domain/models/campus_appearance.dart';
import 'campus_item_icon.dart';
import 'campus_portrait.dart';
import 'campus_scene_registry.dart' show campusSceneSpec, eventSetting;
import 'scene/campus_scene_palette.dart';
import 'scene/campus_scene_spec.dart' show CampusSetting, EventAct;

class CampusSceneResult extends StatelessWidget {
  const CampusSceneResult(
      {super.key,
      required this.task,
      required this.appearance,
      required this.reward,
      required this.scoreChange,
      required this.progress,
      required this.resultStart,
      required this.resultSceneHeight,
      required this.classroomAccent,
      required this.mediaAccent,
      required this.resolveFace});
  final CampusTask task;
  final CampusAppearance appearance;
  final String reward;
  final int? scoreChange;
  final double progress;
  final double resultStart;
  final double resultSceneHeight;
  final Color classroomAccent;
  final Color mediaAccent;
  final CampusExpression Function(EventAct act) resolveFace;

  @override
  Widget build(BuildContext context) {
    final location = eventSetting(task);
    final item = CampusItemArt.food(task.id) ??
        (location == CampusSetting.chicken ? CampusItemArt.chicken : null);
    final act = campusSceneSpec(task).act;
    final resultFace = resolveFace(act);
    if (location == CampusSetting.catLane && scoreChange == null) {
      final sceneReveal = ((progress - resultStart) / .13).clamp(0.0, 1.0);
      final slide = -90 * (1 - Curves.easeOutCubic.transform(sceneReveal));
      return Align(
          alignment: Alignment.topCenter,
          child: Transform.translate(
              offset: Offset(slide, 0),
              child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: const Color(0xfffaf3df),
                          borderRadius: BorderRadius.circular(7)),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          child: Text(reward,
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xff385849))))))));
    }
    final (icon, accent) = switch (location) {
      CampusSetting.pianoRoom => (Icons.piano_rounded, const Color(0xff916245)),
      CampusSetting.kitchen || CampusSetting.workshop => (
          Icons.celebration_rounded,
          const Color(0xffb26242)
        ),
      CampusSetting.theatre => (
          Icons.music_note_rounded,
          const Color(0xff865880)
        ),
      CampusSetting.gallery => (
          Icons.photo_camera_outlined,
          const Color(0xff596e83)
        ),
      CampusSetting.pizzeria => (
          Icons.local_pizza_outlined,
          const Color(0xffa4573c)
        ),
      CampusSetting.chicken ||
      CampusSetting.bayBistro ||
      CampusSetting.dining ||
      CampusSetting.trayReturn =>
        (Icons.restaurant_rounded, const Color(0xff985d40)),
      CampusSetting.foodCart || CampusSetting.market => (
          Icons.storefront_outlined,
          const Color(0xffa16d39)
        ),
      CampusSetting.lake || CampusSetting.pool => (
          Icons.water_rounded,
          const Color(0xff507b86)
        ),
      CampusSetting.lanterns => (
          Icons.nightlight_round,
          const Color(0xff9c6740)
        ),
      CampusSetting.wuhanCherryLane => (
          Icons.local_florist_outlined,
          const Color(0xffa26078)
        ),
      CampusSetting.garden => (Icons.eco_outlined, const Color(0xff517955)),
      CampusSetting.lab || CampusSetting.hackathon => (
          Icons.laptop_mac_rounded,
          const Color(0xff42736d)
        ),
      CampusSetting.tieredHall ||
      CampusSetting.seminarRoom ||
      CampusSetting.hybridForum ||
      CampusSetting.lecture =>
        (Icons.slideshow_outlined, classroomAccent),
      CampusSetting.computerClass ||
      CampusSetting.cubicles ||
      CampusSetting.digitalHub =>
        (Icons.desktop_windows_outlined, classroomAccent),
      CampusSetting.mediaClass || CampusSetting.screeningRoom => (
          Icons.movie_outlined,
          mediaAccent
        ),
      CampusSetting.library => (
          Icons.menu_book_rounded,
          const Color(0xff686385)
        ),
      CampusSetting.cafe => (
          Icons.local_cafe_outlined,
          const Color(0xff896951)
        ),
      CampusSetting.haunted => (Icons.flashlight_on, const Color(0xff71597e)),
      CampusSetting.arcade => (
          Icons.sports_esports_outlined,
          const Color(0xff806397)
        ),
      CampusSetting.laundry => (
          Icons.local_laundry_service_outlined,
          const Color(0xff557e84)
        ),
      CampusSetting.nyuQiantan ||
      CampusSetting.xjtluCentral ||
      CampusSetting.track ||
      CampusSetting.shanghai ||
      CampusSetting.hangzhou ||
      CampusSetting.courtyard ||
      CampusSetting.dorm ||
      CampusSetting.clubroom ||
      CampusSetting.facultyOffice ||
      CampusSetting.atrium ||
      CampusSetting.readingWindows ||
      CampusSetting.teamStudy ||
      CampusSetting.printCorner ||
      CampusSetting.mediaBooth ||
      CampusSetting.coveredWalk ||
      CampusSetting.catLane ||
      CampusSetting.treeAvenue ||
      CampusSetting.roofGarden ||
      CampusSetting.posterHall ||
      CampusSetting.innovationStudio ||
      CampusSetting.backstage ||
      CampusSetting.sportsLawn ||
      CampusSetting.campusGate ||
      CampusSetting.readingSteps ||
      CampusSetting.teaRoom ||
      CampusSetting.teachingLab ||
      CampusSetting.biologyLab ||
      CampusSetting.physicsLab ||
      CampusSetting.materialsLab ||
      CampusSetting.fieldwork ||
      CampusSetting.badmintonHall ||
      CampusSetting.dormGaming ||
      CampusSetting.groupGaming ||
      CampusSetting.dormLounge ||
      CampusSetting.stadiumStand ||
      CampusSetting.deliveryLocker ||
      CampusSetting.parcelDesk ||
      CampusSetting.tieredCinema ||
      CampusSetting.quietCarrels ||
      CampusSetting.avLounge ||
      CampusSetting.facultyMapOffice ||
      CampusSetting.bayBalcony ||
      CampusSetting.bayRoundRoom ||
      CampusSetting.bayBikePath ||
      CampusSetting.projectionStudio ||
      CampusSetting.convenienceStore ||
      CampusSetting.academicFront ||
      CampusSetting.academicWaterCourt ||
      CampusSetting.corporateOffice ||
      CampusSetting.overpassSunset ||
      CampusSetting.railStation ||
      CampusSetting.airportTerminal ||
      CampusSetting.redLightCrossing ||
      CampusSetting.rainyDorm =>
        (Icons.bookmark_outline_rounded, const Color(0xff5d806d)),
    };
    final reveal = ((progress - resultStart) / .13).clamp(0.0, 1.0);
    final ease = Curves.easeOutCubic.transform(reveal);
    final slide = 92 * (1 - ease);
    final paper = Color.lerp(const Color(0xfffffbef), accent, .045)!;
    return Opacity(
        opacity: (reveal * 2).clamp(0.0, 1.0),
        child: Stack(fit: StackFit.expand, children: [
          ColoredBox(color: paper.withAlpha(116)),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: LayoutBuilder(builder: (context, limits) {
                // Keep room for reward text on narrow result cards.
                final portraitSize = math.min(200.0, limits.maxWidth * .46);
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Transform.translate(
                          offset: Offset(-slide, 0),
                          child: DecoratedBox(
                              decoration: BoxDecoration(
                                  color: paper,
                                  border: Border(
                                      left:
                                          BorderSide(color: accent, width: 3)),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Color(0x33776248),
                                        blurRadius: 4,
                                        offset: Offset(1, 2))
                                  ]),
                              child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(10, 9, 10, 9),
                                  child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (item != null)
                                          CampusItemIcon(item,
                                              size: 18, color: accent)
                                        else
                                          ExcludeSemantics(
                                              child: Icon(icon,
                                                  size: 18, color: accent)),
                                        const SizedBox(width: 7),
                                        Flexible(
                                            child: Semantics(
                                                liveRegion: true,
                                                child: Text(reward,
                                                    style: const TextStyle(
                                                        fontSize: 15,
                                                        height: 1.22,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Color(
                                                            0xff304b40)))))
                                      ])))),
                    ),
                    const SizedBox(width: 9),
                    Transform.translate(
                      offset: Offset(slide, 0),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          SizedBox(
                            height: resultSceneHeight,
                            width: portraitSize,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: TickerMode(
                                enabled: TickerMode.of(context),
                                child: CampusHalfPortrait(
                                  size: portraitSize,
                                  resultHeight: portraitSize,
                                  appearance: appearance,
                                  interactive: false,
                                  baseFrame: appearance.frameFor(resultFace),
                                  variationFrames: [
                                    appearance.look.frameForMood(
                                      CampusPortraitMood.fromExpression(resultFace),
                                    ),
                                  ]),
                              ),
                            ),
                          ),
                          Positioned(
                              left: -15,
                              top: -8,
                              width: 40,
                              height: 34,
                              child: ExcludeSemantics(
                                  child: _CompletionFlourish(
                                      setting: location,
                                      act: act,
                                      accent: accent,
                                      progress: ((progress - resultStart) /
                                              (1 - resultStart))
                                          .clamp(0.0, 1.0)))),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ]));
  }
}

class _CompletionFlourish extends StatelessWidget {
  const _CompletionFlourish(
      {required this.setting,
      required this.act,
      required this.accent,
      required this.progress});

  final CampusSetting setting;
  final EventAct act;
  final Color accent;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final travel = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final icon = switch (setting) {
      CampusSetting.garden ||
      CampusSetting.wuhanCherryLane => Icons.eco_rounded,
      CampusSetting.theatre ||
      CampusSetting.pianoRoom =>
        Icons.music_note_rounded,
      CampusSetting.kitchen ||
      CampusSetting.workshop ||
      CampusSetting.lanterns ||
      CampusSetting.dining ||
      CampusSetting.haunted =>
        Icons.celebration_rounded,
      CampusSetting.lecture || CampusSetting.tieredHall || CampusSetting.seminarRoom ||
      CampusSetting.hybridForum => Icons.slideshow_outlined,
      CampusSetting.mediaClass || CampusSetting.screeningRoom => Icons.movie_outlined,
      CampusSetting.computerClass || CampusSetting.cubicles || CampusSetting.digitalHub => Icons.save_outlined,
      CampusSetting.lab ||
      CampusSetting.hackathon =>
        Icons.lightbulb_outline_rounded,
      CampusSetting.lake || CampusSetting.pool => Icons.auto_awesome,
      CampusSetting.nyuQiantan ||
      CampusSetting.xjtluCentral ||
      CampusSetting.track ||
      CampusSetting.shanghai ||
      CampusSetting.hangzhou ||
      CampusSetting.courtyard ||
      CampusSetting.library ||
      CampusSetting.gallery ||
      CampusSetting.pizzeria ||
      CampusSetting.chicken ||
      CampusSetting.market ||
      CampusSetting.foodCart ||
      CampusSetting.cafe ||
      CampusSetting.laundry ||
      CampusSetting.arcade ||
      CampusSetting.trayReturn ||
      CampusSetting.dorm ||
      CampusSetting.clubroom ||
      CampusSetting.facultyOffice ||
      CampusSetting.atrium ||
      CampusSetting.readingWindows ||
      CampusSetting.teamStudy ||
      CampusSetting.printCorner ||
      CampusSetting.mediaBooth ||
      CampusSetting.coveredWalk ||
      CampusSetting.catLane ||
      CampusSetting.treeAvenue ||
      CampusSetting.roofGarden ||
      CampusSetting.posterHall ||
      CampusSetting.innovationStudio ||
      CampusSetting.backstage ||
      CampusSetting.sportsLawn ||
      CampusSetting.campusGate ||
      CampusSetting.readingSteps ||
      CampusSetting.teaRoom ||
      CampusSetting.teachingLab ||
      CampusSetting.biologyLab ||
      CampusSetting.physicsLab ||
      CampusSetting.materialsLab ||
      CampusSetting.fieldwork ||
      CampusSetting.badmintonHall ||
      CampusSetting.dormGaming ||
      CampusSetting.groupGaming ||
      CampusSetting.dormLounge ||
      CampusSetting.stadiumStand ||
      CampusSetting.deliveryLocker ||
      CampusSetting.parcelDesk ||
      CampusSetting.tieredCinema ||
      CampusSetting.quietCarrels ||
      CampusSetting.avLounge ||
      CampusSetting.facultyMapOffice ||
      CampusSetting.bayBistro ||
      CampusSetting.bayBalcony ||
      CampusSetting.bayRoundRoom ||
      CampusSetting.bayBikePath ||
      CampusSetting.projectionStudio ||
      CampusSetting.convenienceStore ||
      CampusSetting.academicFront ||
      CampusSetting.academicWaterCourt ||
      CampusSetting.corporateOffice ||
      CampusSetting.overpassSunset ||
      CampusSetting.railStation ||
      CampusSetting.airportTerminal ||
      CampusSetting.redLightCrossing ||
      CampusSetting.rainyDorm =>
        act == EventAct.music ? Icons.music_note_rounded : Icons.auto_awesome,
    };
    return IgnorePointer(
      child: Transform.translate(
        offset: Offset(14 * (1 - travel), 14 * (1 - travel) - 6 * travel),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: 5,
              top: 7,
              child: Icon(icon,
                  key: const ValueKey('completion-star'),
                  size: 15,
                  color: accent)),
          Positioned(
              left: 24,
              top: 3,
              child: Icon(Icons.auto_awesome,
                  size: 8, color: CampusScenePalette.accent(accent, lightnessOffset: .03))),
          Positioned(
              left: 17,
              top: 21,
              child: Icon(
                  icon == Icons.music_note_rounded
                      ? Icons.music_note_rounded
                      : Icons.grain_rounded,
                  size: 9,
                  color: CampusScenePalette.accent(accent))),
        ]),
      ),
    );
  }
}
