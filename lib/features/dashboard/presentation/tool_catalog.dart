import 'package:flutter/material.dart';

class Tool {
  final String key, route;
  final IconData icon;
  const Tool(this.key, this.route, this.icon);
}

const tools = [
  Tool('calculator', '/calculator', Icons.calculate),
  Tool('percentage', '/percentage', Icons.percent),
  Tool('area', '/area', Icons.square_foot),
  Tool('volume', '/volume', Icons.view_in_ar),
  Tool('currency', '/exchange', Icons.currency_exchange),
  Tool('gold', '/gold', Icons.diamond),
  Tool('shareholder', '/shareholder', Icons.groups),
  Tool('distance', '/distance', Icons.straighten),
];

const topicIcons = <String, IconData>{
  'calculator': Icons.calculate,
  'percentage': Icons.percent,
  'distance': Icons.straighten,
  'currency': Icons.currency_exchange,
  'gold': Icons.diamond,
  'area': Icons.square_foot,
  'volume': Icons.view_in_ar,
  'shareholder': Icons.groups,
};

Tool? toolFor(String key) {
  for (final t in tools) {
    if (t.key == key) return t;
  }
  return null;
}
