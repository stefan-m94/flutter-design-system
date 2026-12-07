import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import '__MATERIAL__' show ThemeMode;

import 'screen_catalog.dart';
import 'screen_stage.dart';

const _outputFolder = 'build/screens';
const _pixelRatio = 2.0;
const _gap = 24.0;

/// Draws every screen of the catalog to `build/screens/`, to look at. Each picture shows light,
/// dark and large text next to each other. Nothing is compared, so this is not a golden test.
///
/// Run it with `flutter test test/screens/draw_screens.dart`. The file name does not end in
/// `_test`, so a normal `flutter test` leaves it out.
void main() {
  setUpAll(() async {
    await ScreenStage.loadFonts();
    final folder = Directory(_outputFolder);
    if (folder.existsSync()) {
      folder.deleteSync(recursive: true);
    }
    folder.createSync(recursive: true);
  });

  for (final example in screenCatalog) {
    testWidgets('draw ${example.name}', (tester) async {
      // Tests replace shadows with solid borders by default.
      debugDisableShadows = false;
      try {
        final stage = ScreenStage(tester);
        final pictures = <ui.Image>[];
        for (final (themeMode, textScale) in [
          (ThemeMode.light, 1.0),
          (ThemeMode.dark, 1.0),
          (ThemeMode.light, ScreenStage.largeText),
        ]) {
          await stage.show(example, themeMode: themeMode, textScale: textScale);
          pictures.add(await stage.takePicture(pixelRatio: _pixelRatio));
        }
        await tester.runAsync(
          () => _writeSideBySide(pictures, '$_outputFolder/${example.name}.png'),
        );
      } finally {
        debugDisableShadows = true;
      }
    });
  }
}

Future<void> _writeSideBySide(List<ui.Image> pictures, String path) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..drawColor(const Color(0xFF808080), BlendMode.src);
  var left = _gap;
  for (final picture in pictures) {
    canvas.drawImage(picture, Offset(left, _gap), Paint());
    left += picture.width + _gap;
  }
  final height = pictures.first.height + 2 * _gap;
  final sheet = await recorder.endRecording().toImage(left.round(), height.round());
  final bytes = await sheet.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}
