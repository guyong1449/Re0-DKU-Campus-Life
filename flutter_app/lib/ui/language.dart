import 'package:flutter/material.dart';

extension GameLanguage on BuildContext {
  String get gameTitle => choose('DKU CS Life from Zero', '从零开始的 DKU CS 生活');
  bool get isChinese => Localizations.localeOf(this).languageCode == 'zh';
  String choose(String english, String chinese) => isChinese ? chinese : english;
}

const campusEnterLabel = 'Enter';
