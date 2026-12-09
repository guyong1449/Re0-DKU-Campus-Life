import 'package:flutter/material.dart';
import '../domain/models/campus_appearance.dart';

const semesterPadding = EdgeInsets.fromLTRB(16, 8, 16, 20);

typedef CampusStart = ({
  String goal,
  String studentName,
  String gender,
  String pronouns,
  CampusAppearance appearance
});
