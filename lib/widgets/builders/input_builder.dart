import 'package:flutter_json_ui/widgets/builders/widget_builder.dart';

import '../../models/ui_node.dart';
import 'package:flutter/material.dart';

class InputBuilder extends UiBuilder {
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
    final placeholder = node.placeholder;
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

    Widget? label = buildContent(
      node.copyWith(text: node.label),
      context,
      builder,
      onActionTriggered: onActionTriggered,
      onValueChanged: onValueChanged,
      values: values,
    );

    return TextField(
      controller: controller,
      key: node.name != null ? ValueKey(node.name) : null,
      maxLines: node.maxLines,
      minLines: node.minLines,
      keyboardType: node.inputType == null
          ? TextInputType.values.firstWhere(
              (v) => "$v" == node.inputType,
              orElse: () => TextInputType.text,
            )
          : null,
      decoration: InputDecoration(
        label: label,
        hintText: placeholder,
        border: node.inputStyle == InputStyle.outline
            ? OutlineInputBorder()
            : null,
      ),
    );
  }
}
