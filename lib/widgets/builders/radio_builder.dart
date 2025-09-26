import 'package:flutter_json_ui/widgets/builders/widget_builder.dart';

import '../../models/ui_node.dart';
import 'package:flutter/material.dart';

class RadioBuilder extends UiBuilder {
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
    final options = node.options ?? [];
    String? selectedValue = values[name];

    Widget? label = buildContent(
      node.copyWith(text: node.label),
      context,
      builder,
      onActionTriggered: onActionTriggered,
      onValueChanged: onValueChanged,
      values: values,
    );
    List<Widget> children = [
      if (label != null) label,
      ...options.map((opt) {
        return RadioGroup(
          groupValue: selectedValue,
          onChanged: (value) {
            selectedValue = value;
            if (name != null && onValueChanged != null) {
              onValueChanged(name, value);
            }
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Radio<String>(value: opt.value),
              Text(opt.label),
            ],
          ),
        );
      }),
    ];
    switch (node.display) {
      case Display.column:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        );
      case Display.row:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        );
      default:
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: children,
        );
    }
  }
}
