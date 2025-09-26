import 'package:flutter/foundation.dart';
import 'package:flutter_json_ui/models/condition.dart';

// ======================
// Operator Enum & Helpers
// ======================

enum ActionTrigger { tap, input }

extension ActionTriggerExtension on ActionTrigger {
  String get name {
    return this.toString().split('.').last;
  }

  static ActionTrigger fromName(String? name) {
    return ActionTrigger.values.firstWhere(
      (e) => e.name == name,
      orElse: () => ActionTrigger.tap,
    );
  }
}

// ======================
// Display Enum & Helpers
// ======================

enum Display { row, column, natural, flex }

extension DisplayExtension on Display {
  String get name {
    return this.toString().split('.').last;
  }

  static Display fromName(String name) {
    return Display.values.firstWhere((e) {
      final s = e.name;
      return s == name;
    }, orElse: () => Display.column);
  }
}

// ======================
// Option Model
// ======================

class Option {
  final String name;
  final String label;
  final String value;
  final bool selected;

  Option({
    required this.name,
    required this.label,
    required this.value,
    required this.selected,
  });

  Map<String, dynamic> toJson() {
    return {'name': name, 'label': label, 'value': value, 'selected': selected};
  }

  factory Option.fromJson(Map<String, dynamic> json) {
    return Option(
      name: json['name'] ?? '',
      label: json['label'] ?? '',
      value: json['value'] ?? '',
      selected: json['selected'] ?? false,
    );
  }

  Option copyWith({
    String? name,
    String? label,
    String? value,
    bool? selected,
  }) {
    return Option(
      name: name ?? this.name,
      label: label ?? this.label,
      value: value ?? this.value,
      selected: selected ?? this.selected,
    );
  }
}

// ======================
// Action Model
// ======================

class UIAction {
  final String type;
  final String? targetId;
  final ActionTrigger trigger;

  UIAction({
    required this.type,
    this.trigger = ActionTrigger.tap,
    this.targetId,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'target_id': targetId, // snake_case
      'trigger': trigger,
    };
  }

  factory UIAction.fromJson(Map<String, dynamic> json) {
    return UIAction(
      type: json['type'] ?? '',
      targetId: json['target_id'], // snake_case
      trigger: json['trigger'] != null
          ? ActionTriggerExtension.fromName(json['trigger'])
          : ActionTrigger.tap,
    );
  }

  UIAction copyWith({String? type, String? targetId}) {
    return UIAction(
      type: type ?? this.type,
      targetId: targetId ?? this.targetId,
    );
  }
}

enum InputStyle { outline, underline }

extension InputStyleExtension on InputStyle {
  String get name {
    return this.toString().split('.').last;
  }

  static InputStyle fromName(String name) {
    return InputStyle.values.firstWhere((e) {
      final s = e.name;
      return s == name;
    }, orElse: () => InputStyle.underline);
  }
}

// ======================
// UiNode Model (Main)
// ======================

class UiNode {
  final String type;
  final List<Option>? options;
  final Display? display;
  final String? id;
  final String? placeholder;
  final String? text;
  final String? regexp;
  final bool? isRequired; // JSON: required
  final String? label;
  final String? name;
  final double? total;
  final dynamic value;
  final List<UIAction>? action;
  final List<UiNode> children;
  final List<Condition> condition;
  final String? margin;
  final String? padding;
  final String? borderRadius; // JSON: border_radius
  final String? childMargin; // JSON: child_margin
  final String? childPadding; // JSON: child_padding

  final String? title;
  final UiNode? content;
  final List<UiNode>? buttons;

  final String? inputType; // JSON: input_type
  final InputStyle? inputStyle; // JSON: input_style
  final int? maxLines; // JSON: max_lines
  final int? minLines; // JSON: min_lines

  final String? buttonType; // JSON: button_type

  UiNode({
    required this.type,
    this.options,
    this.display,
    this.id,
    this.placeholder,
    this.text,
    this.regexp,
    this.isRequired,
    this.label,
    this.name,
    this.value,
    this.action,
    this.children = const [],
    this.condition = const [],
    this.margin,
    this.padding,
    this.borderRadius,
    this.childMargin,
    this.childPadding,
    this.content,
    this.title,
    this.buttons,
    this.inputType,
    this.buttonType,
    this.total,
    this.inputStyle,
    this.maxLines,
    this.minLines,
  });

  // =========================
  // Deserialize from Snake Case JSON
  // =========================

  factory UiNode.fromJson(Map<String, dynamic> json) {
    return UiNode(
      type: json['type'] ?? '',
      options: json['options'] != null
          ? (json['options'] as List).map((e) => Option.fromJson(e)).toList()
          : null,
      display: json['display'] != null
          ? DisplayExtension.fromName(json['display'])
          : null,
      id: json['id'],
      placeholder: json['placeholder'],
      text: json['text'],
      regexp: json['regexp'],
      isRequired: json['required'], // ✅ snake_case
      label: json['label'],
      name: json['name'],
      value: json['value'],
      title: json['title'],
      total: json['total'],
      maxLines: json['max_lines'],
      minLines: json['min_lines'],
      inputStyle: json['input_style'] != null
          ? InputStyleExtension.fromName(json['input_style'])
          : null,
      inputType: json['input_type'],
      buttons: (json['buttons'] as List<dynamic>?)
          ?.map((e) => UiNode.fromJson(e))
          .toList(),
      content: json['content'] != null
          ? UiNode.fromJson(json['content'])
          : null,
      action: (json['action'] as List<dynamic>?)
          ?.map((e) => UIAction.fromJson(e))
          .toList(),
      children:
          (json['children'] as List<dynamic>?)
              ?.map((e) => UiNode.fromJson(e))
              .toList() ??
          [],
      condition:
          (json['condition'] as List<dynamic>?)
              ?.map((e) => Condition.fromJson(e))
              .toList() ??
          [],
      margin: json['margin'],
      padding: json['padding'],
      buttonType: json['button_type'],
      borderRadius: json['border_radius'], // ✅ snake_case
      childMargin: json['child_margin'], // ✅ snake_case
      childPadding: json['child_padding'], // ✅ snake_case
    );
  }

  // =========================
  // Serialize to Snake Case JSON
  // =========================

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'options': options?.map((e) => e.toJson()).toList(),
      'display': display?.name,
      'id': id,
      'placeholder': placeholder,
      'total': total,
      'text': text,
      'regexp': regexp,
      'input_type': inputType,
      'required': isRequired, // ✅ snake_case
      'label': label,
      'name': name,
      'value': value,
      'action': action?.map((e) => e.toJson()).toList(),
      'children': children.map((e) => e.toJson()).toList(),
      'condition': condition.map((e) => e.toJson()).toList(),
      'margin': margin,
      'padding': padding,
      'title': title,
      'max_lines': maxLines,
      'min_lines': minLines,
      'input_style': inputStyle?.name,
      'buttons': buttons?.map((e) => e.toJson()).toList(),
      'content': content?.toJson(),
      'button_type': buttonType,
      'border_radius': borderRadius, // ✅ snake_case
      'child_margin': childMargin, // ✅ snake_case
      'child_padding': childPadding, // ✅ snake_case
    };
  }

  // =========================
  // CopyWith
  // =========================

  UiNode copyWith({
    String? type,
    List<Option>? options,
    Display? display,
    String? id,
    String? placeholder,
    String? text,
    String? regexp,
    bool? isRequired,
    String? label,
    String? name,
    dynamic value,
    List<UIAction>? action,
    List<UiNode>? children,
    List<Condition>? condition,
    String? margin,
    String? padding,
    String? borderRadius,
    String? childMargin,
    String? childPadding,
    UiNode? content,
    String? title,
    List<UiNode>? buttons,
    String? buttonType,
    String? inputType,
    InputStyle? inputStyle,
    int? maxLines,
    int? minLines,
  }) {
    return UiNode(
      type: type ?? this.type,
      options: options ?? this.options,
      display: display ?? this.display,
      id: id ?? this.id,
      placeholder: placeholder ?? this.placeholder,
      text: text ?? this.text,
      regexp: regexp ?? this.regexp,
      isRequired: isRequired ?? this.isRequired,
      label: label ?? this.label,
      name: name ?? this.name,
      value: value ?? this.value,
      inputType: inputType ?? this.inputType,
      action: action ?? this.action,
      children: children ?? this.children,
      condition: condition ?? this.condition,
      margin: margin ?? this.margin,
      padding: padding ?? this.padding,
      borderRadius: borderRadius ?? this.borderRadius,
      childMargin: childMargin ?? this.childMargin,
      childPadding: childPadding ?? this.childPadding,
      content: content ?? this.content,
      title: title ?? this.title,
      buttons: buttons ?? this.buttons,
      buttonType: buttonType ?? this.buttonType,
      inputStyle: inputStyle ?? this.inputStyle,
      maxLines: maxLines ?? this.maxLines,
      minLines: minLines ?? this.minLines,
    );
  }

  @override
  String toString() => 'UiNode(type: $type, label: $label)';

  containAction(ActionTrigger trigger) {
    if (action == null) {
      return false;
    }
    for (var a in action!) {
      if (a.trigger == trigger) {
        return true;
      }
    }
    return false;
  }
}
