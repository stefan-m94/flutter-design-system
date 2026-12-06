# Flutter design system

A Claude Code plugin that sets up a design system in a Flutter app.

1. You choose between a few visual directions for your app.
2. Claude writes the look as design tokens (named values in a JSON file) and
   draws your main screens with them on an HTML page. Pictures of that page go
   in a pull request, so you review the look before any app code changes.
3. After you approve it, the Dart theme is generated from the same tokens and
   the screens are restyled.

Later you can try a v2 next to v1 in the same way.

## Install

In Claude Code:

```
/plugin marketplace add stefan-m94/flutter-design-system
/plugin install flutter-design-system@stefan-m94
```

If the repository is private, you need access to it and a working `git` login
for GitHub (`gh auth login`, then `gh auth setup-git`).

From a local copy, use the path of this folder in the first command.

## Use

Open your Flutter project in Claude Code and ask for a design system, or type:

```
/flutter-design-system:design-system
```

You need Flutter with Dart 3 or newer, and Chrome or Edge for the pictures.

## Update

Raise `version` in `.claude-plugin/plugin.json` with every release, or people
who installed it do not get the change. They update with:

```
/plugin marketplace update stefan-m94
```
