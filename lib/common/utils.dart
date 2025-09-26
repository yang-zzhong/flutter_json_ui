import 'package:flutter/material.dart';

/// 将 CSS 格式的 margin/padding 字符串（如 "10px 20px 30px 40px"）转换为 Flutter EdgeInsets
///
/// 支持的单位目前只处理 px，如果你传入其它单位（如 em、rem、%），需要额外解析
/// 如果不带单位，默认按 px 处理（为了简便，可根据需求调整）
EdgeInsets? cssMarginPaddingToEdgeInsets(String cssValue) {
  // 去掉首尾空格
  cssValue = cssValue.trim();

  // 正则匹配数字和可能的 'px' 单位，例如：10px, 20, 30.5px
  final regex = RegExp(r'(\d+\.?\d*)\s*(px)?');
  final matches = regex
      .allMatches(cssValue)
      .map((m) {
        final valueStr = m.group(1)!;
        final isPx = m.group(2) != null; // 是否有 px 单位（其实可以忽略，统一按 px 处理）
        final value = double.tryParse(valueStr);
        return value;
      })
      .whereType<double>()
      .toList();

  if (matches.length == 0) {
    print('⚠️ 未解析到有效的数值: $cssValue');
    return null;
  }

  // 根据匹配到的数值个数生成对应的 EdgeInsets
  if (matches.length == 1) {
    final value = matches[0];
    return EdgeInsets.all(value);
  } else if (matches.length == 2) {
    final vertical = matches[0];
    final horizontal = matches[1];
    return EdgeInsets.symmetric(vertical: vertical, horizontal: horizontal);
  } else if (matches.length == 3) {
    final top = matches[0];
    final horizontal = matches[1];
    final bottom = matches[2];
    return EdgeInsets.only(
      top: top,
      right: horizontal,
      bottom: bottom,
      left: horizontal,
    );
  } else if (matches.length == 4) {
    final top = matches[0];
    final right = matches[1];
    final bottom = matches[2];
    final left = matches[3];
    return EdgeInsets.only(top: top, right: right, bottom: bottom, left: left);
  } else {
    print('⚠️ 不支持的数值数量（期望 1~4 个数值，实际 ${matches.length} 个）: $cssValue');
    return null;
  }
}
