import 'dart:convert';
import 'dart:io';

/// Copies the design system files into the Flutter project in the current folder. Files that
/// already exist are never overwritten.
///
/// `dart install.dart design --theme-folder lib/theme` copies the tokens, the page and the tool.
/// `dart install.dart app --widgets-folder lib/widgets` copies the theme and the shared widgets.
/// `dart install.dart screens` copies the files that draw and check the real screens.
void main(List<String> args) {
  if (!File('pubspec.yaml').existsSync()) {
    _stopWithError('No pubspec.yaml here. Run this from the root of the Flutter project.');
  }
  switch (args) {
    case ['design', '--theme-folder', final folder]:
      _installDesign(_normalizeFolder(folder));
    case ['app', '--widgets-folder', final folder]:
      _installApp(_normalizeFolder(folder));
    case ['screens']:
      _installScreens();
    default:
      _stopWithError(
        'Usage: dart install.dart design --theme-folder lib/theme\n'
        '       dart install.dart app --widgets-folder lib/widgets\n'
        '       dart install.dart screens',
      );
  }
}

final _templates = Directory.fromUri(Platform.script.resolve('../templates/'));

void _installDesign(String themeFolder) {
  final replacements = {'__TOKEN_FOLDER__': '$themeFolder/tokens'};
  _copyFolder('design', 'design', replacements);
  _copyFolder('tool', 'tool', replacements);
  _addLineEndingRules();
}

void _installApp(String widgetsFolder) {
  final tokenFolder = _readTokenFolder();
  final replacements = _buildImportReplacements(tokenFolder);
  _copyFolder('app/theme', _parentOf(tokenFolder), replacements);
  _copyFolder('app/widgets', widgetsFolder, replacements);
}

void _installScreens() {
  _copyFolder('app/screens', 'test/screens', _buildImportReplacements(_readTokenFolder()));
}

String _readTokenFolder() {
  final config = File('design/config.json');
  if (!config.existsSync()) {
    _stopWithError('design/config.json not found. Install the design part first.');
  }
  final json = jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
  return json['dartTokenFolder'] as String;
}

Map<String, String> _buildImportReplacements(String tokenFolder) {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final package = RegExp(r'^name:\s*(\w+)', multiLine: true).firstMatch(pubspec)![1];
  final hasMaterialPackage = RegExp(r'^  material_ui:', multiLine: true).hasMatch(pubspec);
  final tokens = 'package:$package/${tokenFolder.replaceFirst('lib/', '')}';
  return {
    '__TOKENS__': tokens,
    '__THEME__': _parentOf(tokens),
    '__MATERIAL__': hasMaterialPackage
        ? 'package:material_ui/material_ui.dart'
        : 'package:flutter/material.dart',
  };
}

String _parentOf(String path) => path.substring(0, path.lastIndexOf('/'));

void _copyFolder(String template, String target, Map<String, String> replacements) {
  final source = Directory.fromUri(_templates.uri.resolve('$template/'));
  for (final file in source.listSync(recursive: true).whereType<File>()) {
    final relativePath = file.uri.path.substring(source.uri.path.length);
    final output = File('$target/$relativePath');
    if (output.existsSync()) {
      stdout.writeln('Skipped ${output.path}, it already exists');
      continue;
    }
    var text = file.readAsStringSync().replaceAll('\r\n', '\n');
    replacements.forEach((placeholder, value) => text = text.replaceAll(placeholder, value));
    output.parent.createSync(recursive: true);
    output.writeAsStringSync(text);
    stdout.writeln('Wrote ${output.path}');
  }
}

/// The build writes LF, so git must not turn these files into CRLF on Windows.
void _addLineEndingRules() {
  const rule = 'design/** text=auto eol=lf';
  final file = File('.gitattributes');
  final current = file.existsSync() ? file.readAsStringSync() : '';
  if (current.contains(rule)) {
    return;
  }
  final separator = current.isEmpty || current.endsWith('\n') ? '' : '\n';
  file.writeAsStringSync('$current$separator# The design build writes LF.\n$rule\n');
  stdout.writeln('Added a line ending rule to .gitattributes');
}

String _normalizeFolder(String folder) {
  final normalized = folder.replaceAll(r'\', '/').replaceAll(RegExp(r'/+$'), '');
  if (!normalized.startsWith('lib/')) {
    _stopWithError('The folder has to be inside lib/, such as lib/theme.');
  }
  return normalized;
}

Never _stopWithError(String message) {
  stderr.writeln(message);
  exit(1);
}
