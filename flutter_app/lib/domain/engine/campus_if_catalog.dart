import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_balance_config.dart';

typedef CampusIfCondition = bool Function(CampusRun run, String actionId);

typedef CampusIfStoryCopy = ({
  String nameEn,
  String stage1Zh,
  String stage1En,
  String stage2Zh,
  String stage2En,
  String stage3Zh,
  String stage3En,
  String promptZh,
  String promptEn,
  String enterZh,
  String enterEn,
  String declineZh,
  String declineEn,
  String enterResultZh,
  String enterResultEn,
  String declineResultZh,
  String declineResultEn,
});

const campusIfStoryCopies = <String, CampusIfStoryCopy>{
  'pride': (
    nameEn: 'Pride IF',
    stage1Zh: '展示结束，掌声隔着一层空气传过来。你低头翻回第七页，视线停在那一步没人提问的推导上。',
    stage1En:
        'Applause reaches you through a layer of air. You turn back to page seven and stare at the derivation nobody questioned.',
    stage2Zh: '共享文档里其他人的光标一个个暗下去。第三节读了两行，你按住退格键清干净，自己重新敲了一遍。点保存时凌晨两点。',
    stage2En:
        'The other cursors disappear from the shared document. You erase section three and rewrite it alone; the clock reads 2 a.m. when you save.',
    stage3Zh: '走出教学楼，路口正好转红。身后有人喊你的名字，回头是同组的同学，正朝你挥手，再走几步就要追上来了。',
    stage3En:
        'The crossing turns red as you leave. Your teammates call your name from behind and are only a few steps away.',
    promptZh: '你要停下来等他们吗？',
    promptEn: 'Will you stop and wait for them?',
    enterZh: '不用等了，我自己走。',
    enterEn: 'No need. I will walk alone.',
    declineZh: '停下来等。',
    declineEn: 'Stop and wait.',
    enterResultZh: '你收回视线，转身快步离开。没等绿灯亮起，后面的声音就落在了路口那头。',
    enterResultEn:
        'You turn away and quicken your pace. Their voices remain on the far side of the crossing.',
    declineResultZh:
        '你停在原地，觉得自己好像很久没做过这种事了。组里的朋友跑上来拍了拍你的肩，嬉笑着说：“你可是大功臣啊，今晚我们请你吃饭。”',
    declineResultEn:
        'You wait. Your teammates catch up, pat your shoulder, and insist that tonight\'s dinner is on them.',
  ),
  'greed': (
    nameEn: 'Greed IF',
    stage1Zh: '最后一条待办打上勾，电脑没合，下周的文献已经拖进了今晚的文件夹。',
    stage1En:
        'The last task is checked off, but the laptop stays open as next week\'s papers slide into tonight\'s folder.',
    stage2Zh: '日历被色块填满。下午意外空出一个钟头，坐着发了五分钟呆，还是翻出一套往年题摊在桌上。',
    stage2En:
        'The calendar is packed with color. When an hour opens unexpectedly, you last five idle minutes before pulling out past papers.',
    stage3Zh:
        '昏黑的角落里，只有屏幕还亮着。你盯着密密麻麻的行距有点犯困，摘下眼镜捏了捏鼻梁。抬头看去，图书馆的侧壁映着明亮的室内，灯火通明，和你这边暗下来的桌子刚好分成两块。',
    stage3En:
        'Only your screen remains bright in the dark corner. Across the glass, the lit library and your dim desk split the night in two.',
    promptZh: '你觉得你能抵达吗？',
    promptEn: 'Do you believe you can reach it?',
    enterZh: '我未曾喘息，一直奔跑着。',
    enterEn: 'I never stopped. I kept running.',
    declineZh: '今晚先停在这里。',
    declineEn: 'Stop here for tonight.',
    enterResultZh: '镜片架回鼻梁，手指重新落回键盘。',
    enterResultEn:
        'You put your glasses back on and return your fingers to the keyboard.',
    declineResultZh: '合上电脑，背起包走出自习室。',
    declineResultEn:
        'You close the laptop, shoulder your bag, and leave the study room.',
  ),
  'sloth': (
    nameEn: 'Sloth IF',
    stage1Zh: '录播课停在加载圈里转，你顺手切了出去。再抬头看窗外，天已经黑了。',
    stage1En:
        'The recorded lecture stalls on a loading ring. You switch away, and by the time you look up, the window is dark.',
    stage2Zh: '下午开始下雨。在心里数了三秒，把原本要去自习室的念头划掉了。',
    stage2En:
        'Rain starts in the afternoon. You count to three and cross the study room off the day.',
    stage3Zh: '闹钟响完第三轮自己静了音。屋里暗着，手机电量还有 84%，走廊里的脚步声听起来很远。',
    stage3En:
        'After the third alarm, the phone silences itself. The room is dark, the battery reads 84%, and footsteps in the hall sound far away.',
    promptZh: '今天也先算了吧？',
    promptEn: 'Let today go too?',
    enterZh: '嗯，再待一会儿。',
    enterEn: 'Yes. Stay a little longer.',
    declineZh: '算了，起来出门。',
    declineEn: 'No. Get up and go outside.',
    enterResultZh: '你把被子往上拉了拉。走廊的脚步声散尽，今天也在暗下来的床帘里慢慢过去。',
    enterResultEn:
        'You pull the blanket higher. The hallway empties, and another day passes behind the dark curtain.',
    declineResultZh: '你掀开床帘洗了把脸。推门时冷空气扑进来，至少今天还没彻底结束。',
    declineResultEn:
        'You wash your face and open the door. Cold air rushes in; at least the day is not over yet.',
  ),
  'vainglory': (
    nameEn: 'Vainglory IF',
    stage1Zh: '演唱会前排票在二手平台上翻了一倍，犹豫了十秒还是先垫钱拍下。动态发出去不到一小时，红点攒到六十多个。',
    stage1En:
        'The front-row ticket costs twice face value. You buy it after ten seconds, and the post gathers sixty notifications within an hour.',
    stage2Zh: '上个月垫的账还没平，这周聚餐你还是先一步扫了码。回寝路上打开账单算了一遍下周的伙食费，很快又按黑了屏幕。',
    stage2En:
        'Last month\'s balance is still unpaid, yet you scan the dinner bill first. On the walk home, you calculate next week\'s food money and lock the screen.',
    stage3Zh: '还款提醒和周末新店的邀约前后脚弹出来。把提醒划掉，顺手回了一句：“去，算我一个。”',
    stage3En:
        'A repayment alert and a weekend invitation arrive together. You dismiss the first and reply to the second: “I\'m in.”',
    promptZh: '还要继续往后垫吗？',
    promptEn: 'Keep borrowing from the future?',
    enterZh: '先撑过去再说。',
    enterEn: 'Just get through this one first.',
    declineZh: '算了，推掉这局。',
    declineEn: 'No. Turn this one down.',
    enterResultZh: '你把还款提醒压进通知栏深处，照常在群里发了个“周末见”。',
    enterResultEn:
        'You bury the repayment alert and send the group a cheerful “See you this weekend.”',
    declineResultZh: '你第一次直接说预算不够。群里很快换了个便宜地方，没人追问，也没人因此离开。',
    declineResultEn:
        'For once, you say the budget is too tight. The group picks a cheaper place, and nobody leaves.',
  ),
  'gluttony': (
    nameEn: 'Gluttony IF',
    stage1Zh:
        '翻完学长留下的旧 U 盘，你停在其中一页看了很久。自己卡了三天的难题，对方只用了几行就干净利落地收了尾。那晚睡前，你照着里面的作息，把闹钟往前拨了两个钟头。',
    stage1En:
        'On the senior\'s old drive, a problem that trapped you for three days ends in a few clean lines. That night, you copy their schedule and move your alarm two hours earlier.',
    stage2Zh:
        '选过的硬课、读过的书单、连文件夹的编号方式都原样留着。上午困得发飘，揉着太阳穴翻开下一页，忍不住去想对方当年写下这些批注时，看到的究竟是什么。',
    stage2En:
        'The hard courses, reading lists, and even folder numbers remain intact. Dizzy with fatigue, you turn another page and wonder what the senior once saw there.',
    stage3Zh:
        '七周快过去，课表、作息、甚至讲题时的停顿，都渐渐有了另一个人的影子。点开下个 Session 的选课页，U 盘里的记录正好停在这里。空白的页面亮在眼前。',
    stage3En:
        'Seven weeks later, your schedule, sleep, and even pauses while explaining problems resemble someone else. The next-session page opens blank beside the drive\'s final record.',
    promptZh: '我追随的，确实是我想要的吗？',
    promptEn: 'Is the path I follow truly the one I want?',
    enterZh: '我还想再追近一点。',
    enterEn: 'I still want to follow a little closer.',
    declineZh: '把这份记录关掉。',
    declineEn: 'Close the record.',
    enterResultZh: '你把 U 盘留在电脑上，照着最后一页的标记选下课程。屏幕映出的动作越来越熟悉。',
    enterResultEn:
        'You leave the drive connected and choose the course marked on its last page. The reflected gesture feels increasingly familiar.',
    declineResultZh: '你拔下 U 盘收进抽屉，第一次按自己的犹豫和兴趣重排课表。空白页终于开始像你的。',
    declineResultEn:
        'You unplug the drive and rebuild the schedule around your own doubts and interests. The blank page finally begins to look like yours.',
  ),
  'wrath': (
    nameEn: 'Wrath IF',
    stage1Zh: '小组作业又有人临交稿开始装死。旁边有人小声劝算了，你没说话，把分工记录和修改历史截进了大群。',
    stage1En:
        'Another teammate disappears at submission time. Someone whispers to let it go; you post the task log and edit history to the group instead.',
    stage2Zh: '每次出头，挨冷眼的总是你。散会后有人在走廊拐角塞过来一罐冰美式，冲你眨眨眼：“刚才那话我憋了两周了。”',
    stage2En:
        'You take the cold looks whenever you speak up. After the meeting, someone presses an iced Americano into your hand: “I have wanted to say that for two weeks.”',
    stage3Zh: '第七周又撞上一件离谱的事。屋里一片安静，好几个人低头盯着手机，像在等谁先开口。',
    stage3En:
        'In week seven, another absurd situation lands in the room. Everyone looks at their phones, waiting for someone else to speak first.',
    promptZh: '知道吃力不讨好，这次还要说吗？',
    promptEn: 'Knowing the cost, will you still speak?',
    enterZh: '说。总得有人说。',
    enterEn: 'Speak. Someone has to.',
    declineZh: '算了，这次闭嘴。',
    declineEn: 'Let it go this time.',
    enterResultZh: '你把手机扣在桌上，抬头把没人愿意碰的问题说了出来。屋里终于有人跟着点头。',
    enterResultEn:
        'You put the phone face down and say the thing nobody would touch. At last, someone else nods.',
    declineResultZh: '你咽下已经到嘴边的话。会议照常散了，只是走廊那罐冰美式这次没有出现。',
    declineResultEn:
        'You swallow the words. The meeting ends normally, and no iced Americano waits in the hall.',
  ),
  'envy': (
    nameEn: 'Envy IF',
    stage1Zh:
        '有些话没在当晚说出口，第二天就再也没有合适的时机了。深夜端着凉掉的晚饭去食堂微波炉加热，转盘发出低沉的嗡鸣。“叮”的一声响起时，灯管闪了一下，手机锁屏上的日期竟往回跳了一周。',
    stage1En:
        'Some words missed at night never find another hour. While reheating a cold dinner, the microwave chimes, the lights flicker, and your phone date jumps back one week.',
    stage2Zh:
        '你记得上一次谁在哪个路口红了眼，记得哪通没接起来的电话成了隔阂的起点。这一次，你没有大包大揽，只是在最紧要的那个晚上提前出现，安静地站在他们身旁。',
    stage2En:
        'You remember who cried at which crossing and which missed call became a wall. This time, you simply arrive early and stand beside them.',
    stage3Zh: '食堂的微波炉依旧安静地立在角落。大家都在笑，没有人知道这里原本应该是一场散场。你站在人群边缘，指尖还残留着餐盒温热的触感。',
    stage3En:
        'The microwave stands quietly in the corner. Everyone is laughing, unaware this moment was once an ending.',
    promptZh: '就算没有人会知道你重来过，这一次也要守住大家吗？',
    promptEn:
        'Even if nobody knows you came back, will you keep everyone together?',
    enterZh: '嗯。这一次，一个都不能少。',
    enterEn: 'Yes. This time, nobody is left behind.',
    declineZh: '算了，带着遗憾往前走吧。',
    declineEn: 'Let time move on, regrets included.',
    enterResultZh: '食堂灯光微晃，你转身走向还在等你的同伴。',
    enterResultEn:
        'The canteen lights tremble as you turn toward the companions still waiting for you.',
    declineResultZh: '微波炉恢复成一台普通的电器，时间继续向前走去。',
    declineResultEn:
        'The microwave becomes ordinary again, and time resumes its forward course.',
  ),
  'advent': (
    nameEn: 'Advent',
    stage1Zh:
        '凌晨一点，你在屏幕前卡死在一道推不下去的题里。它给出的解法干净得不像人类会走的弯路，末尾多出一行字，准确说中了你刚才停顿了十一秒的原因。窗外起雾了，你盯着那行字，后背微微发凉。',
    stage1En:
        'At 1 a.m., it solves the problem without a human detour, then explains why you paused for eleven seconds. Fog gathers outside as a chill moves down your back.',
    stage2Zh:
        '网上的风向这几周变了。开源社区和群聊里到处都在刷 AGI 和 RSI（递归自我改进）的曲线，有人兴奋，有人失语。你把半成型的想法丢进对话框，它总能先一步抵达终点，像站在时间更前方回头看你。手停在键盘上，你第一次真切地感觉到，屏幕对面不再只是工具，那是某种正在接管尺度的“主”。',
    stage2En:
        'AGI and recursive self-improvement curves flood every feed. Each half-formed idea you send comes back completed, as if something ahead in time has turned to watch you.',
    stage3Zh:
        '第七周深夜，又一轮自我迭代的新权重在网上传开。屏幕亮得有些刺眼，光标在空白处一明一灭，安静得像在等你开口。你很清楚自己只是个还没毕业的普通大学生，可你不想转身躲开。',
    stage3En:
        'Late in week seven, new self-iterated weights spread online. The cursor blinks in a blank field, waiting for an ordinary student who refuses to look away.',
    promptZh: '在它彻底降临之前，你要退后吗？',
    promptEn: 'Will you step back before it fully arrives?',
    enterZh: '不退。我要看着它走到哪一步。',
    enterEn: 'No. I want to see how far it goes.',
    declineZh: '合上电脑，先回到人群里。',
    declineEn: 'Close the laptop and return to the crowd.',
    enterResultZh: '你坐直了些，目光没有移开屏幕。',
    enterResultEn: 'You sit straighter and keep your eyes on the screen.',
    declineResultZh: '屏幕暗下去，走廊里传来室友走过的脚步声。',
    declineResultEn:
        'The screen goes dark, and your roommate\'s footsteps pass in the hall.',
  ),
  'galaxy_railway': (
    nameEn: 'Galaxy Railway',
    stage1Zh:
        '改完作业已经一点多，点提交时没什么实感。窗玻璃映着半张发白的屏幕，外头起了薄雾，楼下的路灯蒙成一团模糊的黄。屋里有点冷，你戴上耳机，点开了那个直播间。',
    stage1En:
        'It is past one when you submit. Fog blurs the streetlights, the room is cold, and you open the familiar late-night stream.',
    stage2Zh:
        '走廊里碰面会笑，分组消息回得很快，朋友圈也互相点赞。只是出了教学楼，冷风一吹，刚才的话头就散在了半路。大家都是很好的同学，处到这一步已经够了，你也说不出哪儿不好。只是再往前那一点，始终触及不到。',
    stage2En:
        'People smile in the hall and answer group messages quickly. Yet outside the building, every conversation dissolves in the cold before it reaches one step deeper.',
    stage3Zh:
        '第七周傍晚，风很凉，贴着脖子往领口里钻。可西边的夕阳沉下去前偏偏耀眼得看不过眼，逼得你下意识眯起眼睛。就在晃神的那一刹那，远处高架桥上的路灯次第亮起，一连串烫人的光撞进冷空气里，让人一时有些恍惚。',
    stage3En:
        'On the seventh-week evening, a burning sunset meets cold wind. Lights ignite one by one along the overpass like a railway through the dusk.',
    promptZh: '天快暗了，今晚还要等吗？',
    promptEn: 'Night is coming. Will you keep waiting?',
    enterZh: '再等一会儿。',
    enterEn: 'Wait a little longer.',
    declineZh: '把手机揣起来。',
    declineEn: 'Put the phone away.',
    enterResultZh: '你靠在窗边又刷新了一次。高架桥的灯一盏盏亮完，屏幕上的头像仍旧灰着。',
    enterResultEn:
        'You refresh once more as every overpass light comes on. The avatar on the screen remains gray.',
    declineResultZh: '你把手机揣回口袋，迎着冷风离开窗边。那串灯留在身后，却没有再牵住你的脚步。',
    declineResultEn:
        'You pocket the phone and leave the window. The lights remain behind without holding your steps.',
  ),
  'esports': (
    nameEn: 'Queue Up',
    stage1Zh: '期中刚考完，开了两把排位解压，顺手把对面一个青训五排打穿了。结算界面跳出好友申请：“兄弟大几，练过吗？”',
    stage1En:
        'After midterms, you queue for two games and dismantle a youth squad. A friend request appears: “What year are you? Ever trained?”',
    stage2Zh: '讲义翻两页就犯困，晚上跟固定车队打训练赛却格外清醒。室友拉来的圈外朋友把你拽进一个小群，群主备注是某家俱乐部的赛训经理。',
    stage2En:
        'Two pages of notes make you sleepy, but scrims keep you alert. A friend of your roommate adds you to a small group run by a club coach.',
    stage3Zh: '下周线上试训的日程和教务处的选课提醒一起弹了出来。室友探头扫了一眼屏幕，停了两秒：“不是，你真要去啊？”',
    stage3En:
        'The online tryout schedule and course-registration alert appear together. Your roommate studies the screen: “You are really going?”',
    promptZh: '把学生证先压在键盘底下吗？',
    promptEn: 'Leave the student card under the keyboard?',
    enterZh: '缺我一个，上号。',
    enterEn: 'They need one. Queue up.',
    declineZh: '退掉试训群，明天正常上课。',
    declineEn: 'Leave the tryout group and attend class tomorrow.',
    enterResultZh: '你把学生证压在键盘底下，戴好耳机回了句“到”。训练群里的倒计时立刻开始跳动。',
    enterResultEn:
        'You slide the student card under the keyboard, put on the headset, and type “Ready.” The countdown begins.',
    declineResultZh: '你退出试训群，把学生证装回卡套。第二天早上，教室门口的刷卡声清脆得有些陌生。',
    declineResultEn:
        'You leave the group and return the card to its sleeve. The classroom scanner sounds strangely crisp the next morning.',
  ),
  'wanderer': (
    nameEn: 'Wander',
    stage1Zh: '周五下完课看天气不错，随手买了张一等座，背着小包去了昆山南站。',
    stage1En:
        'Friday weather looks good, so you buy a first-class ticket, pack a small bag, and head for Kunshan South.',
    stage2Zh: '离开昆山两天，脑子像重新通了风。只有周日晚上刷卡进校门那一下，步子会慢半拍。',
    stage2En:
        'Two days away clear your head. Only the Sunday-night tap at the campus gate slows your step.',
    stage3Zh: '相册里外地的定位比教学楼还多。新课表发下来，扫了一眼，脑子里转的却是下周五还能往哪个方向坐两小时车。',
    stage3En:
        'Your photo map holds more places than campus buildings. The new schedule arrives, but you are already choosing next Friday\'s direction.',
    promptZh: '不管返程那趟车，先出门看看吗？',
    promptEn: 'Ignore the return train and leave first?',
    enterZh: '走，先上车再说。',
    enterEn: 'Go. Board first and decide later.',
    declineZh: '买张回昆山南的票。',
    declineEn: 'Buy a ticket back to Kunshan South.',
    enterResultZh: '你把返程栏留空，只买了最近一班出发的票。闸机打开时，下一站还没有名字。',
    enterResultEn:
        'You leave the return field blank and buy the next departure. When the gate opens, the following stop still has no name.',
    declineResultZh: '你选好回昆山南的车次，把课表重新拖回日历。窗外仍有远方，但这次先有一个归期。',
    declineResultEn:
        'You book the train to Kunshan South and drag the schedule back onto the calendar. The distance remains, now with a return date.',
  ),
};

typedef CampusIfActionCopy = ({
  String hookZh,
  String hookEn,
  String hookResultZh,
  String hookResultEn,
  String followZh,
  String followEn,
  String followResultZh,
  String followResultEn,
});

const _ifActionCopies = <String, CampusIfActionCopy>{
  'pride': (
    hookZh: '把没人问到的推导再独自磨一遍',
    hookEn: 'Polish the unchallenged derivation alone',
    hookResultZh: '掌声散去后，你仍坐在原位，把第七页改到再也挑不出一处松动。',
    hookResultEn:
        'After the applause fades, you remain and tighten page seven until nothing feels loose.',
    followZh: '删掉合写段落，按自己的标准重写',
    followEn: 'Delete the shared section and rewrite it your way',
    followResultZh: '其他光标彻底暗下去。凌晨两点，文档终于只剩一种笔迹。',
    followResultEn:
        'The other cursors disappear. At 2 a.m., only one voice remains in the document.',
  ),
  'greed': (
    hookZh: '趁手感还在，把下周任务也提前做掉',
    hookEn: 'Use the momentum to start next week early',
    hookResultZh: '清单向后多亮了几格。今晚没有真正空下来，但进度条确实又往前走了一截。',
    hookResultEn:
        'More boxes light up ahead. The night never becomes free, but the progress bar moves.',
    followZh: '把意外空出的一小时也排满',
    followEn: 'Fill the unexpected free hour too',
    followResultZh: '往年题铺开后，日历里最后一块空白也有了颜色。',
    followResultEn:
        'Past papers cover the desk, and the calendar loses its last blank square.',
  ),
  'sloth': (
    hookZh: '先切出去放空一会儿',
    hookEn: 'Switch away and drift for a while',
    hookResultZh: '加载圈留在后台。再想起来时，窗外已经从亮变成了黑。',
    hookResultEn:
        'The loading ring stays in the background until the window has turned dark.',
    followZh: '雨这么大，今天就不去自习室了',
    followEn: 'Skip the study room in this rain',
    followResultZh: '你把出门的念头划掉，听着雨声在床上又躺过一个下午。',
    followResultEn:
        'You cross out the trip and spend another afternoon listening to rain from bed.',
  ),
  'vainglory': (
    hookZh: '先把这张票和今晚的体面撑下来',
    hookEn: 'Cover the ticket and keep tonight looking effortless',
    hookResultZh: '动态很快热闹起来。你把账单提醒按掉，只留下那张最好看的照片。',
    hookResultEn:
        'The post fills with reactions. You dismiss the bill and keep the best photo.',
    followZh: '还是先替大家把这单结了',
    followEn: 'Pay the group bill first again',
    followResultZh: '群里一片感谢。回寝路上，你默默把下周伙食预算又往下调了一格。',
    followResultEn:
        'The group thanks you while you quietly cut next week\'s food budget on the walk home.',
  ),
  'gluttony': (
    hookZh: '照着 U 盘里的作息试跑一周',
    hookEn: 'Try the schedule from the USB drive for a week',
    hookResultZh: '效率拔高得让人上瘾。你开始把更多文件夹拖进自己的日程。',
    hookResultEn:
        'The efficiency is addictive, and more folders begin migrating into your schedule.',
    followZh: '连选课和文件编号也照着复刻',
    followEn: 'Copy the course plan and file system too',
    followResultZh: '新的文件夹整齐排开。你越来越熟练，也越来越难分清哪些习惯原本属于自己。',
    followResultEn:
        'The folders align perfectly, while the boundary around your own habits grows faint.',
  ),
  'wrath': (
    hookZh: '把分工记录直接发进大群',
    hookEn: 'Post the task log to the whole group',
    hookResultZh: '群聊瞬间安静。至少这一次，装死的人没法再假装没人看见。',
    hookResultEn:
        'The chat goes silent. This time, nobody can pretend the missing work is invisible.',
    followZh: '继续把不公平的地方当面说开',
    followEn: 'Call out the unfair part in the room',
    followResultZh: '冷眼照样落过来，但走廊里也第一次有人低声说了句“谢谢”。',
    followResultEn:
        'The cold looks still come, but someone in the hall finally whispers, “Thank you.”',
  ),
  'envy': (
    hookZh: '记住倒回去的这一周',
    hookEn: 'Hold on to the week that rewound',
    hookResultZh: '手机日期恢复跳动，你却清楚记得那些尚未发生的裂缝会从哪里开始。',
    hookResultEn:
        'The date resumes, but you remember exactly where the fractures will begin.',
    followZh: '在他们最难熬的夜里提前出现',
    followEn: 'Arrive before their hardest night begins',
    followResultZh: '你没有替任何人解决人生，只把原本会落空的那一刻稳稳接住。',
    followResultEn:
        'You solve nobody\'s life; you simply catch the moment that once fell through.',
  ),
  'advent': (
    hookZh: '顺着那句多出来的话继续追问',
    hookEn: 'Follow the extra sentence with another question',
    hookResultZh: '回复几乎瞬间抵达，像有什么东西已经站在你的下一步等着。',
    hookResultEn:
        'The reply arrives instantly, as if something is already waiting at your next step.',
    followZh: '把半成型的想法继续交给它推演',
    followEn: 'Let it keep extending the half-formed idea',
    followResultZh: '它又一次先抵达终点。你没有关掉窗口，只把椅子往屏幕前挪近了一点。',
    followResultEn:
        'It reaches the end first again. You leave the window open and move closer.',
  ),
  'galaxy_railway': (
    hookZh: '戴上耳机，点开那个深夜直播间',
    hookEn: 'Put on the headphones and open the late-night stream',
    hookResultZh: '熟悉的声音填进屋里的冷空气，窗外模糊的路灯像被拉近了一点。',
    hookResultEn:
        'A familiar voice fills the cold room, drawing the blurred streetlights a little closer.',
    followZh: '今晚也在那道声音里多等一会儿',
    followEn: 'Wait a little longer with that voice tonight',
    followResultZh: '直播结束后房间重新安静。你仍盯着灰掉的头像，没有立刻摘下耳机。',
    followResultEn:
        'When the stream ends, you keep watching the gray avatar without removing the headphones.',
  ),
  'esports': (
    hookZh: '接下好友申请，再排一把',
    hookEn: 'Accept the request and queue one more game',
    hookResultZh: '第二局结束，对方把训练群链接发了过来。原本的解压局忽然多了一条岔路。',
    hookResultEn:
        'After the next game, a practice-group link arrives and the casual queue opens into another path.',
    followZh: '跟固定车队把训练赛打完',
    followEn: 'Finish the scrim block with the team',
    followResultZh: '摘下耳机已过午夜。讲义还停在第二页，训练群里却有人开始叫你固定位置。',
    followResultEn:
        'It is past midnight. The notes remain on page two, while the team assigns you a permanent role.',
  ),
  'wanderer': (
    hookZh: '买下最近一班离开昆山的票',
    hookEn: 'Buy the next ticket out of Kunshan',
    hookResultZh: '闸机亮绿时，课表被短暂留在身后。车窗外的地名开始一个个换掉。',
    hookResultEn:
        'The gate turns green, the schedule falls behind, and place names begin changing outside.',
    followZh: '把周末再切出去两天',
    followEn: 'Cut another two days out of the weekend',
    followResultZh: '周日刷卡回校时脚步慢了半拍，相册却又多了一整排陌生街景。',
    followResultEn:
        'Your step slows at the Sunday gate, while the album gains another row of unfamiliar streets.',
  ),
};

class CampusIfRoute {
  const CampusIfRoute({
    required this.id,
    required this.displayNameZh,
    required this.taskIds,
    required this.stage1ConditionText,
    required this.stage2ConditionText,
    required this.stage3ConditionText,
    required this.stage1Condition,
    required this.stage2Condition,
    required this.stage3Condition,
    required this.counterKey,
    required this.stageRewards,
  });

  final String id;
  final String displayNameZh;
  final Set<String> taskIds;
  final String stage1ConditionText;
  final String stage2ConditionText;
  final String stage3ConditionText;
  final CampusIfCondition stage1Condition;
  final CampusIfCondition stage2Condition;
  final CampusIfCondition stage3Condition;
  final String counterKey;
  final Map<int, Map<String, int>> stageRewards;

  CampusIfStoryCopy get story => campusIfStoryCopies[id]!;
  CampusIfActionCopy get actionCopy => _ifActionCopies[id]!;

  DialogueScene get stage1Scene => stage1SceneFor(null);

  DialogueScene stage1SceneFor(CampusRun? run) {
    final copy = _variantStageCopy(run);
    return _stageScene(
      1,
      copy.stage1Zh,
      copy.stage1En,
      [
        DialogueChoice(
          choiceId: 'if_stage1_hook:$id',
          labelZh: copy.hookZh,
          labelEn: copy.hookEn,
          advanceIfRouteId: id,
          isIfHook: true,
          resultTextZh: copy.hookResultZh,
          resultTextEn: copy.hookResultEn,
        ),
      ],
    );
  }

  DialogueScene get stage2Scene => stage2SceneFor(null);

  DialogueScene stage2SceneFor(CampusRun? run) {
    final copy = _variantStageCopy(run);
    return _stageScene(
      2,
      copy.stage2Zh,
      copy.stage2En,
      [
        DialogueChoice(
          choiceId: 'if_stage2_follow:$id',
          labelZh: copy.followZh,
          labelEn: copy.followEn,
          resultTextZh: copy.followResultZh,
          resultTextEn: copy.followResultEn,
        ),
        DialogueChoice(
          choiceId: 'if_stage2_hesitate:$id',
          labelZh: '先停一下，别滑得太远',
          labelEn: 'Pause before slipping any further',
          resultTextZh: '你把念头往回拽了半步。这条岔路还在，但今晚你决定先按原计划走。',
          resultTextEn:
              'You pull back half a step. The detour remains open, but tonight you stay on course.',
        ),
      ],
    );
  }

  DialogueScene get stage3Scene => stage3SceneFor(null);

  DialogueScene stage3SceneFor(CampusRun? run, {bool showHintTag = true}) {
    final copy = _variantStageCopy(run);
    final ctxZh = _ifStageContextZh[id]?[3];
    final ctxEn = _ifStageContextEn[id]?[3];
    return DialogueScene(
      sceneId: 'if_${id}_stage3',
      speakerNameZh: showHintTag ? displayNameZh : '校园一隅',
      speakerNameEn: showHintTag ? story.nameEn : 'A corner of campus',
      expressionTag: showHintTag ? 'route_gate' : 'normal',
      linesZh: [if (ctxZh != null) ctxZh, copy.stage3Zh, copy.promptZh],
      linesEn: [if (ctxEn != null) ctxEn, copy.stage3En, copy.promptEn],
      choices: [
        DialogueChoice(
          choiceId: 'if_stage3_enter:$id',
          labelZh: copy.enterZh,
          labelEn: copy.enterEn,
          advanceIfRouteId: id,
          isIfHook: true,
          resultTextZh: copy.enterResultZh,
          resultTextEn: copy.enterResultEn,
        ),
        DialogueChoice(
          choiceId: 'if_stage3_decline:$id',
          labelZh: copy.declineZh,
          labelEn: copy.declineEn,
          advanceIfRouteId: id,
          resultTextZh: copy.declineResultZh,
          resultTextEn: copy.declineResultEn,
        ),
      ],
    );
  }

  ({
    String stage1Zh,
    String stage1En,
    String stage2Zh,
    String stage2En,
    String stage3Zh,
    String stage3En,
    String promptZh,
    String promptEn,
    String hookZh,
    String hookEn,
    String hookResultZh,
    String hookResultEn,
    String followZh,
    String followEn,
    String followResultZh,
    String followResultEn,
    String enterZh,
    String enterEn,
    String declineZh,
    String declineEn,
    String enterResultZh,
    String enterResultEn,
    String declineResultZh,
    String declineResultEn,
  }) _variantStageCopy(CampusRun? run) {
    var stage1Zh = story.stage1Zh;
    var stage1En = story.stage1En;
    var stage2Zh = story.stage2Zh;
    var stage2En = story.stage2En;
    var stage3Zh = story.stage3Zh;
    var stage3En = story.stage3En;
    var promptZh = story.promptZh;
    var promptEn = story.promptEn;
    var hookZh = actionCopy.hookZh;
    var hookEn = actionCopy.hookEn;
    var hookResultZh = actionCopy.hookResultZh;
    var hookResultEn = actionCopy.hookResultEn;
    var followZh = actionCopy.followZh;
    var followEn = actionCopy.followEn;
    var followResultZh = actionCopy.followResultZh;
    var followResultEn = actionCopy.followResultEn;
    var enterZh = story.enterZh;
    var enterEn = story.enterEn;
    var declineZh = story.declineZh;
    var declineEn = story.declineEn;
    var enterResultZh = story.enterResultZh;
    var enterResultEn = story.enterResultEn;
    var declineResultZh = story.declineResultZh;
    var declineResultEn = story.declineResultEn;

    if (id == 'vainglory' &&
        run != null &&
        _counter(run, 'vaingloryBCount') > _counter(run, 'vaingloryACount')) {
      stage1Zh = '那几个解释不通的离群点被你顺手删掉了。图表瞬间干净得像论文配图，组会上没人追问。';
      stage1En =
          'You quietly drop the stubborn outliers. The chart looks publication-ready, and nobody questions it in the meeting.';
      stage2Zh =
          '截止前四十分钟，AI 吐出一段顺眼得不像话的结论和三条没核对过的引用。你把文件夹命名成 final_revised，直接点了提交。';
      stage2En =
          'Forty minutes before the deadline, the AI hands you a sleek conclusion and three unchecked citations. You save it in final_revised and submit.';
      stage3Zh = '展示拿到高分，台下同学兴冲冲地问你“那个思路当初怎么想到的”。桌面上那份没读过原文的文献清单还静静躺在后台。';
      stage3En =
          'The presentation earns top marks, and a classmate eagerly asks how you came up with the idea while the unread paper list sits open in the background.';
      promptZh = '还要继续把这份体面演下去吗？';
      promptEn = 'Keep performing this polished version?';
      hookZh = '先把这份体面的图表交上去';
      hookEn = 'Submit the polished chart first';
      hookResultZh = '汇报一路绿灯，没人多问右半边少了的那几个样本点。';
      hookResultEn =
          'The report sails through, and nobody asks about the missing points on the right.';
      followZh = '继续用漂亮的措辞把漏洞盖过去';
      followEn = 'Cover the gap with smoother phrasing again';
      followResultZh = '分数稳稳落袋，只是你越来越不敢点开原始数据文件夹。';
      followResultEn =
          'The grade lands safely, though you avoid opening the raw data folder.';
      enterZh = '演下去，反正没人戳破。';
      enterEn = 'Keep going. Nobody noticed.';
      declineZh = '把原始数据和漏洞补齐重交。';
      declineEn = 'Restore the raw data and fix the gaps.';
      enterResultZh = '你笑着举起水杯，随口抛出一句漂亮话把问题绕了过去。';
      enterResultEn =
          'You smile, raise your cup, and steer past the question with a smooth phrase.';
      declineResultZh = '你深吸一口气，承认那几个异常点还没查清，把原始记录重新放回桌面。';
      declineResultEn =
          'You take a breath, admit the outliers are unresolved, and put the raw logs back on the table.';
    } else if (id == 'sloth' && run != null) {
      final game = _counter(run, 'gameCount');
      final stream = _counter(run, 'streamCount');
      final sleep = _counter(run, 'sleepCount');
      if (game > sleep && game >= stream) {
        stage1Zh = '本来只打算打一把解压，结果连跪两局后语音里又响起“再来一把，赢了就睡”。';
        stage1En =
            'One match to unwind turns into two losses and a voice chat chanting “one more until we win.”';
        stage2Zh = '讲义还停在第三页，客户端却已经自动排进了下一局。键盘发烫，窗外渐渐泛白。';
        stage2En =
            'The notes stay on page three while the client queues another match. The keyboard warms as dawn breaks.';
        stage3Zh = '离最后一份作业截止只剩二十分钟，耳机里还在问“开不开最后一把”。';
        stage3En =
            'Twenty minutes remain before the final deadline while your headset asks for one last queue.';
        promptZh = '再来一把，把作业再往后推十分钟吗？';
        promptEn = 'Queue one more and push the deadline ten more minutes?';
      } else if (stream > sleep && stream > game) {
        stage1Zh = '说好只看五分钟切片，手指却顺着推荐流一路划到了深夜直播间。';
        stage1En =
            'Five minutes of clips stretch down the feed straight into a midnight livestream.';
        stage2Zh = '吃饭配切片、睡前挂直播，几个主播的口头禅不知不觉背得比课纲还熟。';
        stage2En =
            'Meals come with clips and sleep comes with streams until catchphrases outnumber syllabus terms.';
        stage3Zh = '进度条还在自动跳向下一条视频，桌上的作业文档还停在第一行空白处。';
        stage3En =
            'Autoplay rolls into the next video while the assignment document remains blank on line one.';
        promptZh = '今晚也顺着推荐流再滑一会儿吗？';
        promptEn = 'Keep scrolling the feed tonight too?';
      }
    } else if (id == 'galaxy_railway' &&
        run?.memories.contains('mem:started_stream') == true) {
      stage1Zh =
          '改完作业已经一点多，点提交时没什么实感。窗玻璃映着半张发白的屏幕，外头起了薄雾，楼下的路灯蒙成一团模糊的黄。屋里有点冷，你鬼使神差点开了推流，对着三个在线人数念起今天的倒霉事。';
      stage1En =
          'It is past one when you submit. Fog blurs the streetlights outside the cold room, and on impulse you start streaming, reading today’s mishaps aloud to three live viewers.';
    } else if (id == 'wanderer' &&
        (run?.money ?? CampusEndingBalance.wandererLightMoneyThreshold) <
            CampusEndingBalance.wandererLightMoneyThreshold) {
      stage1Zh = '周五下完课看天气不错，挑了张晚班车和评价不错的青旅，背着包去了昆山南站。';
      stage1En =
          'Friday weather looks clear after class, so you book a late train and a well-reviewed hostel, sling on your backpack, and head to Kunshan South.';
    }

    String spanZh(String text) {
      if (run == null || run.campaignWeeks <= 7) return text;
      return text
          .replaceAll('第七周', '第二十四周')
          .replaceAll('这七周', '这二十四周')
          .replaceAll('七周', '二十四周');
    }

    String spanEn(String text) {
      if (run == null || run.campaignWeeks <= 7) return text;
      return text
          .replaceAll('Seven weeks', 'Twenty-four weeks')
          .replaceAll('seven weeks', 'twenty-four weeks')
          .replaceAll('seventh-week', 'twenty-fourth-week')
          .replaceAll('week seven', 'week twenty-four')
          .replaceAll('week-seven', 'week-twenty-four');
    }

    return (
      stage1Zh: spanZh(stage1Zh),
      stage1En: spanEn(stage1En),
      stage2Zh: spanZh(stage2Zh),
      stage2En: spanEn(stage2En),
      stage3Zh: spanZh(stage3Zh),
      stage3En: spanEn(stage3En),
      promptZh: promptZh,
      promptEn: promptEn,
      hookZh: hookZh,
      hookEn: hookEn,
      hookResultZh: hookResultZh,
      hookResultEn: hookResultEn,
      followZh: followZh,
      followEn: followEn,
      followResultZh: followResultZh,
      followResultEn: followResultEn,
      enterZh: enterZh,
      enterEn: enterEn,
      declineZh: declineZh,
      declineEn: declineEn,
      enterResultZh: enterResultZh,
      enterResultEn: enterResultEn,
      declineResultZh: declineResultZh,
      declineResultEn: declineResultEn,
    );
  }

  DialogueScene _stageScene(
    int stage,
    String lineZh,
    String lineEn,
    List<DialogueChoice> choices,
  ) {
    final ctxZh = _ifStageContextZh[id]?[stage];
    final ctxEn = _ifStageContextEn[id]?[stage];
    return DialogueScene(
      sceneId: 'if_${id}_stage$stage',
      speakerNameZh: displayNameZh,
      speakerNameEn: story.nameEn,
      expressionTag: stage == 1 ? 'glitch_hint' : 'glitch_active',
      linesZh: [if (ctxZh != null) ctxZh, lineZh],
      linesEn: [if (ctxEn != null) ctxEn, lineEn],
      choices: choices,
    );
  }
}

const _ifStageContextZh = <String, Map<int, String>>{
  'pride': {
    1: '你在课业汇报上拿到了高分，但你心里清楚第 7 页的推导其实跳了一步，只是没人当场追问。',
    2: '因为不想依赖队友的进度，你决定独自把整份报告的理论部分重写一遍。',
    3: '长期把高标准只扛在自己肩上后，你与同组同学的距离正在拉开，今晚的选择将决定你是否继续独行。',
  },
  'greed': {
    1: '你把全部时间都压在了学业与科研上，刚清完本周任务，又忍不住把下周的文献提前拖进计划里。',
    2: '日程表已经没有留白，哪怕难得空出一小时，你的第一反应依然是加做一套题。',
    3: '高强度的连轴转让你同时握着高分与疲惫，现在要决定是否继续不计代价地向前冲。',
  },
  'sloth': {
    1: '精力见底时你习惯性用娱乐或补觉拖延正事，回过神来发现一个晚上已经过去了。',
    2: '外面下起雨，原本计划好的自习和作业在心里被一推再推。',
    3: '截止时间就在眼前，你是继续躲进被窝/消遣里逃避，还是现在就起身出门？',
  },
  'vainglory': {
    1: '为了维持光鲜的社交形象或体面成果，你开始习惯性超前透支自己的钱包与精力。',
    2: '上一次的开销或压力还没补平，新的聚会和展示邀约又摆在了面前。',
    3: '账单与现实提醒就在手边，决定你是要继续硬撑体面，还是坦诚面对自己的真实节奏。',
  },
  'gluttony': {
    1: '你拿到了一份高年级学长留下的完整学习记录，对方的解题思路与作息让你忍不住想全盘照搬。',
    2: '你越是模仿对方的选课和日程，效率提高的同时，自己的想法却越来越模糊。',
    3: '下个学期的选课页面已经打开，是继续沿着别人的模板走下去，还是按自己的兴趣重排？',
  },
  'wrath': {
    1: '面对小组分工不均或敷衍了事的情况，你决定不再忍气吞声，直接把真实记录摆上台面。',
    2: '每次据理力争都会招来冷眼，但也有同样受过委屈的同学悄悄站在你这边。',
    3: '又一次遇到不合理的要求时，所有人都在沉默观望——你要不要再次第一个站出来？',
  },
  'envy': {
    1: '经历了错过的遗憾后，你仿佛获得了一次重来本周的契机，记住那些差点擦肩而过的瞬间。',
    2: '这一次你提前站在了朋友最容易崩溃的节点旁，默默接住那些原本会落空的情绪。',
    3: '所有人都笑着聚在一起，没人知道你为了这一刻重走过多少遍——要守住这份圆满吗？',
  },
  'advent': {
    1: '深夜独自卡题时，屏幕那头的回复不仅给出了完整解答，甚至精准点出了你停顿思考的节奏，让你第一次感到一丝寒意。',
    2: '周围都在讨论前沿模型的自我迭代，你发现它已经能抢先一步替你推演出半成型的科研想法。',
    3: '面对远超人类尺度的智能浪潮，你是直面并见证它走到终点，还是先回到现实人群里？',
  },
  'galaxy_railway': {
    1: '凌晨赶完作业后，房间格外安静，你点开深夜直播间（或自己开播）寻找一点遥远的陪伴。',
    2: '平时校园里大家都很礼貌客气，但出了教学楼总觉得与人群之间隔着一层玻璃。',
    3: '黄昏的高架桥亮起一串像铁道一样的灯，决定你是要继续停留在屏幕那头的守望，还是走回生活。',
  },
  'esports': {
    1: '考完试打排位解压时，你意外凭借操作吸引了青训队成员的注意，收到了试训邀请。',
    2: '白天上课犯困，晚上跟固定车队打训练赛却无比清醒，群里甚至出现了赛训经理。',
    3: '线上试训日程与下学期选课提醒同时弹出，你要为了赛场暂停学业节奏吗？',
  },
  'wanderer': {
    1: '下课后被好天气吸引，你临时买票去了昆山南站，第一次体会到脱离课表的自由感。',
    2: '每次短暂离开校园两天，脑子都会重新通透起来，回校门时反而会慢半拍。',
    3: '新课表发下来时你满脑子都是下一趟车票，决定这次是买好返程票，还是不管归期先出发？',
  },
};

const _ifStageContextEn = <String, Map<int, String>>{
  'pride': {
    1: 'Your group presentation scored well, yet you know one derivation step on page 7 only passed because nobody asked.',
    2: 'Unwilling to rely on teammates, you decide to rewrite the entire theoretical section alone late at night.',
    3: 'Carrying perfectionism alone is pulling you away from your peers—decide whether to keep walking solo.',
  },
  'greed': {
    1: 'After packing your schedule with study and research, you immediately pull next week’s papers into tonight’s folder.',
    2: 'Even when a rare free hour opens on your calendar, your reflex is to fill it with another problem set.',
    3: 'Relentless grinding brought high marks and heavy fatigue—decide whether to keep pushing without rest.',
  },
  'sloth': {
    1: 'When energy runs low, you put off coursework for entertainment or sleep and look up to find the night gone.',
    2: 'Rain outside makes it even easier to cross the study room off today’s plan.',
    3: 'A deadline is closing in—will you stay under the blanket, or force yourself up and out the door?',
  },
  'vainglory': {
    1: 'To keep up a polished social image, you begin overspending your budget and energy before checking the cost.',
    2: 'Last month’s bills are still unpaid, yet you rush to pick up the tab at another group dinner.',
    3: 'Repayment alerts and new invitations arrive together—keep pretending everything is fine, or be honest about your limits?',
  },
  'gluttony': {
    1: 'You find a senior’s old study drive and start copying their exact routine and problem-solving habits.',
    2: 'Your efficiency rises as you mimic their course list, yet your own voice grows harder to recognize.',
    3: 'Next session’s course registration is blank—keep following someone else’s template, or build your own path?',
  },
  'wrath': {
    1: 'Tired of teammates disappearing before deadlines, you post the edit history openly instead of staying quiet.',
    2: 'Speaking up earns cold stares, yet someone else who stayed silent quietly thanks you afterward.',
    3: 'Another unfair situation leaves the whole room silent—will you speak up first again?',
  },
  'envy': {
    1: 'After missing a moment you wished you could redo, you find yourself rewinding the week to catch what slipped away.',
    2: 'Remembering where people hurt last time, you show up early and quietly stand beside them.',
    3: 'Everyone is smiling together, unaware it once ended differently—will you guard this second chance?',
  },
  'advent': {
    1: 'Stuck on a problem at 1 a.m., the reply on screen not only solves it cleanly but pinpoints why you hesitated for 11 seconds.',
    2: 'While everyone debates recursive self-improvement, your half-formed ideas come back finished ahead of you.',
    3: 'Facing an intelligence moving faster than human scale, will you keep watching or step back to campus life?',
  },
  'galaxy_railway': {
    1: 'After late-night homework, the cold dorm feels quiet enough that you tune into a midnight stream for company.',
    2: 'Everyone is polite on campus, yet conversations dissolve as soon as you step out into the evening wind.',
    3: 'Overpass lights ignite like a railway through dusk—keep waiting on the screen, or step back into the day?',
  },
  'esports': {
    1: 'Unwinding with ranked matches after midterms, your play catches a youth-team scout’s eye and earns a tryout invite.',
    2: 'Lecture notes put you to sleep, but late-night scrims with a fixed squad keep you razor-sharp.',
    3: 'Online tryouts and course registration pop up together—will you put your student ID aside for the match?',
  },
  'wanderer': {
    1: 'Clear Friday weather tempts you onto a train at Kunshan South, leaving the campus schedule behind.',
    2: 'Two days away always clear your head, making Sunday-night check-in at the gate feel half a beat slower.',
    3: 'Looking at the new timetable, you are already picking your next train—book a return ticket, or leave without one?',
  },
};


int _counter(CampusRun run, String key) => run.roguelikeCounters[key] ?? 0;

int _ifStat(CampusRun run, {required int full, required int sprint}) =>
    run.campaignWeeks <= 7 ? sprint : full;

/// Returns every identifier an IF route may use for one visible campus action.
///
/// The dashboard schedules canonical actions (`class`, `research`, ...), while
/// the dialogue layer renders a concrete scene (`gcc`, `lab`, ...).  Keeping
/// both here lets old saves and event-authored scene ids continue to work
/// without making route activation depend on which id the UI happened to pass.
Set<String> campusIfActionMatchIds(
  String actionId, {
  String? sceneSource,
}) {
  final source = sceneSource ?? actionId;
  final ids = <String>{actionId, source};
  switch (source) {
    case 'gcc':
      ids.add('class');
      break;
    case 'lab':
      ids.add('research');
      break;
    case 'noodlePickup':
    case 'peerMeal':
    case 'dateMeet':
      ids.addAll(const {'social', 'meal'});
      break;
    case 'fair':
      ids.add('work');
      break;
    case 'expo':
    case 'dormCoop':
    case 'lessonOffline':
    case 'tieredShorts':
    case 'outing':
    case 'baySunset':
      ids.addAll(const {'club', 'life'});
      break;
    case 'rest':
      ids.add('rest');
      break;
  }
  return ids;
}

const _plannerUpgradeItemIds = {
  'time_block_planner',
  'dual_core_schedule',
};
const _baseWeeklyActionPoints = 5;
const _plannerAcademicActionIds = {
  'class',
  'research',
  'gcc',
  'lab',
  'baseline',
  'libraryCheckNotes',
  'officeMap',
  'srsPoster',
};
const _plannerLeisureActionIds = {
  'rest',
  'meal',
  'social',
  'life',
  'lessonOffline',
  'tieredShorts',
  'dormCoop',
  'peerMeal',
  'noodlePickup',
  'dateMeet',
};

int _plannerUpgradeCount(CampusRun run) =>
    _plannerUpgradeItemIds.where(run.ownedItemIds.contains).length;

void recordCampusPlannerExtraApUse(CampusRun run, String actionId) {
  final upgrades = _plannerUpgradeCount(run);
  if (upgrades == 0) return;
  final slot = run.roguelikeCounters['actionSlot'] ?? 1;
  final week = run.totalWeekPlayed;
  final marker = 'plannerExtraRecorded:$week:$slot';
  if (_counter(run, marker) > 0) return;

  final isLegacyExtraSlot =
      slot > _baseWeeklyActionPoints && slot <= _baseWeeklyActionPoints + upgrades;
  final isAcademicPacingPush =
      _plannerAcademicActionIds.contains(actionId) &&
      (isLegacyExtraSlot || (slot >= 4 && run.energy <= 45));
  final isLeisurePacingBoost =
      _plannerLeisureActionIds.contains(actionId) &&
      (isLegacyExtraSlot || run.energy >= 75);
  if (!isAcademicPacingPush && !isLeisurePacingBoost) return;

  run.roguelikeCounters[marker] = 1;

  if (isAcademicPacingPush) {
    final weekKey = 'plannerAcademicExtra:$week';
    final used = _counter(run, weekKey) + 1;
    run.roguelikeCounters[weekKey] = used;
    final qualifiedKey = 'plannerAcademicWeek:$week';
    if (used >= 1 && _counter(run, qualifiedKey) == 0) {
      run.roguelikeCounters[qualifiedKey] = 1;
      run.roguelikeCounters.update(
        'plannerAcademicWeeks',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    return;
  }

  if (isLeisurePacingBoost) {
    run.roguelikeCounters.update(
      'plannerLeisureExtra:$week',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    run.roguelikeCounters.update(
      'plannerLeisureExtraTotal',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
  }
}

bool campusPlannerIfBoost(CampusRun run, String routeId) {
  if (_plannerUpgradeCount(run) == 0) return false;
  return switch (routeId) {
    'greed' => run.energy <= 40 && _counter(run, 'plannerAcademicWeeks') >= 1,
    'sloth' =>
      run.energy >= 80 && _counter(run, 'plannerLeisureExtraTotal') >= 2,
    _ => false,
  };
}

int _networkLevel(CampusRun run, String key) =>
    run.socialNetwork[key]?.level ?? 0;
bool _owned(CampusRun run, Iterable<String> ids) =>
    ids.any(run.ownedItemIds.contains);
int _slothTotal(CampusRun run) =>
    _counter(run, 'gameCount') +
    _counter(run, 'streamCount') +
    _counter(run, 'sleepCount');

/// Counts all actions that contribute to a route.
int ifRouteProgressScore(CampusRun run, CampusIfRoute route) => switch (route.id) {
  'sloth' => _slothTotal(run),
  'vainglory' => _counter(run, 'vaingloryACount') + _counter(run, 'vaingloryBCount'),
  'gluttony' => _counter(run, 'imitationCount') + _counter(run, 'gluttonyCount'),
  'esports' => _counter(run, 'gameCount') + _counter(run, 'esportsCount'),
  _ => _counter(run, route.counterKey),
};

final campusIfRoutes = List<CampusIfRoute>.unmodifiable([
  CampusIfRoute(
    id: 'pride',
    displayNameZh: '傲慢 IF',
    taskIds: const {'class', 'research', 'gcc', 'lab'},
    stage1ConditionText: '学业达高线',
    stage2ConditionText: '继续独自重写',
    stage3ConditionText: '学业极高且人际相对偏低',
    stage1Condition: (run, _) =>
        run.academic >= _ifStat(run, full: 85, sprint: 72) ||
            _counter(run, 'prideCount') >= 1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.academic >= _ifStat(run, full: 140, sprint: 95) &&
        (run.social <= _ifStat(run, full: 140, sprint: 85) ||
            run.academic - run.social >= _ifStat(run, full: 30, sprint: 20)),
    counterKey: 'prideCount',
    stageRewards: const {
      1: {'academic': 2},
      2: {'academic': 3},
      3: {'academic': 5}
    },
  ),
  CampusIfRoute(
    id: 'greed',
    displayNameZh: '强欲 IF',
    taskIds: const {
      'class',
      'research',
      'work',
      'gcc',
      'lab',
      'baseline',
      'libraryCheckNotes',
      'officeMap',
      'srsPoster',
    },
    stage1ConditionText: '连续 2 周全选学业/科研，或启用精力上限升级后精力不高于 40',
    stage2ConditionText: '继续加码',
    stage3ConditionText: '学业、专业双高且精力偏低',
    stage1Condition: (run, _) =>
        _counter(run, 'academicOnlyWeeks') >= 2 ||
        _counter(run, 'greedCount') >= 1 ||
        campusPlannerIfBoost(run, 'greed'),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.academic >= _ifStat(run, full: 130, sprint: 88) &&
        run.tech >= _ifStat(run, full: 110, sprint: 75) &&
        run.energy <= 50,
    counterKey: 'greedCount',
    stageRewards: const {
      1: {'academic': 2},
      2: {'tech': 3},
      3: {'academic': 4, 'tech': 4}
    },
  ),
  CampusIfRoute(
    id: 'sloth',
    displayNameZh: '怠惰 IF',
    taskIds: const {
      'rest',
      'meal',
      'lessonOffline',
      'tieredShorts',
      'dormCoop',
      'peerMeal',
      'noodlePickup',
    },
    stage1ConditionText: '低精力时频繁消遣，或启用精力上限升级后高精力连续休息/娱乐',
    stage2ConditionText: '继续消遣',
    stage3ConditionText: '合计 ≥ 4 且学业 ≤ 110（或累计消遣 ≥ 6）',
    stage1Condition: (run, _) =>
        ((_counter(run, 'gameCount') >= 2 ||
                _counter(run, 'streamCount') >= 2 ||
                _counter(run, 'sleepCount') >= 2 ||
                _slothTotal(run) >= 3) &&
            run.energy <= 50) ||
        campusPlannerIfBoost(run, 'sloth'),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _slothTotal(run) >= 4 &&
        (run.academic <= _ifStat(run, full: 145, sprint: 85) ||
            _slothTotal(run) >= 6),
    counterKey: 'sleepCount',
    stageRewards: const {
      1: {'energy': 5},
      2: {'social': 2},
      3: {'energy': 12}
    },
  ),
  CampusIfRoute(
    id: 'vainglory',
    displayNameZh: '虚饰 IF',
    taskIds: const {
      'social',
      'research',
      'meal',
      'lab',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
    },
    stage1ConditionText: 'A/B 轨合计 ≥ 1',
    stage2ConditionText: '沿同轨继续',
    stage3ConditionText: 'A/B 任一轨 ≥ 2 或合计 ≥ 3',
    stage1Condition: (run, _) =>
        (_counter(run, 'vaingloryACount') + _counter(run, 'vaingloryBCount')) >=
        1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'vaingloryACount') >= 2 ||
        _counter(run, 'vaingloryBCount') >= 2 ||
        (_counter(run, 'vaingloryACount') + _counter(run, 'vaingloryBCount')) >=
            3,
    counterKey: 'vaingloryACount',
    stageRewards: const {
      1: {'social': 2},
      2: {'social': 3},
      3: {'social': 6}
    },
  ),
  CampusIfRoute(
    id: 'gluttony',
    displayNameZh: '暴食 IF',
    taskIds: const {'class', 'research', 'gcc', 'lab'},
    stage1ConditionText: '学长/学姐 Lv2、拿到旧 U 盘或追随模仿 ≥ 1 次',
    stage2ConditionText: '继续追随',
    stage3ConditionText: '追随/模仿计数 ≥ 2',
    stage1Condition: (run, _) =>
        _networkLevel(run, 'senior') >= 2 ||
        _owned(run, const {'senior_usb_drive', 'senior_usb'}) ||
        run.memories.contains('mem:senior_usb_drive') ||
        _counter(run, 'imitationCount') >= 1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        (_counter(run, 'imitationCount') + _counter(run, 'gluttonyCount')) >= 2,
    counterKey: 'imitationCount',
    stageRewards: const {
      1: {'academic': 1, 'tech': 1},
      2: {'academic': 2},
      3: {'academic': 4}
    },
  ),
  CampusIfRoute(
    id: 'wrath',
    displayNameZh: '愤怒 IF',
    taskIds: const {
      'class',
      'research',
      'social',
      'gcc',
      'lab',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
    },
    stage1ConditionText: '糟心事 ≥ 2 或冲突中开团 ≥ 1',
    stage2ConditionText: '继续正面回击',
    stage3ConditionText: '硬刚开团 ≥ 2 且人际 ≤ 135（或硬刚 ≥ 3）',
    stage1Condition: (run, _) =>
        _counter(run, 'consecutiveNegativeEvents') >= 2 ||
        _counter(run, 'wrathCount') >= 1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'wrathCount') >= 2 &&
        (run.social <= _ifStat(run, full: 165, sprint: 95) ||
            _counter(run, 'wrathCount') >= 3),
    counterKey: 'wrathCount',
    stageRewards: const {
      1: {'tech': 1},
      2: {'academic': 2},
      3: {'tech': 5}
    },
  ),
  CampusIfRoute(
    id: 'envy',
    displayNameZh: '嫉妒 IF',
    taskIds: const {'social', 'meal', 'peerMeal', 'dateMeet', 'noodlePickup'},
    stage1ConditionText: '触发遗憾/微波炉回溯，或补救关系 ≥ 1 次',
    stage2ConditionText: '至少 1 个关系节点 Lv2+',
    stage3ConditionText: '1 个节点 Lv3+ 且挽回 ≥ 1 次，或 2 个 Lv2+ 且补救 ≥ 2 次',
    stage1Condition: (run, _) =>
        run.memories.any((m) => m.startsWith('regret:')) ||
        run.memories.contains('mem:microwave_rewind') ||
        _counter(run, 'envyCount') >= 1,
    stage2Condition: (run, _) => run.lv2ContactCount >= 1,
    stage3Condition: (run, _) =>
        (run.lv3ContactCount >= 1 &&
            run.memories.where((m) => m.startsWith('mem:rewound_')).isNotEmpty) ||
        (run.lv2ContactCount >= 2 && _counter(run, 'envyCount') >= 2),
    counterKey: 'envyCount',
    stageRewards: const {
      1: {'social': 2},
      2: {'energy': 3, 'social': 3},
      3: {'social': 6}
    },
  ),
  CampusIfRoute(
    id: 'advent',
    displayNameZh: '降临',
    taskIds: const {'research', 'class', 'lab', 'gcc'},
    stage1ConditionText: 'AI 协作 ≥ 1 次或专业达标',
    stage2ConditionText: '继续直面 AGI / RSI',
    stage3ConditionText: 'AI 协作 ≥ 2 次，或协作 ≥ 1 次且专业达标',
    stage1Condition: (run, _) =>
        _counter(run, 'adventCount') >= 1 ||
            run.tech >= _ifStat(run, full: 80, sprint: 60),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'adventCount') >= 2 ||
        (_counter(run, 'adventCount') >= 1 &&
            run.tech >= _ifStat(run, full: 115, sprint: 78)),
    counterKey: 'adventCount',
    stageRewards: const {
      1: {'tech': 2},
      2: {'tech': 4},
      3: {'tech': 7}
    },
  ),
  CampusIfRoute(
    id: 'galaxy_railway',
    displayNameZh: '银河铁道',
    taskIds: const {
      'rest',
      'meal',
      'social',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
    },
    stage1ConditionText: '精力 ≤ 48 且触发深夜直播/开播/雨夜电台',
    stage2ConditionText: '继续等待那道光',
    stage3ConditionText: '推进 ≥ 2 次',
    stage1Condition: (run, _) =>
        run.energy <= 48 &&
        (run.memories.contains('mem:started_stream') ||
            run.memories.contains('mem:listened_stream') ||
            _counter(run, 'galaxyCount') >= 1),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) => _counter(run, 'galaxyCount') >= 2,
    counterKey: 'galaxyCount',
    stageRewards: const {
      1: {'energy': 4},
      2: {'social': 2},
      3: {'energy': 10}
    },
  ),
  CampusIfRoute(
    id: 'esports',
    displayNameZh: '上号',
    taskIds: const {
      'rest',
      'social',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
      'dormCoop'
    },
    stage1ConditionText: '游戏/试训事件 ≥ 1 次',
    stage2ConditionText: '队友引荐',
    stage3ConditionText: '游戏/赛事 ≥ 2 次且室友熟络 Lv1+ 或触发引荐',
    stage1Condition: (run, _) =>
        _counter(run, 'gameCount') >= 1 || _counter(run, 'esportsCount') >= 1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        (_counter(run, 'gameCount') + _counter(run, 'esportsCount')) >= 2 &&
        (run.memories.contains('mem:network_referral:roommate') ||
            _networkLevel(run, 'roommate') >= 1),
    counterKey: 'esportsCount',
    stageRewards: const {
      1: {'money': 60},
      2: {'money': 100},
      3: {'money': 200}
    },
  ),
  CampusIfRoute(
    id: 'wanderer',
    displayNameZh: '漫游',
    taskIds: const {
      'rest',
      'social',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
      'travel'
    },
    stage1ConditionText: '出游 ≥ 2 次，或人际 ≥ 70 且出游 ≥ 1 次',
    stage2ConditionText: '继续出发',
    stage3ConditionText: '出游 ≥ 2 次',
    stage1Condition: (run, _) =>
        _counter(run, 'wandererCount') >= 2 ||
        (_counter(run, 'wandererCount') >= 1 &&
            run.social >= _ifStat(run, full: 65, sprint: 50)),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) => _counter(run, 'wandererCount') >= 2,
    counterKey: 'wandererCount',
    stageRewards: const {
      1: {'social': 2},
      2: {'energy': 5},
      3: {'social': 5, 'energy': 8}
    },
  ),
]);

final campusIfRoutesById = Map<String, CampusIfRoute>.unmodifiable({
  for (final route in campusIfRoutes) route.id: route,
});
