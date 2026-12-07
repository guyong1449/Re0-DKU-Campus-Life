import '../models/campus_run.dart';

typedef CampusItemSource = ({
  String itemId,
  String en,
  String zh,
});

typedef CampusDirectedItemSource = ({
  String actionId,
  String en,
  List<String> itemIds,
  String zh,
});

/// Explicit daily rewards, limited per item per in-game week.
const campusDailyItemSources = <String, CampusItemSource>{
  'accept_drink:peerMeal': (
    itemId: 'energy_drink',
    en: 'Friends & romance · Take the drink at a meal with friends',
    zh: '社交与恋爱 · 约朋友吃饭时收下饮料',
  ),
};

const campusStoryItemSources = <CampusItemSource>[
  (
    itemId: 'iced_americano',
    en: 'Breakfast · Buy an iced Americano before class',
    zh: '早餐 · 早八前买一杯冰美式',
  ),
  (
    itemId: 'senior_usb_drive',
    en: 'Story · Follow up on a senior’s old project',
    zh: '剧情 · 跟进学长学姐留下的旧项目'
  ),
  (
    itemId: 'campus_cat_charm',
    en: 'Surprise · Pick up a limited Duke plush bear on campus',
    zh: '突发惊喜 · 偶遇一只限定的 Duke 毛绒熊熊'
  ),
  (
    itemId: 'duo_show_ticket',
    en: 'Social or shop · Pick up an instant film pack for hangouts',
    zh: '人脉或小卖部 · 收到一盒拍立得相纸盒'
  ),
];

const campusDirectedDropSources = <CampusDirectedItemSource>[
  (
    actionId: 'class',
    en: 'Class and study',
    zh: '上课与备考',
    itemIds: [
      'pocket_mint_tin',
      'butter_croissant',
      'iced_lemon_tea',
      'usbc_adapter',
      'clear_umbrella',
    ],
  ),
  (
    actionId: 'research',
    en: 'Research and projects',
    zh: '科研与项目',
    itemIds: [
      'iced_americano',
      'iced_lemon_tea',
      'drip_coffee_bag',
      'usbc_adapter',
      'steam_eye_mask',
      'local_open_model',
      'senior_usb_drive',
    ],
  ),
  (
    actionId: 'social',
    en: 'Networking and shared meals',
    zh: '人脉与约饭',
    itemIds: [
      'dayuwan_takoyaki',
      'blind_box_figure',
      'familymart_oden',
      'milk_tea_coupon',
      'cat_treat_stick',
      'club_free_sticker_pack',
      'dorm_snack_stash',
      'duo_show_ticket',
    ],
  ),
  (
    actionId: 'meal',
    en: 'Networking and shared meals',
    zh: '人脉与约饭',
    itemIds: [
      'dayuwan_takoyaki',
      'blind_box_figure',
      'familymart_oden',
      'milk_tea_coupon',
      'cat_treat_stick',
      'club_free_sticker_pack',
      'dorm_snack_stash',
      'duo_show_ticket',
    ],
  ),
  (
    actionId: 'work',
    en: 'Part-time work',
    zh: '打工与副业',
    itemIds: [
      'energy_drink',
      'iced_americano',
      'fresh_sandwich',
      'iced_lemon_tea',
      'convenience_onigiri',
      'free_coffee_stamp',
      'delivery_coupon',
      'familymart_oden',
      'stream_fan_badge',
      'esports_accelerator',
    ],
  ),
];

final campusDirectedDropPools = Map<String, List<String>>.unmodifiable({
  for (final source in campusDirectedDropSources)
    source.actionId: source.itemIds,
});

const campusSurpriseDropPool = <String>[
  'familymart_oden',
  'milk_tea_coupon',
  'free_coffee_stamp',
  'delivery_coupon',
  'convenience_onigiri',
  'cat_treat_stick',
  'clear_umbrella',
  'hand_warmer_pack',
  'steam_eye_mask',
  'club_free_sticker_pack',
  'dorm_snack_stash',
  'campus_cat_charm',
];

String campusDailyDropKey(CampusRun run, String id) => 'dailyLoot:$id';

bool campusCanClaimDailyDrop(CampusRun run, String id) =>
    run.roguelikeCounters[campusDailyDropKey(run, id)] != run.totalWeekPlayed;
