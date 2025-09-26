import 'package:flutter_json_ui/common/utils.dart';

import '../../models/ui_node.dart';
import './widget_builder.dart';
import 'package:flutter/material.dart';

class BoxBuilder extends UiBuilder {
  @override
  Widget? build(
    UiNode node,
    BuildContext context,
    UiBuilderManager builder, {
    Function(String, String?)? onValueChanged,
    ActionTriggered? onActionTriggered,
    Map<String, dynamic> values = const {},
  }) {
    final display = node.display ?? Display.natural;
    final children = node.children;
    final margin = _parseEdgeInsets(node.margin);
    final padding = _parseEdgeInsets(node.padding);
    final childMargin = _parseEdgeInsets(node.childMargin);
    final childPadding = _parseEdgeInsets(node.childPadding);
    List<Widget> widgets = [];
    for (var child in children) {
      Widget? widget = builder.build(
        child,
        context,
        onValueChanged: onValueChanged,
        onActionTriggered: onActionTriggered,
        values: values,
      );
      if (widget == null) {
        continue;
      }
      if (childPadding == null && childMargin == null) {
        widgets.add(widget);
        continue;
      }
      widgets.add(
        Container(margin: childMargin, padding: childPadding, child: widget),
      );
    }

    Widget child;
    switch (display) {
      case Display.row:
        child = Row(children: widgets);
        break;
      case Display.column:
        child = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: widgets,
        );
        break;
      case Display.flex:
      default:
        child = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: widgets,
        );
        break;
    }

    child = Container(margin: margin, padding: padding, child: child);

    if (!node.containAction(ActionTrigger.tap) && onActionTriggered != null) {
      return child;
    }
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          for (UIAction a in (node.action ?? [])) {
            if (a.trigger == ActionTrigger.tap) {
              onActionTriggered!(node, a);
            }
          }
        },
        child: child,
      ),
    );
  }

  EdgeInsets? _parseEdgeInsets(String? margin) {
    if (margin == null || margin == "") {
      return null;
    }
    return cssMarginPaddingToEdgeInsets(margin);
  }
}
