import '../models/campus_run.dart';

typedef CampusItemSource = ({
  String itemId,
  String en,
  String zh,
});

/// Explicit daily rewards, limited per item per in-game week.
const campusDailyItemSources = <String, CampusItemSource>{
  'regular_chat:gcc': (
    itemId: 'printing_voucher',
    en: 'Academics · Compare homework with a classmate',
    zh: '学业 · 和同学对作业答案',
  ),
  'accept_drink:peerMeal': (
    itemId: 'energy_drink',
    en: 'Friends & romance · Take the drink at a meal with friends',
    zh: '社交与恋爱 · 约朋友吃饭时收下饮料',
  ),
  'accept_takeout:noodlePickup': (
    itemId: 'iced_americano',
    en: 'Friends & romance · Pick up the extra coffee at the canteen',
    zh: '社交与恋爱 · 去食堂拿走多出的一杯冰美式',
  ),
};

const campusStoryItemSources = <CampusItemSource>[
  (
    itemId: 'local_open_model',
    en: 'Research · Ask about the offline model in the lab',
    zh: '科研 · 在实验室问问离线模型'
  ),
  (
    itemId: 'cross_major_timetable',
    en: 'Academics · Pick up the timetable at an open class',
    zh: '学业 · 旁听公开课时带走课表'
  ),
  (
    itemId: 'senior_usb_drive',
    en: 'Story · Follow up on a senior’s old project',
    zh: '剧情 · 跟进学长学姐留下的旧项目'
  ),
];

String campusDailyDropKey(CampusRun run, String id) => 'dailyLoot:$id';

bool campusCanClaimDailyDrop(CampusRun run, String id) =>
    run.roguelikeCounters[campusDailyDropKey(run, id)] != run.totalWeekPlayed;
