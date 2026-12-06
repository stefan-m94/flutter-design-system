# Bringing the look into the app

## 1. Fonts

The app has to include its fonts. List the files you need (one per family and weight in the theme, plus the licence), with source and size, and ask the user before you download them. Google's repository has them under `https://github.com/google/fonts/tree/main/ofl`. Some families are one variable font file instead of a file per weight.

Add them to `pubspec.yaml`. The family name is the same as in the theme, without quotes:

```yaml
flutter:
  assets:
    - assets/fonts/inter/OFL.txt
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/inter/Inter-Regular.ttf
          weight: 400
```

Register the licence at startup with `LicenseRegistry.addLicense`, because the font licence has to ship with the app. A font that every target platform already has can go in `systemFonts` in `design/config.json` instead.

## 2. Tokens

Set `activeTheme` in `design/config.json` to `v1` and run `dart run tool/build_design.dart`. Each group becomes its own class in the token folder:

| Theme file | In the app |
| --- | --- |
| `color.textMuted` | `context.colors.textMuted` |
| `type.body` | `AppTextStyles.body` |
| `space.m` | `AppSpacing.m` |
| `radius.m` | `AppRadius.m` |
| `size.minTapTarget` | `AppSizes.minTapTarget` |

Only colours need the context, because only they change while the app runs (dark and light). The rest are constants and work in `const` widgets.

If the project has checks on generated files, formatting or lints, leave the generated `*.g.dart` files out of formatting and lints.

## 3. Theme and shared widgets

```
dart "${CLAUDE_SKILL_DIR}/scripts/install.dart" app --widgets-folder lib/widgets
```

If `${CLAUDE_SKILL_DIR}` is not filled in above, use the folder of this skill's `SKILL.md`.

This copies `AppTheme`, which maps the tokens onto Material, and four widgets Material has no match for: `RowGroup`, `LabeledTextField`, `ChoiceChipField` and `BottomActionBar`. They are a start:

- Adapt them to the approved page and the project's conventions. Delete the ones the app does not need.
- On an older Flutter version, `AppBarThemeData` and `InputDecorationThemeData` may have to be `AppBarTheme` and `InputDecorationTheme`.
- Run `dart fix --apply` for the project's own constructor and `const` style.

Use `AppTheme.light()` and `AppTheme.dark()` in `MaterialApp`. Style Material widgets there, not per screen.

## 4. Screens

Restyle the existing screens. No hard-coded colours, font sizes, spacing or radii in feature widgets. Keep behaviour the same, and update the tests that look for replaced widgets.

When the app needs something the page does not show, such as a locked field, add it to the page first.

## 5. Check the real screens

Tests that pass say nothing about the look. Draw the real screens to pictures in dark and light with a temporary widget test, and compare them with the approved page:

- Load the app's fonts and `MaterialIcons` with `FontLoader`. Tests draw boxes instead of letters otherwise.
- Set `tester.view.physicalSize` to a phone size with `devicePixelRatio` 1.
- Use `matchesGoldenFile` with a path outside the project and run with `--update-goldens`.
- Include empty, error, locked and dialog states.

Delete the test afterwards. Then run analyze, all tests, and a build.

## 6. Docs

- A decision record, if the project keeps them: context, decision, alternatives, consequences, when to revisit.
- `design/guidelines.md`: fill in the table of shared widgets.
- `CLAUDE.md` and `AGENTS.md`: the build command, and "read `design/guidelines.md` before any UI work".
