import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'design_config.dart';
import 'design_exception.dart';

/// The theme files, by file name without extension (`v1`, `v2`, ...).
class DesignThemes {
  const DesignThemes(this.byId);

  factory DesignThemes.readFromDisk() {
    final files = Directory('design/themes')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.json'))
        .toList();
    final byId = {
      for (final file in files)
        file.uri.pathSegments.last.replaceAll('.json', ''):
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
    };
    if (byId.isEmpty) {
      throw const DesignException('No themes found in design/themes.');
    }
    final sortedIds = byId.keys.toList()..sort(_compareIds);
    return DesignThemes({for (final id in sortedIds) id: byId[id]!});
  }

  static const modes = ['dark', 'light'];

  final Map<String, Map<String, dynamic>> byId;

  /// Throws when a theme misses tokens another theme has, has colours outside its palette, or has
  /// colours that are hard to read.
  void validate(List<ContrastRule> contrastRules) {
    _throwIfAny([..._findTokenDifferences(), ..._findPaletteProblems()]);
    // Needs every colour to resolve, so it comes second.
    _throwIfAny(_findContrastProblems(contrastRules).toList());
  }

  static void _throwIfAny(List<String> problems) {
    if (problems.isNotEmpty) {
      throw DesignException(problems.join('\n'));
    }
  }

  /// Sorts v10 after v9.
  static int _compareIds(String a, String b) {
    final byLength = a.length.compareTo(b.length);
    return byLength != 0 ? byLength : a.compareTo(b);
  }

  /// Palettes are left out: a theme is free to have its own hues and steps.
  Iterable<String> _findTokenDifferences() sync* {
    final tokensById = byId.map(
      (id, theme) => MapEntry(id, _listTokenPaths({...theme}..remove('palette')).toSet()),
    );
    final allTokens = tokensById.values.expand((tokens) => tokens).toSet();
    for (final MapEntry(key: id, value: tokens) in tokensById.entries) {
      for (final missing in allTokens.difference(tokens)) {
        yield '$id: token $missing is missing.';
      }
    }
  }

  Iterable<String> _listTokenPaths(Map<String, dynamic> json, [String prefix = '']) sync* {
    for (final MapEntry(:key, :value) in json.entries) {
      if (value is Map<String, dynamic>) {
        yield* _listTokenPaths(value, '$prefix$key.');
      } else {
        yield '$prefix$key';
      }
    }
  }

  Iterable<String> _findContrastProblems(List<ContrastRule> rules) sync* {
    for (final MapEntry(key: id, value: theme) in byId.entries) {
      for (final mode in modes) {
        for (final (color: foreground, on: backgrounds, :minimum) in rules) {
          for (final background in backgrounds) {
            final contrast = _contrastBetween(
              _readColor(id, theme, foreground, mode),
              _readColor(id, theme, background, mode),
            );
            if (contrast < minimum) {
              yield '$id $mode: $foreground on $background has contrast '
                  '${contrast.toStringAsFixed(2)}, needs $minimum.';
            }
          }
        }
      }
    }
  }

  /// Every colour must point to a palette entry, and every palette entry must be used.
  Iterable<String> _findPaletteProblems() sync* {
    for (final MapEntry(key: id, value: theme) in byId.entries) {
      final unused = _listTokenPaths(theme['palette'] as Map<String, dynamic>).toSet();
      final entries = {...unused};
      for (final MapEntry(key: name, value: color as Map<String, dynamic>)
          in (theme['color'] as Map<String, dynamic>).entries) {
        for (final mode in modes) {
          final reference = color[mode];
          if (!entries.contains(reference)) {
            yield '$id: color.$name.$mode is "$reference", which is not in the palette.';
          }
          unused.remove(reference);
        }
      }
      for (final entry in unused) {
        yield '$id: palette.$entry is not used by any colour.';
      }
    }
  }

  /// The hex value of a palette entry such as `yellow.300`.
  String resolveColor(String id, String reference) {
    final [hue, step] = reference.split('.');
    final palette = byId[id]!['palette'] as Map<String, dynamic>;
    final hex = (palette[hue] as Map<String, dynamic>)[step];
    if (hex is String && RegExp(r'^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$').hasMatch(hex)) {
      return hex;
    }
    throw DesignException('$id: palette.$reference must be a colour like #1E2328.');
  }

  /// The red, green and blue of the palette entry a colour token points to.
  List<int> _readColor(String id, Map<String, dynamic> theme, String name, String mode) {
    final color = (theme['color'] as Map<String, dynamic>)[name] as Map<String, dynamic>?;
    if (color == null) {
      throw DesignException('design/config.json checks color.$name, which $id does not have.');
    }
    final hex = resolveColor(id, color[mode] as String);
    if (hex.length != 7) {
      throw DesignException('$id: color.$name must not be see-through, its contrast is checked.');
    }
    return [
      for (final start in [1, 3, 5]) int.parse(hex.substring(start, start + 2), radix: 16),
    ];
  }

  static double _contrastBetween(List<int> a, List<int> b) {
    final luminances = [_relativeLuminance(a), _relativeLuminance(b)]..sort();
    return (luminances.last + 0.05) / (luminances.first + 0.05);
  }

  static double _relativeLuminance(List<int> color) {
    final [red, green, blue] = [
      for (final channel in color)
        if (channel / 255 <= 0.04045)
          channel / 255 / 12.92
        else
          pow((channel / 255 + 0.055) / 1.055, 2.4).toDouble(),
    ];
    return 0.2126 * red + 0.7152 * green + 0.0722 * blue;
  }
}
