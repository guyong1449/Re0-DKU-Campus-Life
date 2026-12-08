# 从零开始的 DKU AMCS 生活 · DKU AMCS Life from Zero

[中文说明](#中文说明) · [English](#english)

---

<a id="中文说明"></a>
## 中文说明

一款用 **Flutter** 制作的离线校园生活模拟游戏，结合 **肉鸽式的每周构筑与火花叠层** 与 **文字多结局演出**。

故事从你踏进昆山杜克大学（DKU）开始。给主角起个名字，选择一位你喜欢的角色，接下来这趟大学生活怎么玩全由你说了算——想卷就冲高 GPA 傲视群雄，想整活就去当主播、打电竞、逛漫展、到处旅游，想松弛一点就去大渔湾干饭、跑社团、和朋友一起悠闲经营自己的校园小日子。每个事件都有会动的小人演出，每次选择都在悄悄改写你的最终结局。

### 主要亮点

#### 1. 精彩纷呈的小人动画：每个事件都有专属演出
- **一事件一动画**：不管是上课、干饭、夜跑、打游戏还是社团彩排，每个事件都会在上方小舞台实时演出来——小人会自己走位、换手里的道具、和熟人碰头互动，绝不只是干巴巴的文字弹窗。
- **贴近 DKU 校园的 50+ 实景舞台**：从教室、图书馆、琴房、泳池、大渔湾披萨与烤鸡局，到武大樱园、上纽前滩、西浦校际赛、外滩与西湖，场景、插画与事件全部以真实校园生活为载体。
- **穿插在日程里的轻互动**：抢课、寻物、食堂收餐盘、开放麦试音、演示周实验等小玩法直接嵌在周流程里，演完顺滑结算。

#### 2. 肉鸽式构筑、心流连击与“火花”叠层
- **无上限火花倍率 & 溢出转化**：通过装备词条、羁绊、消耗品与任务板连击不断拉高火花概率与倍率；当火花概率超过 100% 时，溢出部分会按 `1:1` 转化为额外火花倍率。
- **心流连击（Flow Combo，最高 ×10）**：顺着周任务板连续行动可叠加心流连击（每层 `+5%` 火花概率），仅事件翻车会重置连击（无随机分心惩罚）；顶部火花栏（`🔥×N`）与任务板均实时展示当前火焰连击数与火花返还状态。
- **装备羁绊与“电表倒转”永动流**：搭配 **续航永动机**、**算力共振**、**效率超频**、**搞钱飞轮**、**跨界全能** 等羁绊，以及 **肩颈按摩仪**、**电动滑板车**、**快充充电器**、**降噪耳机** 等核心装备，中后期可凑出单次火花返还精力大于行动耗能的“电表倒转”滚雪球构筑。

#### 3. 致敬《Re:从零开始》的七条隐藏 IF 线结局
- **傲慢、强欲、怠惰、虚饰、暴食、愤怒、嫉妒**：除了常规的校园结局，游戏里还埋了整整七条致敬《Re:从零开始的异世界生活》的 **IF 线** 潜在结局。
- **藏在日常里的分叉口**：如果你在平时不知不觉走得太偏——比如习惯把一切全揽到自己身上、日历排满到一刻不肯喘息，或者任由雨天和闹钟把日子拖过去——对应的 IF 线就会悄悄推进。到了某个深夜或路口，故事会问你要不要停下来；跨过去，就是一条画风突变的隐藏人生线。

#### 4. 路线超多、风格任选：想怎么过大学都行
- **不止一种活法**：你可以一路选课冲 GPA、泡实验室发论文傲视群雄；也可以不走寻常路，去当主播、打电竞、跑活动、逛漫展、和朋友结伴出游；当然也可以选最舒服的悠闲日常，和大渔湾的饭搭子们慢慢经营属于自己的校园生活。
- **鲜活的校园人际网**：上过的课、一起吃过的饭、逛过的社团都会记在人物簿里。平时约熟人吃饭、看演出、一起散步（支持直接选择邀约对象），关系升温后会收到专属邀约，继续做死党还是谈一场校园恋爱，全看你的选择。

#### 5. 19 位自选角色、21 套造型与动态表情
- **全屏衣柜随时换人**：开局和游玩中途都能进衣柜切换，一共提供 **19 位自选角色、21 套造型**。大立绘与场景小人同步保持同一套发型和穿搭，角色表情也会随着剧情起伏和周结算结果实时变化。
- **收集、双语与离线存档**：路过的节日、工作坊、奇遇和里程碑会收进成就与校园足迹，通关后生成专属的文字生涯报告；界面支持中英文一键切换，本地离线自动存档，随时打开都能接着玩。

### 本地运行与构建

环境要求：Flutter 3.32.8、JDK 17、Android SDK Platform 35（Android 8.0 / API 26+）。

```sh
cd flutter_app
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run
```

构建 Release APK（输出至 `flutter_app/build/app/outputs/flutter-apk/app-release.apk`）：

```sh
cd flutter_app
flutter build apk --release
```

---

<a id="english"></a>
## English

An offline campus life simulation game built with **Flutter**, combining **roguelike weekly builds & Spark stacking** with **multi-ending narrative staging**.

Your story begins the day you arrive at Duke Kunshan University (DKU). Name your protagonist, pick a character look you like, and shape your college years however you want—chase a top GPA and research publications, go off-script as a streamer, esports player, con-goer, or traveler, or enjoy a laid-back routine grabbing meals around Dayu Bay, running clubs, and hanging out with friends. Every event plays out with animated chibi actors on stage, and every choice quietly reshapes your ending.

### Key Highlights

#### 1. Animated Chibi Staging for Every Event
- **One Event, One Live Scene**: Classes, meals, night runs, gaming nights, and club rehearsals all play out live on the stage—characters move across the scene, swap props, and interact with peers rather than showing static text popups.
- **50+ DKU-Inspired Campus & Regional Stages**: Classrooms, library, piano rooms, pool, Dayu Bay pizza and roast-chicken hangouts, Wuhan cherry blossoms, NYU Shanghai Qiantan, XJTLU inter-campus matches, the Bund, and West Lake.
- **Embedded Micro-Interactions**: Course registration, item hunts, canteen tray returns, open-mic soundchecks, and demo-week lab checks run inline inside the weekly loop.

#### 2. Roguelike Builds, Flow Combo & Uncapped Spark Stacking
- **Uncapped Spark Multiplier & Overflow Conversion**: Stack Spark chance and multiplier through equipment, synergies, consumables, and task-board combos; Spark chance above 100% converts `1:1` into extra Spark multiplier.
- **Flow Combo (Up to ×10)**: Completing task-board actions in sequence builds Flow Combo (`+5%` Spark chance per stack). No random distraction interrupts your streak (only failed event checks reset it), and both the top HUD Spark pill (`🔥×N`) and the task board display live combo and Spark refund badges.
- **Equipment Synergies & Perpetual Energy-Refund Loops**: Combine synergies (**Perpetual Stamina**, **Compute Resonance**, **Efficiency Overclock**, **Side-Hustle Flywheel**, **Cross-Track Flow**) with key gear (**Neck Massager**, **Electric Scooter**, **Fast Charger**, **Noise-cancelling Headphones**) to build late-game setups where Spark Energy refunds exceed action costs for net-positive snowballs.

#### 3. Seven Hidden *Re:Zero*-Inspired IF Routes
- **Pride, Greed, Sloth, Vainglory, Gluttony, Wrath, and Envy**: Beyond standard campus endings, seven hidden **IF routes** progress quietly when your everyday habits lean too far in one direction—leading to late-night crossroads where stepping across shifts the entire tone of your run.

#### 4. Open-Ended Playstyles & Campus Social Graph
- **Play Your Way**: Grind GPA and lab research, pursue streaming/esports/travel/conventions, or keep a relaxed campus routine.
- **Living Campus Directory**: Classes, meals, and clubs populate your peer network; invite specific friends to meals, shows, or walks (`Go for a walk` lets you choose who to invite) to unlock deeper stories and romance or close-friendship arcs.

#### 5. 19 Playable Characters, 21 Outfits & Dynamic Expressions
- **Full-Screen Wardrobe Anytime**: Switch among **19 characters and 21 outfits** at setup or mid-run, keeping portraits and animated chibi actors synced with dynamic expressions.
- **Achievements, Bilingual UI & Offline Auto-Save**: Collect campus milestones and generate an end-of-run career report, switch between Chinese and English on the fly, and resume offline anytime.

### Local Setup & Build

Requirements: Flutter 3.32.8, JDK 17, Android SDK Platform 35 (Android 8.0 / API 26+).

```sh
cd flutter_app
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run
```

Build a Release APK (outputs to `flutter_app/build/app/outputs/flutter-apk/app-release.apk`):

```sh
cd flutter_app
flutter build apk --release
```

---

## 美术立绘与开源参考署名 · Credits & References

游戏配乐与音效的作者、原曲链接、授权及剪辑说明见 [音频素材署名](flutter_app/assets/audio/CREDITS.md)。

### 角色立绘来源（わたおきば / Wataokiba）

游戏内角色半身立绘与 A–H 表情差分来自日本免费立绘素材站 **わたおび / わたおきば（Wataokiba）**（游戏内仅做头肩/中胸裁切适配，保留原画表情与异色差分）：

- 素材站主页：<https://wataokiba.net/>
- 使用条款（利用規約）：<https://wataokiba.net/%E5%88%A9%E7%94%A8%E8%A6%8F%E7%B4%84/>
- 完整署名与资源说明见 [`flutter_app/assets/ui/WATAOKIBA-credits.txt`](flutter_app/assets/ui/WATAOKIBA-credits.txt) 与 [`docs/WATAOKIBA-portraits.md`](docs/WATAOKIBA-portraits.md)

| 造型分类 | 角色 ID | 原素材网址 |
| --- | --- | --- |
| 现代便服 | `f03` | <https://wataokiba.net/2018/02/11/7026278/> |
| 现代便服 | `f04` | <https://wataokiba.net/2018/02/15/7093679/> |
| 现代便服 | `f20` | <https://wataokiba.net/2023/05/01/josei20/> |
| 现代便服 | `m03` | <https://wataokiba.net/2018/02/13/7062203/> |
| 现代便服 | `m09` | <https://wataokiba.net/2018/12/09/dansei09/> |
| 现代便服 | `m14` | <https://wataokiba.net/2020/02/17/dansei14/> |
| 现代便服 | `m16` | <https://wataokiba.net/2023/05/03/dansei16/> |
| 校园制服 | `f01` | <https://wataokiba.net/2018/02/06/7000244/> |
| 校园制服 | `f06` | <https://wataokiba.net/2018/03/10/7729482/> |
| 校园制服 | `f07` | <https://wataokiba.net/2018/03/24/7831830/> |
| 校园制服 | `m01` | <https://wataokiba.net/2018/02/07/7001884/> |
| 校园制服 | `m05` | <https://wataokiba.net/2018/03/03/7236542/> |
| 校园制服 | `m06` | <https://wataokiba.net/2018/03/17/7815662/> |
| 病号服 / 针织 | `f11` | <https://wataokiba.net/2019/03/07/josei11/> |
| 正式便服 | `m15` | <https://wataokiba.net/2020/12/07/dansei15/> |
| 和风 | `f05` | <https://wataokiba.net/2018/02/24/7207999/> |
| 和风 | `m04` | <https://wataokiba.net/2018/02/17/7148522/> |
| 浴衣（黑/白发） | `m07` | <https://wataokiba.net/2018/06/20/dansei07/> |
| 浴衣（黑/白发） | `f09` | <https://wataokiba.net/2018/06/20/josei09/> |

### 开源项目、字体与资料参考
- **Flutter Casual Games Toolkit (Card Template)**：<https://github.com/flutter/games/blob/main/templates/card/README.md>（参考休闲游戏菜单、回合与卡片结构）
- **Noto Serif SC Black**：<https://fonts.google.com/specimen/Noto+Serif+SC>（封面与标题字形子集，授权见 [`flutter_app/assets/fonts/CampusTitle-OFL.txt`](flutter_app/assets/fonts/CampusTitle-OFL.txt)）
- **校园设定参考**：[DKU AMCS 专业要求](https://ugstudies.dukekunshan.edu.cn/majors/applied-mathematics-and-computational-sciences-with-tracks-in-computer-science-and-mathematics/) · [DKU Hub](https://dkuhub.dku.edu.cn/) · [DKU 学分与 PE 政策](https://ugstudies.dukekunshan.edu.cn/academic-policies-and-procedures/)（游戏内具体班次、事件与剧情均为虚构演绎，现实选课请以官方 Bulletin 为准）

## 仓库文档导航

- [`docs/WATAOKIBA-portraits.md`](docs/WATAOKIBA-portraits.md)：21 套角色造型、程序表情编号与 A–H 差分对照表
- [`docs/场景动画与人物表情索引.md`](docs/场景动画与人物表情索引.md)：场景动画与人物表情索引
- [`docs/archive/`](docs/archive/)：历史版本架构稿与阶段性重构审计记录归档
