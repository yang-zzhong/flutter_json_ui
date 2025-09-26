import 'package:flutter/material.dart' hide RadioBuilder;
import 'package:flutter_json_ui/widgets/builders/empty_builder.dart';
import 'package:flutter_json_ui/widgets/builders/linear_progress.dart';

import '../../../models/ui_node.dart';
import 'box_builder.dart';
import 'input_builder.dart';
import 'textarea_builder.dart';
import 'select_builder.dart';
import 'radio_builder.dart';
import 'checkbox_builder.dart';
import 'button_builder.dart';
import 'datepicker_builder.dart';
import 'switch_builder.dart';
import 'image_builder.dart';
import 'video_builder.dart';
import 'text_builder.dart';
import 'markdown_builder.dart';

typedef ActionTriggered =
    Function(UiNode node, UIAction action, [dynamic value]);

abstract class UiBuilder {
  Widget? build(
    UiNode node,
    BuildContext context,
    UiBuilderManager manager, {
    Function(String, String?)? onValueChanged,
    ActionTriggered? onActionTriggered,
    Map<String, dynamic> values = const {},
  });

  Widget? buildContent(
    UiNode node,
    BuildContext context,
    UiBuilderManager manager, {
    Function(String, String?)? onValueChanged,
    ActionTriggered? onActionTriggered,
    Map<String, dynamic> values = const {},
  }) {
    if (node.content != null) {
      return manager.build(
        node.content!,
        context,
        onValueChanged: onValueChanged,
        onActionTriggered: onActionTriggered,
        values: values,
      );
    }
    if (node.text != null) {
      return manager.build(
        node.copyWith(type: "text"),
        context,
        onValueChanged: onValueChanged,
        onActionTriggered: onActionTriggered,
        values: values,
      );
    }
    return null;
  }
}

class UiBuilderManager {
  final Map<String, UiBuilder> _builders = {
    'box': BoxBuilder(),
    'input': InputBuilder(),
    'empty': EmptyBuilder(),
    'textarea': TextareaBuilder(),
    'select': SelectBuilder(),
    'radio': RadioBuilder(),
    'checkbox': CheckboxBuilder(),
    'button': ButtonBuilder(),
    'datepicker': DatepickerBuilder(),
    'switch': SwitchBuilder(),
    'image': ImageBuilder(),
    'video': VideoBuilder(),
    'text': TextBuilder(),
    'markdown': MarkdownBuilder(),
    'linear_progress': LinearProgress(),
  };

  final Map<String, TextEditingController> _inputControllers = {};

  UiBuilderManager();

  register(String name, UiBuilder builder) {
    _builders[name] = builder;
  }

  TextEditingController inputController(String name, [String? defaultValue]) {
    final controller = _inputControllers[name];
    if (controller != null) {
      return controller;
    }
    _inputControllers[name] = TextEditingController();
    if (defaultValue != null) {
      _inputControllers[name]!.text = defaultValue;
    }
    return _inputControllers[name]!;
  }

  Widget? build(
    UiNode node,
    BuildContext context, {
    required Function(String name, String? value)? onValueChanged,
    required ActionTriggered? onActionTriggered,
    Map<String, dynamic> values = const {},
  }) {
    if (!_shouldShowNode(node, values)) {
      return null;
    }
    final builder = _builders[node.type];
    if (builder == null) {
      return SizedBox();
    }
    return builder.build(
      node,
      context,
      this,
      onValueChanged: onValueChanged,
      onActionTriggered: onActionTriggered,
      values: values,
    );
  }

  /// 判断当前节点是否应该显示（基于 condition 配置）
  bool _shouldShowNode(UiNode node, Map<String, dynamic> values) {
    if (node.condition.isEmpty) {
      return true; // 没有条件，默认显示
    }
    for (var i = 0; i < node.condition.length; i++) {
      final actual = values[node.condition[i].field];
      if (!node.condition[i].isOK(actual)) {
        return false;
      }
    }
    return true;
  }
}
