import 'package:flutter/material.dart';

class ActionHandler {
  static void handleAction(
      String type, Map<String, dynamic> action, BuildContext context) {
    if (type == 'show_dialog') {
      final target = action['target'];
      // TODO: 查找对应 dialog 并弹出
    } else if (type == 'submit_form') {
      // TODO: 收集表单并触发回调
    }
  }
}
