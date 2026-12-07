---
description: Set up or change a design system in a Flutter app, or extract one from the look and tokens an app already has. Design tokens in JSON are the source of truth, an HTML page and pictures show the look for review in a pull request, and Dart theme code is generated from the tokens. Use when the user wants a design system, design tokens, a consistent look, theme or branding for a Flutter app, wants to extract or document the tokens of an existing app, or wants to try a new look (v2) in a project that has design/themes.
---

# Flutter design system

The look is decided and reviewed on a page first, and built in the app only after the user approves it.

| Part | Role |
| --- | --- |
| `design/themes/v1.json` | Every value: colours, type, spacing, radii, sizes. The source of truth |
| `design/components-preview.html` | The app's main screens and components, drawn from a theme |
| `design/previews/*.png` | Pictures of that page, because GitHub shows images but not HTML pages |
| `design/config.json` | Active theme, folder for the Dart code, contrast rules |
| `design/guidelines.md` | Rules for building screens, for people and AI agents |
| `tool/build_design.dart` | Validates the themes, then writes the Dart tokens, the page and the pictures |
| `test/screens/` | Added in phase 3. Draws the real Flutter screens to look at, and tests them against a few rules |

## Where to start

- No `design/themes/`, and the app has no look of its own yet: do phases 1 to 3.
- No `design/themes/`, but the app has its own tokens, theme or consistent styling: follow [references/existing-app.md](references/existing-app.md) instead of the phases. It keeps the look and the app's own names and classes. If the user did not say whether they want to keep the look or replace it, ask.
- `design/themes/` exists and the user wants another look: go to "Try a new look".
- `design/themes/` exists and the user wants a small change: follow `design/README.md` in the project.
- `design/themes/` exists and the user wants to see or check the real screens: go to step 5 in [references/app.md](references/app.md).
- Not a Flutter app: say that only the Dart generation is tied to Flutter. Ask if the user wants a generator for their framework before you start.

Follow the project's own rules (`CLAUDE.md`, architecture docs, lints, commit rules) over anything here. If it pins Flutter with FVM, use `fvm dart` and `fvm flutter`.

## Phase 1: choose a direction

1. Learn what the app is for, who uses it, where and in what conditions. Read the docs, existing screens and wireframes before asking.
2. Show 3 clearly different directions on the app's most important screen, with realistic content. Give each a name, one sentence on why it fits this app, and its main drawback. Recommend one.
3. Let the user choose. Mixing parts of two directions is fine.

Base each direction on something about this app or its users. Avoid looks that would fit any app, and do not reuse the look of another project. Check each one against "Signs of a generic design" in [templates/design/guidelines.md](templates/design/guidelines.md) before you show it.

## Phase 2: the look, for review

Nothing in `lib/` changes in this phase.

1. From the project root, install the files. Choose the theme folder that fits the project:
   ```
   dart "${CLAUDE_SKILL_DIR}/scripts/install.dart" design --theme-folder lib/theme
   ```
2. Write the chosen direction into `design/themes/v1.json`. Read [references/tokens.md](references/tokens.md) first. The starter values are only placeholders.
3. Replace the example screens in `design/components-preview.html` with the app's 4 to 6 most important screens, and add its own components under Components. Component CSS uses only the token variables. Include the empty and error states that matter most.
4. Run `dart run tool/build_design.dart`. It stops on missing tokens, unused palette entries and low contrast. Fix the theme, not the rules.
5. Look at both pictures yourself, in pieces at full size. Check for text that is cut off or wraps badly, the longest realistic value in every control, uneven alignment, light mode, and the signs of a generic design.
6. Fill in `design/guidelines.md` with the rules of this look.
7. Add the check to CI, after the packages are installed:
   ```yaml
   - name: Design tokens and preview are up to date
     run: dart run tool/build_design.dart --check
   ```
8. Offer a pull request with the pictures in its description. For a private repository, use `https://github.com/OWNER/REPO/blob/COMMIT/design/previews/v1-dark.png?raw=true`.

Stop here and ask if the user approves the look.

## Phase 3: into the app

Only after the user approved the look. Read [references/app.md](references/app.md), which covers fonts, the theme, shared widgets, checking the real screens, and the docs to write.

## Try a new look

1. Copy the newest theme to the next number (`v2.json`), with a new name and description.
2. Change the values and run the build. Older themes stay as they are, and the app does not change.
3. Compare them on the page with "Compare with", and review v2 in a pull request.
4. After approval, set `activeTheme` in `design/config.json` to `v2` and build again. New fonts have to be added to the app first.
