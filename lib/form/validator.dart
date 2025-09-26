class Validators {
  static List<String> validateField(String? value,
      {bool? required, String? regexp, int? minLength}) {
    final errors = <String>[];

    if (required == true && (value == null || value.isEmpty)) {
      errors.add('此字段为必填项');
    }
    if (minLength != null && value != null && value.length < minLength) {
      errors.add('最少需要 $minLength 个字符');
    }
    if (regexp != null && value != null && value.isNotEmpty) {
      final regExp = RegExp(regexp);
      if (!regExp.hasMatch(value)) {
        errors.add('格式不符合要求');
      }
    }

    return errors;
  }
}
