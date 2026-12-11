import 'package:flutter/material.dart';

import '../../domain/engine/campus_fallback_policy.dart';
import '../theme.dart';

enum CampusItemArt {
  aiMembership,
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
      'mentor' => facultyCoffeeInvite,
      'washerUnion' => backpack,
      _ => food(id) ??
          CampusFallbackPolicy.failMissingConfig(
            'item_art',
            'Unknown keepsake id "$id".',
          ),
    };
  }

  static CampusItemArt milestone(String id) {
    if (id.startsWith('lab:')) return lab;
    return switch (id) {
      'study' || 'prereqs' => books,
      'gpa' || 'target' => degree,
      'fullRun' || 'showcase' => chart,
      'topic' => notebook,
      'paperDraft' ||
      'paperSubmit' ||
      'paperReply' ||
      'paperDecision' ||
      'conference' ||
      'mentorJunior' =>
        notebook,
      'dateMeet' || 'dateInvite' || 'dateWalk' || 'dateTogether' =>
        galgameGuide,
      'balance' || 'lifeScore' || 'stories' || 'followUp' => medal,
      _ => id.startsWith('relationship:')
          ? galgameGuide
          : CampusFallbackPolicy.failMissingConfig(
              'item_art',
              'Unknown milestone id "$id".',
            ),
    };
  }

  static CampusItemArt product(String id) => switch (id) {
        'ai_membership' => aiMembership,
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
        'campus_radar_pass' => timetable,
        'pomodoro_timer' => timetable,
        'neck_massager' => eyeMask,
        'gan_fast_charger' => powerBank,
        _ => CampusFallbackPolicy.failMissingConfig(
          'item_art',
          'Unknown product id "$id".',
        ),
      };

  static Color productColor(String id) => switch (id) {
        'ai_membership' || 'local_open_model' => const Color(0xff536fa3),
        'cloud_gpu_pack' => const Color(0xff557c8c),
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
        'campus_radar_pass' ||
        'pomodoro_timer' ||
        'campus_shuttle_voucher' =>
          const Color(0xff39737b),
        'neck_massager' => const Color(0xff6c6b9a),
        'gan_fast_charger' => const Color(0xff557345),
        'top_student_notes' ||
        'lab_sticky_notes' ||
        'past_exam_pack' =>
          const Color(0xff7a5f91),
        'lab_overnight_pass' => const Color(0xff557c8c),
        'auditorium_vip_pass' => const Color(0xffa45f72),
        'dean_coffee_invite' => const Color(0xff895b36),
        _ => CampusFallbackPolicy.failMissingConfig(
          'item_art',
          'Unknown productColor id "$id".',
        ),
      };
}
