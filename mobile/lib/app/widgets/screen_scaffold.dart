import 'package:material_ui/material_ui.dart';

import '../../core/strings_vi.dart';
import '../tokens.dart';

/// Khung chung của mọi màn (design-spec mục 4): AppBar tự dựng cao 56 với
/// "‹ Quay lại" (khi có [onBack]) và "Nghe lại" (khi [showListen]); nội dung
/// cuộn; [bottomBar] cố định ở đáy và được đẩy lên khi bàn phím mở.
class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.body,
    this.onBack,
    this.onListen,
    this.showAppBar = true,
    this.showListen = true,
    this.bottomBar,
    this.scrollable = true,
    this.centerBody = false,
  });

  final Widget body;

  /// Null: không có nút "Quay lại" (WELCOME, HOME, DONE).
  final VoidCallback? onBack;

  /// Đọc lại nội dung chính; giọng nói nối ở ST-11.1.
  final VoidCallback? onListen;
  final bool showAppBar;
  final bool showListen;
  final Widget? bottomBar;
  final bool scrollable;

  /// Đặt nội dung giữa màn (màn chờ, màn lỗi, màn chào).
  final bool centerBody;

  @override
  Widget build(BuildContext context) {
    final padded = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
      child: body,
    );
    final Widget content;
    if (scrollable) {
      content = LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: centerBody
                ? Center(child: padded)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [padded],
                  ),
          ),
        ),
      );
    } else {
      content = centerBody ? Center(child: padded) : padded;
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showAppBar)
              _TopBar(
                onBack: onBack,
                onListen: onListen,
                showListen: showListen,
              ),
            Expanded(child: content),
            ?bottomBar,
          ],
        ),
      ),
    );
  }
}

/// Thanh nút cố định ở đáy: đệm 16, nền trắng, kẻ `divider` 1 dp phía trên,
/// các nút xếp dọc cách nhau 12.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.children, this.showDivider = true});

  final List<Widget> children;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final spaced = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) spaced.add(const SizedBox(height: AppSpace.buttonGap));
      spaced.add(children[i]);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: showDivider
            ? const Border(
                top: BorderSide(
                  color: AppColors.divider,
                  width: AppSpace.dividerThickness,
                ),
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: spaced,
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onBack,
    required this.onListen,
    required this.showListen,
  });

  final VoidCallback? onBack;
  final VoidCallback? onListen;
  final bool showListen;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpace.appBarHeight),
      child: Padding(
        padding: const EdgeInsets.only(left: AppSpace.s / 2, right: AppSpace.s),
        child: Row(
          children: [
            if (onBack != null)
              Flexible(
                child: _BarAction(
                  icon: Icons.arrow_back_ios_new,
                  label: StringsVi.back,
                  onTap: onBack!,
                ),
              ),
            const Spacer(),
            if (showListen)
              Flexible(
                child: _BarAction(
                  icon: Icons.volume_up,
                  label: StringsVi.listenAgain,
                  onTap: onListen ?? () {},
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BarAction extends StatelessWidget {
  const _BarAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpace.radiusField),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpace.touchMin,
            minWidth: AppSpace.touchMin,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppSpace.iconButton, color: AppColors.primary),
                const SizedBox(width: AppSpace.s / 2),
                Flexible(
                  child: Text(
                    label,
                    style: AppText.bodyMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
