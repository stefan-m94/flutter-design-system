# Design guidelines

Rules for anyone, person or AI agent, who builds or changes a screen.
`themes/` has the values, `components-preview.html` shows them in use, and
`previews/` has pictures of it.

## Workflow

- Look at the preview before building a screen, and reuse its components.
- A new or changed component goes on the page first, then in the app, in the
  same pull request.
- Run `dart run tool/build_design.dart` after a change in `design/`.
- Never edit the generated Dart tokens, the themes block in the page or the
  pictures by hand.

## Tokens in Flutter

| Theme file | In the app |
| --- | --- |
| `color.textMuted` | `context.colors.textMuted` |
| `type.body` | `AppTextStyles.body` |
| `space.m` | `AppSpacing.m` |
| `radius.m` | `AppRadius.m` |
| `size.minTapTarget` | `AppSizes.minTapTarget` |

- No hard-coded colours, font sizes, spacing or radii in feature widgets.
- Choose a colour by its `use` text in the theme, not by how it looks.
- If no token fits, reuse the closest one. Add a token only for a new meaning,
  and add it to every theme.
- Change the look of a Material widget in `AppTheme`, not on one screen.

## The look

TODO: the rules of this look, such as where the accent is used and what it
never does, how numbers are shown, and what to avoid.

- `accent` is a fill. Use `accentText` for text in the accent colour.
- One filled button per screen. Other actions are outlined or text buttons.
- `danger` is for removing things and for errors only.
- Colour is never the only sign of a state.

## Layout

- Everything tappable is at least `minTapTarget` high, and the main action is
  `primaryButtonHeight`.
- Check every screen in dark and light.

## Signs of a generic design

One of these can be right. Several together, without a reason from this app,
mean the screen could belong to any app.

- Cards inside cards, or a card around everything. Try space, a divider or a
  plain list first.
- Every button, label and filter is a pill.
- Gradients, glows or tinted icon circles that mean nothing.
- Everything has the same size and weight, so nothing is first.
- Statistics or charts that do not help the user decide or do something.
- Example text that is always short and tidy. Use real names, long values and
  zero.

## Checklist for a screen

- **States:** loading, empty, error, and filled with a lot of data. Also
  disabled and confirm before deleting, where they apply. An empty screen says
  what to do next, and an error says how to continue.
- **Large text:** everything can still be read and reached at 200%. Let text
  wrap and the screen scroll. Never turn text scaling off.
- **Screen readers:** every icon button has a tooltip or label. Decoration is
  left out, and the reading order follows the screen.
- **Languages:** longer words fit. If the app supports a right-to-left
  language, use `start` and `end` instead of `left` and `right`.
- **Motion:** animations respect the system setting to reduce motion.

## Look at the real screens

Once the app has `test/screens/`, add every new screen and its states to
`screen_catalog.dart`. Then:

- `flutter test test/screens/draw_screens.dart` draws them to `build/screens/`
  in light, dark and large text. Compare them with the preview page. These
  pictures are only to look at: they are not committed, and no test compares
  them.
- `flutter test` checks them for overflow with large text, small tap targets,
  missing labels and low contrast. It cannot see text that is cut off with dots
  or a layout that looks wrong, so look at the pictures too.

## Shared widgets

TODO: fill in when the widgets exist.

| On the page | In the app |
| --- | --- |
