import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/app/placeholder_screen.dart';
import 'package:mobile/app/providers.dart';
import 'package:mobile/app/router.dart';
import 'package:mobile/core/domain/session.dart';
import 'package:mobile/core/strings_vi.dart';
import 'package:mobile/features/settings/health_check_page.dart';
import 'package:mobile/main.dart';

http.Client okClient() => MockClient(
  (req) async => http.Response.bytes(
    utf8.encode(jsonEncode({'ok': true, 'model_version': 'final-2026-11-08'})),
    200,
  ),
);

/// Dựng app thật với cài đặt trong bộ nhớ và server giả.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  required bool onboarded,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(
        InMemorySettingsRepository(onboardingDone: onboarded),
      ),
      httpClientProvider.overrideWithValue(okClient()),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MediCheckApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

String location(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

Future<void> go(WidgetTester tester, ProviderContainer c, String path) async {
  c.read(routerProvider).go(path);
  await tester.pumpAndSettle();
}

String? screenId(WidgetTester tester) {
  final f = find.byType(PlaceholderScreen);
  return f.evaluate().isEmpty
      ? null
      : tester.widget<PlaceholderScreen>(f).screenId;
}

void main() {
  group('onboardingRedirect', () {
    test('not onboarded: home and dose go to WELCOME', () {
      for (final p in ['/', '/dose/sang', '/history', '/prescriptions/1']) {
        expect(onboardingRedirect(onboarded: false, path: p), '/welcome');
      }
    });

    test('not onboarded: first-run import flow and settings stay', () {
      for (final p in [
        '/welcome',
        '/import',
        '/import/camera',
        '/reading',
        '/confirm',
        '/confirm/line/0',
        '/share',
        '/settings',
      ]) {
        expect(
          onboardingRedirect(onboarded: false, path: p),
          isNull,
          reason: p,
        );
      }
    });

    test('not onboarded: look-alike paths are not let through', () {
      expect(
        onboardingRedirect(onboarded: false, path: '/importx'),
        '/welcome',
      );
      expect(
        onboardingRedirect(onboarded: false, path: '/confirmed'),
        '/welcome',
      );
    });

    test('onboarded: WELCOME goes HOME, others stay', () {
      expect(onboardingRedirect(onboarded: true, path: '/welcome'), '/');
      expect(onboardingRedirect(onboarded: true, path: '/'), isNull);
      expect(onboardingRedirect(onboarded: true, path: '/dose/toi'), isNull);
    });
  });

  group('AppRoutes', () {
    test('path builders', () {
      expect(AppRoutes.dose(Session.sang), '/dose/sang');
      expect(AppRoutes.capture(Session.toi), '/dose/toi/capture');
      expect(AppRoutes.result(Session.trua), '/dose/trua/result');
      expect(AppRoutes.editLine(2), '/confirm/line/2');
      expect(AppRoutes.presDetail(7), '/prescriptions/7');
    });
  });

  group('app routing', () {
    testWidgets('app starts on WELCOME when not onboarded', (tester) async {
      final c = await pumpApp(tester, onboarded: false);
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(location(c), '/welcome');
      expect(screenId(tester), 'SCR-WELCOME');
    });

    testWidgets('app starts on HOME when onboarded', (tester) async {
      final c = await pumpApp(tester, onboarded: true);
      expect(location(c), '/');
      expect(screenId(tester), 'SCR-HOME');
    });

    testWidgets('marking onboarding done moves WELCOME to HOME', (
      tester,
    ) async {
      final c = await pumpApp(tester, onboarded: false);
      await c.read(onboardingDoneProvider.notifier).markDone();
      await tester.pumpAndSettle();
      expect(location(c), '/');
      expect(c.read(settingsRepositoryProvider).onboardingDone, isTrue);
    });

    testWidgets('every SCR has a route that builds without errors', (
      tester,
    ) async {
      final c = await pumpApp(tester, onboarded: true);
      final expected = <String, String>{
        AppRoutes.home: 'SCR-HOME',
        AppRoutes.import_: 'SCR-IMPORT',
        AppRoutes.presCamera: 'SCR-PRES-CAMERA',
        AppRoutes.reading: 'SCR-READING',
        AppRoutes.confirm: 'SCR-CONFIRM',
        AppRoutes.editLine(0): 'SCR-EDIT-LINE',
        AppRoutes.dose(Session.sang): 'SCR-DOSE',
        AppRoutes.capture(Session.sang): 'SCR-CAPTURE',
        AppRoutes.checking(Session.sang): 'SCR-CHECKING',
        AppRoutes.result(Session.sang): 'SCR-RESULT',
        AppRoutes.selfCheck(Session.sang): 'SCR-SELF-CHECK',
        AppRoutes.done: 'SCR-DONE',
        AppRoutes.share: 'SCR-SHARE',
        AppRoutes.prescriptions: 'SCR-PRES-LIST',
        AppRoutes.presDetail(1): 'SCR-PRES-DETAIL',
        AppRoutes.history: 'SCR-HISTORY',
      };
      for (final e in expected.entries) {
        await go(tester, c, e.key);
        expect(location(c), e.key);
        expect(screenId(tester), e.value, reason: e.key);
        expect(tester.takeException(), isNull, reason: e.key);
      }
      await go(tester, c, AppRoutes.settings);
      expect(find.byType(HealthCheckPage), findsOneWidget);
    });

    testWidgets('/dose/:session opens for each session (notification)', (
      tester,
    ) async {
      final c = await pumpApp(tester, onboarded: true);
      for (final s in Session.values) {
        await go(tester, c, AppRoutes.dose(s));
        expect(location(c), '/dose/${s.code}');
        expect(screenId(tester), 'SCR-DOSE');
      }
    });

    testWidgets('bad session or id goes HOME', (tester) async {
      final c = await pumpApp(tester, onboarded: true);
      for (final p in [
        '/dose/xyz',
        '/dose/xyz/result',
        '/prescriptions/abc',
        '/confirm/line/-1',
      ]) {
        await go(tester, c, p);
        expect(location(c), '/', reason: p);
      }
    });

    testWidgets('placeholder shows "Chưa làm" and goes home', (tester) async {
      final c = await pumpApp(tester, onboarded: true);
      await go(tester, c, AppRoutes.history);
      expect(find.text(StringsVi.notBuiltYet), findsOneWidget);
      await tester.tap(find.text(StringsVi.goHome));
      await tester.pumpAndSettle();
      expect(location(c), '/');
    });

    testWidgets('back on a pushed placeholder pops to the previous screen', (
      tester,
    ) async {
      final c = await pumpApp(tester, onboarded: true);
      c.read(routerProvider).push(AppRoutes.history);
      await tester.pumpAndSettle();
      await tester.tap(find.text(StringsVi.back));
      await tester.pumpAndSettle();
      expect(location(c), '/');
      expect(screenId(tester), 'SCR-HOME');
    });
  });

  test('GoRouter is created once per container', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(routerProvider), isA<GoRouter>());
    expect(identical(c.read(routerProvider), c.read(routerProvider)), isTrue);
  });
}
