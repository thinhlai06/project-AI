import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/strings_vi.dart';
import 'tokens.dart';
import 'widgets/buttons.dart';
import 'widgets/screen_scaffold.dart';

/// Màn tạm cho SCR chưa làm (ST-02.4). Story của màn đó thay nó trong router.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.screenId});

  /// Mã SCR-xx, chỉ để người phát triển nhận ra màn.
  final String screenId;

  @override
  Widget build(BuildContext context) {
    void back() => context.canPop() ? context.pop() : context.go('/');

    return ScreenScaffold(
      onBack: back,
      centerBody: true,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            StringsVi.notBuiltYet,
            style: AppText.title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.m),
          Text(
            StringsVi.notBuiltYetDetail,
            style: AppText.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.s),
          Text(
            screenId,
            style: AppText.body.copyWith(color: AppColors.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      bottomBar: BottomBar(
        children: [
          PrimaryButton(
            label: StringsVi.goHome,
            onPressed: () => context.go('/'),
          ),
        ],
      ),
    );
  }
}
