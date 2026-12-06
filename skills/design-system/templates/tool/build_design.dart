import 'dart:io';

import 'design/design_config.dart';
import 'design/design_exception.dart';
import 'design/design_preview.dart';
import 'design/design_themes.dart';
import 'design/design_token_code.dart';

/// Builds everything that comes from the themes in `design/themes/`: the Dart tokens of the active
/// theme, the components page, and a picture of that page for every theme in dark and light.
///
/// The pictures need Chrome or Edge, and internet for the fonts. The Dart tokens are written first
/// and need neither. Pass `--check` to only verify that everything is up to date.
Future<void> main(List<String> args) async {
  try {
    final config = DesignConfig.readFromDisk();
    final themes = DesignThemes.readFromDisk()..validate(config.contrastRules);
    final tokenCode = DesignTokenCode(themes, config);
    final preview = DesignPreview(themes);
    if (args.contains('--check')) {
      tokenCode.verifyUpToDate();
      preview.verifyUpToDate();
    } else {
      tokenCode.writeTokenFiles();
      await preview.rebuildPageAndPictures();
    }
  } on DesignException catch (exception) {
    stderr.writeln(exception.message);
    exitCode = 1;
  }
}
