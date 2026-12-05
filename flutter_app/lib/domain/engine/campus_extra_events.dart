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
    titleZh: '草坪羽毛球临时约球',
    titleEn: 'A last-minute lawn badminton match',
    lineZh: '球拍和场地都有人带，群里只差一个愿意马上出门的人。',
    lineEn:
        'Someone has rackets and a lawn spot; the group only needs one person who can leave now.',
    actionId: 'club',
    sceneSource: 'parkRun',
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
  // Side hustles and money: 8.
  (
    id: 'peer_tutoring',
    group: 'side_hustle',
    titleZh: '接学弟学妹答疑',
    titleEn: 'Tutoring younger students',
    lineZh: '对方抱来三门课的问题，预约时间却只有一小时。',
    lineEn:
        'They bring questions from three courses to a one-hour tutoring slot.',
    actionId: 'work',
    sceneSource: 'teachBack',
    majorIds: [],
    link: 'money'
  ),
  (
    id: 'event_photography',
    group: 'side_hustle',
    titleZh: '校园活动摄影跟拍',
    titleEn: 'Campus event photography',
    lineZh: '主持人已经上台，客户才说还想要一组竖屏素材。',
    lineEn:
        'The host is on stage when the client asks for vertical footage too.',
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
    titleZh: '二手教材转卖',
    titleEn: 'Reselling used textbooks',
    lineZh: '买家当场翻到一页彩色批注，开始重新议价。',
    lineEn:
        'The buyer finds a page of bright notes and starts bargaining again.',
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

final campusExtraEvents = List<CampusExtraEvent>.unmodifiable(
  _extraEventSpecs.map(_buildEvent),
);

final campusExtraEventsById = Map<String, CampusExtraEvent>.unmodifiable({
  for (final event in campusExtraEvents) event.id: event,
});

CampusExtraEvent campusExtraEventFor(CampusRun run, {int? week}) =>
    campusExtraEventsForWeek(run, week: week).first;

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
        if (campusExtraEventsById[id] case final event?) event,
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
    final candidates = _cooldownCandidates(pool, localRecent, selected);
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
  CampusEventPool pool,
  List<String> recent,
  List<CampusExtraEvent> selected,
) {
  final selectedIds = selected.map((event) => event.id).toSet();
  var candidates = campusExtraEvents
      .where((event) =>
          event.pool == pool &&
          !recent.contains(event.id) &&
          !selectedIds.contains(event.id))
      .toList();
  if (candidates.isEmpty) {
    final lastTwo = recent.skip(max(0, recent.length - 2)).toSet();
    candidates = campusExtraEvents
        .where((event) =>
            event.pool == pool &&
            !lastTwo.contains(event.id) &&
            !selectedIds.contains(event.id))
        .toList();
  }
  if (candidates.isEmpty) {
    candidates = campusExtraEvents
        .where((event) => !selectedIds.contains(event.id))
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
  final focusDeltas = <String, int>{_primaryStat(spec.actionId): 2};
  if (pool == CampusEventPool.pressure) {
    focusDeltas.update('energy', (value) => value - 3, ifAbsent: () => -3);
  } else if (pool == CampusEventPool.turnaround) {
    focusDeltas.update('energy', (value) => value + 4, ifAbsent: () => 4);
  }
  final choices = spec.id == 'study_room_socket'
      ? _libraryClosingChoices()
      : <DialogueChoice>[
          DialogueChoice(
            choiceId: 'extra_focus:${spec.id}',
            labelZh: _focusLabelZh(spec.actionId),
            labelEn: _focusLabelEn(spec.actionId),
            statDeltas: focusDeltas,
            moneyDelta: pool == CampusEventPool.pressure ? -100 : 0,
            resultTextZh: '你把最急的一步先稳稳做完了。',
            resultTextEn: 'You finish the most urgent step with a steady hand.',
          ),
          _linkedChoice(spec),
          DialogueChoice(
            choiceId: 'extra_pace:${spec.id}',
            labelZh: '先留出余地',
            labelEn: 'Leave some breathing room',
            statDeltas: const {'energy': 1},
            moneyDelta: pool == CampusEventPool.pressure ? -40 : 0,
            resultTextZh: '你没有把这件事继续拖成新的麻烦。',
            resultTextEn:
                'You keep the situation from becoming a second problem.',
          ),
        ];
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
        riskMissTextZh: '突然出声的提醒把你吓得一跳，没保存的几行也一起丢了。',
        riskMissTextEn:
            'The sudden reminder makes you jump, and several unsaved lines disappear too.',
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

DialogueChoice _linkedChoice(_ExtraEventSpec spec) {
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
        resultTextZh: '随身物品刚好给了你一个更快的解法。',
        resultTextEn: 'The item gives you a quicker way through the problem.',
        riskNearTextZh: '设备差点掉链子，好在最后一个步骤及时补上了。',
        riskNearTextEn:
            'The gear nearly lets you down, but the final step lands in time.',
        riskMissTextZh: '设备今天偏偏不配合，你只好先把失败日志认真存好。',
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
        resultTextZh: '这次没有敷衍的合作让彼此更熟了一点。',
        resultTextEn:
            'Working together sincerely makes the relationship closer.',
        riskNearTextZh: '话说得有点满，好在对方还是愿意一起把事情收完。',
        riskNearTextEn:
            'You promise a little too much, but they still help finish the job.',
        riskMissTextZh: '开场白完全没对上频道，你们笑着约好下次再聊。',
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
        resultTextZh: '你把交付和报酬写清楚，没有白忙这一趟。',
        resultTextEn: 'Clear terms keep the job from turning into unpaid work.',
        riskNearTextZh: '对方最后答应了，只是临时成本也跟着多出一点。',
        riskNearTextEn:
            'They agree in the end, though a small last-minute cost appears too.',
        riskMissTextZh: '报价刚发出去就被已读，你决定把这次沉默当作经验。',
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
