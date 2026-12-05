part of 'campus_event_scene.dart';

/// Stable, compact appearance for a campus NPC.
///
/// The six appearance choices are packed into [code] in the documented radix
/// order. Keeping the code stable makes an NPC look the same across scenes.
class CampusNpcStyle {
  const CampusNpcStyle(this.code, this.faculty, {this.namedPortrait});

  final int code;
  final bool faculty;
  final CampusPortraitLook? namedPortrait;

  bool get isWoman => code.isOdd;

  CampusPortraitLook get portrait {
    if (namedPortrait case final look?) return look;
    final pool = switch ((faculty, isWoman)) {
      (true, true) => const [CampusPortraitLook.f04, CampusPortraitLook.f03],
      (true, false) => const [
          CampusPortraitLook.m15,
          CampusPortraitLook.m14,
          CampusPortraitLook.m16
        ],
      (false, true) => const [
          CampusPortraitLook.f03,
          CampusPortraitLook.f04,
          CampusPortraitLook.f06,
          CampusPortraitLook.f07,
          CampusPortraitLook.f20
        ],
      (false, false) => const [
          CampusPortraitLook.m01,
          CampusPortraitLook.m03,
          CampusPortraitLook.m05,
          CampusPortraitLook.m06,
          CampusPortraitLook.m09
        ],
    };
    return pool[_look % pool.length];
  }

  int get _look => code ~/ 2;
  int get hairShape => _look % 8;
  Color get hair {
    const colors = [
      0xff393438,
      0xff765343,
      0xff483953,
      0xff805a43,
      0xff965445,
      0xffefc161,
      0xff646675,
      0xffed9fa7
    ];
    final i = (_look ~/ 8) % 8;
    final base = Color(colors[i]);
    return faculty && (i == 5 || i == 7)
        ? Color.lerp(base, const Color(0xff939198), .70)!
        : base;
  }

  Color get skin => Color(const [
        0xffffd9b6,
        0xffedc198,
        0xffdca37d,
        0xffd69e78,
        0xffbb825e,
        0xffaa7157
      ][(_look ~/ 64) % 6]);
  Color get shirt => Color(const [
        0xff7fa587,
        0xff9b89b1,
        0xffdc937f,
        0xff506e87,
        0xffe88057,
        0xff528b78,
        0xffba744b,
        0xff7286a2,
        0xff8b785d,
        0xffa06e7b
      ][(_look ~/ 384) % 10]);
  int get accessory => (_look ~/ 3840) % 4;
  Color get collar => Color(const [
        0xfff7df97,
        0xffe8eadc,
        0xff95b9c1,
        0xffe8ada2,
        0xffc7b1d4,
        0xffa2c8a6
      ][(_look ~/ 15360) % 6]);
  bool get tiedHair => hairShape == 1 || hairShape == 4 || hairShape == 7;
  bool get glasses => accessory == 1;

  // Derive the wardrobe independently without changing existing face identities.
  int get _wardrobe => (((code + 1) * 48271) % 2147483647 * 48271) % 2147483647;
  Color get trousers => Color(const [
        0xff384457,
        0xff507493,
        0xff79614f,
        0xff5c6950,
        0xff774e63,
        0xffaaa086
      ][_wardrobe % 6]);
  bool get skirt => (_wardrobe ~/ 6) % 4 == 0;
  int get neckline => (_wardrobe ~/ 24) % 3;
  int get bag => (_wardrobe ~/ 72) % 3; // No bag, backpack, or hand-carried.
  bool get earrings => (_wardrobe ~/ 216) % 4 == 0;
  Color get trim => Color(const [
        0xff8c5051,
        0xff355d70,
        0xff8e6a44,
        0xff4c695a
      ][(_wardrobe ~/ 864) % 4]);
  @override
  bool operator ==(Object other) =>
      other is CampusNpcStyle &&
      other.code == code &&
      other.faculty == faculty &&
      other.namedPortrait == namedPortrait;

  @override
  int get hashCode => Object.hash(code, faculty, namedPortrait);
}

int _castHash(String text) {
  var value = 17;
  for (final unit in text.codeUnits) {
    value = (value * 31 + unit) & 0x7fffffff;
  }
  return value;
}

CampusNpcStyle campusPersonStyle(CampusRun? run, String key) {
  final faculty = key.startsWith('professor:');
  final index = faculty
      ? run?.facultyAppearanceSlot(key.substring(10)) ?? -1
      : key.startsWith('peer:')
          ? campusPeers.keys.toList().indexOf(key.substring(5))
          : key.startsWith('contact-')
              ? CampusBond.values.indexWhere((b) => 'contact-${b.name}' == key)
              : -1;
  final slot = index < 0
      ? 1024 + _castHash(key) % 175000
      : (key.startsWith('contact-') ? 128 : 0) + index;
  // A permutation of the appearance pool keeps roster entries distinct and alternates gender.
  final seed = run?.seed ?? 306;
  return CampusNpcStyle(
      ((seed % 184320) * 8191 + (slot + (faculty ? 271 : 0)) * 19741) % 184320,
      faculty,
      namedPortrait: switch (key) {
        'peer:maya' => CampusPortraitLook.f20,
        'peer:he' => CampusPortraitLook.m03,
        'peer:zhou' => CampusPortraitLook.m01,
        'peer:yan' => CampusPortraitLook.f01,
        'peer:che' => CampusPortraitLook.m09,
        _ => null,
      });
}

CampusNpcStyle campusSceneNpc(CampusRun? run, CampusTask task,
    {String? person}) {
  if (person != null) return campusPersonStyle(run, 'peer:$person');
  final parts = task.id.split(':');
  if (parts.length >= 3 &&
      {'peerInvite', 'peerMeal', 'peerStudy'}.contains(parts.first)) {
    return campusPersonStyle(run, 'peer:${parts[2]}');
  }
  if (run != null) {
    if (task.id.startsWith('classroom:') && task.course != null) {
      return campusPersonStyle(
          run, 'professor:${run.instructor(task.course!).$2}');
    }
    final peer = campusActivityPeer(run, task.id);
    if (peer != null) return campusPersonStyle(run, 'peer:$peer');
  }
  final bond = task.contactBond;
  final visitor = task.id == 'officeMap' ||
      task.id == 'profLunch' ||
      task.id == 'profCoffee' ||
      task.id.startsWith('facultyCustom:');
  final professor = visitor ||
      bond == CampusBond.mentor ||
      {
        'contact',
        'mentor',
        'visit',
        'guestLecture',
        'speakerQuestion',
        'labUpdate',
        'share',
        'conference'
      }.contains(task.id);
  if (professor) {
    String? name;
    if (run != null) {
      if (visitor) {
        name = run.visitingProfessor.$2;
      } else if (task.id == 'contact' &&
          run.mentorCourse == null &&
          run.courses.isNotEmpty) {
        name = run.instructor(run.courses.first).$2;
      } else {
        name = run.contact(CampusBond.mentor).$2;
      }
    }
    return campusPersonStyle(run, 'professor:${name ?? task.id}');
  }
  if (bond != null) return campusPersonStyle(run, 'contact-${bond.name}');
  return campusPersonStyle(run, 'extra:${task.id}:${run?.round ?? 0}');
}
