import 'dart:convert';
import 'dart:io';

import 'design_exception.dart';

/// Chrome or Edge, run without a window.
class HeadlessBrowser {
  const HeadlessBrowser(this.executable);

  factory HeadlessBrowser.findInstalled() {
    final candidates = [
      Platform.environment['CHROME_EXECUTABLE'] ?? '',
      'C:/Program Files/Google/Chrome/Application/chrome.exe',
      'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
      '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
      '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',
      '/usr/bin/google-chrome',
      '/usr/bin/chromium',
    ];
    for (final candidate in candidates) {
      if (File(candidate).existsSync()) {
        return HeadlessBrowser(candidate);
      }
    }
    throw const DesignException('Chrome or Edge not found. Set CHROME_EXECUTABLE to its path.');
  }

  final String executable;

  /// Saves the whole page as a PNG. The browser only captures its window, so the page height is
  /// read first and used as the window height.
  Future<void> takePicture({required Uri url, required int width, required File output}) async {
    final html = await _openPage(url, width: width, height: 1000, action: '--dump-dom');
    final height = RegExp('data-height="([0-9]+)"').firstMatch(html)?.group(1);
    if (height == null || !html.contains('data-fonts="loaded"')) {
      throw const DesignException(
        'The page or its fonts did not load. Check the internet connection and try again.',
      );
    }
    if (output.existsSync()) {
      output.deleteSync();
    }
    await _openPage(
      url,
      width: width,
      height: int.parse(height),
      action: '--screenshot=${output.absolute.path}',
    );
    if (!output.existsSync()) {
      throw DesignException('The browser did not write ${output.path}.');
    }
  }

  Future<String> _openPage(
    Uri url, {
    required int width,
    required int height,
    required String action,
  }) async {
    // Its own profile, so it also works while the browser is open.
    final profile = Directory.systemTemp.createTempSync('design_preview');
    try {
      final result = await Process.run(executable, [
        '--headless',
        '--disable-gpu',
        '--hide-scrollbars',
        '--no-first-run',
        '--force-device-scale-factor=1',
        '--virtual-time-budget=15000',
        '--user-data-dir=${profile.path}',
        '--window-size=$width,$height',
        action,
        '$url',
      ], stdoutEncoding: utf8);
      return result.stdout as String;
    } finally {
      try {
        profile.deleteSync(recursive: true);
      } on FileSystemException {
        // Windows can still hold a lock for a moment; the system cleans its temp folder itself.
      }
    }
  }
}
