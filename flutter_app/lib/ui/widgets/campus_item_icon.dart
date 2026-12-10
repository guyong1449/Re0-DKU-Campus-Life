import 'package:flutter/material.dart';

import '../../domain/models/campus_item.dart' as model;
import '../theme.dart';
import 'campus_item_art.dart' show CampusItemArt;
import 'campus_item_rarity.dart' show campusItemRarityAccent, campusItemRarityMist;

export 'campus_item_art.dart';
export 'campus_item_bonuses.dart'
    show campusItemAccentColor, campusItemEffectLines;
export 'campus_item_rarity.dart';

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
