# Flutter design system

A Claude Code skill that sets up a design system in a Flutter app.

1. You choose between a few visual directions for your app.
2. Claude writes the look as design tokens (named values in a JSON file) and
   draws your main screens with them on an HTML page. Pictures of that page go
   in a pull request, so you review the look before any app code changes.
3. After you approve it, the Dart theme is generated from the same tokens and
   the screens are restyled.
4. The real Flutter screens are drawn in light, dark and large text, so you can
   compare them with the approved look. Normal tests check for overflow, small
   tap targets, missing labels and low contrast. No pictures are compared, so
   there are no golden files that differ between Windows and macOS.

Later you can try a v2 next to v1 in the same way.

## Apps that already have a look

The skill can also extract the design system from an existing app, whether it
has its own token classes, only a `ThemeData`, or values spread over its
widgets. It copies the values exactly and keeps the app's own names. After you
approve the result, the app's own classes are generated from the tokens, so the
screens do not have to change. Pictures of the real screens from before and
after show that the look stayed the same.

## Install

Choose one. Both contain the same skill, so installing both only shows it twice.

| | Plugin | Plain skill |
| --- | --- | --- |
| Command | `/flutter-design-system:design-system` | `/flutter-design-system` |
| Install | Two commands in Claude Code | Copy a folder |
| Update | One command | Copy the folder again |

### As a plugin

In Claude Code:

```
/plugin marketplace add stefan-m94/flutter-design-system
/plugin install flutter-design-system@stefan-m94
```

To update:

```
/plugin marketplace update stefan-m94
/plugin update flutter-design-system@stefan-m94
```

### As a plain skill

Download the repository:

```
git clone https://github.com/stefan-m94/flutter-design-system.git
cd flutter-design-system
```

Then copy the skill to your own skills folder. The name of the target folder
becomes the command.

Windows (PowerShell):

```powershell
$target = "$HOME\.claude\skills\flutter-design-system"
New-Item -ItemType Directory -Force $target | Out-Null
Copy-Item -Recurse -Force skills\design-system\* $target
```

macOS and Linux:

```sh
mkdir -p ~/.claude/skills/flutter-design-system
cp -R skills/design-system/. ~/.claude/skills/flutter-design-system/
```

To update, run `git pull` and copy it again.

## Use

Open your Flutter project in a new Claude Code session and ask for a design
system, ask to extract the one your app has, or type the command from the table
above.

You need Flutter with Dart 3 or newer, and Chrome or Edge for the pictures.

## Release a change

Raise `version` in `.claude-plugin/plugin.json` with every release, or people
who installed the plugin do not get the change.

## Licence

[MIT](LICENSE)
