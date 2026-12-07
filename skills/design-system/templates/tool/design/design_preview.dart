import 'dart:convert';
import 'dart:io';

import 'design_exception.dart';
import 'design_themes.dart';
import 'headless_browser.dart';

/// The components page, its pictures, and the fingerprint of the page they were taken of.
class DesignPreview {
  const DesignPreview(this.themes);

  final DesignThemes themes;

  static const _command = 'dart run tool/build_design.dart';
  static const _pictureWidth = 1280;

  static final _page = File('design/components-preview.html');
  static final _fingerprint = File('design/previews/fingerprint.txt');
  static final _themesBlock = RegExp(
    '(<script id="themes" type="application/json">\n).*?(</script>)',
    dotAll: true,
  );

  Future<void> rebuildPageAndPictures() async {
    final html = _embedThemes(_readPage());
    _verifyVariablesExist(html);
    _page.writeAsStringSync(html);
    _fingerprint.parent.createSync(recursive: true);
    final browser = HeadlessBrowser.findInstalled();
    for (final (id, mode) in _pictures) {
      final picture = _pictureFile(id, mode);
      final url = _page.absolute.uri.replace(
        queryParameters: {'theme': id, 'mode': mode, 'capture': ''},
      );
      await browser.takePicture(url: url, width: _pictureWidth, output: picture);
      stdout.writeln('Wrote ${picture.path}');
    }
    // Last, so a failed run leaves the old fingerprint and the check keeps failing.
    _fingerprint.writeAsStringSync('${_calculateFingerprint(html)}\n');
  }

  void verifyUpToDate() {
    final html = _readPage();
    _verifyVariablesExist(html);
    final isUpToDate =
        _embedThemes(html) == html &&
        _fingerprint.existsSync() &&
        _fingerprint.readAsStringSync().trim() == _calculateFingerprint(html) &&
        _pictures.every((picture) => _pictureFile(picture.$1, picture.$2).existsSync());
    if (!isUpToDate) {
      throw const DesignException(
        'The components page or its pictures are out of date. Run: $_command',
      );
    }
    stdout.writeln('The components page and its pictures are up to date.');
  }

  Iterable<(String, String)> get _pictures => [
    for (final id in themes.byId.keys)
      for (final mode in themes.modes) (id, mode),
  ];

  File _pictureFile(String id, String mode) => File('design/previews/$id-$mode.png');

  String _readPage() => _page.readAsStringSync().replaceAll('\r\n', '\n');

  /// A browser ignores a style with an unknown variable, so a renamed token would go unnoticed.
  void _verifyVariablesExist(String html) {
    final used = RegExp(
      r'var\(--((?:color|type|letterSpacing|space|radius|size)-[\w-]+)',
    ).allMatches(html).map((match) => match[1]!).toSet();
    // All themes have the same tokens.
    final theme = themes.byId.values.first;
    final known = {
      for (final group in ['color', 'type', 'space', 'radius', 'size'])
        for (final name in (theme[group] as Map<String, dynamic>).keys) ...[
          '$group-$name',
          if (group == 'type') 'letterSpacing-$name',
        ],
    };
    final unknown = used.difference(known);
    if (unknown.isNotEmpty) {
      throw DesignException(
        [
          for (final name in unknown) '${_page.path} uses --$name, which is not a token.',
        ].join('\n'),
      );
    }
  }

  String _embedThemes(String html) {
    if (!_themesBlock.hasMatch(html)) {
      throw DesignException('${_page.path} has no themes block.');
    }
    // A literal "</" inside the JSON could end the script element early.
    final json = const JsonEncoder.withIndent(' ').convert(themes.byId).replaceAll('</', r'<\/');
    return html.replaceFirstMapped(_themesBlock, (match) => '${match[1]}$json\n${match[2]}');
  }

  /// FNV-1a, 64 bits. It only has to notice changes, not resist tampering.
  static String _calculateFingerprint(String text) {
    final prime = BigInt.parse('100000001b3', radix: 16);
    var hash = BigInt.parse('cbf29ce484222325', radix: 16);
    for (final byte in utf8.encode(text)) {
      hash = ((hash ^ BigInt.from(byte)) * prime).toUnsigned(64);
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }
}
