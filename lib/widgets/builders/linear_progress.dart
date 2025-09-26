import 'dart:math';

import 'package:flutter_json_ui/widgets/builders/widget_builder.dart';

import '../../models/ui_node.dart';
import 'package:flutter/material.dart';

class LinearProgress extends UiBuilder {
  @override
  Widget build(
    UiNode node,
    BuildContext context,
    UiBuilderManager builder, {
    Function(String, String?)? onValueChanged,
    ActionTriggered? onActionTriggered,
    Map<String, dynamic> values = const {},
  }) {
    final name = node.name;
    TextEditingController? controller;
    if (name != null) {
      controller = builder.inputController(name);
      controller.addListener(() {
        if (onValueChanged != null) {
          onValueChanged(name, controller!.text);
        }
        if (onActionTriggered == null) {
          return;
        }
        node.action?.forEach((action) {
          if (action.trigger == ActionTrigger.input) {
            onActionTriggered(node, action, controller!.text);
          }
        });
      });
    }
    double molecul = values[name] ?? node.value ?? 0.0;
    double total = node.total ?? 1.0;
    final value = min(molecul / total, 1.0);
    return LinearProgressIndicator(value: value);
  }
}
