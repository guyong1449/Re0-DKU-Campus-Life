import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/models/campus_item.dart' as model;
import '../theme.dart';

enum CampusItemArt {
  aiMembership,
  aiCodingAssistant,
  annotatedNote,
  auditoriumPass,
  backpack,
  bikePass,
  blindBox,
  books,
  camera,
  carpoolVoucher,
  catCharm,
  chart,
  chicken,
  cloudGpu,
  coffee,
  coffeePass,
  coffeeStampCard,
  degree,
  deliveryPass,
  dice,
  dumpling,
  energyDrink,
  esportsGear,
  eyeMask,
  facultyCoffeeInvite,
  fragrance,
  galgameGuide,
  gift,
  gimbal,
  headphones,
  lab,
  labOvernightPass,
  labStickyNotes,
  laptop,
  latexLibrary,
  lollipop,
  lambChops,
  familyMartOden,
  literatureManager,
  localModel,
  mechanicalKeyboard,
  medal,
  milkTeaCoupon,
  microphone,
  monitor,
  noodles,
  notebook,
  pastExamPack,
  pasta,
  powerBank,
  printingVoucher,
  railTicket,
  postcard,
  snackStash,
  showVoucher,
  salad,
  sandwich,
  stickerPack,
  streamBadge,
  takoyaki,
  timetable,
  ticket,
  topStudentNotes,
  usbDrive,
  croissant,
  lemonTea,
  onigiri,
  dripCoffee,
  deliveryCoupon,
  usbcAdapter,
  mintTin,
  catTreat,
  umbrella,
  handWarmer,
  skateboard,
  electricScooter,
  dukeHoodie,
  externalSsd,
  plushBear,
  pourOverKit,
  instantFilm;

  static CampusItemArt? food(String id) => switch (id) {
        'dining:salad' => salad,
        'dining:noodles' => noodles,
        'dining:sandwich' => sandwich,
        'dining:steak' => lambChops,
        'dining:pasta' => pasta,
        'dumplingAlibi' || 'newYearTable' => dumpling,
        'halloween' => lollipop,
        _ => null,
      };

  static CampusItemArt keepsake(String id) {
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

  static CampusItemArt milestone(String id) {
    if (id.startsWith('lab:')) return lab;
    return switch (id) {
      'study' || 'prereqs' => books,
      'gpa' || 'target' => degree,
      'fullRun' || 'showcase' => chart,
      'topic' => notebook,
      _ => medal,
    };
  }

  static CampusItemArt product(String id) => switch (id) {
        'ai_membership' => aiMembership,
        'ai_coding_assistant' => aiCodingAssistant,
        'literature_manager' => literatureManager,
        'latex_notion_library' => latexLibrary,
        'cross_major_timetable' => pourOverKit,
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
        'duo_show_ticket' => instantFilm,
        'galgame_guide' => galgameGuide,
        'senior_usb_drive' => usbDrive,
        'stream_fan_badge' => streamBadge,
        'esports_accelerator' => esportsGear,
        'campus_skateboard' => skateboard,
        'electric_scooter' => electricScooter,
        'duke_hoodie' => dukeHoodie,
        'external_ssd' => externalSsd,
        'iced_americano' => coffee,
        'dayuwan_takoyaki' => takoyaki,
        'energy_drink' => energyDrink,
        'blind_box_figure' => blindBox,
        'pocket_mint_tin' => mintTin,
        'saturday_rail_ticket' => railTicket,
        'familymart_oden' => familyMartOden,
        'milk_tea_coupon' => milkTeaCoupon,
        'free_coffee_stamp' => coffeeStampCard,
        'delivery_coupon' => deliveryCoupon,
        'butter_croissant' => croissant,
        'fresh_sandwich' => sandwich,
        'iced_lemon_tea' => lemonTea,
        'convenience_onigiri' => onigiri,
        'drip_coffee_bag' => dripCoffee,
        'usbc_adapter' => usbcAdapter,
        'cat_treat_stick' => catTreat,
        'clear_umbrella' => umbrella,
        'hand_warmer_pack' => handWarmer,
        'steam_eye_mask' => eyeMask,
        'club_free_sticker_pack' => stickerPack,
        'dorm_snack_stash' => snackStash,
        'campus_cat_charm' => plushBear,
        'top_student_notes' => topStudentNotes,
        'lab_sticky_notes' => labStickyNotes,
        'past_exam_pack' => pastExamPack,
        'campus_shuttle_voucher' => carpoolVoucher,
        'lab_overnight_pass' => labOvernightPass,
        'auditorium_vip_pass' => auditoriumPass,
        'dean_coffee_invite' => facultyCoffeeInvite,
        _ => gift,
      };

  static Color productColor(String id) => switch (id) {
        'ai_membership' || 'local_open_model' => const Color(0xff536fa3),
        'ai_coding_assistant' || 'cloud_gpu_pack' => const Color(0xff557c8c),
        'literature_manager' ||
        'latex_notion_library' =>
          const Color(0xff7a5f91),
        'cross_major_timetable' ||
        'butter_croissant' ||
        'fresh_sandwich' ||
        'convenience_onigiri' ||
        'drip_coffee_bag' ||
        'free_coffee_stamp' =>
          const Color(0xff895b36),
        'pocket_mint_tin' ||
        'iced_lemon_tea' ||
        'clear_umbrella' =>
          const Color(0xff39737b),
        'usbc_adapter' || 'external_ssd' => const Color(0xff557c8c),
        'familymart_oden' ||
        'dorm_snack_stash' ||
        'delivery_coupon' ||
        'hand_warmer_pack' =>
          const Color(0xffa4663f),
        'milk_tea_coupon' ||
        'club_free_sticker_pack' ||
        'cat_treat_stick' ||
        'campus_cat_charm' =>
          const Color(0xffa45f72),
        'campus_skateboard' || 'electric_scooter' => const Color(0xff4f7696),
        'duke_hoodie' => const Color(0xff4b6278),
        'steam_eye_mask' => const Color(0xff6c6b9a),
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
    Color? tint,
  })  : item = CampusItemArt.product(itemId),
        color = tint ?? CampusItemArt.productColor(itemId);

  final CampusItemArt item;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final symbol = switch (item) {
      CampusItemArt.aiMembership => Icons.psychology_alt_outlined,
      CampusItemArt.aiCodingAssistant => Icons.code_rounded,
      CampusItemArt.annotatedNote => Icons.draw_outlined,
      CampusItemArt.auditoriumPass => Icons.theater_comedy_outlined,
      CampusItemArt.backpack => Icons.backpack_outlined,
      CampusItemArt.bikePass => Icons.local_drink_outlined,
      CampusItemArt.blindBox => Icons.inventory_2_outlined,
      CampusItemArt.books => Icons.menu_book_outlined,
      CampusItemArt.camera => Icons.camera_alt_outlined,
      CampusItemArt.carpoolVoucher => Icons.local_taxi_outlined,
      CampusItemArt.catCharm => Icons.pets_outlined,
      CampusItemArt.chart => Icons.insert_chart_outlined,
      CampusItemArt.chicken => Icons.outdoor_grill_outlined,
      CampusItemArt.cloudGpu => Icons.cloud_outlined,
      CampusItemArt.coffeePass => Icons.local_cafe_outlined,
      CampusItemArt.coffeeStampCard => Icons.loyalty_outlined,
      CampusItemArt.degree => Icons.school_outlined,
      CampusItemArt.deliveryPass => Icons.local_offer_outlined,
      CampusItemArt.dice => Icons.casino_outlined,
      CampusItemArt.energyDrink => Icons.bolt_rounded,
      CampusItemArt.esportsGear => Icons.sports_esports_outlined,
      CampusItemArt.eyeMask => Icons.bedtime_outlined,
      CampusItemArt.facultyCoffeeInvite => Icons.groups_outlined,
      CampusItemArt.fragrance => Icons.spa_outlined,
      CampusItemArt.galgameGuide => Icons.favorite_rounded,
      CampusItemArt.gift => Icons.redeem_outlined,
      CampusItemArt.gimbal => Icons.videocam_outlined,
      CampusItemArt.headphones => Icons.headphones_rounded,
      CampusItemArt.lab => Icons.science_outlined,
      CampusItemArt.labOvernightPass => Icons.badge_outlined,
      CampusItemArt.labStickyNotes => Icons.sticky_note_2_outlined,
      CampusItemArt.laptop => Icons.computer_outlined,
      CampusItemArt.latexLibrary => Icons.functions_rounded,
      CampusItemArt.familyMartOden => Icons.soup_kitchen_outlined,
      CampusItemArt.literatureManager => Icons.library_books_outlined,
      CampusItemArt.localModel => Icons.memory_rounded,
      CampusItemArt.mechanicalKeyboard => Icons.keyboard_outlined,
      CampusItemArt.medal => Icons.military_tech_outlined,
      CampusItemArt.milkTeaCoupon => Icons.local_drink_outlined,
      CampusItemArt.microphone => Icons.mic_none_rounded,
      CampusItemArt.monitor => Icons.monitor_outlined,
      CampusItemArt.noodles => Icons.ramen_dining_outlined,
      CampusItemArt.notebook => Icons.note_alt_outlined,
      CampusItemArt.pastExamPack => Icons.quiz_outlined,
      CampusItemArt.pasta => Icons.dinner_dining_outlined,
      CampusItemArt.powerBank => Icons.chair_outlined,
      CampusItemArt.printingVoucher => Icons.print_outlined,
      CampusItemArt.railTicket => Icons.train_outlined,
      CampusItemArt.postcard => Icons.photo_outlined,
      CampusItemArt.showVoucher => Icons.theater_comedy_outlined,
      CampusItemArt.snackStash => Icons.cookie_outlined,
      CampusItemArt.stickerPack => Icons.style_outlined,
      CampusItemArt.streamBadge => Icons.live_tv_outlined,
      CampusItemArt.timetable => Icons.calendar_month_outlined,
      CampusItemArt.usbDrive => Icons.usb_rounded,
      CampusItemArt.lambChops => Icons.outdoor_grill_rounded,
      CampusItemArt.ticket => Icons.confirmation_number_outlined,
      CampusItemArt.topStudentNotes => Icons.auto_stories_outlined,
      CampusItemArt.coffee => Icons.coffee_rounded,
      CampusItemArt.takoyaki => Icons.tapas_outlined,
      CampusItemArt.croissant => Icons.bakery_dining_outlined,
      CampusItemArt.lemonTea => Icons.local_bar_outlined,
      CampusItemArt.onigiri => Icons.rice_bowl_outlined,
      CampusItemArt.dripCoffee => Icons.coffee_maker_outlined,
      CampusItemArt.deliveryCoupon => Icons.delivery_dining_outlined,
      CampusItemArt.usbcAdapter => Icons.cable_rounded,
      CampusItemArt.mintTin => Icons.medication_outlined,
      CampusItemArt.catTreat => Icons.pets_outlined,
      CampusItemArt.umbrella => Icons.umbrella_outlined,
      CampusItemArt.handWarmer => Icons.whatshot_outlined,
      CampusItemArt.skateboard => Icons.skateboarding_rounded,
      CampusItemArt.electricScooter => Icons.electric_scooter_rounded,
      CampusItemArt.dukeHoodie => Icons.checkroom_outlined,
      CampusItemArt.externalSsd => Icons.sd_storage_outlined,
      CampusItemArt.plushBear => Icons.toys_outlined,
      CampusItemArt.pourOverKit => Icons.coffee_maker_outlined,
      CampusItemArt.instantFilm => Icons.photo_camera_back_outlined,
      CampusItemArt.lollipop ||
      CampusItemArt.dumpling ||
      CampusItemArt.salad ||
      CampusItemArt.sandwich =>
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

Color campusItemRarityAccent(model.CampusItemRarity rarity) => switch (rarity) {
      model.CampusItemRarity.common => sky,
      model.CampusItemRarity.rare => seafoam,
      model.CampusItemRarity.epic => moneyAccent,
    };

Color campusItemRarityMist(model.CampusItemRarity rarity) => switch (rarity) {
      model.CampusItemRarity.common => professionalMist,
      model.CampusItemRarity.rare => academicMist,
      model.CampusItemRarity.epic => moneyMist,
    };

IconData campusItemRarityIcon(model.CampusItemRarity rarity) =>
    switch (rarity) {
      model.CampusItemRarity.common => Icons.sell_outlined,
      model.CampusItemRarity.rare => Icons.auto_awesome_outlined,
      model.CampusItemRarity.epic => Icons.auto_awesome_rounded,
    };

String campusItemRarityLabel(
  model.CampusItemRarity rarity,
  bool isChinese,
) =>
    switch (rarity) {
      model.CampusItemRarity.common => isChinese ? '常备' : 'Basic',
      model.CampusItemRarity.rare => isChinese ? '好用' : 'Handy',
      model.CampusItemRarity.epic => isChinese ? '神器' : 'Clutch',
    };

class CampusProductIcon extends StatelessWidget {
  const CampusProductIcon({
    super.key,
    required this.item,
    this.size = 42,
    this.neutralFrame = false,
  });

  final model.CampusItem item;
  final double size;
  final bool neutralFrame;

  @override
  Widget build(BuildContext context) {
    final accent = neutralFrame ? sky : campusItemRarityAccent(item.rarity);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color:
            neutralFrame ? professionalMist : campusItemRarityMist(item.rarity),
        borderRadius: BorderRadius.circular(size * .28),
        border: Border.all(color: accent.withValues(alpha: .45)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: size * .17,
            right: size * .17,
            bottom: size * .18,
            child: Container(
              height: 1,
              color: accent.withValues(alpha: .13),
            ),
          ),
          Positioned(
            right: size * .09,
            top: size * .09,
            child: Container(
              width: size * .13,
              height: size * .13,
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: accent.withValues(alpha: .28),
                  ),
                  bottom: BorderSide(
                    color: accent.withValues(alpha: .28),
                  ),
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(size * .05),
                ),
              ),
            ),
          ),
          CampusItemIcon.product(
            item.id,
            size: size * .54,
            tint: accent,
          ),
        ],
      ),
    );
  }
}

class CampusItemRarityBadge extends StatelessWidget {
  const CampusItemRarityBadge({
    super.key,
    required this.rarity,
    required this.isChinese,
    this.compact = false,
  });

  final model.CampusItemRarity rarity;
  final bool isChinese;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = campusItemRarityAccent(rarity);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 7,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: campusItemRarityMist(rarity),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: .42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            campusItemRarityIcon(rarity),
            size: compact ? 11 : 13,
            color: accent,
          ),
          SizedBox(width: compact ? 3 : 4),
          Flexible(
            child: Text(
              campusItemRarityLabel(rarity, isChinese),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: accent,
                fontSize: compact ? 9 : 11,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
        ],
      ),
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
  ];
}

Color campusItemAccentColor(model.CampusItem item) {
  final modifiers = item.statModifiers;
  if ((modifiers['energyMax'] ?? 0) > 0 ||
      (modifiers['weeklyRestBonus'] ?? 0) > 0 ||
      (modifiers['energy'] ?? 0) > 0 ||
      (modifiers['restBonus'] ?? 0) > 0 ||
      (modifiers['energyCostReductionPercent'] ?? 0) > 0) {
    return energyMint;
  }
  if ((modifiers['academic'] ?? 0) > 0 ||
      (modifiers['academicPercent'] ?? 0) > 0) {
    return seafoam;
  }
  if ((modifiers['tech'] ?? 0) > 0 || (modifiers['techPercent'] ?? 0) > 0) {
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

Color campusItemFlatSurface(model.CampusItemRarity rarity) =>
    Color.lerp(panelInk, campusItemRarityMist(rarity), .24)!;

String _effectEntry(String key, int value, bool isChinese) {
  if (key == 'sparkMultiplierPoints' ||
      key == 'lowEnergySparkMultiplierPoints' ||
      key == 'sparkIgnitionMultiplierPoints') {
    final (labelZh, labelEn) = switch (key) {
      'sparkMultiplierPoints' => ('火花倍率', 'Spark multiplier'),
      'lowEnergySparkMultiplierPoints' => ('${CampusTerms.sparkBounceBackZh}火花倍率', '${CampusTerms.sparkBounceBackEn} spark multiplier'),
      'sparkIgnitionMultiplierPoints' => ('下次火花倍率', 'Next spark multiplier'),
      _ => ('', ''),
    };
    final factor = (value / 100).toStringAsFixed(2);
    return '${isChinese ? labelZh : labelEn} +$factor×';
  }
  final (labelZh, labelEn, isReduction, isPercent) = switch (key) {
    'academicPercent' => ('学业', 'Academic', false, true),
    'techPercent' => ('技能', 'Skill', false, true),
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
    'inspirationPercent' => ('火花概率', 'Spark chance', false, true),
    'sparkIgnitionPercent' => ('下次火花概率', 'Next spark chance', false, true),
    'sparkEnergyRecovery' => ('火花回精', 'Spark energy', false, false),
    'sparkMoneyBonus' => ('火花加钱', 'Spark money', false, false),
    'energyMax' => ('精力上限', 'Energy cap', false, false),
    'weeklyRestBonus' => ('每周休整恢复', 'Weekly rest recovery', false, false),
    'restBonus' => ('休息恢复', 'Rest recovery', false, false),
    'academic' => ('立刻加学业', 'Academic now', false, false),
    'tech' => ('立刻加技能', 'Skill now', false, false),
    'social' => ('立刻加人际', 'Social now', false, false),
    'energy' => value < 0 ? ('消耗精力', 'Energy', false, false) : ('立刻回精力', 'Energy now', false, false),
    'money' => ('立刻得金钱', 'Money now', false, false),
    _ => ('', '', false, false),
  };
  if (labelZh.isEmpty) return '';
  final sign = (isReduction || value < 0) ? '-' : '+';
  return '${isChinese ? labelZh : labelEn} $sign${value.abs()}${isPercent ? '%' : ''}';
}

class _CampusFoodMark extends CustomPainter {
  const _CampusFoodMark(this.item, this.color);

  final CampusItemArt item;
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
      case CampusItemArt.lollipop:
        canvas.drawCircle(const Offset(9, 8.5), 5.6, paint);
        path
          ..moveTo(13.3, 12.6)
          ..lineTo(20, 19.5)
          ..moveTo(6.3, 8.8)
          ..cubicTo(6.2, 5, 12.7, 5.9, 11.3, 9.4)
          ..quadraticBezierTo(10.7, 10.9, 9, 9.5);
      case CampusItemArt.dumpling:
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
      case CampusItemArt.salad:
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
      case CampusItemArt.sandwich:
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
