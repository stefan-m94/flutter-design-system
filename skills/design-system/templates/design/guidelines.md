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

## Shared widgets

TODO: fill in when the widgets exist.

| On the page | In the app |
| --- | --- |
