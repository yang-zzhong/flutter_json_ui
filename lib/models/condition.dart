enum Operator {
  greaterThan,
  lessThan,
  greaterThanEqual,
  lessThanEqual,
  inValue,
  notInValue,
  equal,
  notEqual,
  startsWith,
  endsWith,
  match,
  notMatch,
  presence,
  absence,
  contains,
  notContains,
}

extension OperatorExtension on Operator {
  String get name {
    return this.toString().split('.').last;
  }

  static Map<String, Operator> stringToOperator = {
    // equal
    "=": Operator.equal,
    "equals": Operator.equal,
    "==": Operator.equal,

    // not equal
    "!=": Operator.notEqual,
    "not_equals": Operator.notEqual,
    "<>": Operator.notEqual,

    // greater than
    ">": Operator.greaterThan,
    "greater_than": Operator.greaterThan,

    // less than
    "<": Operator.lessThan,
    "less_than": Operator.lessThan,

    // greater than or equal
    ">=": Operator.greaterThanEqual,
    "greater_than_equal": Operator.greaterThanEqual,
    "=>": Operator.greaterThanEqual, // 注意：这种写法不常见，但有时可能被使用
    // less than or equal
    "<=": Operator.lessThanEqual,
    "less_than_equal": Operator.lessThanEqual,
    "=<": Operator.lessThanEqual, // 同上，非标准但有时可见
    // starts with
    "starts_with": Operator.startsWith,

    // ends with
    "ends_with": Operator.endsWith,

    // contains
    "contains": Operator.contains,

    "in": Operator.inValue,

    // not contains
    "not_contains": Operator.notContains,
    "not_in": Operator.notInValue,

    // matches (e.g., regex)
    "match": Operator.match,

    // does not match
    "not_match": Operator.notMatch,

    // presence (field is not null / has a value)
    "presence": Operator.presence,

    // absence (field is null / does not exist)
    "absence": Operator.absence,
  };

  static Operator? fromName(String name) {
    return stringToOperator[name];
  }
}

typedef ConditionEvaluator = bool Function(String?, dynamic);

// ======================
// Condition Model
// ======================

class Condition {
  final String field;
  final Operator? operator;
  final dynamic value;

  Condition({required this.field, required this.operator, this.value});

  Map<String, dynamic> toJson() {
    return {'field': field, 'operator': operator?.name, 'value': value};
  }

  factory Condition.fromJson(Map<String, dynamic> json) {
    return Condition(
      field: json['field'] ?? '',
      operator: OperatorExtension.fromName(json['operator'] ?? 'equal'),
      value: json['value'],
    );
  }

  Condition copyWith({String? field, Operator? operator, dynamic value}) {
    return Condition(
      field: field ?? this.field,
      operator: operator ?? this.operator,
      value: value ?? this.value,
    );
  }

  bool isOK(dynamic actual) {
    ConditionEvaluator evaluator = _parseOperator(operator);
    return evaluator(actual, value);
  }

  ConditionEvaluator _parseOperator(Operator? operator) {
    switch (operator) {
      case Operator.equal:
        return (actual, expected) =>
            _stringValue(actual) == _stringValue(expected);
      case Operator.notEqual:
        return (actual, expected) =>
            _stringValue(actual) != _stringValue(expected);
      case Operator.contains:
        return (actual, expected) {
          if (actual == null) {
            return false;
          }
          if (expected is List || expected is String) {
            return expected.contains(actual);
          }
          return false;
        };
      case Operator.startsWith:
        return (actual, expected) =>
            _stringValue(
              actual,
            )?.toLowerCase().startsWith(_stringValue(expected).toLowerCase()) ??
            false;
      case Operator.endsWith:
        return (actual, expected) =>
            _stringValue(
              actual,
            )?.toLowerCase().endsWith(_stringValue(expected).toLowerCase()) ??
            false;
      case Operator.greaterThan:
        return (actual, expected) {
          final a = double.tryParse(_stringValue(actual));
          final b = double.tryParse(_stringValue(expected));
          return a != null && b != null && a > b;
        };
      case Operator.greaterThanEqual:
        return (actual, expected) {
          final a = double.tryParse(_stringValue(actual));
          final b = double.tryParse(_stringValue(expected));
          return a != null && b != null && a >= b;
        };
      case Operator.lessThan:
        return (actual, expected) {
          final a = double.tryParse(_stringValue(actual));
          final b = double.tryParse(_stringValue(expected));
          return a != null && b != null && a < b;
        };
      case Operator.lessThanEqual:
        return (actual, expected) {
          final a = double.tryParse(_stringValue(actual));
          final b = double.tryParse(_stringValue(expected));
          return a != null && b != null && a <= b;
        };
      case Operator.match:
        return (actual, expected) {
          if (actual == null) {
            return false;
          }
          final regExp = RegExp(expected);
          return regExp.hasMatch(actual);
        };
      case Operator.absence:
        return (actual, expected) {
          return actual == null;
        };
      case Operator.presence:
        return (actual, expected) {
          return actual != null;
        };
      default:
        print('⚠️ 未知的 operator: $operator，将默认显示控件');
        return (actual, expected) => true;
    }
  }

  /// 将任意值转换为字符串形式（用于大部分文本比较）
  String _stringValue(dynamic value) {
    if (value == null) return "";
    return value.toString().trim();
  }
}
