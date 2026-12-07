# Design system

The look of the app is decided here first and built in the app afterwards.

- `themes/`: the design tokens, the named values for colours, type, spacing,
  corner radii and sizes. This is the source of truth. Colours have two layers:
  - `palette`: the raw values, such as `blue.300`. Higher steps are darker.
  - `color`: named by use, such as `accent` or `textMuted`. Each points to a
    palette entry for dark and one for light, and says what it is for.
- `components-preview.html`: the main screens, the components and all tokens,
  drawn with the values of a theme. Open it in a browser. The bar at the top
  switches theme and light or dark, and can show two looks side by side. The
  fonts and icons need internet.
- `previews/`: a picture of that page for every theme, in dark and light, so a
  pull request shows the look.
- `config.json`: the theme the app uses (`activeTheme`, `null` while the look
  is being reviewed), the folder for the Dart tokens, and the contrast rules.
  `contrastExceptions` lists low contrast that is allowed for now.
- `guidelines.md`: the rules for using all of this in a screen.

## Change a value or a component

1. Edit the theme file for a value, or the page for a component. Component
   styles on the page use tokens only, never their own colours or sizes.
2. Run `dart run tool/build_design.dart`. It writes the Dart tokens, puts the
   themes into the page and takes new pictures. The pictures need Chrome or
   Edge. Set `CHROME_EXECUTABLE` if it is not found.
3. For a component, change the app's version too.
4. Commit everything together.

`dart run tool/build_design.dart --check` only verifies that everything is up
to date. It does not need a browser, so it also runs in CI.

## Try a new look

Copy the newest theme to the next number, such as `themes/v2.json`. Give it a
new `name` and `description`, change the values and run the command. The page
then offers both themes, and the app does not change.

To use the new look in the app, set `activeTheme` in `config.json` to `v2` and
run the command again.
