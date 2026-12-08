# flutter_app

《从零开始的 DKU AMCS 生活》（DKU AMCS Life from Zero）的 Flutter 工程目录。

完整的玩法介绍、角色立绘署名与文档导航已统一整合至仓库根目录的 [`README.md`](../README.md)。

## 常用命令

```sh
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release
```

发布构建默认使用本地调试证书；如需自有签名，可通过环境变量 `CS306_SIGNING_STORE` 与 `CS306_SIGNING_PASSWORD` 指定含 `cs306` 别名的 PKCS12 证书库。

## 游戏音频

- 页面向 [`CampusAudio`](lib/ui/campus_audio.dart) 请求一种用途，例如确认进入、成功检定或普通入包。购买和掉落复用同一份入包音色。新周提示音与背景音乐各自触发。
- [`campus_audio_catalog.dart`](lib/ui/campus_audio_catalog.dart) 集中定义背景音乐和音效的文件与音量。换音效时改所属条目，把新文件放入 `assets/audio/` 并补充[素材署名](assets/audio/CREDITS.md)。同一条用途的所有页面会一起生效。
- 播放器统一处理静音、前后台、短音效播放和场景切歌。普通页面沿用日常曲，指定场景进入和退出时淡出、淡入，回到日常从原播放位置继续。
