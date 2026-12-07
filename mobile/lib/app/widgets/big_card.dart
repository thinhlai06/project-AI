import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Nền của thẻ (design-spec mục 4, `AppCard`).
enum CardTone { neutral, primary, attention }

/// Thẻ lớn: nền `surface` (hoặc tint), góc 16, đệm 16. Thẻ cần chú ý dùng
/// [CardTone.attention] và phải kèm biểu tượng + câu chữ trong [child].
class BigCard extends StatelessWidget {
  const BigCard({
    super.key,
    required this.child,
    this.tone = CardTone.neutral,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final CardTone tone;
  final VoidCallback? onTap;

  /// Nhãn TalkBack khi thẻ bấm được.
  final String? semanticLabel;

  Color get _color => switch (tone) {
    CardTone.neutral => AppColors.surface,
    CardTone.primary => AppColors.primaryTint,
    CardTone.attention => AppColors.yellowTint,
  };

  @override
  Widget build(BuildContext context) {
    Widget card = Material(
      color: _color,
      borderRadius: BorderRadius.circular(AppSpace.radiusCard),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpace.touchMin),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.m),
            child: child,
          ),
        ),
      ),
    );
    if (onTap != null) {
      card = Semantics(
        container: true,
        button: true,
        label: semanticLabel,
        onTap: onTap,
        child: card,
      );
    }
    return card;
  }
}
