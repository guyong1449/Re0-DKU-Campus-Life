import 'package:flutter/material.dart';

import '../theme.dart';

enum CampusItem {
  backpack,
  books,
  chart,
  chicken,
  degree,
  dice,
  dumpling,
  gift,
  lab,
  laptop,
  lollipop,
  medal,
  microphone,
  noodles,
  notebook,
  pasta,
  postcard,
  salad,
  sandwich,
  steak,
  ticket;

  static CampusItem? food(String id) => switch (id) {
        'dining:salad' => salad,
        'dining:noodles' => noodles,
        'dining:sandwich' => sandwich,
        'dining:steak' => steak,
        'dining:pasta' => pasta,
        'dumplingAlibi' || 'newYearTable' => dumpling,
        'halloween' => lollipop,
        _ => null,
      };

  static CampusItem keepsake(String id) {
    if (id.startsWith('keepsake:')) id = id.substring(9);
    return switch (id) {
      'roommate' || 'diceThesis' => dice,
      'poster' || 'posterBlank' || 'baseline' || 'demoLab' => chart,
      'replicatedSample' => lab,
      'micEncore' => microphone,
      'holiday' || 'cultureAfterparty' || 'expo' || 'exhibit' => postcard,
      'shuttle' => ticket,
      'cloudHold' || 'hackSprint' || 'gpuAuction' => laptop,
      'cultureBooth' || 'sortRush' => backpack,
      'makeupReview' ||
      'lessonOffline' ||
      'group' ||
      'teammate' ||
      'sample' ||
      'farewell' ||
      'seminar' ||
      'portfolio' ||
      'project' =>
        notebook,
      _ => food(id) ?? gift,
    };
  }

  static CampusItem milestone(String id) {
    if (id.startsWith('lab:')) return lab;
    return switch (id) {
      'study' || 'prereqs' => books,
      'gpa' || 'target' => degree,
      'fullRun' || 'showcase' => chart,
      'topic' => notebook,
      _ => medal,
    };
  }
}

class CampusItemIcon extends StatelessWidget {
  const CampusItemIcon(this.item,
      {super.key, this.size = 20, this.color = softInk});

  final CampusItem item;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final symbol = switch (item) {
      CampusItem.backpack => Icons.backpack_outlined,
      CampusItem.books => Icons.menu_book_outlined,
      CampusItem.chart => Icons.insert_chart_outlined,
      CampusItem.chicken => Icons.outdoor_grill_outlined,
      CampusItem.degree => Icons.school_outlined,
      CampusItem.dice => Icons.casino_outlined,
      CampusItem.gift => Icons.redeem_outlined,
      CampusItem.lab => Icons.science_outlined,
      CampusItem.laptop => Icons.computer_outlined,
      CampusItem.medal => Icons.military_tech_outlined,
      CampusItem.microphone => Icons.mic_none_rounded,
      CampusItem.noodles => Icons.ramen_dining_outlined,
      CampusItem.notebook => Icons.note_alt_outlined,
      CampusItem.pasta => Icons.dinner_dining_outlined,
      CampusItem.postcard => Icons.photo_outlined,
      CampusItem.steak => Icons.restaurant_rounded,
      CampusItem.ticket => Icons.confirmation_number_outlined,
      CampusItem.lollipop ||
      CampusItem.dumpling ||
      CampusItem.salad ||
      CampusItem.sandwich =>
        null,
    };
    return ExcludeSemantics(
      child: symbol == null
          ? CustomPaint(
              size: Size.square(size),
              painter: _CampusFoodMark(item, color),
            )
          : Icon(symbol, size: size, color: color),
    );
  }
}

class _CampusFoodMark extends CustomPainter {
  const _CampusFoodMark(this.item, this.color);

  final CampusItem item;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.8;
    final path = Path();
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    switch (item) {
      case CampusItem.lollipop:
        canvas.drawCircle(const Offset(9, 8.5), 5.6, paint);
        path
          ..moveTo(13.3, 12.6)
          ..lineTo(20, 19.5)
          ..moveTo(6.3, 8.8)
          ..cubicTo(6.2, 5, 12.7, 5.9, 11.3, 9.4)
          ..quadraticBezierTo(10.7, 10.9, 9, 9.5);
      case CampusItem.dumpling:
        path
          ..moveTo(3, 15)
          ..quadraticBezierTo(6, 7, 12, 6)
          ..quadraticBezierTo(19, 7, 21, 15)
          ..quadraticBezierTo(12, 21, 3, 15)
          ..close()
          ..moveTo(7, 13)
          ..lineTo(8.5, 10)
          ..moveTo(11, 12)
          ..lineTo(12.5, 9)
          ..moveTo(15, 13)
          ..lineTo(16, 11);
      case CampusItem.salad:
        path
          ..moveTo(3, 12)
          ..lineTo(21, 12)
          ..quadraticBezierTo(20, 19, 12, 19)
          ..quadraticBezierTo(4, 19, 3, 12)
          ..moveTo(12, 12)
          ..quadraticBezierTo(6, 12, 6, 6)
          ..quadraticBezierTo(10, 6, 12, 12)
          ..quadraticBezierTo(13, 6, 18, 5)
          ..quadraticBezierTo(18, 10, 15, 12);
      case CampusItem.sandwich:
        path
          ..moveTo(4, 13)
          ..lineTo(11, 5)
          ..quadraticBezierTo(12, 4, 13.5, 5)
          ..lineTo(20, 12)
          ..lineTo(20, 16)
          ..lineTo(11, 20)
          ..lineTo(4, 16)
          ..close()
          ..moveTo(4, 13)
          ..lineTo(11, 16)
          ..lineTo(20, 12);
      default:
        break;
    }
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CampusFoodMark old) =>
      old.item != item || old.color != color;
}
