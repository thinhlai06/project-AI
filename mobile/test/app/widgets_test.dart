import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/app/theme.dart';
import 'package:mobile/app/tokens.dart';
import 'package:mobile/app/widgets/big_card.dart';
import 'package:mobile/app/widgets/buttons.dart';
import 'package:mobile/app/widgets/screen_scaffold.dart';
import 'package:mobile/app/widgets/state_views.dart';
import 'package:mobile/app/widgets/status_badge.dart';
import 'package:mobile/core/domain/pill_status.dart';
import 'package:mobile/core/strings_vi.dart';

/// Dựng [child] trên màn 390 × 844 dp (design-spec mục 2) với cỡ chữ [scale].
Future<void> pumpScreen(
  WidgetTester tester,
  Widget child, {
  double scale = 1.0,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(theme: buildAppTheme(), builder: clampTextScale, home: child),
  );
  await tester.pump();
}

Widget inBar(List<Widget> children) => ScreenScaffold(
  body: const SizedBox.shrink(),
  bottomBar: BottomBar(children: children),
);

Finder semanticsWith(String label, {bool? button}) => find.byWidgetPredicate(
  (w) =>
      w is Semantics &&
      w.properties.label == label &&
      (button == null || w.properties.button == button),
);

void main() {
  testWidgets('system text scale reaches widgets and is capped at 1.5x', (
    tester,
  ) async {
    Future<double> heightAt(double scale) async {
      await pumpScreen(
        tester,
        const ScreenScaffold(body: Text('Chữ', style: AppText.body)),
        scale: scale,
      );
      return tester.getSize(find.text('Chữ')).height;
    }

    final h1 = await heightAt(1.0);
    final h15 = await heightAt(1.5);
    final h2 = await heightAt(2.0);
    expect(h15, closeTo(h1 * 1.5, 1));
    expect(h2, h15);
  });

  group('PrimaryButton', () {
    testWidgets('64 high, full width, Vietnamese semantics, tappable', (
      tester,
    ) async {
      var taps = 0;
      await pumpScreen(
        tester,
        inBar([PrimaryButton(label: 'Tôi hiểu rồi', onPressed: () => taps++)]),
      );
      final size = tester.getSize(find.byType(PrimaryButton));
      expect(size.height, greaterThanOrEqualTo(AppSpace.primaryButtonHeight));
      expect(size.width, 390 - 2 * AppSpace.m);
      expect(semanticsWith('Tôi hiểu rồi', button: true), findsOneWidget);
      await tester.tap(find.byType(PrimaryButton));
      expect(taps, 1);
    });

    testWidgets('disabled shows the reason above and cannot be tapped', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        inBar([
          const PrimaryButton(
            label: 'Đúng rồi, tạo lịch',
            onPressed: null,
            disabledReason: 'Còn dòng chưa có lịch.',
          ),
        ]),
      );
      expect(find.text('Còn dòng chưa có lịch.'), findsOneWidget);
      final reasonY = tester.getCenter(find.text('Còn dòng chưa có lịch.')).dy;
      final labelY = tester.getCenter(find.text('Đúng rồi, tạo lịch')).dy;
      expect(reasonY, lessThan(labelY));
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(PrimaryButton),
          matching: find.byType(Material),
        ),
      );
      expect(material.color, AppColors.divider);
    });
  });

  group('SecondaryButton and DangerButton', () {
    testWidgets('56 high with 2 dp border in accent color', (tester) async {
      await pumpScreen(
        tester,
        inBar([
          SecondaryButton(label: 'Hủy', onPressed: () {}),
          DangerButton(label: 'Xóa đơn', onPressed: () {}),
        ]),
      );
      for (final type in [SecondaryButton, DangerButton]) {
        final size = tester.getSize(find.byType(type));
        expect(
          size.height,
          greaterThanOrEqualTo(AppSpace.secondaryButtonHeight),
        );
        expect(size.width, greaterThanOrEqualTo(AppSpace.touchMin));
      }
      Color borderOf(Type t) {
        final m = tester.widget<Material>(
          find.descendant(of: find.byType(t), matching: find.byType(Material)),
        );
        return ((m.shape! as RoundedRectangleBorder).side).color;
      }

      expect(borderOf(SecondaryButton), AppColors.primary);
      expect(borderOf(DangerButton), AppColors.red);
      expect(semanticsWith('Hủy', button: true), findsOneWidget);
      expect(semanticsWith('Xóa đơn', button: true), findsOneWidget);
    });

    testWidgets('two compact buttons side by side fit at 1.5x', (tester) async {
      await pumpScreen(
        tester,
        inBar([
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Gửi người thân',
                  compact: true,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: AppSpace.buttonGap),
              Expanded(
                child: SecondaryButton(
                  label: StringsVi.cancel,
                  compact: true,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ]),
        scale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ScreenScaffold', () {
    testWidgets('back and listen are >= 48 dp with Vietnamese labels', (
      tester,
    ) async {
      var back = 0, listen = 0;
      await pumpScreen(
        tester,
        ScreenScaffold(
          onBack: () => back++,
          onListen: () => listen++,
          body: const Text('Nội dung'),
        ),
      );
      for (final label in [StringsVi.back, StringsVi.listenAgain]) {
        final f = semanticsWith(label, button: true);
        expect(f, findsOneWidget);
        final size = tester.getSize(f);
        expect(size.height, greaterThanOrEqualTo(AppSpace.touchMin));
        expect(size.width, greaterThanOrEqualTo(AppSpace.touchMin));
      }
      await tester.tap(find.text(StringsVi.back));
      await tester.tap(find.text(StringsVi.listenAgain));
      expect(back, 1);
      expect(listen, 1);
    });

    testWidgets('body is full width inside the 16 dp margins', (tester) async {
      await pumpScreen(
        tester,
        ScreenScaffold(
          body: PrimaryButton(label: 'Chọn đơn thuốc', onPressed: () {}),
        ),
      );
      final rect = tester.getRect(find.byType(PrimaryButton));
      expect(rect.left, AppSpace.m);
      expect(rect.width, 390 - 2 * AppSpace.m);
      expect(rect.height, AppSpace.primaryButtonHeight);
    });

    testWidgets('no back button when onBack is null', (tester) async {
      await pumpScreen(tester, const ScreenScaffold(body: Text('Nội dung')));
      expect(find.text(StringsVi.back), findsNothing);
      expect(find.text(StringsVi.listenAgain), findsOneWidget);
    });

    testWidgets('bottom bar stays fixed while long content scrolls', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        ScreenScaffold(
          onBack: () {},
          body: Column(
            children: [
              for (var i = 0; i < 30; i++) Text('Dòng $i', style: AppText.body),
            ],
          ),
          bottomBar: BottomBar(
            children: [PrimaryButton(label: 'Xong', onPressed: () {})],
          ),
        ),
        scale: 1.5,
      );
      expect(tester.takeException(), isNull);
      final before = tester.getRect(find.byType(PrimaryButton));
      expect(before.bottom, lessThanOrEqualTo(844));
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pump();
      expect(tester.getRect(find.byType(PrimaryButton)), before);
    });
  });

  group('StatusBadge', () {
    testWidgets('each status has color, icon, stroke and text', (tester) async {
      await pumpScreen(
        tester,
        const ScreenScaffold(
          body: Column(
            children: [
              StatusBadge(status: PillStatus.green),
              StatusBadge(status: PillStatus.yellow),
              StatusBadge(status: PillStatus.red),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.byIcon(Icons.question_mark), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.text(StringsVi.statusGreen), findsOneWidget);
      expect(find.text(StringsVi.statusYellow), findsOneWidget);
      expect(find.text(StringsVi.statusRed), findsOneWidget);
      expect(semanticsWith(StringsVi.statusRed), findsOneWidget);
    });

    test('stroke styles differ so status is readable without color', () {
      final g = StatusStyle.of(PillStatus.green);
      final y = StatusStyle.of(PillStatus.yellow);
      final r = StatusStyle.of(PillStatus.red);
      expect(
        [g.stroke, y.stroke, r.stroke],
        [StatusStroke.solid, StatusStroke.dashed, StatusStroke.thick],
      );
      expect([g.strokeWidth, y.strokeWidth, r.strokeWidth], [4, 4, 6]);
      expect({g.icon, y.icon, r.icon}.length, 3);
      expect({g.label, y.label, r.label}.length, 3);
    });

    testWidgets('custom label is used', (tester) async {
      await pumpScreen(
        tester,
        ScreenScaffold(
          body: StatusBadge(
            status: PillStatus.yellow,
            label: StringsVi.msgRowMissing(1),
          ),
        ),
      );
      expect(find.text('Còn thiếu 1 viên'), findsOneWidget);
    });
  });

  group('BigCard', () {
    testWidgets('tone sets background; tappable card has semantics', (
      tester,
    ) async {
      var taps = 0;
      await pumpScreen(
        tester,
        ScreenScaffold(
          body: BigCard(
            tone: CardTone.attention,
            semanticLabel: 'Thẻ cần chú ý',
            onTap: () => taps++,
            child: const Text('Nội dung'),
          ),
        ),
      );
      final m = tester.widget<Material>(
        find.descendant(
          of: find.byType(BigCard),
          matching: find.byType(Material),
        ),
      );
      expect(m.color, AppColors.yellowTint);
      expect(semanticsWith('Thẻ cần chú ý', button: true), findsOneWidget);
      expect(
        tester.getSize(find.byType(BigCard)).height,
        greaterThanOrEqualTo(AppSpace.touchMin),
      );
      await tester.tap(find.byType(BigCard));
      expect(taps, 1);
    });
  });

  group('LoadingView', () {
    testWidgets('spinner, sentence, only a cancel button', (tester) async {
      var cancels = 0;
      await pumpScreen(
        tester,
        LoadingView(
          title: StringsVi.msgReading,
          detail: 'Bác đừng thoát ra nhé.',
          onCancel: () => cancels++,
        ),
        scale: 1.5,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(StringsVi.msgReading), findsOneWidget);
      expect(find.byType(PrimaryButton), findsNothing);
      expect(find.text(StringsVi.back), findsNothing);
      await tester.tap(find.text(StringsVi.cancel));
      expect(cancels, 1);
    });
  });

  group('ErrorView', () {
    testWidgets('retry is the one primary button and an exit always exists', (
      tester,
    ) async {
      var retries = 0, exits = 0;
      await pumpScreen(
        tester,
        ErrorView(
          message: StringsVi.msgNoServer,
          onRetry: () => retries++,
          exitLabel: 'Tôi đã kiểm vỏ hộp',
          onExit: () => exits++,
          onBack: () {},
        ),
        scale: 1.5,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(PrimaryButton), findsOneWidget);
      expect(find.text(StringsVi.msgNoServer), findsOneWidget);
      await tester.tap(find.text(StringsVi.retry));
      await tester.tap(find.text('Tôi đã kiểm vỏ hộp'));
      expect(retries, 1);
      expect(exits, 1);
      expect(semanticsWith(StringsVi.retry, button: true), findsOneWidget);
    });
  });
}
