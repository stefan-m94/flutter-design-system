# Writing the theme file

## Colours have two layers

- `palette` holds raw values as `hue.step`. Higher steps are darker.
- `color` is named by use and points to a palette entry for dark and one for light. Screens only use this layer.

Rules the build enforces:

- Every colour points to the palette. No hex values in `color`.
- Every palette entry is used. Do not fill in a full scale in advance.
- All themes have the same tokens, but each can have its own palette.
- The pairs in `contrast` in `design/config.json` reach their minimum. Text needs 4.5, and icons and the edges of controls need 3.

Write `#RRGGBB`, or `#RRGGBBAA` for see-through colours such as `scrim`. The contrast of a see-through text colour is measured as it looks on its background.

An app with only one mode leaves `dark` or `light` out of every colour.

`contrastExceptions` in `design/config.json` is only for a look that was taken over from an existing app. In a new look, fix the colour.

## Colours that need care

- `accent` is a fill, with `onAccent` on top. `accentText` is the accent used as text. A bright accent such as yellow needs a much darker `accentText` in light mode.
- `surface` and `surfaceRaised` have to be visibly different from `background` without shadows.
- `border` is decorative. `borderControl` is the edge of something you can use, so it needs contrast 3.

## Adding and removing tokens

- In a new design system, the names in the starter theme are used by the `AppTheme` template and the page. Keep them, and add to them.
- Add a colour for a meaning this app has, such as one per category or status. Give it a `use` text, and a line in `contrast` if it is used for text or icons.
- No tokens per component (`buttonRadius`). They only help when several brands share components.
- `use` becomes the doc comment in Dart. Write a short phrase without a full stop.

## Type

- `font.body` is for text and `font.number` for numbers that matter. They can be the same family.
- Choose families that are on Google Fonts, because the page loads them from there. They also need a licence that allows use in an app.
- Use few weights. Each one is a font file in the app.
- `lineHeight` and `letterSpacing` are in pixels and optional. Without them, the font decides the line height and the letter spacing is 0.
- `label` is the smallest style. Keep it at 14 or above.

## Sizes

Keep `minTapTarget` at 48 or above. Choose larger controls when the app is used with one hand, gloves or wet fingers.
