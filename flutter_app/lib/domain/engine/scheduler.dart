import 'dart:math';

import '../models/course.dart';

enum SchedulingStrategy { fcfs, sjf, rr, mlfq }

class CourseScheduler {
  static List<String> timeline({
    required List<CourseProcess> courses,
    required SchedulingStrategy strategy,
    required int totalAp,
    Map<String, int> caps = const {},
  }) {
    final queue = [...courses];
    final order = {for (final (i, c) in courses.indexed) c.id: i};
    final result = <String>[];
    final used = {for (final course in courses) course.id: 0};
    double remainingWork(CourseProcess c) =>
        max(0, 100 - c.progress) * c.burstW * c.targetMultiplier / c.efficiency;
    int cap(CourseProcess c) => caps[c.id] ?? 3;
    void grant(CourseProcess c, int amount) {
      final give =
          min(amount, min(cap(c) - used[c.id]!, totalAp - result.length));
      for (var i = 0; i < give; i++) {
        result.add(c.id);
      }
      if (give > 0) used[c.id] = used[c.id]! + give;
    }

    switch (strategy) {
      case SchedulingStrategy.fcfs:
        for (final c in queue) {
          grant(c, cap(c));
        }
      case SchedulingStrategy.sjf:
        queue.sort((a, b) {
          final byWork = remainingWork(a).compareTo(remainingWork(b));
          return byWork != 0 ? byWork : order[a.id]!.compareTo(order[b.id]!);
        });
        for (final c in queue) {
          grant(c, cap(c));
        }
      case SchedulingStrategy.rr:
        for (var round = 0; round < 4 && result.length < totalAp; round++) {
          for (final c in queue) {
            grant(c, 1);
          }
        }
      case SchedulingStrategy.mlfq:
        queue.sort((a, b) {
          final byLevel = b.mlfqLevel.compareTo(a.mlfqLevel);
          return byLevel != 0 ? byLevel : order[a.id]!.compareTo(order[b.id]!);
        });
        for (final c in queue) {
          grant(c, c.mlfqLevel);
        }
        for (final c in queue) {
          grant(c, cap(c));
        }
    }
    return result;
  }
}
