part of 'campus_run.dart';

extension _CampusRunFaculty on CampusRun {
  RelationshipCopy _assignedFaculty(String id) {
    final name = _facultyNames.putIfAbsent(id, () {
      final chineseFamily = CampusFacultyRoster.chineseSurnames;
      final chineseGiven = CampusFacultyRoster.chineseGivenNames;
      final family = CampusFacultyRoster.internationalSurnames;
      final givenKeys = CampusFacultyRoster.internationalGivenGender.keys;
      final used = {
        ..._facultyNames.values,
        if (mentorName != null) mentorName!,
        ...relationships.contacts.values
      };
      var first = seed;
      for (final unit in id.codeUnits) {
        first = (first * 31 + unit) & 0x7fffffff;
      }
      for (var attempt = 0;; attempt++) {
        final kind = (seed + _facultyNames.length) % 2;
        final group = (first + 37 * attempt) % 100;
        final index = group * 2 + (attempt < 100 ? kind : 1 - kind);
        final row = index ~/ 2;
        final name = index.isEven
            ? '${chineseFamily[row ~/ 10]}${chineseGiven[row % 10]}'
            : '${givenKeys.elementAt(row ~/ 10)} ${family[row % 10]}';
        if (!used.contains(name)) return name;
        // Imported catalogs may have more instructors than the built-in roster.
        if (attempt == 199) return '$name ($id)';
      }
    });
    return CampusFacultyRoster.bilingualName(name);
  }

  RelationshipCopy _restoredContact(RelationshipCopy old) {
    if (old == CampusBond.mentor.defaultContact) {
      return _assignedFaculty('@visitor');
    }
    if (old == ('Research mentor', '科研导师')) return _assignedFaculty('@mentor');
    const suffix = ' instructor';
    if (old.$1.endsWith(suffix)) {
      final course = old.$1.substring(0, old.$1.length - suffix.length);
      if (old.$2 == '$course 任课老师') return instructor(course);
    }
    if (old.$1 == old.$2) {
      return CampusFacultyRoster.bilingualName(old.$1);
    }
    return old;
  }

  CampusRelationshipEpisode? _restoreEpisode(CampusRelationshipEpisode? event) {
    if (event == null || event.bond != CampusBond.mentor) return event;
    final old = event.contact;
    final name = _restoredContact(old);
    if (old == name) return event;
    return CampusRelationshipEpisode(
        id: event.id,
        bond: event.bond,
        contact: name,
        title: event.title,
        message: (
          event.message.$1.replaceAll(old.$1, name.$1),
          event.message.$2.replaceAll(old.$2, name.$2)
        ),
        action: event.action,
        success: event.success,
        affinity: event.affinity,
        romanticOutcome: event.romanticOutcome);
  }

  void _restoreProfessors(Map<String, dynamic> json) {
    final names = json['facultyNames'];
    if (names is Map) {
      _facultyNames.addAll({
        for (final entry in names.entries)
          if (entry.key is String && entry.value is String)
            entry.key as String:
                CampusFacultyDirectory.find(entry.value as String)?.nameZh ??
                    entry.value as String
      });
    }
    final attended = json['attendedFacultyCourses'];
    if (attended is Map) {
      for (final entry in attended.entries) {
        if (entry.key is! String) continue;
        final key = _normalizeProfessorKey(entry.key as String);
        final ids = _restoredStringList(entry.value);
        if (key.isNotEmpty && ids.isNotEmpty) {
          _attendedFacultyCourses.putIfAbsent(key, () => <String>{}).addAll(ids);
        }
      }
    }
    for (final course in {...transcript.keys, ...courses}) {
      instructor(course);
    }
    if (attended == null) {
      // Older saves tracked completed courses, but not individual attendance.
      for (final course in {...transcript.keys, ...completedCourseIds}) {
        recordClassAttendance(course);
      }
    }
    completedCustomInvites.updateAll((_, e) => _restoreEpisode(e)!);
    final saved = json['professorEncounters'];
    if (saved is Map) {
      for (final row in saved.entries) {
        if (row.value case [final String en, final String zh]) {
          professorEncounters[row.key as String] = _restoredContact((en, zh));
        }
      }
    } else {
      for (final event in completedCustomInvites.values) {
        recordProfessor(event);
      }
    }
  }
}
