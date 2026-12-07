# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A Claude Code skill, not a Flutter app. `skills/design-system/` holds the instructions Claude follows (`SKILL.md`, `references/`) and the files it copies into someone else's Flutter project (`scripts/install.dart`, `templates/`). It is shipped both as a plugin (`.claude-plugin/`) and as a plain copy of `skills/design-system/`, so everything the skill needs has to stay inside that folder.

## Testing a change

There is no `pubspec.yaml`, test suite or CI here. The app templates contain placeholders, so they only compile after installation. Test in a throwaway Flutter app outside this repository, from its root (`SKILL` is the path to `skills/design-system` here):

```sh
flutter create --platforms=android --empty scratch_app && cd scratch_app
dart "$SKILL/scripts/install.dart" design --theme-folder lib/theme
# In design/config.json: set "activeTheme" to "v1" and "systemFonts" to ["Inter"].
# The second skips the check that the font is in pubspec.yaml. Only do this in a scratch app.
dart run tool/build_design.dart            # needs Chrome or Edge, and internet for the fonts
dart run tool/build_design.dart --check    # needs neither
dart "$SKILL/scripts/install.dart" app --widgets-folder lib/widgets
dart "$SKILL/scripts/install.dart" screens
flutter analyze
flutter test test/screens/screen_rules_test.dart
flutter test test/screens/screen_rules_test.dart --plain-name "has readable text in dark mode"
flutter test test/screens/draw_screens.dart    # pictures in build/screens/
```

The order matters: `app` and `screens` read the token folder from the installed `design/config.json`, and `app_theme.dart` imports the generated tokens. The installer never overwrites files, so delete the installed copy (or start a new app) to test a changed template.

Dart code is formatted with a line length of 100.

## How the parts fit together

The skill works in phases with a review in between: choose a direction, build the look as tokens plus an HTML page (nothing in `lib/` changes), and only after approval generate Dart and restyle the app. `"activeTheme": null` in `config.json` is what marks "still in review": the build then writes the page and pictures but no Dart.

`templates/tool/` becomes the project's own build tool. It reads `design/themes/*.json` and `design/config.json`, validates them, then writes the Dart tokens, and after that the page and its pictures. It uses only the Dart SDK, so it adds no dependencies to the user's project.

An app that already has a look follows `references/existing-app.md` instead. There Claude uses the app's own token names and rewrites the `_generate` methods in the project's copy of `design_token_code.dart`, so the generated code has the app's own classes. The rest of the tool therefore must not depend on the starter token names, on both modes existing, or on the generated class names.

Things that are coupled across files:

- **Placeholders.** `install.dart` replaces `__TOKEN_FOLDER__` in `design` and `tool`, and `__TOKENS__`, `__THEME__` and `__MATERIAL__` in `app`. `__MATERIAL__` depends on whether the project uses the separate `material_ui` package. `design_token_code.dart` detects the same thing on its own, so change both.
- **Token names.** The names in `themes/v1.json` are used by `app_theme.dart`, the shared widgets, the CSS variables in `components-preview.html` (`--color-*`, `--type-*`, `--space-*`) and the contrast rules in `config.json`. A rename has to reach all of them. The build only catches unknown variables on the page and unknown colours in the contrast rules.
- **Page and picture tool.** `design_preview.dart` fills the `<script id="themes">` block with a regex and opens the page with `theme`, `mode` and `capture` in the query. `headless_browser.dart` waits for the `data-height` and `data-fonts="loaded"` attributes that the page's script sets.
- **`--check`.** It compares a fingerprint of the page, not the pictures, so it runs in CI without a browser. The fingerprint is written last, so a failed run keeps failing the check. Line endings matter here: the build writes LF and the installer adds a `.gitattributes` rule.
- **Screen check.** `draw_screens.dart` and `screen_rules_test.dart` share `screen_catalog.dart`, the only file the user fills in. `draw_screens.dart` deliberately does not end in `_test`, so a normal `flutter test` skips it. These are deliberately not golden tests, because text renders differently per platform.
- **Docs.** The workflow is described in `SKILL.md` and `references/` (for Claude while it runs the skill) and in `templates/design/README.md` and `guidelines.md` (which stay in the user's project). The token table is in both `references/app.md` and `guidelines.md`.

Starter values in `v1.json` and the example screens on the page are neutral placeholders that the skill replaces for each app. Keep them free of any particular brand or look.

## Releasing

Raise `version` in `.claude-plugin/plugin.json` with every release, or people who installed the plugin do not get the change.

`SKILL.md` has no `name` on purpose: the folder name decides the command, which gives `/flutter-design-system:design-system` as a plugin and `/flutter-design-system` as a plain skill.
