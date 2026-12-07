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

The page is HTML, so the app can still look different. Install the screen check:

```
dart "${CLAUDE_SKILL_DIR}/scripts/install.dart" screens
```

It copies these files to `test/screens/`:

| File | Role |
| --- | --- |
| `screen_catalog.dart` | The screens and their states. The only file to fill in |
| `draw_screens.dart` | Draws each screen in light, dark and large text, side by side in one picture |
| `screen_rules_test.dart` | Normal tests: overflow with large text, tap targets, labels and contrast |
| `screen_stage.dart`, `screen_example.dart` | Shared by the two above |

1. Fill in `screen_catalog.dart`. Start with the screens on the page, and add the states from the checklist in `design/guidelines.md`. Use fixed data and fake repositories, and a fixed date if the screen shows one. Put localizations and providers in `buildAppAround`. Use `prepare` to open a dialog or scroll down.
2. Run `flutter test test/screens/draw_screens.dart` and open every picture in `build/screens/`. Compare it with the approved page and fix the differences. A screen that overflows is still drawn, and reported as failed.
3. Run `flutter test`. Fix the screen, not the rule.
4. Show the user the pictures. They can be dragged into the pull request on GitHub.

This is not a golden test. The pictures are not committed or compared, because text looks slightly different on Windows, macOS and Linux. The rules have no saved pictures, so they can run in CI on any of them.

The rules do not find everything. They miss text cut off with dots, anything below the part of the screen that is shown, and some low contrast, such as text on its own small background. They do not replace trying a screen reader.

Only add golden tests if the user asks for them. Then one kind of machine, usually the CI machine, has to make and compare all the pictures, and the tests are skipped elsewhere.

Then run analyze, all tests, and a build.

## 6. Docs

- A decision record, if the project keeps them: context, decision, alternatives, consequences, when to revisit.
- `design/guidelines.md`: fill in the table of shared widgets.
- `CLAUDE.md` and `AGENTS.md`: the build command, the command that draws the screens, and "read `design/guidelines.md` before any UI work".
