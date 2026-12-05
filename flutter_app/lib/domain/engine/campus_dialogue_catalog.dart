import '../models/campus_dialogue.dart';

typedef CampusDialogueCopy = ({
  String category,
  String speakerZh,
  String speakerEn,
  String lineZh,
  String lineEn,
});

const campusDialogueTaskIdsByCategory = <String, List<String>>{
  'academic': [
    'gcc',
    'peer',
    'libraryCheckNotes',
    'swapNotes',
    'courseShowcase',
    'srsPoster',
    'algoRelay',
    'makeupReview',
    'lessonOffline',
    'majorMixer',
  ],
  'research': [
    'lab',
    'data',
    'baseline',
    'officeMap',
    'demoProjection',
    'hackSprint',
    'cloudHold',
    'posterBlank',
  ],
  'social': [
    'dateMeet',
    'peerMeal',
    'peerInvite',
    'outing',
    'baySunset',
    'shareTable',
    'gradPhoto',
    'cafe',
    'fair',
    'expo',
  ],
  'life': [
    'dormCoop',
    'studyRoomCoop',
    'noodlePickup',
    'tieredShorts',
    'rain',
    'travel',
    'shanghaiDay',
    'hangzhouDay',
    'wuhanVisit',
    'filmScoreRoom',
    'takeout',
    'ac',
  ],
};

const campusDialogueCopies = <String, CampusDialogueCopy>{
  'gcc': (
    category: 'academic',
    speakerZh: '共享文档里的队友',
    speakerEn: 'Teammate in the shared doc',
    lineZh: '共享文档空白了十分钟，光标们终于同时开始移动。',
    lineEn:
        'The shared document stayed blank for ten minutes. At last, every cursor starts moving.',
  ),
  'peer': (
    category: 'academic',
    speakerZh: '同桌',
    speakerEn: 'Classmate',
    lineZh: '他把草稿推过来，页边写着三个大大的“这里不懂”。',
    lineEn:
        'They slide over a draft with three enormous “I don’t get this” notes in the margin.',
  ),
  'libraryCheckNotes': (
    category: 'academic',
    speakerZh: '图书馆搭子',
    speakerEn: 'Library partner',
    lineZh: '闭馆音乐响了，彼此的笔记还差最后一页没有对完。',
    lineEn:
        'The closing music starts while one last page of notes still needs comparing.',
  ),
  'swapNotes': (
    category: 'academic',
    speakerZh: '隔壁座位的同学',
    speakerEn: 'Student in the next seat',
    lineZh: '两本笔记拼在一起，刚好补上了彼此走神的十分钟。',
    lineEn:
        'Put together, the two notebooks perfectly cover the ten minutes each of you zoned out.',
  ),
  'courseShowcase': (
    category: 'academic',
    speakerZh: '展示搭档',
    speakerEn: 'Showcase partner',
    lineZh: '翻页笔忽然没电，台下却正等着最关键的那张图。',
    lineEn:
        'The clicker dies just as the audience waits for the most important slide.',
  ),
  'srsPoster': (
    category: 'academic',
    speakerZh: '海报前的老师',
    speakerEn: 'Faculty at the poster',
    lineZh: '老师盯着误差条停了两秒，问的问题比海报标题还短。',
    lineEn:
        'The professor studies the error bars for two seconds, then asks a question shorter than the title.',
  ),
  'algoRelay': (
    category: 'academic',
    speakerZh: '接力赛队友',
    speakerEn: 'Relay teammate',
    lineZh: '最后一组样例又红了，倒计时只剩一杯冰美式的时间。',
    lineEn:
        'The final sample turns red again, with only one iced Americano’s worth of time left.',
  ),
  'makeupReview': (
    category: 'academic',
    speakerZh: '助教',
    speakerEn: 'Teaching assistant',
    lineZh: '补交入口还亮着，文件名里已经出现了 final_final_3。',
    lineEn:
        'The late-submission portal is still open, and the file is already named final_final_3.',
  ),
  'lessonOffline': (
    category: 'academic',
    speakerZh: '离线课程页面',
    speakerEn: 'Offline course page',
    lineZh: '校园网断在最关键的一句，缓存只留下老师半张嘴。',
    lineEn:
        'Campus Wi-Fi drops on the key sentence, leaving half the lecturer’s face in the cache.',
  ),
  'majorMixer': (
    category: 'academic',
    speakerZh: '旁专业的同学',
    speakerEn: 'Student from another major',
    lineZh: '聊到第三门课时，你们才发现彼此的 DDL 居然能拼成一周。',
    lineEn:
        'By the third course, you realize your deadlines fit together into one impossible week.',
  ),
  'lab': (
    category: 'research',
    speakerZh: '实验室搭档',
    speakerEn: 'Lab partner',
    lineZh: '训练日志停在 99%，风扇声比你们任何人都更有信心。',
    lineEn:
        'The training log freezes at 99%, while the fans sound more confident than anyone here.',
  ),
  'data': (
    category: 'research',
    speakerZh: '数据文件',
    speakerEn: 'The dataset',
    lineZh: '缺失值不是随机的，像有人故意从表格里挖走一块。',
    lineEn:
        'The missing values are not random. It feels as if someone deliberately cut a hole in the table.',
  ),
  'baseline': (
    category: 'research',
    speakerZh: '研究搭档',
    speakerEn: 'Research partner',
    lineZh: '基线只跑了十分钟，却比你折腾两晚的模型高了两分。',
    lineEn:
        'The ten-minute baseline beats the model you tuned for two nights by two points.',
  ),
  'officeMap': (
    category: 'research',
    speakerZh: '办公室门口',
    speakerEn: 'Outside the faculty office',
    lineZh: '你在门牌之间绕了两圈，准备好的问题也跟着重排了一遍。',
    lineEn:
        'After two laps among the office signs, your carefully prepared questions have reordered themselves.',
  ),
  'demoProjection': (
    category: 'research',
    speakerZh: '大屏上的光标',
    speakerEn: 'Cursor on the big screen',
    lineZh: '你没有碰鼠标，光标却自己圈出了最不该被看见的误差。',
    lineEn:
        'You never touch the mouse, yet the cursor circles the one error nobody should have seen.',
  ),
  'hackSprint': (
    category: 'research',
    speakerZh: '通宵队友',
    speakerEn: 'Hackathon teammate',
    lineZh: '凌晨三点，大家开始用表情包给每一次成功构建计数。',
    lineEn:
        'At three in the morning, the team starts counting successful builds with reaction memes.',
  ),
  'cloudHold': (
    category: 'research',
    speakerZh: '云端队列',
    speakerEn: 'Cloud queue',
    lineZh: 'GPU 队列又卡住了，账单却很准时地先跳了一格。',
    lineEn: 'The GPU queue stalls again, but the bill advances right on time.',
  ),
  'posterBlank': (
    category: 'research',
    speakerZh: '空白海报',
    speakerEn: 'Blank poster',
    lineZh: '标题框闪着输入光标，离打印店关门只剩四十分钟。',
    lineEn:
        'The title box keeps blinking with forty minutes left before the print shop closes.',
  ),
  'dateMeet': (
    category: 'social',
    speakerZh: '约好见面的人',
    speakerEn: 'The person you came to meet',
    lineZh: '对方比约定早到五分钟，手里还拿着你提过的那杯饮料。',
    lineEn:
        'They arrive five minutes early, holding the drink you once mentioned.',
  ),
  'peerMeal': (
    category: 'social',
    speakerZh: '饭搭子',
    speakerEn: 'Dinner buddy',
    lineZh: '小丸子刚端上来，对方先把最后一颗推到了你这边。',
    lineEn:
        'The takoyaki has barely arrived when they slide the last piece toward you.',
  ),
  'peerInvite': (
    category: 'social',
    speakerZh: '新消息',
    speakerEn: 'New message',
    lineZh: '“周六有空吗”停在聊天框里，后面跟着一只装作随意的猫。',
    lineEn:
        '“Free Saturday?” sits in the chat, followed by a cat sticker pretending to be casual.',
  ),
  'outing': (
    category: 'social',
    speakerZh: '同行的人',
    speakerEn: 'Your companion',
    lineZh: '回程车快到了，你们都故意把最后一个话题说得很慢。',
    lineEn:
        'The ride home is almost here, and both of you deliberately slow down the final topic.',
  ),
  'baySunset': (
    category: 'social',
    speakerZh: '大渔湾晚风',
    speakerEn: 'Dayu Bay evening breeze',
    lineZh: '晚风把头发吹乱，刚才没说出口的话反而变得更清楚。',
    lineEn:
        'The wind tangles your hair and somehow makes the unsaid words clearer.',
  ),
  'shareTable': (
    category: 'social',
    speakerZh: '拼桌的同学',
    speakerEn: 'Student sharing the table',
    lineZh: '你们为最后一个插座让了三次，最后干脆把线都接在一起。',
    lineEn:
        'After yielding the last outlet three times, you simply connect every cable together.',
  ),
  'gradPhoto': (
    category: 'social',
    speakerZh: '镜头后的人',
    speakerEn: 'Person behind the camera',
    lineZh: '快门落下前，有人忽然喊了你的名字，于是笑得不太标准。',
    lineEn:
        'Someone calls your name just before the shutter, so your smile comes out perfectly unposed.',
  ),
  'cafe': (
    category: 'social',
    speakerZh: '咖啡店窗边',
    speakerEn: 'Cafe window seat',
    lineZh: '冰美式的水珠爬到桌面，话题也从课程慢慢绕到了以后。',
    lineEn:
        'Condensation reaches the table as the conversation drifts from classes toward the future.',
  ),
  'fair': (
    category: 'social',
    speakerZh: '招聘会摊位前',
    speakerEn: 'At the career fair booth',
    lineZh: '简历刚递出去，校友先问你最近真正着迷的是什么。',
    lineEn:
        'You hand over your resume, and the alum first asks what has genuinely fascinated you lately.',
  ),
  'expo': (
    category: 'social',
    speakerZh: '社团摊位',
    speakerEn: 'Club booth',
    lineZh: '扫码进群只用一秒，留下来帮忙却让你认识了一整排人。',
    lineEn:
        'Joining the group takes one second; staying to help introduces you to an entire row of people.',
  ),
  'dormCoop': (
    category: 'life',
    speakerZh: '上铺室友',
    speakerEn: 'Roommate on the top bunk',
    lineZh: '宿舍熄灯后，耳机里那句“再来一把”显得格外有说服力。',
    lineEn:
        'After lights-out, “one more round” sounds unusually convincing through the headset.',
  ),
  'studyRoomCoop': (
    category: 'life',
    speakerZh: '自习室搭子',
    speakerEn: 'Study-room partner',
    lineZh: '你们说好各学各的，十分钟后却开始一起排查同一个报错。',
    lineEn:
        'You agree to study separately, then spend ten minutes debugging the same error together.',
  ),
  'noodlePickup': (
    category: 'life',
    speakerZh: '取餐柜',
    speakerEn: 'Pickup locker',
    lineZh: '凌晨的取餐码亮起，走廊尽头传来一段没有署名的电台声。',
    lineEn:
        'The late-night pickup code lights up as an unsigned radio program drifts down the corridor.',
  ),
  'tieredShorts': (
    category: 'life',
    speakerZh: '短视频下一条',
    speakerEn: 'The next short video',
    lineZh: '你只想看五分钟，抬头时窗外的天已经换了一种蓝。',
    lineEn:
        'You meant to watch for five minutes; when you look up, the sky has changed shades of blue.',
  ),
  'rain': (
    category: 'life',
    speakerZh: '雨夜广播',
    speakerEn: 'Rainy-night broadcast',
    lineZh: '雨点敲着伞面，耳机里的主播却准确说出了你经过的路口。',
    lineEn:
        'Rain taps the umbrella while the host names the exact intersection you are crossing.',
  ),
  'travel': (
    category: 'life',
    speakerZh: '检票口',
    speakerEn: 'Ticket gate',
    lineZh: '早鸟票刷过闸机，今天的日程第一次没有任何课程名字。',
    lineEn:
        'The early-bird ticket clears the gate; for once, today’s schedule contains no course names.',
  ),
  'shanghaiDay': (
    category: 'life',
    speakerZh: '上海街角',
    speakerEn: 'A Shanghai street corner',
    lineZh: '导航让你左转，朋友却指向一家只在闲鱼见过的外设店。',
    lineEn:
        'Navigation says left, but your friend points toward a gear shop you only knew from Xianyu.',
  ),
  'hangzhouDay': (
    category: 'life',
    speakerZh: '湖边长椅',
    speakerEn: 'Bench by the lake',
    lineZh: '手机只剩百分之八，你们决定先把这一段风景留给眼睛。',
    lineEn:
        'With eight percent battery left, you decide to save this view for your eyes instead.',
  ),
  'wuhanVisit': (
    category: 'life',
    speakerZh: '樱花大道',
    speakerEn: 'Cherry Blossom Avenue',
    lineZh: '风一吹，花瓣落进背包拉链，像一张不用买的返程票。',
    lineEn:
        'A petal slips into your backpack zipper like a return ticket nobody had to buy.',
  ),
  'filmScoreRoom': (
    category: 'life',
    speakerZh: '配乐教室',
    speakerEn: 'Film-scoring room',
    lineZh: '画面已经黑了，最后一个和弦却在教室里多停了几秒。',
    lineEn:
        'The screen has gone black, but the final chord lingers in the room for several extra seconds.',
  ),
  'takeout': (
    category: 'life',
    speakerZh: '外卖骑手',
    speakerEn: 'Delivery rider',
    lineZh: '省钱卡又省了六块，袋子里还多塞了一张手写小票。',
    lineEn:
        'The discount card saves six yuan, and the bag contains an extra handwritten receipt.',
  ),
  'ac': (
    category: 'life',
    speakerZh: '宿舍空调',
    speakerEn: 'Dorm air conditioner',
    lineZh: '遥控器显示二十六度，出风口却坚持活在另一个季节。',
    lineEn:
        'The remote says 26°C, while the vent insists on living in another season.',
  ),
};

DialogueScene? campusRegularDialogueScene(String actionId) {
  final copy = campusDialogueCopies[actionId];
  if (copy == null) return null;
  final (
    secondZh,
    secondEn,
    firstZh,
    firstEn,
    secondChoiceZh,
    secondChoiceEn,
    stat
  ) = switch (copy.category) {
    'academic' => (
        'DDL 还在往前走，但这一刻值得先做个选择。',
        'The deadline keeps moving closer, but this moment still deserves a choice.',
        '把关键思路写进笔记',
        'Write down the key idea',
        '拉上身边的人一起拆题',
        'Work through it together',
        'academic',
      ),
    'research' => (
        '日志、图表和直觉指向不同方向，你得决定先信谁。',
        'The logs, plots, and your intuition point in different directions. You must choose where to start.',
        '先做一个最小可复现实验',
        'Run the smallest reproducible test',
        '叫上搭档核对假设',
        'Check the assumption with a partner',
        'tech',
      ),
    'social' => (
        '人群还在流动，这段对话却像单独慢了半拍。',
        'The crowd keeps moving, but this conversation seems to slow down by half a beat.',
        '顺着对方的话认真聊下去',
        'Stay with what they are saying',
        '用一个轻松的玩笑接住',
        'Catch it with a gentle joke',
        'social',
      ),
    _ => (
        '课表之外的这一小段，忽然有了自己的节奏。',
        'This small moment outside the timetable suddenly finds a rhythm of its own.',
        '就按此刻的心情继续',
        'Follow the mood of the moment',
        '拍下来发给熟悉的人',
        'Capture it for someone close',
        'energy',
      ),
  };
  return DialogueScene(
    sceneId: 'regular:$actionId',
    speakerNameZh: copy.speakerZh,
    speakerNameEn: copy.speakerEn,
    expressionTag: copy.category,
    linesZh: [copy.lineZh, secondZh],
    linesEn: [copy.lineEn, secondEn],
    choices: [
      DialogueChoice(
        choiceId: 'regular_focus:$actionId',
        labelZh: firstZh,
        labelEn: firstEn,
        statDeltas: {stat: 1},
        resultTextZh: '你把这一刻变成了能带走的经验。',
        resultTextEn:
            'You turn the moment into something you can carry forward.',
      ),
      DialogueChoice(
        choiceId: 'regular_chat:$actionId',
        labelZh: secondChoiceZh,
        labelEn: secondChoiceEn,
        statDeltas: const {'social': 1},
        resultTextZh: '一句不敷衍的回应，让现场多留了一点余温。',
        resultTextEn:
            'A sincere reply leaves a little more warmth in the scene.',
      ),
    ],
  );
}
