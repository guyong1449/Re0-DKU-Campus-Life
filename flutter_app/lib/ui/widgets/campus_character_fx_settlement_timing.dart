import 'package:flutter/material.dart';

double settlementMarkOpacity(double seconds, double delay, double life) {
  final age = seconds - delay;
  if (age <= 0 || age >= life) return 0;
  final rise = Curves.easeOut.transform((age / .24).clamp(0.0, 1.0));
  final tail = Curves.easeIn.transform(((life - age) / (life - .24)).clamp(0.0, 1.0));
  return rise * tail;
}
