import 'package:material_ui/material_ui.dart';

import '../../core/strings_vi.dart';
import '../tokens.dart';
import 'buttons.dart';
import 'screen_scaffold.dart';

/// Màn chờ (thiết kế `reading`, `checking`): vòng chờ 104, câu chính cỡ
/// `title`, câu phụ `muted`, chỉ một nút "Hủy". Không có AppBar.
class LoadingView extends StatelessWidget {
  const LoadingView({
    super.key,
    required this.title,
    this.detail,
    this.onCancel,
  });

  final String title;
  final String? detail;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      showAppBar: false,
      centerBody: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: AppSpace.spinnerSize,
              height: AppSpace.spinnerSize,
              child: CircularProgressIndicator(
                strokeWidth: AppSpace.spinnerStroke,
                color: AppColors.primary,
                backgroundColor: AppColors.divider,
                semanticsLabel: StringsVi.loading,
              ),
            ),
            const SizedBox(height: AppSpace.l),
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                style: AppText.title,
                textAlign: TextAlign.center,
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: AppSpace.l),
              Text(
                detail!,
                style: AppText.body.copyWith(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
      bottomBar: onCancel == null
          ? null
          : BottomBar(
              showDivider: false,
              children: [
                SecondaryButton(label: StringsVi.cancel, onPressed: onCancel),
              ],
            ),
    );
  }
}

/// Màn lỗi (thiết kế `result-error`): vòng 112 nền tint + biểu tượng, câu lỗi,
/// nút chính "Thử lại" và **luôn** có một lối thoát (P4).
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    required this.exitLabel,
    required this.onExit,
    this.detail,
    this.icon = Icons.cloud_off,
    this.onBack,
    this.onListen,
  });

  final String message;
  final String? detail;
  final IconData icon;
  final VoidCallback onRetry;
  final String exitLabel;
  final VoidCallback onExit;
  final VoidCallback? onBack;
  final VoidCallback? onListen;

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      onBack: onBack,
      onListen: onListen,
      centerBody: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSpace.statusCircleLarge,
              height: AppSpace.statusCircleLarge,
              decoration: const BoxDecoration(
                color: AppColors.yellowTint,
                shape: BoxShape.circle,
              ),
              child: ExcludeSemantics(
                child: Icon(
                  icon,
                  size: AppSpace.statusIconLarge,
                  color: AppColors.yellow,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.l),
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: AppText.title,
                textAlign: TextAlign.center,
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: AppSpace.l),
              Text(
                detail!,
                style: AppText.body.copyWith(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
      bottomBar: BottomBar(
        children: [
          PrimaryButton(
            label: StringsVi.retry,
            icon: Icons.refresh,
            onPressed: onRetry,
          ),
          SecondaryButton(label: exitLabel, onPressed: onExit),
        ],
      ),
    );
  }
}
