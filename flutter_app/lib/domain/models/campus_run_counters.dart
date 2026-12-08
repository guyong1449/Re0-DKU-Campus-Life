/// A typed view over the existing persistent counter map.
/// Reads never insert defaults; null assignments remove optional counters.
class CampusRunCounters {
  CampusRunCounters(this._values);

  final Map<String, int> _values;

  void _write(String key, int? value) {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  int get actionSlot => _values['actionSlot'] ?? 1;
  set actionSlot(int? value) => _write('actionSlot', value);

  int get weekStartEnergy => _values['weekStartEnergy'] ?? 0;
  set weekStartEnergy(int? value) => _write('weekStartEnergy', value);

  int get wellRestedActions => _values['wellRestedActions'] ?? 0;
  set wellRestedActions(int? value) => _write('wellRestedActions', value);

  int get hotStreakActions => _values['hotStreakActions'] ?? 0;
  set hotStreakActions(int? value) => _write('hotStreakActions', value);

  int get attendanceStreak => _values['attendanceStreak'] ?? 0;
  set attendanceStreak(int? value) => _write('attendanceStreak', value);

  int get missedStudyWeeks => _values['missedStudyWeeks'] ?? 0;
  set missedStudyWeeks(int? value) => _write('missedStudyWeeks', value);

  int get sparkMissStreak => _values['sparkMissStreak'] ?? 0;
  set sparkMissStreak(int? value) => _write('sparkMissStreak', value);

  int get sparkIgnitionPercent => _values['sparkIgnitionPercent'] ?? 0;
  set sparkIgnitionPercent(int? value) => _write('sparkIgnitionPercent', value);

  int get sparkIgnitionMultiplierPoints =>
      _values['sparkIgnitionMultiplierPoints'] ?? 0;
  set sparkIgnitionMultiplierPoints(int? value) =>
      _write('sparkIgnitionMultiplierPoints', value);

  int get studyActionCount => _values['studyActionCount'] ?? 0;
  set studyActionCount(int? value) => _write('studyActionCount', value);

  int get researchActionCount => _values['researchActionCount'] ?? 0;
  set researchActionCount(int? value) => _write('researchActionCount', value);

  int get socialActionCount => _values['socialActionCount'] ?? 0;
  set socialActionCount(int? value) => _write('socialActionCount', value);

  int get campusLifeActionCount => _values['campusLifeActionCount'] ?? 0;
  set campusLifeActionCount(int? value) =>
      _write('campusLifeActionCount', value);

  int get mealOutingCount => _values['mealOutingCount'] ?? 0;
  set mealOutingCount(int? value) => _write('mealOutingCount', value);

  int get randomEventHandledCount => _values['randomEventHandledCount'] ?? 0;
  set randomEventHandledCount(int? value) =>
      _write('randomEventHandledCount', value);

  int get inspirationOrComboCount => _values['inspirationOrComboCount'] ?? 0;
  set inspirationOrComboCount(int? value) =>
      _write('inspirationOrComboCount', value);

  bool get courseSelectionRequired => _values['courseSelectionRequired'] == 1;
  set courseSelectionRequired(bool value) =>
      _write('courseSelectionRequired', value ? 1 : null);
}
