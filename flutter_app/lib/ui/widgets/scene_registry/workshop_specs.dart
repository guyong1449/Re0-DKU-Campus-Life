import '../scene/campus_scene_spec.dart';

abstract final class _WorkshopSpeakers {
  static const code = ('Groupmate', '同组同学');
  static const film = ('Editing partner', '剪辑搭档');
  static const interview = ('Interview partner', '访谈搭档');
  static const photo = ('Photography club member', '摄影社同学');
  static const reading = ('Reading group member', '读书会同学');
  static const research = ('Research partner', '科研搭档');
}

const workshopSceneSpecs = <String, CampusSceneSpec>{
  'workshop/code/computerClass/0': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/computerClass/1': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/computerClass/2': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/computerClass/3': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/cubicles/0': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/cubicles/1': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/cubicles/2': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/cubicles/3': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/digitalHub/0': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/digitalHub/1': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/digitalHub/2': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/digitalHub/3': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/film/hybridForum/0': CampusSceneSpec(
      CampusSetting.hybridForum, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/hybridForum/1': CampusSceneSpec(
      CampusSetting.hybridForum, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/hybridForum/2': CampusSceneSpec(
      CampusSetting.hybridForum, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/hybridForum/3': CampusSceneSpec(
      CampusSetting.hybridForum, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/mediaClass/0': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/mediaClass/1': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/mediaClass/2': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/mediaClass/3': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/screeningRoom/0': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/screeningRoom/1': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/screeningRoom/2': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/screeningRoom/3': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/interview/clubroom/0': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/clubroom/1': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/clubroom/2': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/clubroom/3': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/mediaBooth/0': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/mediaBooth/1': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/mediaBooth/2': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/mediaBooth/3': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/seminarRoom/0': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/seminarRoom/1': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/seminarRoom/2': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/seminarRoom/3': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/photo/atrium/0': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/atrium/1': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/atrium/2': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/atrium/3': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/gallery/0': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/gallery/1': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/gallery/2': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/gallery/3': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/posterHall/0': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/posterHall/1': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/posterHall/2': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/photo/posterHall/3': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo,
      photographyWorkshop: true),
  'workshop/reading/readingSteps/0': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/readingSteps/1': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/readingSteps/2': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/readingSteps/3': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teaRoom/0': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teaRoom/1': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teaRoom/2': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teaRoom/3': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teamStudy/0': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teamStudy/1': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teamStudy/2': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teamStudy/3': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/research/computerClass/0': CampusSceneSpec(
      CampusSetting.computerClass,
      CampusSceneActivity.compare,
      EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/computerClass/1': CampusSceneSpec(
      CampusSetting.computerClass,
      CampusSceneActivity.compare,
      EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/computerClass/2': CampusSceneSpec(
      CampusSetting.computerClass,
      CampusSceneActivity.compare,
      EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/computerClass/3': CampusSceneSpec(
      CampusSetting.computerClass,
      CampusSceneActivity.compare,
      EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/digitalHub/0': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/digitalHub/1': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/digitalHub/2': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/digitalHub/3': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/teamStudy/0': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/teamStudy/1': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/teamStudy/2': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/teamStudy/3': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
};
