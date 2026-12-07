import '__THEME__/app_theme.dart';
import '__MATERIAL__';

import 'screen_example.dart';

/// The screens that are drawn and checked. Use fixed example data, no real database or network.
final List<ScreenExample> screenCatalog = [
  // TODO: replace this with the screens of the app.
  ScreenExample(
    name: 'example',
    screen: Scaffold(
      appBar: AppBar(title: const Text('Example')),
      body: Center(
        child: FilledButton(onPressed: () {}, child: const Text('Replace me')),
      ),
    ),
  ),
];

/// Wraps a screen in what it needs from the app, such as localizations and providers.
Widget buildAppAround(Widget screen, ThemeMode themeMode) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: themeMode,
    home: screen,
  );
}
