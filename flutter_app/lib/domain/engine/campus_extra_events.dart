import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_item_catalog.dart';
import 'campus_shop_engine.dart';

enum CampusEventPool { opportunity, pressure, turnaround }

class CampusExtraEvent {
  CampusExtraEvent({
    required this.id,
    required this.group,
    required this.titleZh,
    required this.titleEn,
    required this.lineZh,
    required this.lineEn,
    required this.actionId,
    required this.sceneSource,
    required this.pool,
    this.majorIds = const [],
    required this.dialogue,
  });

  final String id;
  final String group;
  final String titleZh;
  final String titleEn;
  final String lineZh;
  final String lineEn;
  final String actionId;
  final String sceneSource;
  final CampusEventPool pool;
  final List<String> majorIds;
  final DialogueScene dialogue;

  bool matchesMajor(CampusRun run) =>
      majorIds.isEmpty || majorIds.contains(run.majorId);

  DialogueScene dialogueFor(CampusRun run) => DialogueScene(
        sceneId: dialogue.sceneId,
        speakerNameZh: dialogue.speakerNameZh,
        speakerNameEn: dialogue.speakerNameEn,
        expressionTag: dialogue.expressionTag,
        linesZh: dialogue.linesZh,
        linesEn: dialogue.linesEn,
        choices: [
          for (final choice in dialogue.choices)
            if (choice.requiredItemId == null ||
                run.ownedItemIds.contains(choice.requiredItemId) ||
                run.equippedItemIds.contains(choice.requiredItemId))
              choice,
        ],
      );
}

typedef _ExtraEventSpec = ({
  String id,
  String group,
  String titleZh,
  String titleEn,
  String lineZh,
  String lineEn,
  String actionId,
  String sceneSource,
  List<String> majorIds,
  String link,
});

const _extraEventSpecs = <_ExtraEventSpec>[
  // Major-specific campus events: 33.
  (
    id: 'behavior_subject',
    group: 'major',
    titleZh: '行为实验被试招募',
    titleEn: 'Behavioral study recruitment',
    lineZh: '屏幕里的反应时快得让助教又校准了一遍。',
    lineEn:
        'The reaction time looks so fast that the TA calibrates the screen again.',
    actionId: 'research',
    sceneSource: 'data',
    majorIds: ['behavioral'],
    link: 'contact:study_partner'
  ),
  (
    id: 'model_un_debate',
    group: 'major',
    titleZh: '模拟联合国政策辩论',
    titleEn: 'Model UN policy debate',
    lineZh: '临时修正案刚发到群里，各国代表就立刻举牌。',
    lineEn:
        'A last-minute amendment lands in the chat and every delegate raises a placard.',
    actionId: 'club',
    sceneSource: 'guestLecture',
    majorIds: ['ppe', 'inst_gov'],
    link: 'if:pride'
  ),
  (
    id: 'bio_culture_crash',
    group: 'major',
    titleZh: '湿实验养菌翻车',
    titleEn: 'Cell culture contamination',
    lineZh: '培养皿里长出了不该有的颜色，整组都沉默了。',
    lineEn:
        'An impossible color blooms in the dish and the whole group falls silent.',
    actionId: 'research',
    sceneSource: 'lab',
    majorIds: ['mol_bio'],
    link: 'item:literature_manager'
  ),
  (
    id: 'materials_sem_queue',
    group: 'major',
    titleZh: '材料表征排电镜',
    titleEn: 'Waiting for the electron microscope',
    lineZh: '样品盒排到深夜，前一组的图像还没扫完。',
    lineEn:
        'The sample box is queued past midnight while the previous scan keeps running.',
    actionId: 'research',
    sceneSource: 'lab',
    majorIds: ['materials'],
    link: 'item:coffee_monthly_pass'
  ),
  (
    id: 'dayuwan_water_sample',
    group: 'major',
    titleZh: '大渔湾环境采样',
    titleEn: 'Dayu Bay water sampling',
    lineZh: '风把记录表吹得哗哗响，水样标签差点贴反。',
    lineEn:
        'Wind rattles the field sheet and nearly flips the labels on two water samples.',
    actionId: 'research',
    sceneSource: 'projectInterview',
    majorIds: ['env_sci'],
    link: 'item:bike_monthly_pass'
  ),
  (
    id: 'curation_labels',
    group: 'major',
    titleZh: '策展熬夜贴标签',
    titleEn: 'Late-night exhibition labels',
    lineZh: '最后一张作品标签总是贴歪，展厅灯却已经关了一半。',
    lineEn:
        'The last wall label keeps tilting while half the gallery lights shut down.',
    actionId: 'club',
    sceneSource: 'exhibit',
    majorIds: ['media_arts'],
    link: 'item:printing_voucher'
  ),
  (
    id: 'film_construction_audio',
    group: 'major',
    titleZh: '短片收音录进施工声',
    titleEn: 'Construction noise in the short film',
    lineZh: '演员这遍情绪最对，背后却正好响起了电钻。',
    lineEn:
        'The actor finally nails the scene just as a drill starts behind the set.',
    actionId: 'research',
    sceneSource: 'music',
    majorIds: ['media_arts'],
    link: 'item:noise_cancelling_headphones'
  ),
  (
    id: 'finance_margin_call',
    group: 'major',
    titleZh: '金融模拟盘爆仓',
    titleEn: 'Margin call in the trading simulation',
    lineZh: '价格曲线突然下折，小组账户的保证金瞬间见底。',
    lineEn:
        'The price line folds downward and the team account runs out of margin.',
    actionId: 'class',
    sceneSource: 'data',
    majorIds: ['econ_pe'],
    link: 'if:greed'
  ),
  (
    id: 'fieldwork_dialect',
    group: 'major',
    titleZh: '田野访谈遇到方言',
    titleEn: 'A dialect in the field interview',
    lineZh: '受访者笑着换回方言，录音笔记只剩下一串问号。',
    lineEn:
        'The interviewee slips into dialect and the transcript fills with question marks.',
    actionId: 'research',
    sceneSource: 'projectInterview',
    majorIds: ['cultures_soc'],
    link: 'contact:mentor_club'
  ),
  (
    id: 'signature_topic_collision',
    group: 'major',
    titleZh: '跨学科项目选题撞车',
    titleEn: 'Signature Work topic collision',
    lineZh: '两组在提案会上亮出了几乎一样的问题意识。',
    lineEn:
        'Two teams reveal almost the same research question at the proposal session.',
    actionId: 'research',
    sceneSource: 'poster',
    majorIds: ['amcs', 'ds', 'comp_design', 'global_health'],
    link: 'if:envy'
  ),
  (
    id: 'interactive_installation',
    group: 'major',
    titleZh: '交互装置现场调试',
    titleEn: 'Interactive installation debugging',
    lineZh: '传感器只对某个角落有反应，观众却已经开始排队。',
    lineEn:
        'The sensor responds in one corner only while visitors begin to queue.',
    actionId: 'research',
    sceneSource: 'demoRehearsal',
    majorIds: ['media_arts'],
    link: 'item:handheld_gimbal'
  ),
  (
    id: 'parametric_model_fail',
    group: 'major',
    titleZh: '参数化建模翻车',
    titleEn: 'Parametric model collapse',
    lineZh: '只改了一个滑块，整栋虚拟建筑就折成了一团。',
    lineEn:
        'One slider moves and the entire virtual building folds into itself.',
    actionId: 'research',
    sceneSource: 'demoRehearsal',
    majorIds: ['comp_design'],
    link: 'item:portable_high_refresh_monitor'
  ),
  (
    id: 'health_community_survey',
    group: 'major',
    titleZh: '社区健康问卷',
    titleEn: 'Community health questionnaire',
    lineZh: '第三位受访者都跳过同一题，问卷设计显然出了问题。',
    lineEn:
        'A third participant skips the same question, exposing a flaw in the survey.',
    actionId: 'research',
    sceneSource: 'projectInterview',
    majorIds: ['global_health'],
    link: 'contact:mentor_club'
  ),
  (
    id: 'archive_manuscript',
    group: 'major',
    titleZh: '档案室找手稿',
    titleEn: 'Searching for a manuscript',
    lineZh: '目录写着第七盒，柜子里却只排到第六盒。',
    lineEn: 'The catalog says box seven, but the cabinet stops at box six.',
    actionId: 'class',
    sceneSource: 'friendPhoto',
    majorIds: ['humanities'],
    link: 'item:literature_manager'
  ),
  (
    id: 'china_oral_history',
    group: 'major',
    titleZh: '全球中国学口述史',
    titleEn: 'Global China oral history',
    lineZh: '老照片里的街口换了名字，讲述者却还记得旧称。',
    lineEn:
        'The street has a new name, but the narrator remembers the old one.',
    actionId: 'research',
    sceneSource: 'projectInterview',
    majorIds: ['global_china'],
    link: 'contact:senior'
  ),
  (
    id: 'behavior_replication_check',
    group: 'major',
    titleZh: '行为实验复现核对',
    titleEn: 'Behavioral study replication check',
    lineZh: '预实验和正式样本的趋势相反，同组同学陪我重新核对流程。',
    lineEn:
        'The pilot and full sample point in opposite directions, so a teammate helps audit the procedure.',
    actionId: 'research',
    sceneSource: 'data',
    majorIds: ['behavioral'],
    link: 'contact:study_partner'
  ),
  (
    id: 'ppe_argument_map',
    group: 'major',
    titleZh: 'PPE 论证图卡住',
    titleEn: 'PPE argument map deadlock',
    lineZh: '同一条前提被三种颜色连向相反结论，讨论彻底卡住了。',
    lineEn:
        'Three colored arrows send one premise toward opposite conclusions and the discussion stalls.',
    actionId: 'class',
    sceneSource: 'teachBack',
    majorIds: ['ppe'],
    link: 'if:pride'
  ),
  (
    id: 'ppe_policy_clinic',
    group: 'major',
    titleZh: 'PPE 政策门诊',
    titleEn: 'PPE policy clinic',
    lineZh: '把效率、公平和权利写上白板后，争论终于有了落点。',
    lineEn:
        'Putting efficiency, fairness, and rights on the board finally gives the debate a structure.',
    actionId: 'class',
    sceneSource: 'guestLecture',
    majorIds: ['ppe'],
    link: 'contact:mentor_club'
  ),
  (
    id: 'governance_hearing_minutes',
    group: 'major',
    titleZh: '治理听证会临时加议题',
    titleEn: 'A late item at the governance hearing',
    lineZh: '听证会临时加了议题，会议记录还停在上一项。',
    lineEn:
        'A late agenda item enters the hearing while the minutes still lag one topic behind.',
    actionId: 'class',
    sceneSource: 'speakerQuestion',
    majorIds: ['inst_gov'],
    link: 'if:wrath'
  ),
  (
    id: 'governance_implementation_map',
    group: 'major',
    titleZh: '政策执行断点图',
    titleEn: 'Mapping a policy implementation gap',
    lineZh: '流程画到一半，大家发现执行断点不在原先猜的位置。',
    lineEn:
        'Halfway through the process map, the implementation gap appears somewhere nobody expected.',
    actionId: 'research',
    sceneSource: 'projectInterview',
    majorIds: ['inst_gov'],
    link: 'contact:mentor_club'
  ),
  (
    id: 'bio_faint_band',
    group: 'major',
    titleZh: '显影只剩一条淡带',
    titleEn: 'A single faint band',
    lineZh: '显影后只剩一条淡带，学姐陪我从对照组重新排查。',
    lineEn:
        'Only one faint band appears, so a senior helps trace the controls from the beginning.',
    actionId: 'research',
    sceneSource: 'lab',
    majorIds: ['mol_bio'],
    link: 'item:literature_manager'
  ),
  (
    id: 'materials_sample_crack',
    group: 'major',
    titleZh: '材料样品出炉开裂',
    titleEn: 'The materials sample cracks',
    lineZh: '升温曲线刚走完，样品边缘却裂出一道细纹。',
    lineEn:
        'The heating curve finishes cleanly, but a thin crack appears along the sample edge.',
    actionId: 'research',
    sceneSource: 'lab',
    majorIds: ['materials'],
    link: 'contact:study_partner'
  ),
  (
    id: 'environment_sensor_drift',
    group: 'major',
    titleZh: '雨后传感器漂移复测',
    titleEn: 'Rechecking sensor drift after rain',
    lineZh: '雨后读数整体偏高，沿原路线复测才找出漂移点。',
    lineEn:
        'Readings rise after the rain, and retracing the route reveals where the sensor drift began.',
    actionId: 'research',
    sceneSource: 'projectInterview',
    majorIds: ['env_sci'],
    link: 'item:bike_monthly_pass'
  ),
  (
    id: 'econometrics_sign_flip',
    group: 'major',
    titleZh: '回归系数突然变号',
    titleEn: 'The regression coefficient flips sign',
    lineZh: '控制一个变量后系数换了方向，组员先把模型重跑一遍。',
    lineEn:
        'One added control flips the coefficient, so the team reruns the model before arguing about it.',
    actionId: 'research',
    sceneSource: 'data',
    majorIds: ['econ_pe'],
    link: 'item:latex_notion_library'
  ),
  (
    id: 'fieldwork_consent_rewrite',
    group: 'major',
    titleZh: '田野同意说明重写',
    titleEn: 'Rewriting fieldwork consent',
    lineZh: '受访者对一处措辞皱眉，我们当场重写了同意说明。',
    lineEn:
        'An interviewee hesitates at one phrase, so we rewrite the consent explanation together.',
    actionId: 'research',
    sceneSource: 'projectInterview',
    majorIds: ['cultures_soc'],
    link: 'contact:study_partner'
  ),
  (
    id: 'amcs_solver_divergence',
    group: 'major',
    titleZh: '数值迭代突然发散',
    titleEn: 'Numerical iteration diverges',
    lineZh: '迭代到第三十步数值突然爆开，截止时间还在倒数。',
    lineEn:
        'The numerical iteration blows up at step thirty while the deadline keeps counting down.',
    actionId: 'research',
    sceneSource: 'data',
    majorIds: ['amcs'],
    link: 'item:cloud_gpu_pack'
  ),
  (
    id: 'amcs_counterexample',
    group: 'major',
    titleZh: '白板上找到反例',
    titleEn: 'A counterexample on the whiteboard',
    lineZh: '猜想被一个反例推翻，新的证明路线反而清楚了。',
    lineEn:
        'One counterexample breaks the conjecture and makes a better proof strategy visible.',
    actionId: 'class',
    sceneSource: 'teachBack',
    majorIds: ['amcs'],
    link: 'item:latex_notion_library'
  ),
  (
    id: 'ds_label_leakage',
    group: 'major',
    titleZh: '验证集发现标签泄漏',
    titleEn: 'Label leakage in validation',
    lineZh: '验证分数高得离谱，检查后发现标签信息混进了特征。',
    lineEn:
        'The validation score looks impossible until label information turns up among the features.',
    actionId: 'research',
    sceneSource: 'data',
    majorIds: ['ds'],
    link: 'item:ai_coding_assistant'
  ),
  (
    id: 'ds_missing_data_audit',
    group: 'major',
    titleZh: '缺失值审计救回模型',
    titleEn: 'A missing-data audit saves the model',
    lineZh: '补值前先画分布，隐藏的分组差异终于露了出来。',
    lineEn:
        'Plotting the distributions before imputation finally exposes a hidden group difference.',
    actionId: 'research',
    sceneSource: 'data',
    majorIds: ['ds'],
    link: 'item:cloud_gpu_pack'
  ),
  (
    id: 'design_user_misclick',
    group: 'major',
    titleZh: '用户把说明当成按钮',
    titleEn: 'The user taps the caption',
    lineZh: '体验者把说明文字当成按钮，反而指出真正的交互入口。',
    lineEn:
        'A tester taps the caption as if it were a button and reveals the interaction they actually need.',
    actionId: 'research',
    sceneSource: 'demoRehearsal',
    majorIds: ['comp_design'],
    link: 'item:portable_high_refresh_monitor'
  ),
  (
    id: 'health_question_translation',
    group: 'major',
    titleZh: '健康问卷翻译复核',
    titleEn: 'Health questionnaire translation check',
    lineZh: '同一道健康问题换种说法后，受访者给出了不同答案。',
    lineEn:
        'The same health question produces a different answer after one phrase is translated another way.',
    actionId: 'research',
    sceneSource: 'projectInterview',
    majorIds: ['global_health'],
    link: 'contact:mentor_club'
  ),
  (
    id: 'humanities_footnote_trail',
    group: 'major',
    titleZh: '脚注里藏着另一场争论',
    titleEn: 'Another debate in the footnotes',
    lineZh: '脚注把我带到一篇旧评论，原来争论早有另一条线索。',
    lineEn:
        'A footnote leads to an older review and reveals a second path through the debate.',
    actionId: 'class',
    sceneSource: 'friendPhoto',
    majorIds: ['humanities'],
    link: 'item:literature_manager'
  ),
  (
    id: 'china_place_name_bridge',
    group: 'major',
    titleZh: '新旧地名接不上',
    titleEn: 'Bridging old and new place names',
    lineZh: '旧地图和新地址对不上，社区来宾补出了中间的变迁。',
    lineEn:
        'The old map and current address do not align until a community visitor fills in the changes.',
    actionId: 'research',
    sceneSource: 'projectInterview',
    majorIds: ['global_china'],
    link: 'contact:senior'
  ),

  // AI-era, entertainment, sports, and contemporary campus life: 15.
  (
    id: 'wifi_ddl',
    group: 'daily',
    titleZh: '校园网断连抢交截止',
    titleEn: 'Campus Wi-Fi dies at the deadline',
    lineZh: '上传进度卡在百分之九十九，网页却突然显示离线。',
    lineEn:
        'The upload freezes at ninety-nine percent as the page goes offline.',
    actionId: 'class',
    sceneSource: 'data',
    majorIds: [],
    link: 'item:magnetic_power_bank'
  ),
  (
    id: 'api_quota_midnight',
    group: 'daily',
    titleZh: '深夜 API 额度耗尽',
    titleEn: 'The API quota runs out at midnight',
    lineZh: '调试刚跑到关键一步，控制台却弹出本月额度已用尽。',
    lineEn:
        'Debugging reaches the critical step when the console reports that this month\'s API quota is gone.',
    actionId: 'research',
    sceneSource: 'data',
    majorIds: [],
    link: 'item:local_open_model'
  ),
  (
    id: 'roommate_game_queue',
    group: 'daily',
    titleZh: '室友开黑差最后一人',
    titleEn: 'The squad needs one more player',
    lineZh: '室友已经拉好语音，只等我决定要不要加入下一局。',
    lineEn:
        'My roommate has the voice channel ready and needs one more player for the next match.',
    actionId: 'club',
    sceneSource: 'dormCoop',
    majorIds: [],
    link: 'item:esports_accelerator'
  ),
  (
    id: 'mahjong_fourth_seat',
    group: 'daily',
    titleZh: '宿舍楼下凑一桌麻将',
    titleEn: 'A fourth seat at the mahjong table',
    lineZh: '三个人已经洗好牌，第四把椅子正好朝向我。',
    lineEn:
        'Three players have shuffled the tiles and the empty fourth chair faces me.',
    actionId: 'club',
    sceneSource: 'diceThesis',
    majorIds: [],
    link: 'if:greed'
  ),
  (
    id: 'lawn_badminton_match',
    group: 'daily',
    titleZh: '体育馆羽毛球临时约球',
    titleEn: 'Last-minute gym badminton',
    lineZh: '体育馆刚空出一块晚间场地，群里只差一个能立刻赶过去的人。',
    lineEn:
        'A court just opened in the gym tonight, and the group needs one person who can get there now.',
    actionId: 'club',
    sceneSource: 'badmintonHall',
    majorIds: [],
    link: 'contact:roommate'
  ),
  (
    id: 'track_night_run',
    group: 'daily',
    titleZh: '操场夜跑偶遇同伴',
    titleEn: 'Finding a partner on a night run',
    lineZh: '本想独自慢跑两圈，起步时却有人自然地跟上了节奏。',
    lineEn:
        'I plan two easy laps alone, but someone falls into pace beside me at the start.',
    actionId: 'rest',
    sceneSource: 'trackLaps',
    majorIds: [],
    link: 'contact:study_partner'
  ),
  (
    id: 'pool_lane_checkin',
    group: 'daily',
    titleZh: '游泳馆打卡抢空道',
    titleEn: 'Checking in for an open swim lane',
    lineZh: '预约时间只剩半小时，最后一条空泳道也有人准备下水。',
    lineEn:
        'Thirty minutes remain in the booking and someone else is stepping toward the last open lane.',
    actionId: 'rest',
    sceneSource: 'swim',
    majorIds: [],
    link: 'if:pride'
  ),
  (
    id: 'dayuwan_evening_ride',
    group: 'daily',
    titleZh: '大渔湾傍晚骑行',
    titleEn: 'An evening ride around Dayu Bay',
    lineZh: '风刚好凉下来，骑到湾边时大家决定再绕一小圈。',
    lineEn:
        'The air cools at the bay and the group decides to ride one more short loop.',
    actionId: 'rest',
    sceneSource: 'bayRide',
    majorIds: [],
    link: 'item:bike_monthly_pass'
  ),
  (
    id: 'used_monitor_meetup',
    group: 'daily',
    titleZh: '二手显示器校门面交',
    titleEn: 'Meeting for a used monitor',
    lineZh: '卖家抱来的纸箱比照片旧得多，屏幕倒是真能点亮。',
    lineEn:
        'The box looks older than the listing, though the screen actually turns on.',
    actionId: 'work',
    sceneSource: 'fair',
    majorIds: [],
    link: 'item:portable_high_refresh_monitor'
  ),
  (
    id: 'ai_fake_library',
    group: 'daily',
    titleZh: 'AI 编出不存在的库',
    titleEn: 'AI invents a nonexistent library',
    lineZh: '报错查到最后，才发现那个包名根本不存在。',
    lineEn:
        'After an hour of debugging, the suggested package turns out not to exist.',
    actionId: 'research',
    sceneSource: 'data',
    majorIds: [],
    link: 'item:ai_coding_assistant'
  ),
  (
    id: 'takeout_mystery',
    group: 'daily',
    titleZh: '外卖被拿错的悬疑追踪',
    titleEn: 'The missing takeout mystery',
    lineZh: '柜子里留着同店的另一单，取餐码只差了一位。',
    lineEn:
        'Another order from the same shop remains, with a code one digit apart.',
    actionId: 'meal',
    sceneSource: 'diceThesis',
    majorIds: [],
    link: 'contact:roommate'
  ),
  (
    id: 'lawson_professor',
    group: 'daily',
    titleZh: '深夜罗森遇到教授',
    titleEn: 'Late-night Lawson encounter',
    lineZh: '我端着关东煮转身，正好和拿咖啡的教授对上眼。',
    lineEn: 'I turn with a cup of oden and meet the professor holding coffee.',
    actionId: 'meal',
    sceneSource: 'profCoffee',
    majorIds: [],
    link: 'contact:mentor_club'
  ),
  (
    id: 'study_room_socket',
    group: 'daily',
    titleZh: '过了十一点保安催场',
    titleEn: 'Security returns after eleven',
    lineZh: '保安提醒闭馆后我又写了一小时，再抬头时他已悄无声息站在身后。',
    lineEn:
        'I keep writing for an hour after the closing reminder, then look up to find security silently behind me.',
    actionId: 'class',
    sceneSource: 'libraryCheckNotes',
    majorIds: [],
    link: 'if:wrath'
  ),
  (
    id: 'library_tea_room',
    group: 'daily',
    titleZh: '图书馆三楼茶室蹭茶',
    titleEn: 'Tea on the library third floor',
    lineZh: '本想接杯热水，却被拉进一场临时品茶局。',
    lineEn:
        'I came for hot water and got pulled into an impromptu tea tasting.',
    actionId: 'rest',
    sceneSource: 'guestLecture',
    majorIds: [],
    link: 'contact:study_partner'
  ),
  (
    id: 'cat_on_keyboard',
    group: 'daily',
    titleZh: '校猫霸占键盘',
    titleEn: 'Campus cat takes the keyboard',
    lineZh: '刚跑完的代码还没保存，猫已经踩上了回车键。',
    lineEn: 'The code has not been saved when the cat steps on Enter.',
    actionId: 'rest',
    sceneSource: 'friendPhoto',
    majorIds: [],
    link: 'if:gluttony'
  ),
  (
    id: 'concert_ticket_dm',
    group: 'daily',
    titleZh: '有人私信转出演唱会门票',
    titleEn: 'A DM offering a concert ticket',
    lineZh: '你一直蹲的歌手巡演抢票秒空，正遗憾时，忽然有人私信说手里多出一张好位置的票想原价转出。',
    lineEn:
        'Tickets for your favorite artist sold out in seconds—then a DM pops up offering a great seat at face value.',
    actionId: 'rest',
    sceneSource: 'music',
    majorIds: [],
    link: 'if:greed'
  ),
  // Side hustles and money: 8.
  (
    id: 'peer_tutoring',
    group: 'side_hustle',
    titleZh: '周末兼职家教',
    titleEn: 'Weekend tutoring gig',
    lineZh: '家长临时把三科错题本全推过来，约定的辅导时间却只有一小时。',
    lineEn:
        'The parent suddenly sends error notebooks for three subjects, but the booked lesson is only one hour.',
    actionId: 'work',
    sceneSource: 'teachBack',
    majorIds: [],
    link: 'money'
  ),
  (
    id: 'event_photography',
    group: 'side_hustle',
    titleZh: '校外活动摄影跟拍',
    titleEn: 'Off-campus event photography',
    lineZh: '校内摄影活动认识的人介绍了这单，开场前主办方又临时加要竖屏素材。',
    lineEn:
        'A campus photography contact referred this commercial job, and the organizer adds vertical footage just before it starts.',
    actionId: 'work',
    sceneSource: 'hangPrints',
    majorIds: [],
    link: 'item:retro_ccd_camera'
  ),
  (
    id: 'club_trailer_edit',
    group: 'side_hustle',
    titleZh: '帮社团剪预告片',
    titleEn: 'Editing a club trailer',
    lineZh: '社长发来第五版修改意见，发布时间还是今晚。',
    lineEn:
        'The fifth revision arrives while the release is still due tonight.',
    actionId: 'work',
    sceneSource: 'music',
    majorIds: [],
    link: 'item:handheld_gimbal'
  ),
  (
    id: 'hrc_reimbursement',
    group: 'side_hustle',
    titleZh: '学生助理整理报销单',
    titleEn: 'Student assistant reimbursement stack',
    lineZh: '一叠发票少了两个签字，提交窗口半小时后关闭。',
    lineEn:
        'Two signatures are missing and the reimbursement window closes soon.',
    actionId: 'work',
    sceneSource: 'data',
    majorIds: [],
    link: 'money'
  ),
  (
    id: 'used_textbook_resale',
    group: 'side_hustle',
    titleZh: '昆山本地高分学科辅导',
    titleEn: 'Local Kunshan tutoring post',
    lineZh: '网上有昆山家长找高分大学生一对一辅导，但要先试讲二十分钟。',
    lineEn:
        'A Kunshan parent is looking online for a high-achieving university tutor, starting with a twenty-minute trial lesson.',
    actionId: 'work',
    sceneSource: 'fair',
    majorIds: [],
    link: 'money'
  ),
  (
    id: 'esports_boosting',
    group: 'side_hustle',
    titleZh: '电竞陪玩代练诱惑',
    titleEn: 'The boosting-job temptation',
    lineZh: '私信开出了很高的价格，但账号截图看起来很可疑。',
    lineEn: 'The pay is high, but the account screenshots look suspicious.',
    actionId: 'work',
    sceneSource: 'diceThesis',
    majorIds: [],
    link: 'if:streamer'
  ),
  (
    id: 'food_vlog_ad',
    group: 'side_hustle',
    titleZh: '探店短视频接广',
    titleEn: 'Sponsored food short',
    lineZh: '店家要求每句都说好吃，我的试吃笔记却写得很诚实。',
    lineEn:
        'The sponsor wants only praise, but my tasting notes are bluntly honest.',
    actionId: 'work',
    sceneSource: 'speakerQuestion',
    majorIds: [],
    link: 'item:handheld_gimbal'
  ),
  (
    id: 'miniprogram_rush',
    group: 'side_hustle',
    titleZh: '小程序外包急单',
    titleEn: 'Rush mini-program contract',
    lineZh: '需求文档只有三行，上线时间却写着明天早上。',
    lineEn:
        'The brief is three lines long and the launch date is tomorrow morning.',
    actionId: 'work',
    sceneSource: 'demoRehearsal',
    majorIds: [],
    link: 'item:ai_coding_assistant'
  ),

  // High-tension relationships and IF setup: 8.
  (
    id: 'anonymous_treehole',
    group: 'tension',
    titleZh: '匿名树洞挂人风波',
    titleEn: 'Anonymous confession-board fallout',
    lineZh: '截图已经传遍班群，原帖却在几分钟前被删掉了。',
    lineEn:
        'Screenshots fill the class chat after the original post disappears.',
    actionId: 'club',
    sceneSource: 'speakerQuestion',
    majorIds: [],
    link: 'if:vainglory'
  ),
  (
    id: 'two_crushes_table',
    group: 'tension',
    titleZh: '两位心动对象同桌',
    titleEn: 'Two crushes at one table',
    lineZh: '我端着餐盘走近，才发现两个聊天框的主人坐在一起。',
    lineEn:
        'I approach with my tray and find both chat-window names at one table.',
    actionId: 'meal',
    sceneSource: 'shareTable',
    majorIds: [],
    link: 'if:lust'
  ),
  (
    id: 'summer_research_rival',
    group: 'tension',
    titleZh: '和同届天花板同投暑研',
    titleEn: 'Competing for the same summer lab',
    lineZh: '录取邮件到了，竞争对手的聊天框也同时亮起。',
    lineEn: 'The decision email arrives as my rival starts typing.',
    actionId: 'research',
    sceneSource: 'poster',
    majorIds: [],
    link: 'if:envy'
  ),
  (
    id: 'encrypted_usb',
    group: 'tension',
    titleZh: '学长毕业前的加密旧 U 盘',
    titleEn: 'The senior encrypted USB drive',
    lineZh: '学长只留下一句密码提示，然后就拖着行李去了校车站。',
    lineEn:
        'The senior leaves one password hint and wheels a suitcase to the shuttle.',
    actionId: 'research',
    sceneSource: 'friendPhoto',
    majorIds: [],
    link: 'item:senior_usb_drive'
  ),
  (
    id: 'rain_bus_breakdown',
    group: 'tension',
    titleZh: '雨夜校巴抛锚',
    titleEn: 'Shuttle breakdown in the rain',
    lineZh: '车内灯闪了两下，司机说下一班至少还要四十分钟。',
    lineEn:
        'The cabin lights blink and the next shuttle is forty minutes away.',
    actionId: 'club',
    sceneSource: 'guestLecture',
    majorIds: [],
    link: 'if:galaxy_railway'
  ),
  (
    id: 'dayuwan_radio',
    group: 'tension',
    titleZh: '凌晨三点大渔湾电台连麦',
    titleEn: '3 a.m. Dayu Bay radio call',
    lineZh: '匿名听众突然念出我白天才说过的一句话。',
    lineEn: 'An anonymous caller repeats a sentence I said earlier that day.',
    actionId: 'club',
    sceneSource: 'music',
    majorIds: [],
    link: 'if:galaxy_railway'
  ),
  (
    id: 'teammate_missing',
    group: 'tension',
    titleZh: '小组答辩前夜队友失联',
    titleEn: 'Teammate missing before the defense',
    lineZh: '主讲部分还是空的，队友的所有设备却都显示离线。',
    lineEn:
        'The main section is blank and every teammate device shows offline.',
    actionId: 'class',
    sceneSource: 'demoRehearsal',
    majorIds: [],
    link: 'if:wrath'
  ),
  (
    id: 'local_model_todo',
    group: 'tension',
    titleZh: '本地小模型改了待办清单',
    titleEn: 'Local model rewrites the to-do list',
    lineZh: '早上打开待办，里面多了一项我完全没写过的任务。',
    lineEn: 'My morning list contains a task I never wrote.',
    actionId: 'research',
    sceneSource: 'data',
    majorIds: [],
    link: 'if:advent'
  ),
];

class _EventChoicePack {
  const _EventChoicePack({
    required this.safeZh,
    required this.safeEn,
    required this.safeStats,
    this.safeMoney = 0,
    required this.safeResultZh,
    required this.safeResultEn,
    required this.riskZh,
    required this.riskEn,
    required this.riskStats,
    this.riskMoney = 0,
    this.riskChance = .54,
    this.riskContactDelta = 3,
    required this.riskResultZh,
    required this.riskResultEn,
    required this.riskNearZh,
    required this.riskNearEn,
    required this.restZh,
    required this.restEn,
    required this.restStats,
    this.restMoney = 0,
    required this.restResultZh,
    required this.restResultEn,
  });

  final String safeZh;
  final String safeEn;
  final Map<String, int> safeStats;
  final int safeMoney;
  final String safeResultZh;
  final String safeResultEn;
  final String riskZh;
  final String riskEn;
  final Map<String, int> riskStats;
  final int riskMoney;
  final double riskChance;
  final int riskContactDelta;
  final String riskResultZh;
  final String riskResultEn;
  final String riskNearZh;
  final String riskNearEn;
  final String restZh;
  final String restEn;
  final Map<String, int> restStats;
  final int restMoney;
  final String restResultZh;
  final String restResultEn;
}

const _eventChoicePacks = <String, _EventChoicePack>{
  'behavior_subject': _EventChoicePack(
    safeZh: '按正式流程重做一轮校准',
    safeEn: 'Repeat calibration by the formal protocol',
    safeStats: {'tech': 2},
    safeResultZh: '校准记录完整，异常反应时也有了可信的上下文。',
    safeResultEn:
        'A complete calibration log gives the unusual reaction time proper context.',
    riskZh: '请实验搭档加开一组交叉验证',
    riskEn: 'Ask the study partner to run a cross-check',
    riskStats: {'tech': 3, 'social': 1},
    riskContactDelta: 4,
    riskResultZh: '两套记录相互印证，你们抓住了真正值得追的效应。',
    riskResultEn: 'The two records agree and reveal an effect worth following.',
    riskNearZh: '交叉验证只完成一半，但足够排除设备误差。',
    riskNearEn:
        'The cross-check only gets halfway through, but it rules out equipment error.',
    restZh: '先登记异常并退出本轮',
    restEn: 'Log the anomaly and leave this round',
    restStats: {'energy': 1},
    restResultZh: '你保住了干净数据，也没有硬撑到影响下一位被试。',
    restResultEn:
        'You preserve clean data without exhausting yourself before the next participant.',
  ),
  'model_un_debate': _EventChoicePack(
    safeZh: '逐条核对修正案与本国立场',
    safeEn: 'Check the amendment against the delegation position',
    safeStats: {'academic': 2, 'social': 1},
    safeResultZh: '你举牌时论点和条款都对得上。',
    safeResultEn:
        'When you raise the placard, every argument matches the text.',
    riskZh: '抢先组织一轮临时联盟游说',
    riskEn: 'Rush to organize a last-minute voting bloc',
    riskStats: {'social': 4},
    riskResultZh: '几国代表当场响应，修正案按你的版本进入表决。',
    riskResultEn: 'Several delegations join and your version reaches the vote.',
    riskNearZh: '联盟勉强成形，但你为换票让掉了一条次要条款。',
    riskNearEn: 'The bloc barely holds, at the cost of one minor clause.',
    restZh: '放弃抢话只提交书面意见',
    restEn: 'Skip the floor fight and submit a written note',
    restStats: {'energy': 2},
    restResultZh: '意见被记入会议记录，你也避开了无效拉扯。',
    restResultEn:
        'Your position enters the minutes without another draining floor fight.',
  ),
  'bio_culture_crash': _EventChoicePack(
    safeZh: '封存污染皿并从阴性对照排查',
    safeEn: 'Seal the contaminated plates and audit the negative control',
    safeStats: {'tech': 2, 'academic': 1},
    safeMoney: -180,
    safeResultZh: '污染源被缩小到一次换液操作。',
    safeResultEn: 'The contamination is narrowed to one media-change step.',
    riskZh: '用文献管理库连夜重建培养流程',
    riskEn:
        'Use the literature library to rebuild the culture protocol overnight',
    riskStats: {'tech': 4, 'energy': -2},
    riskResultZh: '新流程保住了剩余样本，复现实验也有了清晰版本。',
    riskResultEn:
        'The revised protocol saves the remaining samples and documents a reproducible version.',
    riskNearZh: '流程勉强重建完成，但你多耗掉了一套备用培养基。',
    riskNearEn:
        'The protocol is rebuilt, but one backup set of media is used up.',
    restZh: '接受本批作废并预约下一次实验',
    restEn: 'Discard the batch and book the next lab slot',
    restStats: {'energy': 1},
    restMoney: -80,
    restResultZh: '你完整写下失败节点，下一批不会从同一个坑开始。',
    restResultEn:
        'You document the failure point so the next batch will not repeat it.',
  ),
  'materials_sem_queue': _EventChoicePack(
    safeZh: '先筛掉不合格样品只留关键两件',
    safeEn: 'Screen the samples and keep only the two essential ones',
    safeStats: {'tech': 2},
    safeMoney: -160,
    safeResultZh: '队列缩短后，最关键的两件样品都排进了今晚。',
    safeResultEn: 'The shorter queue fits both essential samples into tonight.',
    riskZh: '用咖啡月卡守到深夜接空档',
    riskEn: 'Use the coffee pass and wait for a late-night opening',
    riskStats: {'tech': 4, 'energy': -3},
    riskResultZh: '前一组提前结束，你抓住空档扫完了全套图像。',
    riskResultEn:
        'The previous group finishes early and you capture the full image set.',
    riskNearZh: '只扫完核心区域，剩余样品得改天补拍。',
    riskNearEn:
        'Only the core regions are scanned; the rest must wait for another day.',
    restZh: '重约白天机时并给样品补标签',
    restEn: 'Rebook a daytime slot and relabel the samples',
    restStats: {'energy': 2},
    restMoney: -80,
    restResultZh: '样品顺序重新核清，今晚不再继续透支。',
    restResultEn:
        'The sample order is verified and tonight no longer costs more energy.',
  ),
  'dayuwan_water_sample': _EventChoicePack(
    safeZh: '按编号逐瓶复核水样标签',
    safeEn: 'Verify every water-sample label by number',
    safeStats: {'tech': 2},
    safeResultZh: '所有采样点与时间戳重新对应起来。',
    safeResultEn: 'Every sampling point is matched back to its timestamp.',
    riskZh: '骑车沿岸折返补采可疑点位',
    riskEn: 'Bike back along the shore to resample the doubtful sites',
    riskStats: {'tech': 4, 'energy': -2},
    riskResultZh: '补采数据解释了异常峰值，整条剖面终于连贯。',
    riskResultEn:
        'The resampling explains the spike and restores a coherent transect.',
    riskNearZh: '赶在天黑前补到一处，另一处只能标记为缺测。',
    riskNearEn:
        'One site is resampled before dark; the other remains marked missing.',
    restZh: '保留现有样本并标注不确定性',
    restEn: 'Keep the samples and mark the uncertainty',
    restStats: {'academic': 1, 'energy': 1},
    restResultZh: '你没有硬凑结论，数据边界写得很清楚。',
    restResultEn:
        'You avoid forcing a conclusion and state the data limits clearly.',
  ),
  'curation_labels': _EventChoicePack(
    safeZh: '拉线定位后逐张重贴标签',
    safeEn: 'Realign and remount each label with a guide line',
    safeStats: {'social': 2, 'tech': 1},
    safeMoney: -100,
    safeResultZh: '最后一面墙终于横平竖直，作品信息也都对上。',
    safeResultEn:
        'The final wall is aligned and every caption matches its artwork.',
    riskZh: '用打印券现场重做整套标签',
    riskEn: 'Use the printing voucher to remake the entire label set',
    riskStats: {'tech': 3, 'social': 2, 'energy': -2},
    riskResultZh: '新标签版式统一，关灯前正好全部上墙。',
    riskResultEn:
        'The new labels share one layout and reach the wall before lights-out.',
    riskNearZh: '重印赶上了大半，入口处两张只能先手工修正。',
    riskNearEn:
        'Most labels are reprinted; two by the entrance need manual fixes.',
    restZh: '只修观众动线上的明显歪斜',
    restEn: 'Fix only the crooked labels on the visitor route',
    restStats: {'energy': 1},
    restMoney: -60,
    restResultZh: '关键位置恢复整齐，其余细节留到明早。',
    restResultEn:
        'The visible route is tidy and minor fixes wait until morning.',
  ),
  'film_construction_audio': _EventChoicePack(
    safeZh: '保留表演并补录一条干净环境声',
    safeEn: 'Keep the take and record clean room tone',
    safeStats: {'tech': 2, 'social': 1},
    safeMoney: -160,
    safeResultZh: '表演没有浪费，后期也拿到了可用的降噪底。',
    safeResultEn:
        'The performance survives and post-production gets usable room tone.',
    riskZh: '戴上降噪耳机现场拆分电钻频段',
    riskEn: 'Use noise-cancelling headphones to isolate the drill frequencies',
    riskStats: {'tech': 4, 'energy': -2},
    riskResultZh: '对白完整救回，演员最好的这一遍得以保留。',
    riskResultEn:
        'The dialogue is restored and the actor’s best take survives.',
    riskNearZh: '主对白能用，但两个停顿仍要靠拟音遮住。',
    riskNearEn:
        'The main dialogue works, though two pauses still need Foley cover.',
    restZh: '暂停拍摄等施工间隙再补一遍',
    restEn: 'Pause and reshoot during the next construction break',
    restStats: {'energy': 1},
    restMoney: -80,
    restResultZh: '全组先休息十分钟，下一遍收到了干净声音。',
    restResultEn: 'The crew rests for ten minutes and the next take is clean.',
  ),
  'finance_margin_call': _EventChoicePack(
    safeZh: '立即平掉波动最大的仓位',
    safeEn: 'Close the most volatile position immediately',
    safeStats: {'academic': 2},
    safeMoney: -40,
    safeResultZh: '账户止住下坠，复盘还保留了完整交易记录。',
    safeResultEn:
        'The account stops falling and retains a complete record for review.',
    riskZh: '押注反弹重配剩余保证金',
    riskEn: 'Bet on a rebound with the remaining margin',
    riskStats: {'academic': 4},
    riskMoney: 100,
    riskResultZh: '反弹踩中，你用清晰的仓位逻辑追回了损失。',
    riskResultEn: 'The rebound lands and disciplined sizing recovers the loss.',
    riskNearZh: '仓位勉强回到安全线，但手续费吃掉了大半收益。',
    riskNearEn:
        'The account barely returns to safety, with fees consuming most gains.',
    restZh: '退出模拟盘只做书面复盘',
    restEn: 'Exit the simulation and write a postmortem',
    restStats: {'academic': 1, 'energy': 1},
    restResultZh: '你把爆仓原因拆清楚，没有继续用情绪追单。',
    restResultEn:
        'You identify the cause of the margin call without chasing emotionally.',
  ),
  'fieldwork_dialect': _EventChoicePack(
    safeZh: '请受访者用熟悉的词逐句解释',
    safeEn: 'Ask the interviewee to explain each phrase in familiar words',
    safeStats: {'tech': 2, 'social': 1},
    safeResultZh: '访谈慢下来后，关键概念反而讲得更具体。',
    safeResultEn: 'Slowing down makes the key concepts more concrete.',
    riskZh: '请熟悉方言的导师现场搭桥',
    riskEn: 'Ask a dialect-speaking mentor to bridge the interview',
    riskStats: {'tech': 3, 'social': 2},
    riskContactDelta: 4,
    riskResultZh: '方言里的细节被完整接住，访谈多出一层地方语境。',
    riskResultEn:
        'The dialect details survive and add a layer of local context.',
    riskNearZh: '大意被接住，但几处双关仍只能留作待核。',
    riskNearEn:
        'The meaning comes through, though several puns remain unverified.',
    restZh: '先停录并约一次翻译复访',
    restEn: 'Pause recording and schedule a translated follow-up',
    restStats: {'energy': 1, 'social': 1},
    restResultZh: '你尊重了表达边界，也保住了后续沟通。',
    restResultEn:
        'You respect the speaker’s boundaries and keep the follow-up open.',
  ),
  'signature_topic_collision': _EventChoicePack(
    safeZh: '把两组问题意识拆成不同研究边界',
    safeEn: 'Separate the two projects by research boundary',
    safeStats: {'academic': 2, 'tech': 1},
    safeResultZh: '双方都找到可独立推进的对象与材料。',
    safeResultEn: 'Both teams leave with distinct subjects and evidence.',
    riskZh: '当场提出合并成跨组联合项目',
    riskEn: 'Propose an immediate cross-team joint project',
    riskStats: {'tech': 3, 'social': 3},
    riskResultZh: '竞争被改写成合作，提案范围也因此更完整。',
    riskResultEn:
        'Competition becomes collaboration and the proposal gains scope.',
    riskNearZh: '联合框架勉强成立，但署名顺序还要再谈。',
    riskNearEn:
        'The joint frame holds, but authorship order remains unsettled.',
    restZh: '保留核心问题并更换案例',
    restEn: 'Keep the core question but change the case',
    restStats: {'energy': 1},
    restResultZh: '你及时收窄范围，避免把一周耗在争题上。',
    restResultEn:
        'You narrow the scope before losing a week to topic conflict.',
  ),
  'interactive_installation': _EventChoicePack(
    safeZh: '重画感应区并引导首批观众',
    safeEn: 'Mark the sensing zone and guide the first visitors',
    safeStats: {'tech': 2, 'social': 1},
    safeResultZh: '观众知道从哪里开始，装置也稳定响应。',
    safeResultEn:
        'Visitors know where to begin and the installation responds reliably.',
    riskZh: '用稳定器重新标定整块互动区域',
    riskEn: 'Use the gimbal to recalibrate the whole interaction area',
    riskStats: {'tech': 4, 'social': 1},
    riskResultZh: '感应范围铺开，排队观众都完成了完整互动。',
    riskResultEn:
        'The sensing field expands and the queue gets the full interaction.',
    riskNearZh: '大部分区域恢复，最远角落仍需要人工提示。',
    riskNearEn:
        'Most of the area returns, though the far corner still needs guidance.',
    restZh: '切成单人演示模式控制流量',
    restEn: 'Switch to a one-person demo mode',
    restStats: {'energy': 1, 'social': 1},
    restResultZh: '队伍慢了下来，但每位观众都看到了完整效果。',
    restResultEn: 'The line slows, but every visitor sees the complete effect.',
  ),
  'parametric_model_fail': _EventChoicePack(
    safeZh: '回退到上一个可用参数快照',
    safeEn: 'Restore the last stable parameter snapshot',
    safeStats: {'tech': 2},
    safeResultZh: '建筑重新展开，错误被锁定在一个约束关系。',
    safeResultEn:
        'The building unfolds again and the fault is isolated to one constraint.',
    riskZh: '接上高刷便携屏并排检查依赖图',
    riskEn:
        'Use the portable high-refresh monitor to audit the dependency graph',
    riskStats: {'tech': 4, 'energy': -1},
    riskResultZh: '依赖链被彻底理顺，模型也能承受更大的参数变化。',
    riskResultEn:
        'The dependency chain is repaired and the model tolerates wider changes.',
    riskNearZh: '核心体量救回来了，两个立面参数仍需冻结。',
    riskNearEn:
        'The main massing returns, while two facade parameters stay frozen.',
    restZh: '导出静态版本先完成展示',
    restEn: 'Export a static version for the presentation',
    restStats: {'energy': 1},
    restResultZh: '展示没有被拖垮，动态部分留到下一轮修。',
    restResultEn:
        'The presentation survives and dynamic behavior waits for the next pass.',
  ),
  'health_community_survey': _EventChoicePack(
    safeZh: '现场改写那道高跳过率问题',
    safeEn: 'Rewrite the frequently skipped question on site',
    safeStats: {'academic': 1, 'tech': 2},
    safeResultZh: '新措辞更直白，后续受访者都能顺利作答。',
    safeResultEn: 'The clearer wording works for every later participant.',
    riskZh: '请导师一起做五分钟认知访谈',
    riskEn: 'Run a five-minute cognitive interview with the mentor',
    riskStats: {'tech': 3, 'social': 2},
    riskContactDelta: 4,
    riskResultZh: '你们发现了隐藏假设，并把整组相关题目一起修正。',
    riskResultEn:
        'You expose a hidden assumption and repair the whole question block.',
    riskNearZh: '问题原因找到一半，今天的数据还得分层标记。',
    riskNearEn:
        'Half the cause is found, so today’s data still needs stratified flags.',
    restZh: '暂停该题并保留其他问卷数据',
    restEn: 'Suspend the item and preserve the rest of the survey',
    restStats: {'energy': 1},
    restResultZh: '你没有让一处设计缺陷污染整份问卷。',
    restResultEn: 'One flawed item does not contaminate the entire survey.',
  ),
  'archive_manuscript': _EventChoicePack(
    safeZh: '按借阅记录反查第七盒去向',
    safeEn: 'Trace box seven through the circulation log',
    safeStats: {'academic': 2},
    safeResultZh: '记录指向修复室，手稿去向终于明确。',
    safeResultEn:
        'The log points to conservation and resolves the missing box.',
    riskZh: '用文献管理库串起旧目录编号',
    riskEn: 'Use the literature manager to reconcile old catalog numbers',
    riskStats: {'academic': 3, 'tech': 2},
    riskResultZh: '新旧目录被完整对齐，你还找出一份关联手稿。',
    riskResultEn: 'The catalogs align and reveal a related manuscript as well.',
    riskNearZh: '编号大致接上，但最后一条来源仍缺少印章确认。',
    riskNearEn:
        'The numbering mostly aligns, though one provenance line lacks confirmation.',
    restZh: '提交调阅申请改天再来',
    restEn: 'File a retrieval request and return later',
    restStats: {'energy': 1},
    restResultZh: '申请留下清楚线索，你没有在闭馆前乱翻档案。',
    restResultEn:
        'The request preserves the lead without a rushed search before closing.',
  ),
  'china_oral_history': _EventChoicePack(
    safeZh: '把新旧地名并排标在照片上',
    safeEn: 'Annotate the photo with both old and new place names',
    safeStats: {'academic': 2, 'social': 1},
    safeResultZh: '讲述者沿着标注补出了完整的街区变化。',
    safeResultEn:
        'The annotations help the narrator reconstruct the neighborhood’s changes.',
    riskZh: '请学长带着旧地图加入复访',
    riskEn: 'Ask a senior to bring an old map into the follow-up',
    riskStats: {'academic': 3, 'social': 2},
    riskContactDelta: 4,
    riskResultZh: '地图、照片与口述互相扣上，时间线变得清楚。',
    riskResultEn: 'Map, photograph, and testimony lock into a clear timeline.',
    riskNearZh: '大部分地点对上了，河边一段仍存在两种说法。',
    riskNearEn:
        'Most places align, while one riverside stretch keeps two accounts.',
    restZh: '只记录旧称并预约二次核对',
    restEn: 'Record the old name and schedule a second check',
    restStats: {'energy': 1, 'social': 1},
    restResultZh: '你没有急着替讲述者下结论。',
    restResultEn: 'You avoid imposing a conclusion on the narrator.',
  ),
  'behavior_replication_check': _EventChoicePack(
    safeZh: '逐项比对预实验与正式流程',
    safeEn: 'Compare the pilot and full procedures step by step',
    safeStats: {'tech': 2, 'academic': 1},
    safeResultZh: '一个被忽略的随机化设置解释了趋势反转。',
    safeResultEn:
        'An overlooked randomization setting explains the reversed trend.',
    riskZh: '和实验搭档盲法重跑小样本',
    riskEn: 'Rerun a blinded mini-sample with the study partner',
    riskStats: {'tech': 4, 'social': 1},
    riskContactDelta: 4,
    riskResultZh: '重跑结果稳定复现，程序差异被实证锁定。',
    riskResultEn:
        'The rerun reproduces cleanly and confirms the procedural difference.',
    riskNearZh: '方向重新一致，但样本太小还不能判断效应大小。',
    riskNearEn:
        'The direction aligns again, though the sample cannot size the effect.',
    restZh: '冻结结论先写偏差说明',
    restEn: 'Freeze the conclusion and write a deviation note',
    restStats: {'energy': 2},
    restResultZh: '组内先共享风险，没人继续围着错误趋势加分析。',
    restResultEn:
        'The team shares the risk before anyone builds more analysis on it.',
  ),
  'ppe_argument_map': _EventChoicePack(
    safeZh: '先统一三种箭头各自代表什么',
    safeEn: 'Define what each of the three arrow colors means',
    safeStats: {'academic': 2, 'social': 1},
    safeMoney: -70,
    safeResultZh: '符号一统一，真正冲突的两条前提立刻显出来。',
    safeResultEn:
        'Once symbols align, the two genuinely conflicting premises stand out.',
    riskZh: '用最强反方立场重画整张论证图',
    riskEn: 'Redraw the map from the strongest opposing position',
    riskStats: {'academic': 4, 'social': 1},
    riskResultZh: '原本的盲点被逼出来，结论反而更扎实。',
    riskResultEn: 'The blind spot surfaces and leaves the conclusion stronger.',
    riskNearZh: '新图能走通，但一位组员仍不同意核心定义。',
    riskNearEn:
        'The new map works, though one teammate rejects the core definition.',
    restZh: '各自写一版后明天再合图',
    restEn: 'Write separate versions and merge tomorrow',
    restStats: {'energy': 1},
    restMoney: -30,
    restResultZh: '争论停在可记录的位置，没有继续原地打转。',
    restResultEn:
        'The debate stops at a documented point instead of looping again.',
  ),
  'ppe_policy_clinic': _EventChoicePack(
    safeZh: '按效率公平权利分栏回应',
    safeEn: 'Respond under efficiency, fairness, and rights',
    safeStats: {'academic': 2, 'social': 1},
    safeResultZh: '每条建议都有明确价值依据，讨论不再混线。',
    safeResultEn: 'Each recommendation now has a clear value basis.',
    riskZh: '请导师扮演决策者连续追问',
    riskEn: 'Ask the mentor to role-play a decision maker',
    riskStats: {'academic': 3, 'social': 3},
    riskContactDelta: 4,
    riskResultZh: '连续追问压出了可执行的政策折中。',
    riskResultEn:
        'The questioning produces an implementable policy compromise.',
    riskNearZh: '方案守住核心原则，但预算部分还没有答透。',
    riskNearEn:
        'The plan keeps its principles but leaves the budget underdeveloped.',
    restZh: '收下反馈只改最关键一页',
    restEn: 'Take the feedback and revise only the key page',
    restStats: {'energy': 1, 'academic': 1},
    restResultZh: '你没有把门诊意见扩成一次彻夜重写。',
    restResultEn: 'The clinic does not turn into an overnight rewrite.',
  ),
  'governance_hearing_minutes': _EventChoicePack(
    safeZh: '先补齐上一项决议再开新页',
    safeEn: 'Finish the previous decision before opening the new item',
    safeStats: {'academic': 2},
    safeMoney: -70,
    safeResultZh: '记录没有断档，新议题也从准确时间点开始。',
    safeResultEn:
        'The minutes stay continuous and timestamp the new item correctly.',
    riskZh: '举手要求主席重述临时议题边界',
    riskEn: 'Ask the chair to restate the late item’s scope',
    riskStats: {'academic': 3, 'social': 2},
    riskResultZh: '主席接受澄清，整场听证避免跑题。',
    riskResultEn:
        'The chair clarifies the scope and prevents the hearing from drifting.',
    riskNearZh: '边界勉强说清，但你的追问压缩了后续发言时间。',
    riskNearEn:
        'The scope clears, but your question shortens later speaking time.',
    restZh: '标记缺口并请求会后录音',
    restEn: 'Flag the gap and request the recording afterward',
    restStats: {'energy': 1},
    restMoney: -30,
    restResultZh: '你保留核对入口，没有在现场乱补结论。',
    restResultEn:
        'You preserve a verification path instead of inventing the missing line.',
  ),
  'governance_implementation_map': _EventChoicePack(
    safeZh: '沿真实经办流程重新画一遍',
    safeEn: 'Redraw the map along the actual handling process',
    safeStats: {'tech': 2, 'academic': 1},
    safeResultZh: '断点落在交接环节，不再只是抽象猜测。',
    safeResultEn:
        'The gap lands at a handoff instead of remaining an abstract guess.',
    riskZh: '请导师补进一线执行者视角',
    riskEn: 'Ask the mentor to add a frontline implementer’s view',
    riskStats: {'tech': 3, 'social': 2},
    riskContactDelta: 4,
    riskResultZh: '一条被忽略的反馈回路补上，政策图终于闭环。',
    riskResultEn: 'A missing feedback loop closes the implementation map.',
    riskNearZh: '执行视角补进来了，但责任归属还存在灰区。',
    riskNearEn:
        'The frontline view is added, while responsibility remains blurred.',
    restZh: '保留断点不急着补责任人',
    restEn: 'Keep the gap visible without assigning blame yet',
    restStats: {'energy': 1, 'academic': 1},
    restResultZh: '不确定性被诚实保留，下一轮访谈有了明确问题。',
    restResultEn:
        'The uncertainty stays honest and gives the next interview a clear question.',
  ),
  'bio_faint_band': _EventChoicePack(
    safeZh: '从阳性对照开始逐层排查',
    safeEn: 'Audit the run from the positive control outward',
    safeStats: {'tech': 2, 'academic': 1},
    safeResultZh: '问题被锁定在抗体稀释，不必整套推倒重来。',
    safeResultEn:
        'The issue is traced to antibody dilution without discarding the whole run.',
    riskZh: '调出文献记录重配条件梯度',
    riskEn: 'Use the literature notes to rebuild a condition gradient',
    riskStats: {'tech': 4, 'energy': -2},
    riskResultZh: '梯度显影拉开清晰信号，淡带终于能被解释。',
    riskResultEn:
        'The gradient produces a clear signal and makes the faint band interpretable.',
    riskNearZh: '信号增强到可读，但背景噪声仍偏高。',
    riskNearEn:
        'The signal becomes readable, though background noise remains high.',
    restZh: '保存原片并预约下一轮显影',
    restEn: 'Archive the image and schedule another development',
    restStats: {'energy': 1},
    restResultZh: '你留下完整原始记录，没有用过度处理掩盖问题。',
    restResultEn:
        'You preserve the raw record instead of hiding the problem with processing.',
  ),
  'materials_sample_crack': _EventChoicePack(
    safeZh: '切取裂纹边缘做失效记录',
    safeEn: 'Section the crack edge for a failure record',
    safeStats: {'tech': 2},
    safeMoney: -200,
    safeResultZh: '裂纹路径指向升温阶段的一次应力集中。',
    safeResultEn:
        'The crack path points to a stress concentration during heating.',
    riskZh: '和实验搭档连夜调整烧结曲线',
    riskEn: 'Rework the sintering curve overnight with the study partner',
    riskStats: {'tech': 4, 'social': 1, 'energy': -2},
    riskContactDelta: 4,
    riskResultZh: '新样品完整出炉，曲线调整也被记录成可复用方案。',
    riskResultEn:
        'The new sample emerges intact and the revised curve becomes reusable.',
    riskNearZh: '主裂纹消失了，边缘仍留下一道不影响测试的细纹。',
    riskNearEn:
        'The main crack disappears, leaving one edge hairline that does not block testing.',
    restZh: '停止补炉并保留样品做反例',
    restEn: 'Stop rerunning and keep the cracked sample as a counterexample',
    restStats: {'academic': 1, 'energy': 1},
    restMoney: -100,
    restResultZh: '失败样品变成可分析证据，今晚也不再继续烧。',
    restResultEn:
        'The failed sample becomes evidence and no more firing happens tonight.',
  ),
  'environment_sensor_drift': _EventChoicePack(
    safeZh: '用标准液逐台校准雨后读数',
    safeEn: 'Calibrate each post-rain reading with a standard',
    safeStats: {'tech': 2},
    safeResultZh: '漂移系数被标出，旧数据可以按设备修正。',
    safeResultEn:
        'Drift coefficients are identified so earlier data can be corrected by device.',
    riskZh: '骑车重走全线补采对照点',
    riskEn: 'Bike the full route again for control measurements',
    riskStats: {'tech': 4, 'energy': -2},
    riskResultZh: '整条路线的漂移起点被定位，雨后变化也不再混淆。',
    riskResultEn:
        'The drift origin is located without confusing it for a post-rain change.',
    riskNearZh: '主要路段补齐了，最远点因积水只能沿用校准值。',
    riskNearEn:
        'The main route is covered; the far site remains calibrated because of flooding.',
    restZh: '暂停发布并给图表加质量标记',
    restEn: 'Pause publication and add quality flags to the plots',
    restStats: {'energy': 1, 'academic': 1},
    restResultZh: '可疑读数没有被当成环境结论发出去。',
    restResultEn:
        'Suspicious readings do not escape as environmental conclusions.',
  ),
  'econometrics_sign_flip': _EventChoicePack(
    safeZh: '逐步加入控制变量查看变号点',
    safeEn: 'Add controls one by one to locate the sign flip',
    safeStats: {'academic': 2, 'tech': 1},
    safeResultZh: '变号发生在加入地区固定效应之后，解释路径清楚了。',
    safeResultEn:
        'The sign flips after regional fixed effects, clarifying the explanation.',
    riskZh: '调用公式笔记重构识别策略',
    riskEn: 'Use the formula notes to rebuild the identification strategy',
    riskStats: {'academic': 4, 'tech': 1},
    riskResultZh: '新设定通过稳健性检验，争论从符号转回机制。',
    riskResultEn:
        'The new specification passes robustness checks and returns the debate to mechanism.',
    riskNearZh: '两项检验通过，异方差处理仍需要补一版。',
    riskNearEn:
        'Two checks pass, while heteroskedasticity still needs another treatment.',
    restZh: '保留两套结果并明确模型依赖',
    restEn: 'Keep both results and state the model dependence',
    restStats: {'energy': 1, 'academic': 1},
    restResultZh: '你没有挑选更好看的符号，而是把条件写明。',
    restResultEn:
        'You state the conditions instead of selecting the prettier sign.',
  ),
  'fieldwork_consent_rewrite': _EventChoicePack(
    safeZh: '用受访者自己的话重述同意说明',
    safeEn: 'Rewrite consent in the participant’s own language',
    safeStats: {'social': 2, 'academic': 1},
    safeResultZh: '新说明更直接，受访者清楚知道可以随时退出。',
    safeResultEn:
        'The revision is direct and makes the right to withdraw unmistakable.',
    riskZh: '请实验搭档现场做理解回述',
    riskEn: 'Ask the study partner to run a teach-back check',
    riskStats: {'social': 3, 'tech': 2},
    riskContactDelta: 4,
    riskResultZh: '回述暴露出两处歧义，整份说明都因此改得更可靠。',
    riskResultEn:
        'Teach-back exposes two ambiguities and improves the full consent script.',
    riskNearZh: '核心权利讲清了，一处数据用途仍需会后确认。',
    riskNearEn:
        'Core rights are clear, while one data-use phrase needs later review.',
    restZh: '暂停访谈先撤回旧版本',
    restEn: 'Pause the interview and withdraw the old version',
    restStats: {'energy': 1, 'social': 1},
    restResultZh: '你没有让进度压过知情同意。',
    restResultEn: 'Schedule pressure does not override informed consent.',
  ),
  'amcs_solver_divergence': _EventChoicePack(
    safeZh: '缩小步长并保存首次发散点',
    safeEn: 'Reduce the step size and save the first divergence point',
    safeStats: {'tech': 2, 'academic': 1},
    safeMoney: -120,
    safeResultZh: '迭代稳定下来，发散条件也有了可复现实例。',
    safeResultEn:
        'The iteration stabilizes and the divergence has a reproducible case.',
    riskZh: '调用云端算力并行扫描参数区间',
    riskEn: 'Use the cloud GPU pack to sweep the parameter range',
    riskStats: {'tech': 4, 'energy': -1},
    riskResultZh: '稳定区间被完整画出，截止前还产出了一张关键图。',
    riskResultEn:
        'The stable region is mapped and yields a key figure before the deadline.',
    riskNearZh: '扫描覆盖了主要区间，边界附近仍有几个空点。',
    riskNearEn:
        'The main region is covered, with a few gaps near the boundary.',
    restZh: '提交稳定基线并注明未收敛范围',
    restEn: 'Submit the stable baseline and disclose the nonconvergent range',
    restStats: {'energy': 1, 'academic': 1},
    restMoney: -60,
    restResultZh: '你交出了可验证结果，没有用最后一小时赌参数。',
    restResultEn:
        'You submit a verifiable result instead of gambling the final hour.',
  ),
  'amcs_counterexample': _EventChoicePack(
    safeZh: '把反例的最小条件写完整',
    safeEn: 'Write the counterexample with minimal assumptions',
    safeStats: {'academic': 2},
    safeResultZh: '反例站稳后，原猜想需要补的条件一目了然。',
    safeResultEn:
        'Once formalized, the counterexample reveals the missing condition.',
    riskZh: '用公式笔记当场改写并证明新命题',
    riskEn: 'Use the formula notes to state and prove a revised theorem',
    riskStats: {'academic': 4, 'tech': 1},
    riskResultZh: '新命题闭合，反例从破坏变成了证明入口。',
    riskResultEn:
        'The revised theorem closes and turns the counterexample into a proof route.',
    riskNearZh: '命题改对了，但最后一步仍需要补一个引理。',
    riskNearEn:
        'The statement is fixed, though the last step still needs a lemma.',
    restZh: '先停在反例并标记证明缺口',
    restEn: 'Stop at the counterexample and mark the proof gap',
    restStats: {'energy': 2},
    restResultZh: '今天的发现被保存下来，不必假装证明已经完成。',
    restResultEn:
        'Today’s insight is preserved without pretending the proof is complete.',
  ),
  'ds_label_leakage': _EventChoicePack(
    safeZh: '重做特征清单并隔离标签来源',
    safeEn: 'Rebuild the feature list and isolate label sources',
    safeStats: {'tech': 2, 'academic': 1},
    safeMoney: -100,
    safeResultZh: '泄漏字段被移除，分数回到可信区间。',
    safeResultEn:
        'The leaking fields are removed and the score returns to a credible range.',
    riskZh: '用代码助手审计整条数据管线',
    riskEn: 'Use the coding assistant to audit the full data pipeline',
    riskStats: {'tech': 4, 'energy': -1},
    riskResultZh: '除了标签泄漏，你还抓到一个跨折重复样本。',
    riskResultEn:
        'The audit finds both label leakage and duplicates across folds.',
    riskNearZh: '主泄漏被堵住，但一个时间戳字段仍需人工确认。',
    riskNearEn:
        'The main leak is sealed, while one timestamp field needs manual review.',
    restZh: '撤下高分结果并重开基线实验',
    restEn: 'Withdraw the inflated score and restart the baseline',
    restStats: {'energy': 1},
    restMoney: -50,
    restResultZh: '漂亮数字没有进入汇报，可信度被保住了。',
    restResultEn:
        'The flashy number stays out of the report and credibility survives.',
  ),
  'ds_missing_data_audit': _EventChoicePack(
    safeZh: '按分组画缺失率再决定补值',
    safeEn: 'Plot missingness by group before imputing',
    safeStats: {'tech': 2, 'academic': 1},
    safeResultZh: '缺失不是随机发生，模型评估因此改用分层方案。',
    safeResultEn:
        'Missingness is not random, so evaluation moves to a stratified design.',
    riskZh: '用云端算力比较多套缺失机制',
    riskEn: 'Use cloud compute to compare multiple missing-data mechanisms',
    riskStats: {'tech': 4},
    riskResultZh: '敏感性分析跑全，结论在合理假设下都保持稳定。',
    riskResultEn:
        'The sensitivity analysis completes and the conclusion remains stable.',
    riskNearZh: '主要机制比较完成，最昂贵的一组只跑到一半。',
    riskNearEn:
        'The main mechanisms finish, while the most expensive run stops halfway.',
    restZh: '只报告完整案例并写清偏差',
    restEn: 'Report complete cases and state the bias',
    restStats: {'energy': 1, 'academic': 1},
    restResultZh: '结果暂时保守，但没有把补值当成魔法。',
    restResultEn:
        'The result stays conservative without treating imputation as magic.',
  ),
  'design_user_misclick': _EventChoicePack(
    safeZh: '把真实点击路径画成新流程',
    safeEn: 'Turn the actual tap path into a revised flow',
    safeStats: {'tech': 2, 'social': 1},
    safeResultZh: '说明文字被改成真正入口，下一位体验者不再犹豫。',
    safeResultEn:
        'The caption becomes the real entry and the next tester moves without hesitation.',
    riskZh: '接上高刷屏现场重做交互原型',
    riskEn: 'Use the high-refresh monitor to rebuild the prototype live',
    riskStats: {'tech': 4, 'social': 1},
    riskResultZh: '新原型当场通过连续测试，错误入口变成了更自然的设计。',
    riskResultEn:
        'The live prototype passes repeated tests and turns the mistake into a better design.',
    riskNearZh: '主流程顺了，返回路径仍有一次误触。',
    riskNearEn:
        'The main flow works, though the back path still causes one mistap.',
    restZh: '记录误触并暂停新增功能',
    restEn: 'Log the mistap and freeze new features',
    restStats: {'energy': 1},
    restResultZh: '团队先修核心入口，没有用更多按钮掩盖问题。',
    restResultEn:
        'The team fixes the core entry instead of hiding it under more buttons.',
  ),
  'health_question_translation': _EventChoicePack(
    safeZh: '让受访者分别解释两种译法',
    safeEn: 'Ask participants to explain both translations',
    safeStats: {'academic': 2, 'social': 1},
    safeResultZh: '差异来自一个程度副词，新译法更贴近原意。',
    safeResultEn: 'One intensity word caused the difference and is corrected.',
    riskZh: '请导师组织双语回译核对',
    riskEn: 'Ask the mentor to organize a bilingual back-translation',
    riskStats: {'academic': 3, 'social': 2},
    riskContactDelta: 4,
    riskResultZh: '回译把概念边界对齐，整份问卷的术语也统一了。',
    riskResultEn:
        'Back-translation aligns the concept and standardizes terms across the survey.',
    riskNearZh: '核心问题对齐了，两个文化例子还需要本地化。',
    riskNearEn:
        'The core item aligns, while two cultural examples still need localization.',
    restZh: '暂缓该题并保留原始回答',
    restEn: 'Hold the item and retain the original responses',
    restStats: {'energy': 1},
    restResultZh: '原始语境被保留，仓促翻译没有覆盖真实回答。',
    restResultEn:
        'The original context survives instead of being overwritten by a rushed translation.',
  ),
  'humanities_footnote_trail': _EventChoicePack(
    safeZh: '沿脚注只追到第一手来源',
    safeEn: 'Follow the footnote only to its primary source',
    safeStats: {'academic': 2},
    safeResultZh: '旧评论的论点回到原始文本，争论脉络清楚了。',
    safeResultEn:
        'The older review reconnects to the primary text and clarifies the debate.',
    riskZh: '用文献库补齐整条引用谱系',
    riskEn: 'Use the literature manager to reconstruct the citation lineage',
    riskStats: {'academic': 4, 'tech': 1},
    riskResultZh: '几十年的引用关系被串起，你找到了真正的分歧起点。',
    riskResultEn:
        'Decades of citations reveal where the disagreement actually began.',
    riskNearZh: '主要谱系接上了，中间一篇绝版评论仍找不到全文。',
    riskNearEn:
        'The main lineage connects, though one out-of-print review remains unavailable.',
    restZh: '记下线索回到当前章节',
    restEn: 'Save the lead and return to the current chapter',
    restStats: {'energy': 1, 'academic': 1},
    restResultZh: '脚注没有吞掉整晚，正文仍按计划推进。',
    restResultEn:
        'The footnote does not consume the night and the chapter still advances.',
  ),
  'china_place_name_bridge': _EventChoicePack(
    safeZh: '建立一张新旧地名对照表',
    safeEn: 'Build a table linking old and new place names',
    safeStats: {'academic': 2, 'tech': 1},
    safeResultZh: '不同年代的材料终于能按同一地点检索。',
    safeResultEn:
        'Sources from different decades become searchable by the same place.',
    riskZh: '请学长核对地方志与旧地图',
    riskEn: 'Ask a senior to cross-check gazetteers and old maps',
    riskStats: {'academic': 3, 'social': 2},
    riskContactDelta: 4,
    riskResultZh: '别名、旧称和行政区变更全部接上，地点线索完整了。',
    riskResultEn:
        'Aliases and boundary changes align into a complete location trail.',
    riskNearZh: '城区地名都对上了，郊区一处仍有重名冲突。',
    riskNearEn:
        'Urban names align, while one suburban duplicate remains unresolved.',
    restZh: '先标记无法确认的地名',
    restEn: 'Flag the place names that cannot yet be verified',
    restStats: {'energy': 1},
    restResultZh: '不确定地点被单独隔离，没有混进主时间线。',
    restResultEn: 'Uncertain places stay isolated from the main timeline.',
  ),
  'wifi_ddl': _EventChoicePack(
    safeZh: '切到手机热点只上传最终文件',
    safeEn: 'Use a phone hotspot to upload only the final file',
    safeStats: {'academic': 2, 'energy': -1},
    safeMoney: -80,
    safeResultZh: '文件在截止前落库，校验码也完整。',
    safeResultEn: 'The file lands before the deadline with a valid checksum.',
    riskZh: '接上磁吸充电宝跑去另一栋楼重传',
    riskEn: 'Use the power bank and sprint to another building to reupload',
    riskStats: {'academic': 4, 'energy': -2},
    riskResultZh: '稳定网络完成整包上传，附件和演示视频都没有缺。',
    riskResultEn:
        'A stable connection uploads the full package, attachments included.',
    riskNearZh: '主文件赶上了，演示视频只能补交云盘链接。',
    riskNearEn:
        'The main file makes it, while the demo video becomes a cloud link.',
    restZh: '立刻邮件说明并附时间戳',
    restEn: 'Email the instructor immediately with a timestamp',
    restStats: {'energy': 1},
    restMoney: -40,
    restResultZh: '你留下故障证据，没有让断网变成失联。',
    restResultEn:
        'You leave evidence of the outage instead of simply disappearing.',
  ),
  'api_quota_midnight': _EventChoicePack(
    safeZh: '缓存现有结果并缩小测试样本',
    safeEn: 'Cache the results and shrink the test sample',
    safeStats: {'tech': 2},
    safeMoney: -120,
    safeResultZh: '最关键路径在本地样本上跑通，调试没有完全停摆。',
    safeResultEn:
        'The critical path works on a local sample and debugging continues.',
    riskZh: '切到本地开源模型补完验证',
    riskEn: 'Switch to the local open model to finish validation',
    riskStats: {'tech': 4, 'energy': -2},
    riskResultZh: '接口被替换成功，离线验证覆盖了全部关键分支。',
    riskResultEn:
        'The replacement works and offline validation covers every critical branch.',
    riskNearZh: '主流程验证完成，两个边缘案例因模型差异暂时跳过。',
    riskNearEn:
        'The main flow passes, with two edge cases skipped because of model differences.',
    restZh: '记录断点等额度刷新',
    restEn: 'Record the breakpoint and wait for quota reset',
    restStats: {'energy': 2},
    restMoney: -60,
    restResultZh: '你保存了可续接状态，今晚不再对着报错空耗。',
    restResultEn:
        'You save a resumable state instead of staring at the quota error.',
  ),
  'roommate_game_queue': _EventChoicePack(
    safeZh: '先说好只打一局就下线',
    safeEn: 'Agree to play exactly one match',
    safeStats: {'energy': 3, 'social': 1},
    safeResultZh: '一局结束就收手，室友开心，你也没有拖到深夜。',
    safeResultEn:
        'One match is enough for both roommate time and a reasonable bedtime.',
    riskZh: '开加速器冲一轮完整排位',
    riskEn: 'Use the accelerator for a full ranked run',
    riskStats: {'energy': 5, 'social': 3},
    riskResultZh: '连胜把寝室气氛拉满，你们默契也上了一个台阶。',
    riskResultEn:
        'A win streak lifts the room and sharpens the duo’s chemistry.',
    riskNearZh: '最后一局险胜，但下线时间比约定晚了不少。',
    riskNearEn:
        'The final match is a narrow win, but bedtime slips well past the agreement.',
    restZh: '婉拒组队并在旁边看一会儿',
    restEn: 'Decline the queue and watch for a while',
    restStats: {'energy': 2, 'social': 1},
    restResultZh: '你参与了寝室聊天，也保住了自己的休息节奏。',
    restResultEn:
        'You share the dorm moment without giving up your recovery time.',
  ),
  'mahjong_fourth_seat': _EventChoicePack(
    safeZh: '先约定只打一个东风圈',
    safeEn: 'Agree to play one short round only',
    safeStats: {'energy': 3, 'social': 2},
    safeMoney: -20,
    safeResultZh: '一圈结束准时散桌，笑声比输赢多。',
    safeResultEn: 'The table breaks on time with more laughter than stakes.',
    riskZh: '带着二十块筹码挑战连庄',
    riskEn: 'Take a small stake and challenge the dealer streak',
    riskStats: {'social': 4, 'energy': 2},
    riskMoney: 60,
    riskResultZh: '你读准牌局连庄收尾，整桌都记住了这一把。',
    riskResultEn:
        'You read the table, end on a dealer streak, and own the night’s story.',
    riskNearZh: '最后一把勉强回本，时间却比计划多耗了一小时。',
    riskNearEn: 'The last hand breaks even, but the game costs an extra hour.',
    restZh: '帮忙凑好牌后回寝室',
    restEn: 'Help set the table and head back upstairs',
    restStats: {'energy': 2},
    restResultZh: '第四把椅子留给别人，你今晚只收下一段热闹。',
    restResultEn:
        'Someone else takes the fourth chair and you keep only the warm atmosphere.',
  ),
  'lawn_badminton_match': _EventChoicePack(
    safeZh: '立刻确认场号并带水赶过去',
    safeEn: 'Confirm the court and head over with water',
    safeStats: {'energy': 4, 'social': 1},
    safeResultZh: '你准时补上双打位，晚场正好完整打满。',
    safeResultEn:
        'You fill the doubles slot on time and use the full evening court.',
    riskZh: '拉上室友临时组队挑战连场',
    riskEn: 'Bring the roommate and challenge the next pair',
    riskStats: {'energy': 6, 'social': 3},
    riskContactDelta: 4,
    riskResultZh: '你们连打几场还拿下关键分，配合一下熟了起来。',
    riskResultEn:
        'Several games and a clutch point quickly build team chemistry.',
    riskNearZh: '连场勉强撑完，最后几球只能靠轮换守住。',
    riskNearEn:
        'You scrape through the extra game and survive the last rallies by rotating.',
    restZh: '把位置让给近的人改约下次',
    restEn: 'Give the slot to someone nearby and book another day',
    restStats: {'energy': 2},
    restResultZh: '场地没有空着，你也没有为赶路打乱整晚。',
    restResultEn: 'The court stays used without derailing your entire evening.',
  ),
  'track_night_run': _EventChoicePack(
    safeZh: '保持能聊天的配速跑两圈',
    safeEn: 'Run two laps at a conversational pace',
    safeStats: {'energy': 4, 'social': 1},
    safeResultZh: '两圈不快但很顺，呼吸和聊天都没有断。',
    safeResultEn:
        'Two easy laps keep both breathing and conversation comfortable.',
    riskZh: '和学习搭档约一次末圈加速',
    riskEn: 'Race the final lap with the study partner',
    riskStats: {'energy': 6, 'social': 2},
    riskContactDelta: 4,
    riskResultZh: '末圈一起提速完成，学习之外也多了一份默契。',
    riskResultEn:
        'You finish the fast lap together and find chemistry beyond studying.',
    riskNearZh: '加速勉强跟住，但冲线后需要多走一圈缓下来。',
    riskNearEn:
        'You barely hold the pace and need an extra walking lap afterward.',
    restZh: '改成散步一圈就回去',
    restEn: 'Walk one lap and call it a night',
    restStats: {'energy': 3},
    restResultZh: '身体活动到了，疲劳也没有继续堆高。',
    restResultEn: 'You get some movement without adding to the fatigue.',
  ),
  'pool_lane_checkin': _EventChoicePack(
    safeZh: '和对方商量分半条泳道',
    safeEn: 'Offer to split the lane',
    safeStats: {'energy': 4, 'social': 1},
    safeMoney: -60,
    safeResultZh: '两人按方向错开，剩下半小时都游得很顺。',
    safeResultEn: 'You stagger directions and both get a smooth half hour.',
    riskZh: '挑战半小时完成目标组数',
    riskEn: 'Push to finish the target set in thirty minutes',
    riskStats: {'energy': 7},
    riskResultZh: '你稳住节奏完成整套，短时间也游出了质量。',
    riskResultEn:
        'You hold the pace and complete a quality set in limited time.',
    riskNearZh: '目标组数勉强完成，最后两趟动作已经有些散。',
    riskNearEn:
        'The set barely finishes and form loosens over the last two lengths.',
    restZh: '只做放松游不抢训练量',
    restEn: 'Swim easy without chasing volume',
    restStats: {'energy': 3},
    restMoney: -20,
    restResultZh: '你让身体舒展开来，没有把放松变成考核。',
    restResultEn: 'The swim loosens your body without becoming another test.',
  ),
  'dayuwan_evening_ride': _EventChoicePack(
    safeZh: '沿灯亮的环湾路线再骑一圈',
    safeEn: 'Take one more loop along the lit bay route',
    safeStats: {'energy': 5, 'social': 1},
    safeResultZh: '凉风和稳定路况让这一圈刚好收住一天。',
    safeResultEn:
        'Cool air and a safe route make the loop a clean end to the day.',
    riskZh: '用骑行月卡带队追落日前最后一段',
    riskEn:
        'Use the bike pass to lead the group toward the last sunset stretch',
    riskStats: {'energy': 7, 'social': 2},
    riskResultZh: '你们赶上湾边落日，返程也在天黑前完整收队。',
    riskResultEn: 'The group catches the sunset and returns before full dark.',
    riskNearZh: '落日看到了，返程却遇上逆风只能放慢速度。',
    riskNearEn: 'You catch the sunset, but a headwind slows the entire return.',
    restZh: '在湾边坐十分钟就返程',
    restEn: 'Sit by the bay for ten minutes and head back',
    restStats: {'energy': 4},
    restResultZh: '你看完天色变化，身体也得到真正休息。',
    restResultEn:
        'You watch the light change and give your body real recovery.',
  ),
  'used_monitor_meetup': _EventChoicePack(
    safeZh: '现场测亮点接口和连续开机',
    safeEn: 'Test pixels, ports, and sustained power-on',
    safeStats: {'tech': 2},
    safeMoney: -80,
    safeResultZh: '屏幕核心功能过关，你按成色重新谈下合理价格。',
    safeResultEn:
        'The display passes its core checks and the wear earns a fair discount.',
    riskZh: '接上便携高刷屏逐项对比参数',
    riskEn:
        'Compare every specification against the portable high-refresh monitor',
    riskStats: {'tech': 4},
    riskMoney: 100,
    riskResultZh: '对比抓出标注错误，卖家主动大幅降价完成交易。',
    riskResultEn:
        'The comparison exposes a listing error and wins a major discount.',
    riskNearZh: '主要参数核清了，但回寝室后还得另买一根转接线。',
    riskNearEn: 'The specs check out, though you still need to buy an adapter.',
    restZh: '拍下序列号并放弃当场成交',
    restEn: 'Record the serial number and walk away',
    restStats: {'energy': 1},
    restResultZh: '你没有被面交压力推着付款，回去还能继续查机器历史。',
    restResultEn:
        'Meetup pressure does not force payment and you can research the unit later.',
  ),
  'ai_fake_library': _EventChoicePack(
    safeZh: '回到官方文档确认依赖名称',
    safeEn: 'Return to the official docs and verify the dependency name',
    safeStats: {'tech': 2, 'academic': 1},
    safeMoney: -120,
    safeResultZh: '不存在的包被删掉，真正可用的标准库接口接了回来。',
    safeResultEn:
        'The invented package disappears and a real standard-library API replaces it.',
    riskZh: '用代码助手扫描全部生成依赖',
    riskEn: 'Use the coding assistant to audit every generated dependency',
    riskStats: {'tech': 4, 'energy': -1},
    riskResultZh: '审计清出三处幻觉引用，项目重新干净构建。',
    riskResultEn:
        'The audit removes three hallucinated imports and restores a clean build.',
    riskNearZh: '主要假依赖清掉了，一个边缘模块仍需手工替换。',
    riskNearEn:
        'The main fake dependencies are gone, with one edge module left for manual replacement.',
    restZh: '回退到出错前版本明天再查',
    restEn: 'Revert to the last working version and continue tomorrow',
    restStats: {'energy': 2},
    restMoney: -60,
    restResultZh: '项目恢复可运行，你也没有继续在假包名上浪费夜晚。',
    restResultEn:
        'The project runs again and the fake package does not consume the night.',
  ),
  'takeout_mystery': _EventChoicePack(
    safeZh: '按取餐码联系另一单的同学',
    safeEn: 'Contact the other order by pickup code',
    safeStats: {'social': 2},
    safeResultZh: '两单只是拿反了，十分钟后各自换回正确外卖。',
    safeResultEn:
        'The orders were swapped and return to their owners in ten minutes.',
    riskZh: '拉上室友沿监控时间线追一圈',
    riskEn: 'Trace the pickup timeline with the roommate',
    riskStats: {'social': 3, 'energy': 2},
    riskContactDelta: 4,
    riskResultZh: '你们找到拿错的人，还顺手补上了柜门标签。',
    riskResultEn: 'You find the mistaken pickup and fix the cabinet label too.',
    riskNearZh: '外卖追回来了，但汤在来回折腾中洒掉一半。',
    riskNearEn:
        'The order returns, though half the soup spills during the chase.',
    restZh: '申请平台补偿改吃备用零食',
    restEn: 'Request platform compensation and eat a backup snack',
    restStats: {'energy': 2},
    restMoney: -20,
    restResultZh: '你没有饿着继续追单，赔付流程也及时提交。',
    restResultEn:
        'You stop chasing while hungry and submit the refund promptly.',
  ),
  'lawson_professor': _EventChoicePack(
    safeZh: '简单问候后聊两句近况',
    safeEn: 'Say hello and exchange a brief update',
    safeStats: {'academic': 1, 'social': 1, 'energy': 1},
    safeResultZh: '短短几句没有打扰休息，却让教授记住了你的近况。',
    safeResultEn:
        'A brief exchange respects the late hour and keeps your progress visible.',
    riskZh: '和教授寒暄聊到很晚，顺路又绕校园一起散了会儿步',
    riskEn:
        'Chat with the professor late into the night and take a campus walk',
    riskStats: {'academic': 2, 'social': 3, 'energy': 2},
    riskContactDelta: 4,
    riskResultZh: '长聊和散步都很投缘，你带着新思路回到寝室。',
    riskResultEn:
        'The long conversation and walk click, and you return to the dorm with new ideas.',
    riskNearZh: '散步聊出一个研究方向，回寝室时却已经很晚。',
    riskNearEn:
        'The walk produces one research lead, but it is very late when you return.',
    restZh: '打个招呼就带着关东煮回寝室',
    restEn: 'Say hello and take the oden back to the dorm',
    restStats: {'energy': 2},
    restResultZh: '你礼貌收住话题，热食和睡眠都没有被耽误。',
    restResultEn:
        'You close politely and protect both the hot meal and bedtime.',
  ),
  'library_tea_room': _EventChoicePack(
    safeZh: '坐下只尝一轮茶就继续学习',
    safeEn: 'Taste one round of tea and return to studying',
    safeStats: {'energy': 3, 'social': 1},
    safeResultZh: '热茶让脑子松下来，短暂停留也刚好够用。',
    safeResultEn:
        'The hot tea clears your head without swallowing the study session.',
    riskZh: '和学习搭档一起参加盲品挑战',
    riskEn: 'Join a blind tasting with the study partner',
    riskStats: {'energy': 5, 'social': 3},
    riskContactDelta: 4,
    riskResultZh: '你们猜中大半茶样，三楼多了一段共同记忆。',
    riskResultEn:
        'You identify most teas and gain a shared third-floor memory.',
    riskNearZh: '盲品猜对几款，但咖啡因让今晚的睡意晚了一点。',
    riskNearEn: 'Several guesses land, though the caffeine delays sleep.',
    restZh: '接完热水婉拒入局',
    restEn: 'Fill the cup and decline the tasting',
    restStats: {'energy': 2},
    restResultZh: '你收下一杯热水，按原计划回到座位。',
    restResultEn: 'You keep the hot water and return to the original plan.',
  ),
  'cat_on_keyboard': _EventChoicePack(
    safeZh: '先抱开校猫再立刻保存代码',
    safeEn: 'Move the cat gently and save the code immediately',
    safeStats: {'energy': 3, 'tech': 1},
    safeResultZh: '误触只多了一行字符，保存后的项目仍然正常。',
    safeResultEn:
        'The mistap adds one stray line and the saved project remains healthy.',
    riskZh: '顺着猫踩出的命令看看会发生什么',
    riskEn: 'Follow the command the cat accidentally entered',
    riskStats: {'tech': 3, 'energy': 4},
    riskResultZh: '意外命令打开了一个新视图，你还顺手发现了旧 bug。',
    riskResultEn:
        'The accidental command opens a useful view and exposes an old bug.',
    riskNearZh: '新视图确实有用，但你先花时间恢复了被改的布局。',
    riskNearEn:
        'The view helps, though restoring the changed layout costs time.',
    restZh: '合上电脑陪猫晒一会儿太阳',
    restEn: 'Close the laptop and sit with the cat in the sun',
    restStats: {'energy': 4},
    restResultZh: '代码暂停十分钟，你的肩膀和注意力都松了下来。',
    restResultEn: 'Ten minutes away relaxes both your shoulders and attention.',
  ),
  'concert_ticket_dm': _EventChoicePack(
    safeZh: '坚持走官方实名转票平台核验，确认无误再付款去看场爽的',
    safeEn: 'Verify through the official transfer platform before paying',
    safeStats: {'energy': 5, 'social': 1},
    safeMoney: -120,
    safeResultZh: '实名信息和票面都核验通过，你顺利进场看完了期待已久的演出。',
    safeResultEn:
        'The identity and ticket checks pass, and you finally enjoy the long-awaited show.',
    riskZh: '赌一把手速直接锁定内场好座，顺便认识同担搭子',
    riskEn: 'Take the chance on a great floor seat right away',
    riskStats: {'energy': 8, 'social': 3},
    riskMoney: -100,
    riskChance: .50,
    riskResultZh: '内场好座是真的，你还和同担一起唱完整场。',
    riskResultEn:
        'The floor seat is real, and you sing through the whole show with a new fan friend.',
    riskNearZh: '票能进场，但临时补验证和差价让这次快乐打了折。',
    riskNearEn:
        'The ticket works, but extra verification and cost blunt the excitement.',
    restZh: '觉得私信太玄乎果断婉拒，留在宿舍听现场录音',
    restEn: 'Decline the sketchy DM and listen to live recordings in the dorm',
    restStats: {'energy': 2},
    restResultZh: '你避开了可疑交易，关灯后把喜欢的现场录音听了个遍。',
    restResultEn:
        'You avoid the suspicious deal and spend the night with favorite live recordings.',
  ),
  'peer_tutoring': _EventChoicePack(
    safeZh: '挑最薄弱的一科讲透',
    safeEn: 'Teach the weakest subject thoroughly',
    safeStats: {'academic': 1},
    safeMoney: 80,
    safeResultZh: '一小时只攻一科，学生真正弄懂了最卡的题型。',
    safeResultEn:
        'Focusing on one subject lets the student master the hardest problem type.',
    riskZh: '谈成长期分科加时提价',
    riskEn: 'Negotiate a longer-term, subject-based premium plan',
    riskStats: {'social': 2},
    riskMoney: 160,
    riskResultZh: '家长认可分科方案，后续课时和新价格一起定了下来。',
    riskResultEn:
        'The parent accepts the subject plan, future hours, and higher rate.',
    riskNearZh: '长期课约下了，但第一周得先按原价多上一小时。',
    riskNearEn:
        'The long-term plan is booked, but the first week adds an hour at the old rate.',
    restZh: '给重点提纲准点结束',
    restEn: 'Give a focused outline and finish on time',
    restStats: {'energy': 1},
    restMoney: 60,
    restResultZh: '三科重点都写进提纲，你按约定时间结束了辅导。',
    restResultEn:
        'The outline covers all three subjects and the lesson ends on schedule.',
  ),
  'event_photography': _EventChoicePack(
    safeZh: '先重排机位兼顾横竖两套素材',
    safeEn:
        'Replan the camera positions for both horizontal and vertical coverage',
    safeStats: {'tech': 1},
    safeMoney: 60,
    safeResultZh: '主流程没有漏拍，新增竖屏素材也按清单交齐。',
    safeResultEn:
        'The main event stays covered and the added vertical list is delivered.',
    riskZh: '用复古 CCD 抢拍一组竖屏商业氛围片',
    riskEn: 'Use the retro CCD for a vertical commercial mood set',
    riskStats: {'tech': 3, 'social': 2},
    riskMoney: 120,
    riskResultZh: '竖屏成片风格突出，主办方当场追加了后续合作。',
    riskResultEn:
        'The vertical set stands out and the organizer books another job.',
    riskNearZh: '氛围片能交付，但临时转码占掉了原定收工时间。',
    riskNearEn: 'The mood set works, though emergency transcoding delays wrap.',
    restZh: '只按原合同拍主流程并减价交付',
    restEn: 'Cover the original contract only and deliver at a reduced fee',
    restStats: {'energy': 1},
    restMoney: 40,
    restResultZh: '你守住原交付边界，主办方也接受少量竖屏缺口。',
    restResultEn:
        'You preserve the original scope and the organizer accepts limited vertical coverage.',
  ),
  'club_trailer_edit': _EventChoicePack(
    safeZh: '锁定脚本只改影响发布的三处',
    safeEn: 'Lock the script and fix only three release blockers',
    safeStats: {'tech': 1, 'social': 1},
    safeMoney: 30,
    safeResultZh: '预告片准时导出，关键意见也全部落进成片。',
    safeResultEn:
        'The trailer exports on time with every release-critical note addressed.',
    riskZh: '用稳定器素材重剪一版节奏高潮',
    riskEn: 'Recut the climax with the gimbal footage',
    riskStats: {'tech': 3, 'social': 2},
    riskMoney: 60,
    riskResultZh: '新版节奏一下立住，社团把它定成正式发布版。',
    riskResultEn: 'The new rhythm lands and becomes the official release cut.',
    riskNearZh: '高潮救回来了，但字幕只能沿用旧版样式。',
    riskNearEn: 'The climax works, though subtitles must keep the old style.',
    restZh: '交付可发布版本拒绝第六轮修改',
    restEn: 'Deliver a publishable cut and decline a sixth round',
    restStats: {'energy': 1},
    restMoney: 20,
    restResultZh: '文件按时发出，你也把额外修改留到另行报价。',
    restResultEn:
        'The file ships on time and further revisions require a new quote.',
  ),
  'hrc_reimbursement': _EventChoicePack(
    safeZh: '按金额排序逐张补齐签字',
    safeEn: 'Sort by amount and recover each missing signature',
    safeStats: {'academic': 1},
    safeMoney: 30,
    safeResultZh: '两张缺签发票及时补齐，整叠一次通过。',
    safeResultEn:
        'Both missing signatures arrive and the stack passes in one submission.',
    riskZh: '谈清加急整理费并直接找经办人补签',
    riskEn: 'Set an urgent-service fee and contact the approvers directly',
    riskStats: {'social': 2},
    riskMoney: 60,
    riskResultZh: '经办人及时补签，加急费和工作边界也写进记录。',
    riskResultEn:
        'Approvers sign in time and the urgent fee is documented clearly.',
    riskNearZh: '窗口前赶上提交，但一张票据被要求下周补说明。',
    riskNearEn:
        'Submission makes the window, with one receipt needing a note next week.',
    restZh: '只交材料齐全的部分',
    restEn: 'Submit only the complete claims',
    restStats: {'energy': 1},
    restMoney: 20,
    restResultZh: '合格材料没有被拖住，缺签部分单独退回补办。',
    restResultEn:
        'Complete claims move forward while the unsigned ones return separately.',
  ),
  'used_textbook_resale': _EventChoicePack(
    safeZh: '备好讲义完成二十分钟试讲',
    safeEn: 'Prepare a handout and complete the twenty-minute trial',
    safeStats: {'academic': 1},
    safeMoney: 100,
    safeResultZh: '讲义和节奏都很清楚，家长按约支付试讲费用。',
    safeResultEn:
        'The handout and pacing are clear, and the parent pays the trial fee.',
    riskZh: '展示高分学习法谈成高价定制冲刺课',
    riskEn: 'Pitch a high-scoring study method for a premium intensive plan',
    riskStats: {'academic': 2},
    riskMoney: 180,
    riskResultZh: '学习法展示击中需求，高价定制冲刺课当场敲定。',
    riskResultEn:
        'The study-method demo fits the need and closes a premium intensive plan.',
    riskNearZh: '家长接受定制方案，但要求先按普通价试上一周。',
    riskNearEn:
        'The custom plan is accepted, but the first week stays at the standard rate.',
    restZh: '只接单次考前答疑',
    restEn: 'Take a one-off pre-exam Q&A session',
    restStats: {'energy': 1},
    restMoney: 60,
    restResultZh: '你把范围限定为一次答疑，收入和时间都可控。',
    restResultEn: 'A one-off Q&A keeps both income and time predictable.',
  ),
  'esports_boosting': _EventChoicePack(
    safeZh: '只接同段位陪练不碰账号代打',
    safeEn: 'Offer same-rank coaching without account access',
    safeStats: {'social': 1},
    safeMoney: 40,
    safeResultZh: '你按小时陪练，账号和规则边界都清清楚楚。',
    safeResultEn: 'Hourly coaching keeps both account access and rules clear.',
    riskZh: '把可疑邀约做成公开陪玩直播',
    riskEn: 'Turn the suspicious offer into a public coaching stream',
    riskStats: {'social': 4, 'tech': 1},
    riskMoney: 80,
    riskResultZh: '公开直播化解了账号风险，还吸引来一批正常订单。',
    riskResultEn:
        'Public streaming removes the account risk and attracts legitimate bookings.',
    riskNearZh: '直播完成了，但可疑客户临时取消了高价部分。',
    riskNearEn:
        'The stream finishes, but the suspicious client cancels the premium portion.',
    restZh: '保存证据并拒绝这单',
    restEn: 'Save the messages and reject the job',
    restStats: {'energy': 1},
    restResultZh: '高价没有换走账号安全，你也及时结束了对话。',
    restResultEn:
        'The high offer does not buy your account security, and the conversation ends.',
  ),
  'food_vlog_ad': _EventChoicePack(
    safeZh: '把真实体验改写成克制推荐',
    safeEn: 'Turn the honest notes into a measured recommendation',
    safeStats: {'social': 1},
    safeMoney: 40,
    safeResultZh: '成片保留真实优缺点，店家也接受了不过度吹捧的版本。',
    safeResultEn:
        'The cut keeps honest pros and cons, and the sponsor accepts it.',
    riskZh: '用稳定器拍一镜到底现场验证',
    riskEn: 'Use the gimbal for a one-take on-site review',
    riskStats: {'tech': 2, 'social': 3},
    riskMoney: 80,
    riskResultZh: '一镜到底真实又有节奏，店家按完整报价结算。',
    riskResultEn: 'The honest one-take has energy and earns the full fee.',
    riskNearZh: '画面能用，但为了避开夸张台词多补拍了一轮。',
    riskNearEn:
        'The footage works, but avoiding exaggerated lines requires another take.',
    restZh: '退掉广告只发布自费探店笔记',
    restEn: 'Drop the sponsorship and post an independent review',
    restStats: {'energy': 1},
    restMoney: 20,
    restResultZh: '你保住表达边界，只收回了基础拍摄成本。',
    restResultEn:
        'You preserve editorial control and recover only basic production costs.',
  ),
  'miniprogram_rush': _EventChoicePack(
    safeZh: '先把三行需求拆成最小交付清单',
    safeEn: 'Turn the three-line brief into a minimum delivery list',
    safeStats: {'tech': 2},
    safeMoney: 50,
    safeResultZh: '客户确认了最小范围，基础版本按时上线。',
    safeResultEn:
        'The client confirms minimum scope and the basic build launches on time.',
    riskZh: '用代码助手冲刺完整交互版本',
    riskEn: 'Use the coding assistant to sprint for the full interactive build',
    riskStats: {'tech': 4, 'energy': -3},
    riskMoney: 100,
    riskResultZh: '完整版本通过验收，加急费也按约结清。',
    riskResultEn: 'The full build passes acceptance and the rush fee is paid.',
    riskNearZh: '核心功能上线了，两个非关键动画推迟到维护期。',
    riskNearEn:
        'Core features launch, while two minor animations move to maintenance.',
    restZh: '拒绝明早上线只卖需求梳理',
    restEn: 'Decline the overnight launch and sell a scoped specification',
    restStats: {'energy': 1, 'academic': 1},
    restMoney: 30,
    restResultZh: '你交付了可执行文档，没有接下不可能的工期。',
    restResultEn:
        'You deliver an actionable specification without accepting an impossible deadline.',
  ),
  'dayuwan_radio': _EventChoicePack(
    safeZh: '先让对方复述白天那句话的上下文',
    safeEn: 'Ask the caller to explain the daytime sentence in context',
    safeStats: {'social': 2, 'academic': 1},
    safeResultZh: '线索指向一次公开活动，诡异感稍微有了来源。',
    safeResultEn:
        'The clue points to a public event and gives the strange moment a source.',
    riskZh: '顺着电台延迟追问匿名听众身份',
    riskEn: 'Follow the broadcast delay and press for the caller’s identity',
    riskStats: {'social': 4, 'energy': -2},
    riskResultZh: '对方留下一个可核对的地点，世界线的缝隙更清楚了。',
    riskResultEn:
        'The caller leaves a verifiable place and sharpens the worldline anomaly.',
    riskNearZh: '地点听清了，连麦却在说出名字前突然中断。',
    riskNearEn:
        'The location comes through, but the call drops before the name.',
    restZh: '关掉连麦保存录音明早再听',
    restEn: 'End the call and save the recording for morning',
    restStats: {'energy': 2},
    restResultZh: '你没有在凌晨继续追陌生人，录音证据仍完整留下。',
    restResultEn:
        'You stop chasing a stranger at 3 a.m. while preserving the recording.',
  ),
  'teammate_missing': _EventChoicePack(
    safeZh: '先接管主讲并整理现有材料',
    safeEn: 'Take over the main section and organize existing material',
    safeStats: {'academic': 2, 'social': 1, 'energy': -1},
    safeMoney: -70,
    safeResultZh: '答辩骨架先站住，队友回来后也能直接接入。',
    safeResultEn:
        'The defense gains a stable structure that the teammate can rejoin.',
    riskZh: '沿最后在线记录追查并重排全组分工',
    riskEn: 'Trace the last online record and redistribute the entire defense',
    riskStats: {'academic': 4, 'social': 2, 'energy': -2},
    riskResultZh: '你联系上临时失联的队友，全组也完成了备用分工。',
    riskResultEn:
        'You reach the teammate and the group completes a robust backup plan.',
    riskNearZh: '备用分工赶出来了，队友只来得及补回一部分内容。',
    riskNearEn:
        'The backup plan works, though the teammate restores only part of the section.',
    restZh: '通知导师并按缺席方案提交',
    restEn: 'Notify the instructor and submit the absence plan',
    restStats: {'energy': 1, 'academic': 1},
    restMoney: -30,
    restResultZh: '风险及时上报，剩余成员不再无休止等待。',
    restResultEn:
        'The risk is reported and the remaining team stops waiting indefinitely.',
  ),
  'local_model_todo': _EventChoicePack(
    safeZh: '对照日志查出待办的生成时间',
    safeEn: 'Trace the task through the local model logs',
    safeStats: {'tech': 2, 'academic': 1},
    safeResultZh: '待办来自一次旧提示词残留，不是凭空出现。',
    safeResultEn:
        'The task traces to an old prompt residue rather than appearing from nowhere.',
    riskZh: '隔离环境复现模型自主改写过程',
    riskEn: 'Reproduce the autonomous rewrite in a sandbox',
    riskStats: {'tech': 4, 'energy': -1},
    riskResultZh: '复现抓到了触发条件，也留下更深一层的异常线索。',
    riskResultEn:
        'The sandbox catches the trigger and reveals a deeper anomaly.',
    riskNearZh: '改写现象复现了，但关键触发只出现了一次。',
    riskNearEn:
        'The rewrite repeats, though the decisive trigger appears only once.',
    restZh: '删除陌生待办并关闭自动写入',
    restEn: 'Delete the unknown task and disable automatic writing',
    restStats: {'energy': 2},
    restResultZh: '清单恢复由你控制，异常日志则单独保留。',
    restResultEn:
        'You regain control of the list while preserving the anomaly log.',
  ),
};

final campusExtraEvents = List<CampusExtraEvent>.unmodifiable(
  _extraEventSpecs.map(_buildEvent),
);

final campusExtraEventsById = Map<String, CampusExtraEvent>.unmodifiable({
  for (final event in campusExtraEvents) event.id: event,
});

CampusExtraEvent campusExtraEventFor(CampusRun run, {int? week}) =>
    campusExtraEventsForWeek(run, week: week).first;

List<CampusExtraEvent> campusMajorProjectsForDirection(
    CampusRun run, String actionId) {
  String direction(String id) => id == 'meal' ? 'social' : id;
  return [
    for (final event in campusExtraEvents)
      if (event.majorIds.isNotEmpty &&
          direction(event.actionId) == direction(actionId) &&
          event.matchesMajor(run))
        event,
  ];
}

List<CampusExtraEvent> campusExtraEventsForWeek(
  CampusRun run, {
  int? week,
  Random? rng,
  bool commit = true,
}) {
  final currentWeek = week ?? run.totalWeekPlayed;
  if (commit &&
      run.scheduledRandomEventWeek == currentWeek &&
      run.scheduledRandomEventIds.isNotEmpty) {
    final restored = [
      for (final id in run.scheduledRandomEventIds)
        if (campusExtraEventsById[id] case final event?)
          if (event.matchesMajor(run)) event,
    ];
    if (restored.isNotEmpty) return List.unmodifiable(restored);
  }

  final random = rng ?? Random(run.seed * 7919 + currentWeek * 104729);
  final secondPity = run.randomEventPity['secondEvent'] ?? 0;
  final secondChance = min(1.0, .24 + secondPity * .16);
  final eventCount = 1 + (random.nextDouble() < secondChance ? 1 : 0);
  final selected = <CampusExtraEvent>[];
  final localRecent = [...run.recentRandomEventIds];
  final pity = Map<String, int>.of(run.randomEventPity);

  for (var draw = 0; draw < eventCount; draw++) {
    final pool = _drawPool(run, pity, random);
    final candidates = _cooldownCandidates(run, pool, localRecent, selected);
    if (candidates.isEmpty) break;
    final event = _drawEvent(run, candidates, random);
    selected.add(event);
    localRecent
      ..remove(event.id)
      ..add(event.id);
    while (localRecent.length > 6) {
      localRecent.removeAt(0);
    }
    for (final candidatePool in CampusEventPool.values) {
      pity[candidatePool.name] = candidatePool == pool
          ? 0
          : min(6, (pity[candidatePool.name] ?? 0) + 1);
    }
  }

  if (commit) {
    run
      ..scheduledRandomEventWeek = currentWeek
      ..scheduledRandomEventIds = [for (final event in selected) event.id]
      ..recentRandomEventIds = localRecent
      ..randomEventPity = pity;
    run.randomEventPity['secondEvent'] = eventCount == 2 ? 0 : secondPity + 1;
    run.roguelikeCounters.update(
      'randomEventsScheduled',
      (value) => value + eventCount,
      ifAbsent: () => eventCount,
    );
  }
  return List.unmodifiable(selected);
}

CampusEventPool _drawPool(
  CampusRun run,
  Map<String, int> pity,
  Random random,
) {
  final longestMissed =
      CampusEventPool.values.map((pool) => pity[pool.name] ?? 0).reduce(max);
  if (longestMissed >= 4) {
    final guaranteed = CampusEventPool.values
        .where((pool) => (pity[pool.name] ?? 0) == longestMissed)
        .toList();
    return guaranteed[random.nextInt(guaranteed.length)];
  }
  final weights = <CampusEventPool, int>{
    CampusEventPool.opportunity:
        100 + (pity[CampusEventPool.opportunity.name] ?? 0) * 18,
    CampusEventPool.pressure: 62 +
        (pity[CampusEventPool.pressure.name] ?? 0) * 18 +
        (run.money >= 900 ? 90 : 0) +
        (run.energy >= 85 ? 30 : 0),
    CampusEventPool.turnaround: 34 +
        (pity[CampusEventPool.turnaround.name] ?? 0) * 18 +
        (run.energy <= 30 ? 170 : 0) +
        ((run.roguelikeCounters['lastRiskMissWeek'] ?? -2) >=
                run.totalWeekPlayed - 1
            ? 110
            : 0),
  };
  var roll =
      random.nextInt(weights.values.fold(0, (sum, value) => sum + value));
  for (final pool in CampusEventPool.values) {
    roll -= weights[pool]!;
    if (roll < 0) return pool;
  }
  return CampusEventPool.opportunity;
}

List<CampusExtraEvent> _cooldownCandidates(
  CampusRun run,
  CampusEventPool pool,
  List<String> recent,
  List<CampusExtraEvent> selected,
) {
  final selectedIds = selected.map((event) => event.id).toSet();
  var candidates = campusExtraEvents
      .where((event) =>
          event.matchesMajor(run) && event.pool == pool &&
          !recent.contains(event.id) &&
          !selectedIds.contains(event.id))
      .toList();
  if (candidates.isEmpty) {
    final lastTwo = recent.skip(max(0, recent.length - 2)).toSet();
    candidates = campusExtraEvents
        .where((event) =>
            event.matchesMajor(run) && event.pool == pool &&
            !lastTwo.contains(event.id) &&
            !selectedIds.contains(event.id))
        .toList();
  }
  if (candidates.isEmpty) {
    candidates = campusExtraEvents
        .where((event) => event.matchesMajor(run) && !selectedIds.contains(event.id))
        .toList();
  }
  return candidates;
}

CampusExtraEvent _drawEvent(
  CampusRun run,
  List<CampusExtraEvent> candidates,
  Random random,
) {
  final pipeline = ItemModifierPipeline.forRun(run);
  final weights = [
    for (final event in candidates)
      max(
        1,
        (100 *
                (event.majorIds.contains(run.majorId) ? 2.2 : 1) *
                  (event.majorIds.length > 1 &&
                          event.majorIds.contains(run.majorId)
                      ? pipeline.crossMajorEventWeightMultiplier
                      : 1) *
                (event.pool == CampusEventPool.opportunity
                    ? pipeline.opportunityWeightMultiplier(
                        _primaryStat(event.actionId),
                      )
                    : 1))
            .round(),
      ),
  ];
  var roll = random.nextInt(weights.fold(0, (sum, value) => sum + value));
  for (var index = 0; index < candidates.length; index++) {
    roll -= weights[index];
    if (roll < 0) return candidates[index];
  }
  return candidates.last;
}

CampusExtraEvent _buildEvent(_ExtraEventSpec spec) {
  final pool = _eventPool(spec);
  final choices = spec.id == 'study_room_socket'
      ? _libraryClosingChoices()
      : _legacyEventIds.contains(spec.id)
          ? _legacyChoices(spec, pool)
          : _bespokeChoices(spec);
  return CampusExtraEvent(
    id: spec.id,
    group: spec.group,
    titleZh: spec.titleZh,
    titleEn: spec.titleEn,
    lineZh: spec.lineZh,
    lineEn: spec.lineEn,
    actionId: spec.actionId,
    sceneSource: spec.sceneSource,
    pool: pool,
    majorIds: List.unmodifiable(spec.majorIds),
    dialogue: DialogueScene(
      sceneId: 'extra:${spec.id}',
      speakerNameZh: spec.id == 'study_room_socket' ? '图书馆保安' : '现场同学',
      speakerNameEn: spec.id == 'study_room_socket'
          ? 'Library security'
          : 'Student on site',
      expressionTag: 'extra_${spec.group}',
      linesZh: [spec.lineZh],
      linesEn: [spec.lineEn],
      choices: choices,
    ),
  );
}

const _legacyEventIds = {
  'anonymous_treehole',
  'two_crushes_table',
  'summer_research_rival',
  'encrypted_usb',
  'rain_bus_breakdown',
};

List<DialogueChoice> _legacyChoices(
  _ExtraEventSpec spec,
  CampusEventPool pool,
) {
  final focusDeltas = <String, int>{_primaryStat(spec.actionId): 2};
  if (pool == CampusEventPool.pressure) {
    focusDeltas.update('energy', (value) => value - 3, ifAbsent: () => -3);
  } else if (pool == CampusEventPool.turnaround) {
    focusDeltas.update('energy', (value) => value + 4, ifAbsent: () => 4);
  }
  return [
    DialogueChoice(
      choiceId: 'extra_focus:${spec.id}',
      labelZh: _focusLabelZh(spec.actionId),
      labelEn: _focusLabelEn(spec.actionId),
      statDeltas: focusDeltas,
      moneyDelta: pool == CampusEventPool.pressure ? -100 : 0,
      resultTextZh: '先把最火烧眉毛的那块摁下去了，长出一口气。',
      resultTextEn: 'You finish the most urgent step with a steady hand.',
    ),
    _legacyLinkedChoice(spec),
    DialogueChoice(
      choiceId: 'extra_pace:${spec.id}',
      labelZh: '先留出余地',
      labelEn: 'Leave some breathing room',
      statDeltas: const {'energy': 1},
      moneyDelta: pool == CampusEventPool.pressure ? -40 : 0,
      resultTextZh: '见好就收，至少没给自己挖新坑。',
      resultTextEn: 'You keep the situation from becoming a second problem.',
    ),
  ];
}

List<DialogueChoice> _bespokeChoices(_ExtraEventSpec spec) {
  final pack = _eventChoicePacks[spec.id];
  if (pack == null) {
    throw StateError('Missing bespoke choices for extra event ${spec.id}');
  }
  return [
    DialogueChoice(
      choiceId: 'extra_safe:${spec.id}',
      labelZh: pack.safeZh,
      labelEn: pack.safeEn,
      statDeltas: pack.safeStats,
      moneyDelta: pack.safeMoney,
      resultTextZh: pack.safeResultZh,
      resultTextEn: pack.safeResultEn,
    ),
    _bespokeRiskChoice(spec, pack),
    DialogueChoice(
      choiceId: 'extra_rest:${spec.id}',
      labelZh: pack.restZh,
      labelEn: pack.restEn,
      statDeltas: pack.restStats,
      moneyDelta: pack.restMoney,
      resultTextZh: pack.restResultZh,
      resultTextEn: pack.restResultEn,
    ),
  ];
}

DialogueChoice _bespokeRiskChoice(
  _ExtraEventSpec spec,
  _EventChoicePack pack,
) {
  final parts = spec.link.split(':');
  final linkType = parts.first;
  final linkId = parts.length > 1 ? parts[1] : null;
  return DialogueChoice(
    choiceId:
        linkType == 'if' ? 'if_stage1_hook:$linkId' : 'extra_risk:${spec.id}',
    labelZh: pack.riskZh,
    labelEn: pack.riskEn,
    requiredItemId: linkType == 'item' ? linkId : null,
    requiredContactId: linkType == 'contact' ? linkId : null,
    statDeltas: pack.riskStats,
    moneyDelta: pack.riskMoney,
    contactDelta: linkType == 'contact' ? pack.riskContactDelta : 0,
    advanceIfRouteId: linkType == 'if' ? linkId : null,
    isIfHook: linkType == 'if',
    riskStat: linkType == 'money' ? 'money' : _primaryStat(spec.actionId),
    riskBaseChance: pack.riskChance,
    riskIfRouteId: switch (linkType) {
      'if' => linkId,
      'contact' => 'lust',
      'money' => 'greed',
      _ => null,
    },
    resultTextZh: pack.riskResultZh,
    resultTextEn: pack.riskResultEn,
    riskNearTextZh: pack.riskNearZh,
    riskNearTextEn: pack.riskNearEn,
    riskMissTextZh: '这次没成，但后劲很大。',
    riskMissTextEn: 'Didn\'t work out this time—and it lingers.',
  );
}

List<DialogueChoice> _libraryClosingChoices() => [
      DialogueChoice(
        choiceId: 'extra_risk:study_room_socket',
        labelZh: '装作镇定把这一段写完',
        labelEn: 'Pretend to stay calm and finish the paragraph',
        statDeltas: const {'academic': 4, 'energy': -3},
        riskStat: 'academic',
        riskBaseChance: .36,
        riskIfRouteId: 'wrath',
        resultTextZh: '你顶着身后的目光写完最后一句，合上电脑立刻离开。',
        resultTextEn:
            'You finish the last sentence under that stare, close the laptop, and leave at once.',
        riskNearTextZh: '手一抖差点删掉整段，好在撤销键及时救了回来。',
        riskNearTextEn:
            'A shaking hand nearly deletes the paragraph, but Undo saves it in time.',
        riskMissTextZh: '这次没成，但后劲很大。',
        riskMissTextEn: 'Didn\'t work out this time—and it lingers.',
      ),
      DialogueChoice(
        choiceId: 'extra_leave:study_room_socket',
        labelZh: '马上保存并离开图书馆',
        labelEn: 'Save now and leave the library',
        statDeltas: const {'energy': 2},
        resultTextZh: '你认真道歉，收好电脑后跟着保安走到出口。',
        resultTextEn:
            'You apologize, pack the laptop, and follow security to the exit.',
      ),
      DialogueChoice(
        choiceId: 'extra_morning:study_room_socket',
        labelZh: '记下断点明早再继续',
        labelEn: 'Mark the stopping point and continue tomorrow',
        statDeltas: const {'academic': 1, 'energy': 1},
        resultTextZh: '你留好批注，明早可以从同一行直接接着写。',
        resultTextEn:
            'You leave a clear note so tomorrow can begin from the same line.',
      ),
    ];

CampusEventPool _eventPool(_ExtraEventSpec spec) {
  const turnaroundIds = {
    'takeout_mystery',
    'lawson_professor',
    'library_tea_room',
    'cat_on_keyboard',
    'encrypted_usb',
    'rain_bus_breakdown',
    'dayuwan_radio',
    'local_model_todo',
    'fieldwork_dialect',
    'behavior_replication_check',
    'governance_implementation_map',
    'bio_faint_band',
    'econometrics_sign_flip',
    'fieldwork_consent_rewrite',
    'amcs_counterexample',
    'ds_missing_data_audit',
    'design_user_misclick',
    'humanities_footnote_trail',
    'track_night_run',
    'dayuwan_evening_ride',
  };
  const pressureIds = {
    'wifi_ddl',
    'concert_ticket_dm',
    'used_monitor_meetup',
    'ai_fake_library',
    'study_room_socket',
    'bio_culture_crash',
    'materials_sem_queue',
    'curation_labels',
    'film_construction_audio',
    'finance_margin_call',
    'anonymous_treehole',
    'two_crushes_table',
    'summer_research_rival',
    'teammate_missing',
    'miniprogram_rush',
    'ppe_argument_map',
    'governance_hearing_minutes',
    'materials_sample_crack',
    'amcs_solver_divergence',
    'ds_label_leakage',
    'api_quota_midnight',
    'mahjong_fourth_seat',
    'pool_lane_checkin',
  };
  if (turnaroundIds.contains(spec.id)) return CampusEventPool.turnaround;
  if (pressureIds.contains(spec.id)) return CampusEventPool.pressure;
  return CampusEventPool.opportunity;
}

DialogueChoice _legacyLinkedChoice(_ExtraEventSpec spec) {
  final parts = spec.link.split(':');
  return switch (parts.first) {
    'item' => DialogueChoice(
        choiceId: 'extra_item:${spec.id}',
        labelZh: '用上【${campusItemsById[parts[1]]!.nameZh}】',
        labelEn: 'Use ${campusItemsById[parts[1]]!.nameEn}',
        requiredItemId: parts[1],
        statDeltas: const {'tech': 2},
        riskStat: 'tech',
        riskBaseChance: .58,
        riskIfRouteId: 'advent',
        resultTextZh: '包里带的家伙派上大用场，省了至少一小时折腾。',
        resultTextEn: 'The item gives you a quicker way through the problem.',
        riskNearTextZh: '中途差点蓝屏吓出一身冷汗，好在最后一把稳住了。',
        riskNearTextEn:
            'The gear nearly lets you down, but the final step lands in time.',
        riskMissTextZh: '偏偏关键时刻掉链子，只能把报错截图留作纪念。',
        riskMissTextEn:
            'The gear refuses to cooperate today, so you carefully save the failed log.',
      ),
    'contact' => DialogueChoice(
        choiceId: 'extra_contact:${spec.id}',
        labelZh: '找熟人一起处理',
        labelEn: 'Ask a familiar contact to help',
        requiredContactId: parts[1],
        contactDelta: 4,
        statDeltas: const {'social': 1},
        riskStat: 'social',
        riskBaseChance: .56,
        riskIfRouteId: 'lust',
        resultTextZh: '配合得意外顺手，顺便约了下次一起吃饭。',
        resultTextEn:
            'Working together sincerely makes the relationship closer.',
        riskNearTextZh: '话说得有点满，好在对方还是愿意一起把事情收完。',
        riskNearTextEn:
            'You promise a little too much, but they still help finish the job.',
        riskMissTextZh: '话没接上茬，俩人尴尬笑完各自溜了。',
        riskMissTextEn:
            'The opening lands on the wrong wavelength, so you laugh and try another day.',
      ),
    'if' => DialogueChoice(
        choiceId: 'if_stage1_hook:${parts[1]}',
        labelZh: '顺着这个念头追下去',
        labelEn: 'Follow the thought a little further',
        advanceIfRouteId: parts[1],
        isIfHook: true,
        riskStat: _primaryStat(spec.actionId),
        riskBaseChance: .50,
        riskIfRouteId: parts[1],
        resultTextZh: '这个选择留下了一道还没解释的苗头。',
        resultTextEn:
            'The choice leaves behind a hint that is not yet explained.',
        riskNearTextZh: '苗头一闪而过，你付了点代价才勉强把它记下来。',
        riskNearTextEn:
            'The hint almost disappears, and it costs a little to hold on to it.',
        riskMissTextZh: '你追得太急，线索反而拐进了一个更奇怪的方向。',
        riskMissTextEn:
            'You chase too quickly and the clue turns somewhere even stranger.',
      ),
    'money' => DialogueChoice(
        choiceId: 'extra_money:${spec.id}',
        labelZh: '先把报酬和边界说清楚',
        labelEn: 'Set the pay and boundaries first',
        moneyDelta: 80,
        riskStat: 'money',
        riskBaseChance: .54,
        riskIfRouteId: 'greed',
        resultTextZh: '账算得明明白白，钱到账那一刻觉得没白累。',
        resultTextEn: 'Clear terms keep the job from turning into unpaid work.',
        riskNearTextZh: '对方最后答应了，只是临时成本也跟着多出一点。',
        riskNearTextEn:
            'They agree in the end, though a small last-minute cost appears too.',
        riskMissTextZh: '报价发出去直接已读不回，行吧，当涨见识了。',
        riskMissTextEn:
            'The quote is read without a reply, so you keep the silence as experience.',
      ),
    _ => throw StateError('Unknown extra-event link: ${spec.link}'),
  };
}

String _primaryStat(String actionId) => switch (actionId) {
      'class' => 'academic',
      'research' => 'tech',
      'club' || 'meal' => 'social',
      'work' => 'money',
      _ => 'energy',
    };

String _focusLabelZh(String actionId) => switch (actionId) {
      'class' => '先把逻辑理清',
      'research' => '先做小规模复现',
      'club' || 'meal' => '先和现场的人聊聊',
      'work' => '先算清时间与报酬',
      _ => '先让自己缓一缓',
    };

String _focusLabelEn(String actionId) => switch (actionId) {
      'class' => 'Clarify the logic first',
      'research' => 'Run a small reproduction first',
      'club' || 'meal' => 'Talk with the people on site',
      'work' => 'Check the time and pay first',
      _ => 'Pause and recover first',
    };
