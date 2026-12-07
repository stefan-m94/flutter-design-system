# Taking over the look of an existing app

The app already has a look. Write it down as it is, and keep the way the app's code uses it. Two things must not change:

- **The look.** Every value is copied exactly, also when it seems wrong. Improvements come later, as a separate change or a v2.
- **The code that uses tokens.** If screens use `BrandColors.ink` or `Theme.of(context).colorScheme.primary`, they still do afterwards. Only the file that defines the values becomes generated.

## 1. Find the values

Nothing in `lib/` changes until step 4.

Look for how the app does it. Many apps mix these:

| The app has | Names come from | What is generated later |
| --- | --- | --- |
| Token classes: constants, a `ThemeExtension`, an enum, getters on `BuildContext` | Those classes | The same classes, with the same members |
| Only `ThemeData`, such as a `ColorScheme` and `TextTheme` | The Material roles in use: `primary`, `bodyMedium` | Constants that the existing `ThemeData` reads |
| Values written in the widgets | Their use, as in [tokens.md](tokens.md) | The default classes of this skill |

In a repository with several packages, work in the package that has the theme.

1. Read the theme, the token files, `MaterialApp`, the shared widgets and the fonts in `pubspec.yaml`. Note which modes the app really offers.
2. Search `lib/` for values outside the tokens: `Color(`, `Colors.`, `fontSize`, `EdgeInsets`, `BorderRadius`, `SizedBox`. Count how often each value is used, and where.
3. Do not guess values that Flutter calculates, such as `ColorScheme.fromSeed`, `copyWith`, `withValues` or the defaults of `TextTheme`. Print them from a temporary test that builds the app's theme, and delete it afterwards. Read text styles with `Theme.of(context)` inside a `MaterialApp`, because their sizes are only filled in there.

Then show the user a short overview:

- The tokens found, with their names and where they are defined.
- Values outside the tokens that are used often.
- Near duplicates, such as three almost equal greys, and tokens that nothing uses.
- What does not fit in the theme file (see step 2).

Ask which near duplicates are meant to be the same. Without an answer, keep them apart. Do not make a token of a value that is used once.

## 2. Write the theme file

Install the files from the project root, with the folder that has the theme now:

```
dart "${CLAUDE_SKILL_DIR}/scripts/install.dart" design --theme-folder lib/theme
```

If `${CLAUDE_SKILL_DIR}` is not filled in above, use the folder of this skill's `SKILL.md`. Set `dartTokenFolder` in `design/config.json` to the folder where the app has its tokens. Leave `activeTheme` at `null`.

Replace everything in `design/themes/v1.json`. Read [tokens.md](tokens.md) for the format, with these differences:

- **Names:** use the app's names, not the ones of the starter theme. For `BrandColors.ink`, the token is `ink`. Nested names become one name: `text.primary` is `textPrimary`.
- **Palette:** use the app's own palette if it has one. Otherwise group the values by hue. Leave out colours that nothing uses, and tell the user.
- **Modes:** if the app has only light or only dark, leave the other one out of every colour. Do not invent it.
- **See-through colours:** `Colors.black54` is `#0000008A`. Dart writes the alpha first (`0x8A000000`), the theme file last.
- **Type:** `lineHeight` is in pixels: `fontSize` times `height`. Leave it out if the app sets no height. Add `letterSpacing` where the app has it, to every theme.
- **Groups:** `color`, `font`, `type`, `space`, `radius` and `size` have to exist, but can be empty (`{}`), except `color` and `font`.
- **Fonts:** add a font to `systemFonts` in `design/config.json` if it is not in `pubspec.yaml`, such as Roboto or one from the `google_fonts` package.

Shadows, gradients and durations stay in the app's own code. Name them in `design/guidelines.md`.

Then make `contrast` in `design/config.json` match the names. List the pairs that the app really uses. The build reports pairs that are hard to read. Do not change the colour or the minimum. Add the pair to `contrastExceptions`, written as in the report, and tell the user:

```json
"contrastExceptions": ["v1 light: inkSoft on paper"]
```

It is then printed as allowed, and only for that theme, so a v2 has to do better.

## 3. Show the look, for review

1. Change `design/components-preview.html` to the app's names. The build lists every variable that is not a token. Do not add tokens only to make the page work: use the closest one, or a fixed size for the sheet itself.
2. Replace the example screens and components with those of the app as they are now. Remove samples of components it does not have. With `font: var(--type-body)`, also set `letter-spacing: var(--letterSpacing-body)` if the style has it.
3. For a font that is not on Google Fonts, add an `@font-face` per weight to the page's style, with the file in the app: `src: url("../assets/fonts/brand/Brand-Regular.ttf")`.
4. Draw the real screens before the code changes. Do step 5.1 and 5.2 of [app.md](app.md), but use the app's own theme in `screen_catalog.dart` instead of `AppTheme`. The installer expects `app_theme.dart`, so change that import. Cover every token with the screens as well as you can.
5. Keep those pictures: copy `build/screens/` to `build/screens-before/`.
6. Run `dart run tool/build_design.dart` and compare the page with the pictures of the real screens. Fix the page or the theme file, not the app.
7. Do steps 6 to 8 of phase 2 in `SKILL.md`: the guidelines, CI and the pull request. In `design/guidelines.md`, describe the rules the app follows now, and change the table "Tokens in Flutter" and the token names in the text to the app's own.

`screen_rules_test.dart` can fail on problems the app already had. Show them to the user, and ask whether to fix them now or to leave that file out until later. Do not change the look to make it pass.

Stop here and ask if the user agrees that this is the app's look.

## 4. Generate the app's own classes

Only after the user agreed. Skip `install.dart app`: the app has its own theme and widgets.

1. Change `tool/design/design_token_code.dart` so that it writes the code the app has now. `_generateTokenFiles` decides the files, and the `_generate` methods the code in them. Keep class names, member names, types, `const` and doc comments. Remove the methods the app does not need.
2. Code that is not a value, such as a helper method or the `ThemeData`, stays in a file that people edit. If it is in the same file as the values, generate the values into a new `*.g.dart` file and `export` it from the old one, so no import changes. A class cannot be split over two files, so a helper that is a member of a class with values, such as `BrandColors.forStatus()`, is written by the generator as fixed text.
3. Before you replace anything, write a temporary test that compares every old value with the generated one, in each mode. Import both with a prefix. Delete it when they are equal and the old values are gone.
4. Set `activeTheme` to `v1`, run the build, and remove the old definitions.
5. Draw the screens again and compare `build/screens/` with `build/screens-before/`. On the same computer the files have to be exactly equal. Explain or fix every difference.
6. Run analyze, all tests, and `dart run tool/build_design.dart --check`.

If the user wants to keep editing the Dart files by hand, leave `activeTheme` at `null` and skip this step. Tell them that nothing then keeps the page and the app the same.

## 5. Values outside the tokens

Offer this as a separate change. Replace a value in a widget only with a token that has exactly the same value and the same meaning, and compare the pictures again. Show the user the values that are close to a token but not equal, and let them decide.

Finish with step 6 of [app.md](app.md), the docs.
