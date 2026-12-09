/// ============================================================================
/// 兜底策略与边界总表（Campus Fallback Policy — 开发期零静默兜底规范）
/// ============================================================================
///
/// 【开发阶段铁律】
/// 本项目禁止在业务/剧情/场景/数值代码中散落“静默兜底”（如未知 ID 偷偷画成图书馆、
/// 拼错属性名按 50 算、缺标题塞“校园一隅”、缺文案塞通用句等）。
/// 任何配置缺失、拼写错误、漏注册都必须立即调用 [failMissingConfig] 抛出 [StateError]，
/// 让问题在开发和测试阶段当场暴露。
///
/// 【唯一允许保留的 4 类“保护边界”（均非静默掩盖 Bug）】
/// 1. 数值护栏（Stat Guard）：精力封顶与非负钳位（`clampEnergy`）。
/// 2. 概率护栏（Chance Guard）：风险成功率与火花概率钳位（`clampChance`）。
/// 3. 首次计数（Zero Init）：首次读取尚未写入的计数器按 0 起算（`counterOrZero`）。
/// 4. 历史旧档兼容（Legacy Save）：仅限读档反序列化，且必须在代码处显式标注
///    `// FALLBACK_POLICY[legacy-save]: <原因>`，便于发版前统一审计或清理。
/// ============================================================================
library campus_fallback_policy;

class CampusFallbackPolicy {
  const CampusFallbackPolicy._();

  /// 开发期统一 Fail-Fast 入口：凡是配置缺失、ID 拼错、场景/文案漏注册，
  /// 必须走这里直接抛 [StateError]，禁止静默替换成默认值。
  static Never failMissingConfig(String domain, String detail) {
    throw StateError('[FailFast:$domain] $detail');
  }

  /// 【显式兜底边界 1：数值护栏】精力钳位到 [0, maxEnergy]。
  static int clampEnergy(int value, int maxEnergy) =>
      value.clamp(0, maxEnergy);

  /// 【显式兜底边界 2：概率护栏】概率钳位到 [minChance, maxChance]。
  static double clampChance(double value, double minChance, double maxChance) =>
      value.clamp(minChance, maxChance);

  /// 【显式兜底边界 3：首次计数】尚未初始化的计数器默认从 0 起算。
  static int counterOrZero(Map<String, int> counters, String key) =>
      counters[key] ?? 0;
}
