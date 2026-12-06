part of 'campus_catalog.dart';

// Fictional weekly programmes inspired by DKU public event formats.
const campusProgrammes = <String, CampusTask>{
  'ecoHumanities': CampusTask(
      'ecoHumanities',
      ("Old maps of a wetland", "一张老地图里的湿地"),
      (
        "The speaker lays two maps side by side. We trace a waterway that disappears between editions.",
        "两张旧地图上，同一个地名挪了位置。听完报告，大家围过去找那条消失的水道"
      ),
      'academic',
      1,
      2,
      sceneSource: 'guestLecture'),
  'fieldNotebook': CampusTask(
      'fieldNotebook',
      ("A page of field notes", "试着写一页田野笔记"),
      (
        "We mark which lines record something we saw and which ones are guesses.",
        "老师请我们先记下看到的东西，再圈出那些其实是自己猜的细节"
      ),
      'academic',
      1,
      2,
      sceneSource: 'teachBack'),
  'oralHistory': CampusTask(
      'oralHistory',
      ("Listening to local oral histories", "和社区来宾聊口述史"),
      (
        "A visitor plays an interview. Three neighbors remember three names for the same corner.",
        "来宾带来一段录音。同一个路口，几个人记得的叫法都不同"
      ),
      'academic',
      1,
      2,
      sceneSource: 'projectInterview'),
  'podcastLive': CampusTask(
      'podcastLive',
      ("At a live podcast conversation", "去听播客现场对谈"),
      (
        "The hosts play a discarded opening and ask where we would start the edit.",
        "主持人放了一段剪掉的开场白，问台下要是自己剪会从哪句开始"
      ),
      'life',
      1,
      2,
      sceneSource: 'speakerQuestion'),
  'kunquWalk': CampusTask(
      'kunquWalk',
      ("A tour of Kunqu playbills", "跟着导览看昆曲藏品"),
      (
        "Our guide pauses at an old playbill and lets us find the matching headdress in a photograph.",
        "翻到老戏单时，导览老师停下来，让我们在演出照片里找同一件头饰"
      ),
      'life',
      1,
      2,
      sceneSource: 'friendPhoto'),
  'kunquSinging': CampusTask(
      'kunquSinging',
      ("Try a line of Kunqu", "跟戏曲社学一句唱腔"),
      (
        "A student singer breaks down the last syllable and we try it together.",
        "学姐先慢慢唱了一句，再把最后一个字拆开，带我们试了两遍"
      ),
      'life',
      1,
      2,
      sceneSource: 'club'),
  'studentFilm': CampusTask(
      'studentFilm',
      ("A student film and a director Q&A", "短片后的十分钟闲聊"),
      (
        "After the credits the director tells us where the final long take was filmed.",
        "片尾字幕亮起来，导演才说出最后那个长镜头是在哪拍的"
      ),
      'life',
      1,
      2,
      sceneSource: 'guestLecture'),
  'translationLab': CampusTask(
      'translationLab',
      ("Two subtitles for one line", "同一句台词怎么翻"),
      (
        "We rewind a line of dialogue and compare two sets of subtitles.",
        "投影上并排放着两版字幕，大家把电影倒回去重听了一遍"
      ),
      'academic',
      1,
      2,
      sceneSource: 'teachBack'),
  'mapStories': CampusTask(
      'mapStories',
      ("Add a local story to a map", "给社区地图补一个地点"),
      (
        "A community partner points out an old ferry landing. We add the story to the map.",
        "合作方指着图上的空白处说，这里以前是个渡口。我帮忙把故事标了上去"
      ),
      'academic',
      1,
      2,
      sceneSource: 'projectInterview'),
  'makerShow': CampusTask(
      'makerShow',
      ("Try a student-built installation", "去看学生做的互动装置"),
      (
        "The lights follow our voices. The maker helps us find the syllable that gives the brightest flash.",
        "台上的灯会跟着说话声音变亮。我和制作者一起找到了让它闪得最明显的音节"
      ),
      'life',
      1,
      2,
      sceneSource: 'demoRehearsal'),
  'dataWalk': CampusTask(
      'dataWalk',
      ("Read a chart without its title", "试着读一张没有标题的图"),
      (
        "Our two guesses disagree. When the legend comes back we see why.",
        "主讲人先遮住图例。隔壁同学和我猜出两个答案，揭开后才发现单位读反了"
      ),
      'academic',
      1,
      2,
      sceneSource: 'data'),
  'alumniCoffee': CampusTask(
      'alumniCoffee',
      ("Coffee with a visiting alum", "听校友讲第一份工作"),
      (
        "An alum opens an old calendar to show us what their first month at work looked like.",
        "有人问刚入职那个月到底在忙什么。校友把当年的日历翻出来给我们看"
      ),
      'life',
      1,
      2,
      sceneSource: 'profCoffee'),
  'photoCrit': CampusTask(
      'photoCrit',
      ("Bring a photograph to the club critique", "带一张照片去评片"),
      (
        "Two crops of one photograph draw our attention to different people.",
        "同一张照片裁出两个版本。朋友说第一眼看到的根本不是同一个人"
      ),
      'life',
      1,
      2,
      sceneSource: 'hangPrints'),
  'bookTranslation': CampusTask(
      'bookTranslation',
      ("Read a translation aloud", "和读书会换着读一段译文"),
      (
        "We read both translations and stop at the one word nobody would say aloud.",
        "我们把同一段译文读出声，停下来讨论那个听着不像人会说的词"
      ),
      'life',
      1,
      2,
      sceneSource: 'swapNotes'),
  'openRehearsal': CampusTask(
      'openRehearsal',
      ("Sit in on an open rehearsal", "去看音乐剧公开排练"),
      (
        "From the back row it is easy to hear where the chorus covers the first line.",
        "坐到最后一排以后才发现，合唱一进来，第一句台词就听不清了"
      ),
      'life',
      1,
      2,
      sceneSource: 'clubMusical'),
  'boardgameTeach': CampusTask(
      'boardgameTeach',
      ("Learn a new board game", "让桌游社教我一局新游戏"),
      (
        "A classmate resets the previous turn and shows me how my card works.",
        "刚开始没弄懂那张牌，旁边的同学干脆把上一步摆回来，陪我重走一轮"
      ),
      'life',
      1,
      2,
      sceneSource: 'diceThesis'),
  'posterWalk': CampusTask(
      'posterWalk',
      ("Ask a question at a poster session", "和课题组同学逛海报展"),
      (
        "The author changes the unit on the horizontal axis so we can compare two lines.",
        "在一张海报前站了好一会儿。作者把横轴换了个单位，我才看懂两条线差在哪"
      ),
      'academic',
      1,
      2,
      sceneSource: 'poster'),
  'publicArchive': CampusTask(
      'publicArchive',
      ("Tracing a letter through the archive", "看档案员整理一封旧信"),
      (
        "Two postmarks give us just enough information to trace the route of a letter.",
        "信封上有两个邮戳。大家对着日期把这封信走过的路线连在一起"
      ),
      'academic',
      1,
      2,
      sceneSource: 'friendPhoto'),
  'audioEdit': CampusTask(
      'audioEdit',
      ("Edit a campus sound recording", "剪辑校园声音"),
      (
        "I move the cut slightly and the two footsteps finally sound continuous.",
        "推开录音间的门刚好赶上试听。我把剪辑点往后拖了一点，脚步声终于接上了"
      ),
      'life',
      1,
      2,
      sceneSource: 'data'),
  'galleryTalk': CampusTask(
      'galleryTalk',
      ("Walk through a humanities exhibition", "跟策展人看人文空间的新展"),
      (
        "The curator asks us to look back at the first photograph and a pairing becomes clear.",
        "快走到出口时，策展人请我们回头看入口那张照片。原来两件作品摆成了一对"
      ),
      'life',
      1,
      2,
      sceneSource: 'exhibit'),
  'designFeedback': CampusTask(
      'designFeedback',
      ("Ask a visitor to try our prototype", "请校外来宾试试项目原型"),
      (
        "A visitor mistakes our button for a caption and sketches where they expected to click.",
        "来宾把按钮当成说明文字。我把笔记本递过去，请他画出本来想点的位置"
      ),
      'academic',
      1,
      2,
      sceneSource: 'demoRehearsal'),
  'readingCircle': CampusTask(
      'readingCircle',
      ("A short story on the reading steps", "去阶梯阅读区读一篇短篇"),
      (
        "We take turns reading and return to the opening joke after the ending changes it.",
        "大家轮流读一段。读到结尾才发现，开头那句玩笑还有另一层意思"
      ),
      'life',
      1,
      2,
      sceneSource: 'swapNotes'),
  'guestMethods': CampusTask(
      'guestMethods',
      ("A visiting researcher on interviewing", "听来访学者讲访谈方法"),
      (
        "We listen to two versions of one question and try rewriting our own.",
        "同一个问题换了种问法，录音里的回答就完全不同。大家试着改写自己的提问"
      ),
      'academic',
      1,
      2,
      sceneSource: 'guestLecture'),
  'musicListening': CampusTask(
      'musicListening',
      ("Compare two film scores", "带耳机去听配乐分享"),
      (
        "A club member screens the same scene with two different scores.",
        "社员放了同一段画面的两版配乐。第二遍响起时，刚才还觉得好笑的镜头突然安静下来"
      ),
      'life',
      1,
      2,
      sceneSource: 'music'),
};

// Shuffle by academic block so reopening a save preserves the printed programme.
// Two talks or activities rotate each week; all entries appear before a new deck.
Iterable<CampusTask> campusProgrammePlans(CampusRun run) sync* {
  if (run.demo) return;
  final week = run.round - 1;
  final slots = campusProgrammes.values.toList();
  final weeksPerDeck = slots.length ~/ 2;
  slots.shuffle(Random(run.seed ^ ((week ~/ weeksPerDeck) * 7919)));
  final start = (week % weeksPerDeck) * 2;
  final offered = {
    slots[start].id,
    slots[start + 1].id,
    if (run.phase == CampusPhase.message)
      ...run.schedule.where(campusProgrammes.containsKey),
  };
  for (final id in offered) {
    yield campusProgrammes[id]!;
  }
}
