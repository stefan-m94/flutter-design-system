import 'dart:convert';
import 'dart:io';

import 'design_exception.dart';

/// A colour, the colours it is drawn on, and the WCAG contrast it needs there.
typedef ContrastRule = ({String color, List<String> on, double minimum});

/// The project's settings in `design/config.json`.
class DesignConfig {
  const DesignConfig({
    required this.activeTheme,
    required this.dartTokenFolder,
    required this.systemFonts,
    required this.contrastRules,
    required this.contrastExceptions,
  });

  factory DesignConfig.readFromDisk() {
    final file = File('design/config.json');
    if (!file.existsSync()) {
      throw const DesignException(
        'design/config.json not found. Run this from the root of the project.',
      );
    }
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return DesignConfig(
      activeTheme: json['activeTheme'] as String?,
      dartTokenFolder: json['dartTokenFolder'] as String,
      systemFonts: (json['systemFonts'] as List).cast<String>(),
      contrastRules: [
        for (final rule in (json['contrast'] as List).cast<Map<String, dynamic>>())
          (
            color: rule['color'] as String,
            on: (rule['on'] as List).cast<String>(),
            minimum: (rule['minimum'] as num).toDouble(),
          ),
      ],
      contrastExceptions: ((json['contrastExceptions'] as List?) ?? []).cast<String>().toSet(),
    );
  }

  /// The theme the app uses, or null while the look is still being reviewed.
  final String? activeTheme;

  final String dartTokenFolder;

  /// Fonts that do not have to be in the app, because every target platform has them.
  final List<String> systemFonts;

  final List<ContrastRule> contrastRules;

  /// Low contrast that is allowed for now, such as `v1 light: textMuted on surface`. Meant for a look
  /// that was taken over from an existing app.
  final Set<String> contrastExceptions;
}
