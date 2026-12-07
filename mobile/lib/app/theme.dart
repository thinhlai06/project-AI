import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Theme sáng duy nhất của app (ui-ux-spec mục 2; chế độ tối để giai đoạn 2).
ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryTint,
    onPrimaryContainer: AppColors.primary,
    secondary: AppColors.primary,
    onSecondary: AppColors.onPrimary,
    error: AppColors.red,
    onError: AppColors.onPrimary,
    errorContainer: AppColors.redTint,
    onErrorContainer: AppColors.red,
    surface: AppColors.bg,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.muted,
    surfaceContainerHighest: AppColors.surface,
    outline: AppColors.outline,
    outlineVariant: AppColors.divider,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      displaySmall: AppText.huge,
      headlineMedium: AppText.title,
      titleLarge: AppText.cardTitle,
      labelLarge: AppText.button,
      bodyLarge: AppText.body,
      bodyMedium: AppText.body,
      titleMedium: AppText.bodyStrong,
    ).apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: AppSpace.dividerThickness,
      space: AppSpace.dividerThickness,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      circularTrackColor: AppColors.divider,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}

/// Chặn cỡ chữ hệ thống ở [AppSpace.maxTextScale] (1,5×). Dùng trong
/// `MaterialApp.builder`.
Widget clampTextScale(BuildContext context, Widget? child) {
  return MediaQuery.withClampedTextScaling(
    maxScaleFactor: AppSpace.maxTextScale,
    child: child ?? const SizedBox.shrink(),
  );
}
