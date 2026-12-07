import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'core/strings_vi.dart';

void main() {
  runApp(const ProviderScope(child: MediCheckApp()));
}

/// Gốc app: theme từ token, chặn cỡ chữ 1,5×, router go_router (ST-02).
class MediCheckApp extends ConsumerWidget {
  const MediCheckApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: StringsVi.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: clampTextScale,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
