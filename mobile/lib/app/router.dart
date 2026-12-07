import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/domain/session.dart';
import '../features/settings/health_check_page.dart';
import 'placeholder_screen.dart';
import 'providers.dart';

/// Đường dẫn của mọi màn (ui-ux-spec mục 3). Màn nào cũng có một route;
/// màn chưa làm dùng [PlaceholderScreen]. Story sau chỉ thêm ở cuối.
abstract final class AppRoutes {
  static const home = '/'; // SCR-HOME
  static const welcome = '/welcome'; // SCR-WELCOME
  static const import_ = '/import'; // SCR-IMPORT
  static const presCamera = '/import/camera'; // SCR-PRES-CAMERA
  static const reading = '/reading'; // SCR-READING
  static const confirm = '/confirm'; // SCR-CONFIRM
  static String editLine(int index) => '/confirm/line/$index'; // SCR-EDIT-LINE
  static String dose(Session s) => '/dose/${s.code}'; // SCR-DOSE (thông báo)
  static String capture(Session s) => '/dose/${s.code}/capture'; // SCR-CAPTURE
  static String checking(Session s) => '/dose/${s.code}/checking';
  static String result(Session s) => '/dose/${s.code}/result'; // SCR-RESULT
  static String selfCheck(Session s) => '/dose/${s.code}/self-check'; // UC-08
  static const done = '/done'; // SCR-DONE
  static const share = '/share'; // SCR-SHARE
  static const prescriptions = '/prescriptions'; // danh sách đơn
  static String presDetail(int id) => '/prescriptions/$id'; // SCR-PRES-DETAIL
  static const history = '/history'; // SCR-HISTORY
  static const settings = '/settings'; // SCR-SETTINGS
}

/// Route được vào khi chưa `onboarding_done`: luồng nhập đơn lần đầu
/// (UC-01, UC-11) và cài đặt địa chỉ server.
bool _allowedBeforeOnboarding(String path) =>
    path == AppRoutes.welcome ||
    path == AppRoutes.import_ ||
    path.startsWith('${AppRoutes.import_}/') ||
    path == AppRoutes.reading ||
    path == AppRoutes.confirm ||
    path.startsWith('${AppRoutes.confirm}/') ||
    path == AppRoutes.share ||
    path == AppRoutes.settings;

/// Chuyển hướng gốc: chưa onboarding → WELCOME; rồi mà vào WELCOME → HOME.
String? onboardingRedirect({required bool onboarded, required String path}) {
  if (!onboarded) {
    return _allowedBeforeOnboarding(path) ? null : AppRoutes.welcome;
  }
  return path == AppRoutes.welcome ? AppRoutes.home : null;
}

/// `/dose/:session` với mã buổi sai → HOME.
String? _validSession(BuildContext context, GoRouterState state) =>
    Session.tryParse(state.pathParameters['session']) == null
    ? AppRoutes.home
    : null;

/// `:index` / `:id` không phải số không âm → HOME.
String? _validInt(GoRouterState state, String name) {
  final v = int.tryParse(state.pathParameters[name] ?? '');
  return v == null || v < 0 ? AppRoutes.home : null;
}

GoRoute _placeholder(
  String path,
  String screenId, {
  GoRouterRedirect? redirect,
}) => GoRoute(
  path: path,
  redirect: redirect,
  builder: (context, state) => PlaceholderScreen(screenId: screenId),
);

GoRouter buildRouter({
  required bool Function() isOnboarded,
  Listenable? refreshListenable,
  String initialLocation = AppRoutes.home,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) =>
        onboardingRedirect(onboarded: isOnboarded(), path: state.uri.path),
    routes: [
      _placeholder(AppRoutes.home, 'SCR-HOME'),
      _placeholder(AppRoutes.welcome, 'SCR-WELCOME'),
      _placeholder(AppRoutes.import_, 'SCR-IMPORT'),
      _placeholder(AppRoutes.presCamera, 'SCR-PRES-CAMERA'),
      _placeholder(AppRoutes.reading, 'SCR-READING'),
      _placeholder(AppRoutes.confirm, 'SCR-CONFIRM'),
      _placeholder(
        '/confirm/line/:index',
        'SCR-EDIT-LINE',
        redirect: (context, state) => _validInt(state, 'index'),
      ),
      _placeholder('/dose/:session', 'SCR-DOSE', redirect: _validSession),
      _placeholder(
        '/dose/:session/capture',
        'SCR-CAPTURE',
        redirect: _validSession,
      ),
      _placeholder(
        '/dose/:session/checking',
        'SCR-CHECKING',
        redirect: _validSession,
      ),
      _placeholder(
        '/dose/:session/result',
        'SCR-RESULT',
        redirect: _validSession,
      ),
      _placeholder(
        '/dose/:session/self-check',
        'SCR-SELF-CHECK',
        redirect: _validSession,
      ),
      _placeholder(AppRoutes.done, 'SCR-DONE'),
      _placeholder(AppRoutes.share, 'SCR-SHARE'),
      _placeholder(AppRoutes.prescriptions, 'SCR-PRES-LIST'),
      _placeholder(
        '/prescriptions/:id',
        'SCR-PRES-DETAIL',
        redirect: (context, state) => _validInt(state, 'id'),
      ),
      _placeholder(AppRoutes.history, 'SCR-HISTORY'),
      // TODO(ST-04.3): thay bằng SCR-SETTINGS thật; tạm giữ màn kiểm kết nối của ST-01.3.
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => HealthCheckPage(
            client: ref.watch(httpClientProvider),
            baseUri: ref.watch(serverBaseUriProvider),
          ),
        ),
      ),
    ],
  );
}

/// Router của app, đi theo [onboardingDoneProvider].
final routerProvider = Provider<GoRouter>((ref) {
  final onboarded = ValueNotifier<bool>(ref.read(onboardingDoneProvider));
  ref.listen<bool>(onboardingDoneProvider, (_, next) => onboarded.value = next);
  final router = buildRouter(
    isOnboarded: () => onboarded.value,
    refreshListenable: onboarded,
  );
  ref.onDispose(() {
    router.dispose();
    onboarded.dispose();
  });
  return router;
});
