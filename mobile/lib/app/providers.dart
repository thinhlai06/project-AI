import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Provider gốc của app (system-architecture mục 4.2).
/// Story sau chỉ thêm khối mới ở cuối file:
/// - `databaseProvider` (drift) ở ST-03;
/// - `apiProvider` (MediCheckApi) ở ST-04.

// --- ST-02: mạng ---

/// Địa chỉ server mặc định cho máy giả lập (deployment.md mục 3).
/// ST-04.3 thay bằng giá trị `server_url` trong cài đặt.
const String kDefaultServerAddress = 'http://10.0.2.2:8000';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final serverBaseUriProvider = Provider<Uri>(
  (ref) => Uri.parse(kDefaultServerAddress),
);

// --- ST-02: cài đặt ---

/// Cài đặt của app (bảng `setting` trong erd.md). Đọc đồng bộ vì router cần
/// biết ngay lúc mở app; bản drift (ST-03) nạp giá trị trước `runApp` rồi
/// override [settingsRepositoryProvider].
abstract interface class SettingsRepository {
  bool get onboardingDone;
  Future<void> setOnboardingDone(bool value);
}

/// Bản tạm trong bộ nhớ (chủ dự án đồng ý 2026-12-07): mỗi lần mở app
/// lại vào WELCOME cho tới khi ST-03 có database.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({this._onboardingDone = false});

  bool _onboardingDone;

  @override
  bool get onboardingDone => _onboardingDone;

  @override
  Future<void> setOnboardingDone(bool value) async {
    _onboardingDone = value;
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => InMemorySettingsRepository(),
);

/// Cờ `onboarding_done`; router theo dõi cờ này để chuyển WELCOME ↔ HOME.
final onboardingDoneProvider = NotifierProvider<OnboardingDone, bool>(
  OnboardingDone.new,
);

class OnboardingDone extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsRepositoryProvider).onboardingDone;

  /// Gọi sau lần xác nhận đơn đầu tiên (FR-SET-03, ST-17.2).
  Future<void> markDone() async {
    await ref.read(settingsRepositoryProvider).setOnboardingDone(true);
    state = true;
  }
}
