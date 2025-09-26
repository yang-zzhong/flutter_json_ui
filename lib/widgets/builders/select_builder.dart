import 'package:flutter_json_ui/widgets/builders/widget_builder.dart';

import '../../models/ui_node.dart';
import 'package:flutter/material.dart';

class SelectBuilder extends UiBuilder {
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
    String? currentValue = values[name];

    Widget? label = buildContent(
      node.copyWith(text: node.label),
      context,
      builder,
      onActionTriggered: onActionTriggered,
      onValueChanged: onValueChanged,
      values: values,
    );

    final items = node.options?.map((opt) {
      return DropdownMenuItem(value: opt.value, child: Text(opt.label));
    }).toList();

    return DropdownButtonFormField(
      initialValue: currentValue,
      items: items,
      onChanged: (value) {
        currentValue = value;
        if (name != null && onValueChanged != null) onValueChanged(name, value);
      },
      decoration: InputDecoration(
        label: label,
        border: node.inputStyle == InputStyle.outline
            ? OutlineInputBorder()
            : null,
      ),
    );
  }
}
