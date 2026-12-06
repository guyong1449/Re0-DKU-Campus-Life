# flutter_app

《从零开始的 DKU AMCS 生活》（DKU AMCS Life from Zero）的 Flutter 工程目录。

完整的玩法介绍、并发架构说明、角色立绘署名与文档导航已统一整合至仓库根目录的 [`README.md`](../README.md)。

## 常用命令

```sh
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release
```

发布构建默认使用本地调试证书；如需自有签名，可通过环境变量 `CS306_SIGNING_STORE` 与 `CS306_SIGNING_PASSWORD` 指定含 `cs306` 别名的 PKCS12 证书库。
