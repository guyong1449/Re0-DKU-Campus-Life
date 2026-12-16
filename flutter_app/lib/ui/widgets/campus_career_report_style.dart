import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

const careerReportTitleFamily = 'CampusTitle';

const careerReportSerifFamily = 'Noto Serif SC';

const careerReportSerifFallback = <String>[
  'Songti SC',
  'STSong',
  'SimSun',
  'NSimSun',
  'Source Han Serif SC',
  'Georgia',
  'serif',
  if (kIsWeb) 'Roboto',
];

const careerReportInk = Color(0xff23332a);

const careerReportTint = Color(0xfffcf0e2);

const careerReportMuted = Color(0xff5b665c);

const careerReportRule = Color(0xffeddcc8);

const careerReportRuleStrong = Color(0xffe0ccb4);

const careerReportGold = Color(0xffc79e54);

const careerReportAmber = Color(0xff355c7d);

const careerReportForest = Color(0xff1e6b47);

const careerReportForestDeep = Color(0xff27493a);

const careerReportForestSoft = Color(0xffeff5f1);

const careerReportCrimson = Color(0xffb83f3a);

const careerReportCrimsonSoft = Color(0xfffdf2f1);

const careerReportCrimsonDeep = Color(0xff8a2c28);

const careerReportCrimsonBorder = Color(0xffebd0ce);

const careerReportTitleStyle = TextStyle(
  fontFamily: careerReportSerifFamily,
  fontFamilyFallback: careerReportSerifFallback,
  fontWeight: FontWeight.w400,
  height: 1.3,
  letterSpacing: 0.4,
);

const careerReportBodyStyle = TextStyle(
  fontFamily: careerReportSerifFamily,
  fontFamilyFallback: careerReportSerifFallback,
  fontWeight: FontWeight.w400,
  fontSize: 14,
  height: 1.72,
  color: careerReportInk,
);

const careerReportLabelStyle = TextStyle(
  fontFamily: careerReportSerifFamily,
  fontFamilyFallback: careerReportSerifFallback,
  fontWeight: FontWeight.w400,
  fontSize: 12,
  letterSpacing: 0.5,
  color: careerReportMuted,
);
