import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

enum _Variant { primary, secondary, danger }

/// Nút chính: cao 64, rộng hết bề ngang, góc 16, nền `primary`.
/// Một nút chính mỗi màn (P1). Khi khóa ([onPressed] null) thì nền `divider`,
/// chữ `textStrong2`, và [disabledReason] hiện ngay trên nút.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.disabledReason,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? disabledReason;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final button = _AppButton(
      variant: _Variant.primary,
      label: label,
      onPressed: onPressed,
      icon: icon,
      semanticLabel: semanticLabel,
    );
    final reason = disabledReason;
    if (onPressed != null || reason == null) {
      return button;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(reason, style: AppText.bodyMedium.copyWith(color: AppColors.text)),
        const SizedBox(height: AppSpace.s),
        button,
      ],
    );
  }
}

/// Nút phụ: cao 56, viền 2 `primary`, nền trắng.
/// Hai nút phụ cạnh nhau: đặt [compact] = true (chữ 20) trong `Row` + `Expanded`.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => _AppButton(
    variant: _Variant.secondary,
    label: label,
    onPressed: onPressed,
    icon: icon,
    compact: compact,
    semanticLabel: semanticLabel,
  );
}

/// Nút nguy hiểm: như nút phụ, viền và chữ `red`. Nơi dùng phải hỏi lại 2 bước.
class DangerButton extends StatelessWidget {
  const DangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => _AppButton(
    variant: _Variant.danger,
    label: label,
    onPressed: onPressed,
    icon: icon,
    compact: compact,
    semanticLabel: semanticLabel,
  );
}

class _AppButton extends StatelessWidget {
  const _AppButton({
    required this.variant,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
    this.semanticLabel,
  });

  final _Variant variant;
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final isPrimary = variant == _Variant.primary;
    final accent = variant == _Variant.danger
        ? AppColors.red
        : AppColors.primary;

    final Color fg;
    final Color bg;
    final BorderSide side;
    if (isPrimary) {
      fg = enabled ? AppColors.onPrimary : AppColors.textStrong2;
      bg = enabled ? AppColors.primary : AppColors.divider;
      side = BorderSide.none;
    } else {
      fg = enabled ? accent : AppColors.textStrong2;
      bg = AppColors.bg;
      side = BorderSide(
        color: enabled ? accent : AppColors.divider,
        width: AppSpace.borderButton,
      );
    }
    final height = isPrimary
        ? AppSpace.primaryButtonHeight
        : AppSpace.secondaryButtonHeight;
    final textStyle = (compact ? AppText.bodyStrong : AppText.button).copyWith(
      color: fg,
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppSpace.iconButton, color: fg),
          const SizedBox(width: AppSpace.iconGap),
        ],
        Flexible(
          child: Text(label, style: textStyle, textAlign: TextAlign.center),
        ),
      ],
    );

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      onTap: onPressed,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: height,
          minWidth: AppSpace.touchMin,
        ),
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpace.radiusButton),
            side: side,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.m,
                vertical: AppSpace.s,
              ),
              child: Center(widthFactor: 1, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
