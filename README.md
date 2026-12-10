# 从零开始的 DKU AMCS 生活 · DKU AMCS Life from Zero

[中文](#cn) · [English](#en) · [下载 APK / Download APK](https://github.com/guyong1449/dku-amcs-campus-life/releases/tag/android-v2.4.5-build57)

<a id="cn"></a>

## 中文

周三下午空出来了。去实验室跑个基线，约同学去大渔湾吃饭，还是回宿舍补觉？这是一个用 Flutter 做的 CS-306 期末项目。校园生活可以离线玩，日程由你排。

**安卓版 v2.4.5（build 57）** 适用于 Android 8.0 及以上。 [下载 APK](https://github.com/guyong1449/dku-amcs-campus-life/releases/download/android-v2.4.5-build57/CS306_AMCS_Life_v2.4.5_build57.apk)

- **开学先选人。** 21 位内置角色都可以选。黑发与白发的浴衣男生和女生各是一位独立角色。
- **挑个适合你的学期。** 7 周快局适合先玩一轮。24 周完整局留出了更多时间选课、做科研、跑社团和约朋友。
- **给日程留点空。** 活动有小人演出，商店装备和连续行动会影响火花。跟谁常见面、把时间花在哪儿，也会带你走向不同结局。
- **玩到一半随时接着来。** 游戏支持中英文切换和本地存档。

<a id="en"></a>

## English

Your Wednesday afternoon just opened up. Run a baseline in the lab, grab dinner with a friend at Dayu Bay, or catch up on sleep? This CS-306 final project is an offline campus life game built with Flutter. The schedule is yours.

**Android v2.4.5 (build 57)** runs on Android 8.0 or later. [Download the APK](https://github.com/guyong1449/dku-amcs-campus-life/releases/download/android-v2.4.5-build57/CS306_AMCS_Life_v2.4.5_build57.apk)

- **Pick a student.** Play as any of the 21 built-in characters. The dark-haired and white-haired yukata boys and girls are four separate characters.
- **Pick your pace.** Try a 7-week sprint, or take 24 weeks to make room for courses, research, clubs, and friends.
- **Leave a little room in your schedule.** Animated students act out campus events. Gear and streaks affect Spark, and the people you see and the things you make time for shape your ending.
- **Pick up where you left off.** The game saves locally and supports Chinese and English.

## 源码与本地运行 · Source and local setup

安装 Flutter 3.32.8 后，检出发布标签并在 `flutter_app` 运行。

With Flutter 3.32.8 installed, check out the release tag and run these commands in `flutter_app`.

```sh
git checkout android-v2.4.5-build57
cd flutter_app
flutter pub get
flutter run
```

[发布源码 / Release source](https://github.com/guyong1449/dku-amcs-campus-life/tree/android-v2.4.5-build57) · [Android 构建说明 / Android build guide](https://github.com/guyong1449/dku-amcs-campus-life/blob/android-v2.4.5-build57/flutter_app/README.md)

## 素材与鸣谢 · Credits

角色立绘来自わたおきば（Wataokiba）。感谢音乐、音效、字体及 Flutter 开源项目的作者。

Character portraits are by Wataokiba. Thanks to the music, sound, font, and Flutter project authors.

[立绘及原作链接 / Portrait credits](https://github.com/guyong1449/dku-amcs-campus-life/blob/android-v2.4.5-build57/flutter_app/assets/ui/WATAOKIBA-credits.txt) · [角色名单 / Character roster](https://github.com/guyong1449/dku-amcs-campus-life/blob/android-v2.4.5-build57/docs/WATAOKIBA-portraits.md) · [音频署名 / Audio credits](https://github.com/guyong1449/dku-amcs-campus-life/blob/android-v2.4.5-build57/flutter_app/assets/audio/CREDITS.md) · [字体许可 / Font license](https://github.com/guyong1449/dku-amcs-campus-life/blob/android-v2.4.5-build57/flutter_app/assets/fonts/CampusTitle-OFL.txt) · [Flutter Games Toolkit](https://github.com/flutter/games)
