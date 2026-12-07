import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '__MATERIAL__';

import 'screen_catalog.dart';
import 'screen_example.dart';

/// Shows screens of the catalog in a test, with the real fonts and on a phone-sized view.
class ScreenStage {
  ScreenStage(this._tester);

  static const phone = Size(390, 844);
  static const smallPhone = Size(360, 640);
  static const largeText = 2.0;

  final WidgetTester _tester;
  final _boundaryKey = GlobalKey();

  /// Without this, tests draw boxes instead of letters and icons, and text is too wide.
  static Future<void> loadFonts() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    final families = <String>{};
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final family = entry['family'] as String;
      families.add(family);
      final loader = FontLoader(family);
      for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
    if (!families.contains('Roboto')) {
      await _loadRobotoFromFlutter();
    }
  }

  /// Android's own font is not part of the app, but Flutter has a copy.
  static Future<void> _loadRobotoFromFlutter() async {
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    final folder = Directory('$flutterRoot/bin/cache/artifacts/material_fonts');
    if (flutterRoot == null || !folder.existsSync()) {
      return;
    }
    final loader = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      final file = File('${folder.path}/Roboto-$weight.ttf');
      if (file.existsSync()) {
        loader.addFont(file.readAsBytes().then(ByteData.sublistView));
      }
    }
    await loader.load();
  }

  Future<void> show(
    ScreenExample example, {
    ThemeMode themeMode = ThemeMode.light,
    double textScale = 1,
    Size size = phone,
  }) async {
    _tester.view.devicePixelRatio = 1;
    _tester.view.physicalSize = size;
    _tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(_tester.view.reset);
    addTearDown(_tester.platformDispatcher.clearTextScaleFactorTestValue);

    // The new key starts the app again, so an open dialog does not stay for the next picture.
    await _tester.pumpWidget(
      RepaintBoundary(
        key: _boundaryKey,
        child: KeyedSubtree(key: UniqueKey(), child: buildAppAround(example.screen, themeMode)),
      ),
    );
    await _waitForScreen();
    if (example.prepare case final prepare?) {
      await prepare(_tester);
      await _waitForScreen();
    }
  }

  Future<ui.Image> takePicture({required double pixelRatio}) async {
    final boundary = _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return (await _tester.runAsync(() => boundary.toImage(pixelRatio: pixelRatio)))!;
  }

  /// Not `pumpAndSettle`, because that never ends on a screen with a loading indicator.
  Future<void> _waitForScreen() async {
    await _tester.pump();
    await _tester.pump(const Duration(milliseconds: 500));
    await _tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate().toList()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    await _tester.pump(const Duration(milliseconds: 500));
  }
}
