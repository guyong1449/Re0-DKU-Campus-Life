# Flutter UI 维护与回归

- 状态壳负责控制器交互、防连点、路由与弹窗，不负责装饰绘制或自行计算数值。
- 展示板块接收强类型数据。报告数据记录、卡片、时间线与结局图鉴各有入口；新增逻辑不要堆回主壳。
- 动效放进对应的 `*_fx.dart`。检查 `TickerMode`、减少动效及 `dispose()`；保留已有静态小头像的行为。
- 道具短标签统一走 `formatConsumableModifierLabels`，属性与玩法术语复用 `CampusSharedCopy` / `CampusTerms`。概率、消耗与实得数值读引擎和结算单，不在页面重算。
- 新 UI 文件优先控制在 500–800 行；超过约 150 行且职责独立的模块优先拆开。迁移不得改既有对外类名、调用方 `import` 或 `ValueKey`。

## 回归命令

在 `flutter_app` 运行 `flutter analyze`。逻辑或结构改动后按影响范围跑下列定向组；发版前跑完整 `flutter test`。纯文案改动不必跑全量。窄屏改动至少检查中文和英文的 360 dp、1.3× 字号。

| 分组 | `flutter test` 后的参数 |
| --- | --- |
| 结算、金额、Hit | `test/campus_action_coordinator_test.dart test/campus_spark_context_test.dart test/campus_money_pipeline_test.dart` |
| UI 主流程 | `test/app_shell_test.dart test/roguelike_ui_flow_test.dart test/campus_activity_spark_ux_test.dart` |
| 报告、语言与线程 | `test/campus_career_report_test.dart test/localization_test.dart test/campus_isolate_monitor_test.dart` |
| 对话、倍率与立绘 | `test/campus_spark_breakdown_dialog_test.dart test/campus_stat_preview_framework_test.dart test/campus_portrait_reactions_test.dart` |
| 装备、商店与成就 | `test/campus_items_endings_regression_test.dart test/campus_shop_loadout_widget_test.dart test/campus_achievement_unlock_toast_test.dart` |

Dart 工作树换行由 `.gitattributes` 指定为 CRLF。不要在功能 PR 里对全仓执行换行重写。
