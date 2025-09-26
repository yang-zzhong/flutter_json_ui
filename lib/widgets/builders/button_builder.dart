import 'package:flutter_json_ui/widgets/builders/widget_builder.dart';
import 'package:flutter_json_ui/widgets/icons_helper.dart';

import '../../models/ui_node.dart';
import 'package:flutter/material.dart';

class ButtonBuilder extends UiBuilder {
  @override
  Widget? build(
    UiNode node,
    BuildContext context,
    UiBuilderManager builder, {
    Function(String, String?)? onValueChanged,
    ActionTriggered? onActionTriggered,
    Map<String, dynamic> values = const {},
  }) {
    onPressed() {
      if (onActionTriggered == null) {
        return;
      }
      node.action?.forEach((UIAction action) {
        if (action.trigger == ActionTrigger.tap) {
          onActionTriggered(node, action);
        }
      });
    }

    switch (node.buttonType) {
      case "text":
        return TextButton(
          onPressed: onPressed,
          child:
              buildContent(
                node.copyWith(text: node.label),
                context,
                builder,
                onValueChanged: onValueChanged,
                onActionTriggered: onActionTriggered,
                values: values,
              ) ??
              Container(),
        );
      case "icon":
        if (node.label == null) {
          return null;
        }
        IconData? iconData = getIconUsingPrefix(name: node.label!);
        return IconButton(onPressed: onPressed, icon: Icon(iconData));
      case 'elevated':
      default:
        return ElevatedButton(
          onPressed: onPressed,
          child:
              buildContent(
                node.copyWith(text: node.label),
                context,
                builder,
                onValueChanged: onValueChanged,
                onActionTriggered: onActionTriggered,
                values: values,
              ) ??
              Container(),
        );
    }
  }
}
