import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// One screen in one state, such as a list without items.
class ScreenExample {
  const ScreenExample({required this.name, required this.screen, this.prepare});

  /// Also the file name of the picture, so use something like `home-empty`.
  final String name;

  final Widget screen;

  /// Brings the screen into its state after it is shown, such as a tap that opens a dialog.
  final Future<void> Function(WidgetTester tester)? prepare;
}
