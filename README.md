# 从零开始的 DKU AMCS 生活 · DKU AMCS Life from Zero

一款用 Flutter 做的离线校园生活游戏，把肉鸽式的周排程和文字多结局揉在了一起。

故事从你踏进昆山杜克大学（DKU）的 AMCS 专业开始。给这一局的主角起个名字，挑一位顺眼的角色，接下来每一周怎么过都由你自己决定——去上课、泡实验室、逛社团、去大渔湾约饭，或者干脆在宿舍补觉。一路上会撞见不少意料之外的小插曲，你当时顺手做下的选择，会在后面的周次里慢慢显出后果，最后把这一局带向不同的结局。

## 这游戏里能玩到什么

### 选课、排周表和突如其来的插曲
选课前可以顺着课程技能树看清 CS / MATH 两个方向的先修关系，修完前置就能解锁后面的高阶课。进到每周排程后，精力和行动格都是有限的，总得在课业、科研、社团和休息之间做取舍。日程推到一半，还可能突然冒出打印机打坏海报、洗衣机吞钱、实验室空出显卡、桌游社临时摇人这类小插曲，怎么处理都会记进校园日记里。

### 致敬《Re:从零开始》的隐藏 IF 线
除了常规的平和校园、冲 GPA、冲科研、随性生活和校园恋爱这些主线结局之外，游戏里还埋了不少致敬《Re:从零开始的异世界生活》的 **IF 线** 潜在结局。如果你在日常里不知不觉走得太偏——比如习惯把小组作业全揽到自己身上、日历排满到一刻不肯喘息，或者任由雨天和闹钟把日子拖过去——对应的 IF 分支就会悄悄推进。到了某个深夜或路口，故事会给你一次停下来还是继续往前的选择，跨过去就是一条完全不同的隐藏人生线。

### 会动的小人画面、轻互动和校园场景
游戏里有 50 多个校园与出行场景，从 DKU 教室、图书馆、琴房、泳池、大渔湾的披萨和烤鸡局，到武大樱园、上纽前滩、西浦校际赛、外滩和西湖都有各自的小舞台。事件推进时，小人会在画面里走动、换道具、和熟人碰头，抢课、寻物、食堂收餐盘、开放麦试音、演示周实验这些轻互动也直接嵌在日程里，演完就接着往下结算。

### 从旁听组会到发论文的科研线
想走科研的话，可以从联系教授、旁听组会开始，一步步经历跑基线、做对照实验、写初稿、投稿前夜、回复审稿意见，直到等来决定信；平时也能顺手去打算法赛、数模赛和创客展。

### 校园人际网与日常往来
上过的课、一起吃过的饭、逛过的社团都会留在人物簿里，记着你和每位同学、教授是怎么认识的。平时可以约熟人去大渔湾吃饭、夜跑、逛漫展或看演出，关系慢慢熟起来后会收到新的邀约，要不要从朋友再往前走一步，也由你自己决定。

### 肉鸽构筑、收集和每局不同的节奏
每周除了安排行动，还可以去校园小店挑道具、凑临时增益，顺着周任务板拿额外奖励，让每一周目的节奏都不太一样。路过的节日、工作坊、奇遇和里程碑会收进成就与校园足迹里，通关后会整理成一份文字生涯报告。

### 19 位自选角色、21 套造型与动态表情
开局和中途都可以进衣柜换人，一共提供 **19 位自选角色、21 套造型**。大立绘和场景里的小人会保持同一套发型和穿搭，角色表情也会随着事件发展和周结算结果自然变化。界面支持中英文随时切换，进度本地离线保存，打开就能接着玩。

## 本地运行与构建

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

## 美术立绘与开源参考署名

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
