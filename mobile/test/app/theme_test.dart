import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/app/theme.dart';
import 'package:mobile/app/tokens.dart';

void main() {
  group('tokens match design-spec section 3', () {
    test('font sizes', () {
      expect(AppText.body.fontSize, 20);
      expect(AppText.bodyStrong.fontSize, 20);
      expect(AppText.bodyMedium.fontSize, 20);
      expect(AppText.button.fontSize, 22);
      expect(AppText.cardTitle.fontSize, 24);
      expect(AppText.title.fontSize, 28);
      expect(AppText.huge.fontSize, 34);
    });

    test('no user-facing text style below 20', () {
      for (final s in [
        AppText.body,
        AppText.bodyMedium,
        AppText.bodyStrong,
        AppText.button,
        AppText.cardTitle,
        AppText.title,
        AppText.huge,
      ]) {
        expect(s.fontSize, greaterThanOrEqualTo(20));
      }
    });

    test('sizes and spacing', () {
      expect(AppSpace.touchMin, 48);
      expect(AppSpace.primaryButtonHeight, 64);
      expect(AppSpace.secondaryButtonHeight, 56);
      expect(AppSpace.appBarHeight, 56);
      expect([AppSpace.s, AppSpace.m, AppSpace.l], [8, 16, 24]);
      expect(AppSpace.maxTextScale, 1.5);
    });

    test('colors', () {
      expect(AppColors.bg, const Color(0xFFFFFFFF));
      expect(AppColors.text, const Color(0xFF111111));
      expect(AppColors.primary, const Color(0xFF0B57D0));
      expect(AppColors.green, const Color(0xFF187038));
      expect(AppColors.yellow, const Color(0xFF8F5600));
      expect(AppColors.red, const Color(0xFFB3261E));
    });
  });

  test('theme is light and uses token colors', () {
    final theme = buildAppTheme();
    expect(theme.brightness, Brightness.light);
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.scaffoldBackgroundColor, AppColors.bg);
    expect(theme.textTheme.bodyLarge?.fontSize, 20);
    expect(theme.textTheme.bodyLarge?.color, AppColors.text);
  });

  group('clampTextScale', () {
    Future<double> scaleOf(WidgetTester tester, double system) async {
      late double seen;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(system)),
          child: Builder(
            builder: (context) => clampTextScale(
              context,
              Builder(
                builder: (inner) {
                  seen = MediaQuery.textScalerOf(inner).scale(10) / 10;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      return seen;
    }

    testWidgets('2.0 is clamped to 1.5', (tester) async {
      expect(await scaleOf(tester, 2.0), closeTo(1.5, 1e-9));
    });

    testWidgets('1.2 is kept', (tester) async {
      expect(await scaleOf(tester, 1.2), closeTo(1.2, 1e-9));
    });
  });
}
