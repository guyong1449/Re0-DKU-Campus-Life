import '../models/campus_appearance.dart';

export '../models/campus_appearance.dart' show CampusExpression;

CampusExpression campusFinaleExpression(
        {required bool reached, bool recovering = false}) => recovering
        ? CampusExpression.resignedSmile
        : (reached ? CampusExpression.happySmile : CampusExpression.neutral);
