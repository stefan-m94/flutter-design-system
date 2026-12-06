import '__TOKENS__/app_colors.g.dart';
import '__TOKENS__/app_radius.g.dart';
import '__TOKENS__/app_sizes.g.dart';
import '__TOKENS__/app_spacing.g.dart';
import '__TOKENS__/app_text_styles.g.dart';
import '__MATERIAL__';

/// Maps the design tokens onto Material, so stock widgets already look right.
abstract final class AppTheme {
  static ThemeData light() => _buildTheme(Brightness.light, AppColors.light);

  static ThemeData dark() => _buildTheme(Brightness.dark, AppColors.dark);

  static ThemeData _buildTheme(Brightness brightness, AppColors colors) {
    return ThemeData(
      colorScheme: _buildColorScheme(brightness, colors),
      textTheme: _buildTextTheme(colors),
      scaffoldBackgroundColor: colors.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: IconThemeData(color: colors.text, size: AppSizes.icon),
      dividerTheme: DividerThemeData(color: colors.border, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.accentText),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accentText,
        selectionHandleColor: colors.accentText,
        selectionColor: colors.accent.withValues(alpha: 0.35),
      ),
      appBarTheme: AppBarThemeData(
        toolbarHeight: AppSizes.minTapTarget + AppSpacing.l,
        titleSpacing: AppSpacing.m,
        centerTitle: false,
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.title.copyWith(color: colors.text),
      ),
      navigationBarTheme: _buildNavigationBarTheme(colors),
      filledButtonTheme: FilledButtonThemeData(style: _buildFilledButtonStyle(colors)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: _buildOutlinedButtonStyle(colors)),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.accentText,
          disabledForegroundColor: colors.textMuted,
          iconSize: AppSizes.icon,
          minimumSize: const Size.square(AppSizes.minTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          shape: _buildRoundedShape(AppRadius.m),
          textStyle: AppTextStyles.button,
        ),
      ),
      chipTheme: _buildChipTheme(colors),
      inputDecorationTheme: _buildInputDecorationTheme(colors),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        horizontalTitleGap: AppSpacing.sm,
        minLeadingWidth: AppSizes.icon,
        iconColor: colors.textMuted,
        titleTextStyle: AppTextStyles.bodyStrong.copyWith(color: colors.text),
        subtitleTextStyle: AppTextStyles.label.copyWith(color: colors.textMuted),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceRaised,
        barrierColor: colors.scrim,
        elevation: 0,
        shape: _buildRoundedShape(AppRadius.l),
        titleTextStyle: AppTextStyles.heading.copyWith(color: colors.text),
        contentTextStyle: AppTextStyles.body.copyWith(color: colors.text),
      ),
      extensions: [colors],
    );
  }

  static ColorScheme _buildColorScheme(Brightness brightness, AppColors colors) {
    return ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.onAccent,
      primaryContainer: colors.accent,
      onPrimaryContainer: colors.onAccent,
      secondary: colors.accent,
      onSecondary: colors.onAccent,
      secondaryContainer: colors.accent,
      onSecondaryContainer: colors.onAccent,
      error: colors.danger,
      onError: colors.background,
      surface: colors.background,
      onSurface: colors.text,
      onSurfaceVariant: colors.textMuted,
      surfaceContainerLowest: colors.surface,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.surfaceRaised,
      surfaceContainerHighest: colors.surfaceRaised,
      outline: colors.borderControl,
      outlineVariant: colors.border,
      scrim: colors.scrim,
      surfaceTint: Colors.transparent,
    );
  }

  static TextTheme _buildTextTheme(AppColors colors) {
    return const TextTheme(
      displayLarge: AppTextStyles.numberLarge,
      displayMedium: AppTextStyles.numberLarge,
      displaySmall: AppTextStyles.number,
      headlineLarge: AppTextStyles.title,
      headlineMedium: AppTextStyles.title,
      headlineSmall: AppTextStyles.title,
      titleLarge: AppTextStyles.title,
      titleMedium: AppTextStyles.heading,
      titleSmall: AppTextStyles.bodyStrong,
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.body,
      bodySmall: AppTextStyles.label,
      labelLarge: AppTextStyles.button,
      labelMedium: AppTextStyles.label,
      labelSmall: AppTextStyles.label,
    ).apply(bodyColor: colors.text, displayColor: colors.text);
  }

  static NavigationBarThemeData _buildNavigationBarTheme(AppColors colors) {
    return NavigationBarThemeData(
      height: AppSizes.navigationBarHeight,
      backgroundColor: colors.surface,
      elevation: 0,
      indicatorColor: colors.accent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: AppSizes.icon,
          color: states.contains(WidgetState.selected) ? colors.onAccent : colors.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => AppTextStyles.label.copyWith(
          color: states.contains(WidgetState.selected) ? colors.text : colors.textMuted,
        ),
      ),
    );
  }

  static ButtonStyle _buildFilledButtonStyle(AppColors colors) {
    return FilledButton.styleFrom(
      backgroundColor: colors.accent,
      foregroundColor: colors.onAccent,
      disabledBackgroundColor: colors.surfaceRaised,
      disabledForegroundColor: colors.textMuted,
      iconSize: AppSizes.icon,
      minimumSize: const Size(AppSizes.minTapTarget, AppSizes.primaryButtonHeight),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      shape: _buildRoundedShape(AppRadius.m),
      textStyle: AppTextStyles.button,
    );
  }

  static ButtonStyle _buildOutlinedButtonStyle(AppColors colors) {
    return OutlinedButton.styleFrom(
      foregroundColor: colors.text,
      disabledForegroundColor: colors.textMuted,
      iconColor: colors.text,
      iconSize: AppSizes.icon,
      minimumSize: const Size.square(AppSizes.minTapTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      shape: _buildRoundedShape(AppRadius.m),
      side: BorderSide(color: colors.borderControl),
      textStyle: AppTextStyles.button,
    );
  }

  static ChipThemeData _buildChipTheme(AppColors colors) {
    WidgetStateColor chooseColor({required Color selected, required Color unselected}) =>
        WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? selected : unselected,
        );
    return ChipThemeData(
      color: chooseColor(selected: colors.accent, unselected: Colors.transparent),
      checkmarkColor: colors.onAccent,
      labelStyle: AppTextStyles.label.copyWith(
        color: chooseColor(selected: colors.onAccent, unselected: colors.text),
      ),
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.selected) ? colors.accent : colors.borderControl,
        ),
      ),
      shape: _buildRoundedShape(AppRadius.s),
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.s),
    );
  }

  static InputDecorationThemeData _buildInputDecorationTheme(AppColors colors) {
    OutlineInputBorder buildBorder(Color color, {double width = 1}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.m),
      borderSide: BorderSide(color: color, width: width),
    );
    return InputDecorationThemeData(
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.all(AppSpacing.m),
      hintStyle: AppTextStyles.body.copyWith(color: colors.textMuted),
      errorStyle: AppTextStyles.label.copyWith(color: colors.danger),
      enabledBorder: buildBorder(colors.borderControl),
      disabledBorder: buildBorder(colors.border),
      focusedBorder: buildBorder(colors.accentText, width: 2),
      errorBorder: buildBorder(colors.danger, width: 2),
      focusedErrorBorder: buildBorder(colors.danger, width: 2),
    );
  }

  static RoundedRectangleBorder _buildRoundedShape(double radius) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
}
