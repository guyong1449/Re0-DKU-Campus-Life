# 从零开始的 DKU AMCS 生活 · DKU AMCS Life from Zero

一款用 **Flutter** 制作的离线校园生活模拟游戏，把 **Roguelike（肉鸽）周排程** 与 **文字多结局演出** 结合在一起。

你可以给刚进入昆山杜克大学（DKU）的 AMCS 新生起个名字、换上一套喜欢的造型，在选课、泡实验室、参加社团、大渔湾约饭和校园社交之间自由安排每一周。每一次随机奇遇与取舍都会留下后续影响，最终带你走向不同的校园人生结局。

## 你可以在游戏里玩到什么

### 1. 选课、技能树与每周排程
- **CS / MATH 双方向与课程技能树**：选课前可以直观查看先修与同修关系，修完前置即可解锁高阶专业课。
- **肉鸽式周排程与突发事件**：每周在有限的精力与行动格里做取舍——上课加练、做实验、跑社团、出门放松还是回宿舍补觉。中途还会冒出各种校园突发插曲（打印机打坏海报、洗衣机吞钱、实验室空出显卡、桌游社临时摇人等），你的选择会写进校园日记，并牵动后续剧情。

### 2. 会动的校园舞台与轻互动
- **50+ 校园与出行场景**：覆盖 DKU 校园、大渔湾披萨与烤鸡聚餐、图书馆、琴房、泳池，以及武大樱园访学、上纽前滩交流、西浦校际赛、外滩与西湖出游等舞台，Canvas 小人会根据场景自动切换动作、道具与走位。
- **嵌在日程里的小游戏**：抢课、寻物、食堂收餐盘、开放麦试音、演示周实验等轻互动直接融入周流程，演完顺滑结算。

### 3. 科研全链路：从旁听组会到发论文
- 从联系教授、旁听组会起步，一路体验 **跑基线 → 做对照实验 → 写初稿 → 投稿前夜 → 回复审稿人 → 等决定信** 的完整科研线，还能顺手参加算法赛、数模赛和创客展。

### 4. 校园人际网与恋爱支线
- **鲜活的伙伴与教授图鉴**：上过的课、逛过的社团、一起吃过的饭都会沉淀到人物簿，记录你们的初遇和每一次往来。
- **从搭话到心动**：约朋友去大渔湾干饭、夜跑、逛漫展、看音乐剧，随着好感升温解锁专属邀约，决定继续做朋友还是正式交往。

### 5. 肉鸽构筑、收集与文字多结局
- **校园小店、道具与周任务板**：收集和搭配各类趣味道具与临时增益，完成周目标拿额外奖励，让每一周目的构筑和节奏都各有玩法。
- **成就、校园足迹与生涯报告**：收录你解锁的节日、工作坊、奇遇和里程碑，通关后根据整局经历生成专属的文字生涯报告与多路线结局（平和校园、冲 GPA、冲科研、随性生活、校园恋爱等）。

### 6. 全屏衣柜、动态立绘与中英双语
- **19 位角色 / 21 套造型 + A–H 动态表情**：开局或随时可在全屏衣柜自由切换造型，大立绘与场景小人的服装、发型实时联动，表情会随剧情起伏和结算结果自动切换。
- **中英文一键切换**：支持英文与简体中文界面，离线自动存档，随时打开都能接着玩。

## 本地运行与构建

环境要求：**Flutter 3.32.8**、**JDK 17**、**Android SDK Platform 35**（Android 8.0 / API 26+）。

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

本项目游戏内角色半身立绘与 A–H 表情差分来自日本免费立绘素材站 **わたおび / わたおきば（Wataokiba）**（游戏内仅做头肩/中胸裁切适配，保留原画表情与异色差分）：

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
