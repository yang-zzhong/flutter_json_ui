import 'package:flutter_json_ui/widgets/builders/widget_builder.dart';

import '../../models/ui_node.dart';
import 'package:flutter/material.dart';

class TextareaBuilder extends UiBuilder {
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
    final label = node.label;
    final placeholder = node.placeholder;
    final controller = node.name != null
        ? builder.inputController(node.name!, node.value)
        : null;

    controller?.addListener(() {
      if (name != null && onValueChanged != null) {
        onValueChanged(name, controller.text);
      }
      if (onActionTriggered == null) {
        return;
      }
      node.action?.forEach((UIAction action) {
        if (action.trigger == ActionTrigger.input) {
          onActionTriggered(node, action, controller.text);
        }
      });
    });

    return TextField(
      controller: controller,
      maxLines: 5,
      decoration: InputDecoration(
        label: Text('$label', style: TextStyle(fontWeight: FontWeight.bold)),
        hintText: placeholder,
        border: OutlineInputBorder(),
      ),
    );
  }
}
