import 'package:flutter_json_ui/widgets/builders/widget_builder.dart';

import '../../models/ui_node.dart';
import 'package:flutter/material.dart';

class VideoBuilder extends UiBuilder {
  @override
  Widget build(
    UiNode node,
    BuildContext context,
    UiBuilderManager builder, {
    Function(String, String?)? onValueChanged,
    ActionTriggered? onActionTriggered,
    Map<String, dynamic> values = const {},
  }) {
    return Text('Video 待实现 (${node.name})');
  }
}
