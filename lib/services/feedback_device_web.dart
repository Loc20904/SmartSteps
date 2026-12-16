// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

String browserFamily() {
  final agent = html.window.navigator.userAgent;
  for (final item in {
    'Edg': 'Edge',
    'Firefox': 'Firefox',
    'FxiOS': 'Firefox',
    'SamsungBrowser': 'Samsung Internet',
    'Chrome': 'Chrome',
    'CriOS': 'Chrome',
    'Safari': 'Safari',
  }.entries) {
    if (agent.contains(item.key)) return item.value;
  }
  return 'Khác';
}
