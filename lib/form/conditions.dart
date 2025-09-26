class ConditionEvaluator {
  static bool shouldShow(
      Map<String, dynamic>? condition, Map<String, dynamic> formData) {
    if (condition == null) return true;
    // TODO: 解析 condition.field/operator/value 并计算是否显示
    return true;
  }
}
