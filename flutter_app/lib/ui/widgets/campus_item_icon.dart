import 'package:flutter/material.dart';

import '../../domain/models/campus_item.dart' as model;
import '../theme.dart';

enum CampusItem {
  aiMembership,
  aiCodingAssistant,
  backpack,
  bikePass,
  blindBox,
  books,
  camera,
  chart,
  chicken,
  cloudGpu,
  coffee,
  coffeePass,
  degree,
  deliveryPass,
  dice,
  dumpling,
  energyDrink,
  esportsGear,
  fragrance,
  galgameGuide,
  gift,
  gimbal,
  headphones,
  lab,
  laptop,
  latexLibrary,
  lollipop,
  literatureManager,
  localModel,
  mechanicalKeyboard,
  medal,
  microphone,
  monitor,
  noodles,
  notebook,
  pasta,
  powerBank,
  printingVoucher,
  railTicket,
  postcard,
  showVoucher,
  salad,
  sandwich,
  steak,
  streamBadge,
  takoyaki,
  timetable,
  ticket,
  usbDrive;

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

  static CampusItem product(String id) => switch (id) {
        'ai_membership' => aiMembership,
        'ai_coding_assistant' => aiCodingAssistant,
        'literature_manager' => literatureManager,
        'latex_notion_library' => latexLibrary,
        'cross_major_timetable' => timetable,
        'time_block_planner' => notebook,
        'dual_core_schedule' => timetable,
        'noise_cancelling_headphones' => headphones,
        'custom_mechanical_keyboard' => mechanicalKeyboard,
        'portable_high_refresh_monitor' => monitor,
        'cloud_gpu_pack' => cloudGpu,
        'local_open_model' => localModel,
        'coffee_monthly_pass' => coffeePass,
        'bike_monthly_pass' => bikePass,
        'delivery_saver_pass' => deliveryPass,
        'magnetic_power_bank' => powerBank,
        'retro_ccd_camera' => camera,
        'handheld_gimbal' => gimbal,
        'niche_fragrance' => fragrance,
        'duo_show_ticket' => showVoucher,
        'galgame_guide' => galgameGuide,
        'senior_usb_drive' => usbDrive,
        'stream_fan_badge' => streamBadge,
        'esports_accelerator' => esportsGear,
        'iced_americano' => coffee,
        'dayuwan_takoyaki' => takoyaki,
        'energy_drink' => energyDrink,
        'blind_box_figure' => blindBox,
        'printing_voucher' => printingVoucher,
        'saturday_rail_ticket' => railTicket,
        _ => gift,
      };

  static Color productColor(String id) => switch (id) {
        'ai_membership' || 'local_open_model' => const Color(0xff536fa3),
        'ai_coding_assistant' || 'cloud_gpu_pack' => const Color(0xff557c8c),
        'literature_manager' ||
        'latex_notion_library' =>
          const Color(0xff7a5f91),
        'cross_major_timetable' ||
        'printing_voucher' =>
          const Color(0xff9a7041),
        'time_block_planner' => energyMint,
        'dual_core_schedule' => const Color(0xff39737b),
        'noise_cancelling_headphones' ||
        'portable_high_refresh_monitor' =>
          const Color(0xff4d6974),
        'custom_mechanical_keyboard' ||
        'esports_accelerator' =>
          const Color(0xff8b554d),
        'coffee_monthly_pass' || 'iced_americano' => const Color(0xff895b36),
        'bike_monthly_pass' ||
        'saturday_rail_ticket' =>
          const Color(0xff39737b),
        'delivery_saver_pass' || 'dayuwan_takoyaki' => const Color(0xffa4663f),
        'magnetic_power_bank' || 'energy_drink' => const Color(0xff557345),
        'retro_ccd_camera' || 'blind_box_figure' => const Color(0xffa45f72),
        'handheld_gimbal' || 'duo_show_ticket' => const Color(0xff4f7696),
        'niche_fragrance' || 'galgame_guide' => const Color(0xff9a668d),
        'senior_usb_drive' || 'stream_fan_badge' => const Color(0xff6c6b9a),
        _ => softInk,
      };
}

class CampusItemIcon extends StatelessWidget {
  const CampusItemIcon(this.item,
      {super.key, this.size = 20, this.color = softInk});

  CampusItemIcon.product(
    String itemId, {
    super.key,
    this.size = 20,
  })  : item = CampusItem.product(itemId),
        color = CampusItem.productColor(itemId);

  final CampusItem item;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final symbol = switch (item) {
      CampusItem.aiMembership => Icons.psychology_alt_outlined,
      CampusItem.aiCodingAssistant => Icons.code_rounded,
      CampusItem.backpack => Icons.backpack_outlined,
      CampusItem.bikePass => Icons.pedal_bike_rounded,
      CampusItem.blindBox => Icons.inventory_2_outlined,
      CampusItem.books => Icons.menu_book_outlined,
      CampusItem.camera => Icons.camera_alt_outlined,
      CampusItem.chart => Icons.insert_chart_outlined,
      CampusItem.chicken => Icons.outdoor_grill_outlined,
      CampusItem.cloudGpu => Icons.cloud_outlined,
      CampusItem.coffeePass => Icons.local_cafe_outlined,
      CampusItem.degree => Icons.school_outlined,
      CampusItem.deliveryPass => Icons.delivery_dining_outlined,
      CampusItem.dice => Icons.casino_outlined,
      CampusItem.energyDrink => Icons.bolt_rounded,
      CampusItem.esportsGear => Icons.sports_esports_outlined,
      CampusItem.fragrance => Icons.spa_outlined,
      CampusItem.galgameGuide => Icons.favorite_border_rounded,
      CampusItem.gift => Icons.redeem_outlined,
      CampusItem.gimbal => Icons.videocam_outlined,
      CampusItem.headphones => Icons.headphones_rounded,
      CampusItem.lab => Icons.science_outlined,
      CampusItem.laptop => Icons.computer_outlined,
      CampusItem.latexLibrary => Icons.functions_rounded,
      CampusItem.literatureManager => Icons.library_books_outlined,
      CampusItem.localModel => Icons.memory_rounded,
      CampusItem.mechanicalKeyboard => Icons.keyboard_outlined,
      CampusItem.medal => Icons.military_tech_outlined,
      CampusItem.microphone => Icons.mic_none_rounded,
      CampusItem.monitor => Icons.monitor_outlined,
      CampusItem.noodles => Icons.ramen_dining_outlined,
      CampusItem.notebook => Icons.note_alt_outlined,
      CampusItem.pasta => Icons.dinner_dining_outlined,
      CampusItem.powerBank => Icons.battery_charging_full_rounded,
      CampusItem.printingVoucher => Icons.print_outlined,
      CampusItem.railTicket => Icons.train_outlined,
      CampusItem.postcard => Icons.photo_outlined,
      CampusItem.showVoucher => Icons.theater_comedy_outlined,
      CampusItem.streamBadge => Icons.live_tv_outlined,
      CampusItem.timetable => Icons.calendar_month_outlined,
      CampusItem.usbDrive => Icons.usb_rounded,
      CampusItem.steak => Icons.restaurant_rounded,
      CampusItem.ticket => Icons.confirmation_number_outlined,
      CampusItem.coffee => Icons.coffee_rounded,
      CampusItem.takoyaki => Icons.tapas_outlined,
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

List<String> campusItemEffectLines(model.CampusItem item, bool isChinese) {
  final statLine = item.statModifiers.entries
      .map((entry) => _effectEntry(entry.key, entry.value, isChinese))
      .where((label) => label.isNotEmpty)
      .join(' · ');
  return [
    if (statLine.isNotEmpty) statLine,
    if (item.isConsumable) isChinese ? '揭晓高风险 +8%' : 'Reveal risky odds +8%',
  ];
}

String campusItemEffectLabel(model.CampusItem item, bool isChinese) =>
    campusItemEffectLines(item, isChinese).join('\n');

Color campusItemAccentColor(model.CampusItem item) {
  final modifiers = item.statModifiers;
  if ((modifiers['weeklyActionPoints'] ?? 0) > 0 ||
      (modifiers['energy'] ?? 0) > 0 ||
      (modifiers['restBonus'] ?? 0) > 0 ||
      (modifiers['energyCostReductionPercent'] ?? 0) > 0) {
    return energyMint;
  }
  if ((modifiers['academic'] ?? 0) > 0 ||
      (modifiers['academicPercent'] ?? 0) > 0) {
    return seafoam;
  }
  if ((modifiers['tech'] ?? 0) > 0 ||
      (modifiers['techPercent'] ?? 0) > 0) {
    return sky;
  }
  if ((modifiers['social'] ?? 0) > 0 ||
      (modifiers['socialPercent'] ?? 0) > 0 ||
      (modifiers['socialCostReductionPercent'] ?? 0) > 0) {
    return alert;
  }
  if ((modifiers['money'] ?? 0) > 0 ||
      (modifiers['moneyGainPercent'] ?? 0) > 0 ||
      (modifiers['shopDiscountPercent'] ?? 0) > 0) {
    return sand;
  }
  return switch (item.category) {
    'hardware_compute' => sky,
    'social_romance' || 'aesthetics_traffic' => alert,
    'home_side_hustle' => sand,
    'life_endurance' => energyMint,
    _ => seafoam,
  };
}

Color campusItemCardColor(model.CampusItem item) {
  final accent = campusItemAccentColor(item);
  if (accent == sky) return professionalMist;
  if (accent == alert) return socialClayMist;
  if (accent == sand) return moneySandMist;
  if (accent == energyMint) return energyMintMist;
  return academicMist;
}

String _effectEntry(String key, int value, bool isChinese) {
  if (key == 'weeklyActionPoints') {
    return isChinese ? '+$value 每周行动点' : '+$value weekly AP';
  }
  final (labelZh, labelEn, isReduction, isPercent) = switch (key) {
    'academicPercent' => ('学业', 'Academic', false, true),
    'techPercent' => ('专业', 'Tech', false, true),
    'socialPercent' => ('人际', 'Social', false, true),
    'moneyGainPercent' => ('收入', 'Income', false, true),
    'energyCostReductionPercent' => ('精力消耗', 'Energy cost', true, true),
    'socialCostReductionPercent' => ('社交消耗', 'Social cost', true, true),
    'shopDiscountPercent' => ('购买价格', 'Shop price', true, true),
    'crossMajorEventWeightPercent' => (
        '跨专业事件',
        'Cross-major events',
        false,
        true
      ),
    'riskChancePercent' => ('高风险胜率', 'Risky odds', false, true),
    'restBonus' => ('休息恢复', 'Rest recovery', false, false),
    'academic' => ('立刻加学业', 'Academic now', false, false),
    'tech' => ('立刻加专业', 'Tech now', false, false),
    'social' => ('立刻加人际', 'Social now', false, false),
    'energy' => ('立刻回精力', 'Energy now', false, false),
    'money' => ('立刻得金钱', 'Money now', false, false),
    _ => ('', '', false, false),
  };
  if (labelZh.isEmpty) return '';
  final sign = isReduction ? '-' : '+';
  return '${isChinese ? labelZh : labelEn} $sign$value${isPercent ? '%' : ''}';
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
