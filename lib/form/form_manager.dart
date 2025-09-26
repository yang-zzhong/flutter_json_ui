class FormManager {
  final Map<String, String?> _fields = {};

  void registerField(String name) {
    if (!_fields.containsKey(name)) {
      _fields[name] = '';
    }
  }

  void setFieldValue(String name, String? value) {
    if (_fields.containsKey(name)) {
      _fields[name] = value;
    }
  }

  Map<String, dynamic> collectValues() {
    return Map.fromEntries(
        _fields.entries.map((e) => MapEntry(e.key, e.value ?? '')));
  }

  Map<String, List<String>> validate() {
    // TODO: 实现校验逻辑（调用 validators.dart）
    return {};
  }
}
