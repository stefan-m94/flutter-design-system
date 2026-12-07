import 'package:flutter_test/flutter_test.dart';
import '__MATERIAL__' show ThemeMode;

import 'screen_catalog.dart';
import 'screen_stage.dart';

/// Rules that every screen of the catalog has to follow. There are no saved pictures to compare
/// with, so the result does not depend on the computer that runs this.
void main() {
  setUpAll(ScreenStage.loadFonts);

  for (final example in screenCatalog) {
    group(example.name, () {
      testWidgets('fits on a small phone with large text', (tester) async {
        // An overflow makes the test fail by itself.
        await ScreenStage(tester)
            .show(example, size: ScreenStage.smallPhone, textScale: ScreenStage.largeText);
      });

      testWidgets('is easy to tap and has labels for screen readers', (tester) async {
        await ScreenStage(tester).show(example);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });

      for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('has readable text in ${themeMode.name} mode', (tester) async {
          await ScreenStage(tester).show(example, themeMode: themeMode);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        });
      }
    });
  }
}
