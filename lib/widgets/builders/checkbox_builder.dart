import 'package:flutter_json_ui/widgets/builders/widget_builder.dart';

import '../../models/ui_node.dart';
import 'package:flutter/material.dart';

class CheckboxBuilder extends UiBuilder {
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
    final selectedValues = <String>{};
    final label = buildContent(
      node.copyWith(text: node.label),
      context,
      builder,
      onActionTriggered: onActionTriggered,
      onValueChanged: onValueChanged,
      values: values,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) label,
          ...options.map((opt) {
            return Row(
              children: [
                Checkbox(
                  value: selectedValues.contains(opt.value),
                  onChanged: (checked) {
                    if (checked == true) {
                      selectedValues.add(opt.value);
                    } else {
                      selectedValues.remove(opt.value);
                    }
                    if (name != null && onValueChanged != null) {
                      onValueChanged(name, selectedValues.join(','));
                    }
                  },
                ),
                Text(opt.label),
              ],
            );
          }),
        ],
      ),
    );
  }
}
