library;

import 'package:flutter/material.dart';
import 'models/ui_node.dart';
import 'widgets/builders/widget_builder.dart';

/// Flutter JSON UI 表单组件入口
///
/// 传入符合规范的 JSON 结构，自动渲染对应的 Flutter 控件树
/// 支持输入、按钮、布局、条件等，可扩展表单校验、action 等
class JsonFormWidget extends StatefulWidget {
  final Map<String, dynamic> uiJson;
  final Function(Map<String, dynamic>)? onSubmit;
  final Function(Map<String, List<String>>)? onValidate;
  final UiBuilderManager? builder;

  const JsonFormWidget({
    super.key,
    required this.uiJson,
    this.onSubmit,
    this.onValidate,
    this.builder,
  });

  @override
  State<StatefulWidget> createState() => _JsonFormWidgetState();
}

class _JsonFormWidgetState extends State<JsonFormWidget> {
  // 表单字段值存储（name -> value）
  final Map<String, String?> formValues = {};

  UiBuilderManager builder = UiBuilderManager();

  UiNode? node;

  @override
  void initState() {
    builder = widget.builder ?? UiBuilderManager();
    initNodeAndValue();
    super.initState();
  }

  initNodeAndValue() {
    node = UiNode.fromJson(widget.uiJson);
    initNodeFormValue(node!);
  }

  initNodeFormValue(UiNode node) {
    if (node.name != null && node.value != null) {
      formValues[node.name!] = node.value;
    }
    node.children.forEach((UiNode n) {
      initNodeFormValue(n);
    });
  }

  @override
  void didUpdateWidget(covariant JsonFormWidget oldWidget) {
    if (oldWidget.uiJson != widget.uiJson) {
      setState(() {
        initNodeAndValue();
      });
    }
    if (oldWidget.builder != widget.builder && widget.builder != null) {
      builder = widget.builder!;
    }
    super.didUpdateWidget(oldWidget);
  }

  // 字段值变化回调
  void _onValueChanged(String name, String? value) {
    if (formValues[name] == value) {
      return;
    }
    setState(() {
      formValues[name] = value;
    });
  }

  void _onActionTriggered(
    UiNode triggerNode,
    UIAction action, [
    dynamic value,
  ]) {
    switch (action.type) {
      case 'show_dialog':
        final targetId = action.targetId;
        // 🔍 从所有节点中查找 id 匹配的 alert_dialog
        List<UiNode> dialogNodes = node!.children
            .where((node) => node.id == targetId)
            .toList();
        if (dialogNodes.isEmpty) {
          return;
        }
        final dialogNode = dialogNodes.first;
        if (dialogNode.type == 'alert_dialog') {
          _showAlertDialog(context: context, dialogNode: dialogNode);
          return;
        }
        debugPrint('⚠️ 未找到 id="$targetId" 的 alert_dialog');
        break;
      case 'hide_dialog':
        Navigator.of(context).maybePop();
        break;
      case 'submit_form':
        final values = formValues;
        debugPrint('🔥 提交表单：$values');
        widget.onSubmit?.call(values);
    }
  }

  // ✅ 新增：根据 alert_dialog 节点弹出对话框
  void _showAlertDialog({
    required BuildContext context,
    required UiNode dialogNode,
  }) {
    final title = dialogNode.title ?? '提示';
    final content = dialogNode.content ?? UiNode(type: 'text', text: '内容未定义');
    final buttonsRaw = dialogNode.buttons;
    List<Widget> buttons = [];
    for (var node in buttonsRaw ?? []) {
      Widget? widget = _buildNode(node, context);
      if (widget != null) {
        buttons.add(widget);
      }
    }
    if (buttons.isEmpty) {
      buttons.add(
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text("OK"),
        ),
      );
    }
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: _buildNode(content, context),
          actions: buttons,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (node == null) {
      return Container();
    }
    final widget = _buildNode(node!, context);
    if (widget != null) {
      return Material(child: _buildNode(node!, context));
    }
    return SizedBox();
  }

  Widget? _buildNode(UiNode node, BuildContext context) {
    return builder.build(
      node,
      context,
      onValueChanged: _onValueChanged,
      onActionTriggered: _onActionTriggered,
      values: formValues,
    );
  }
}
