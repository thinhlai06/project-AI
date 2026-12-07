import 'package:material_ui/material_ui.dart';

import '../../core/domain/pill_status.dart';
import '../../core/strings_vi.dart';
import '../tokens.dart';

/// Kiểu nét của một trạng thái (design-system mục 5).
enum StatusStroke { solid, dashed, thick }

/// Bốn dấu hiệu cùng lúc của một trạng thái: màu + biểu tượng + kiểu nét + chữ (P3).
class StatusStyle {
  const StatusStyle({
    required this.color,
    required this.tint,
    required this.icon,
    required this.stroke,
    required this.strokeWidth,
    required this.label,
  });

  final Color color;
  final Color tint;
  final IconData icon;
  final StatusStroke stroke;
  final double strokeWidth;
  final String label;

  static StatusStyle of(PillStatus status) => switch (status) {
    PillStatus.green => const StatusStyle(
      color: AppColors.green,
      tint: AppColors.greenTint,
      icon: Icons.check,
      stroke: StatusStroke.solid,
      strokeWidth: AppSpace.strokeSolid,
      label: StringsVi.statusGreen,
    ),
    PillStatus.yellow => const StatusStyle(
      color: AppColors.yellow,
      tint: AppColors.yellowTint,
      icon: Icons.question_mark,
      stroke: StatusStroke.dashed,
      strokeWidth: AppSpace.strokeDashed,
      label: StringsVi.statusYellow,
    ),
    PillStatus.red => const StatusStyle(
      color: AppColors.red,
      tint: AppColors.redTint,
      icon: Icons.close,
      stroke: StatusStroke.thick,
      strokeWidth: AppSpace.strokeThick,
      label: StringsVi.statusRed,
    ),
  };
}

/// Nhãn trạng thái: ô vuông màu với biểu tượng trắng + chữ màu trạng thái,
/// trong khung nền tint có viền theo kiểu nét. Chỉ hiển thị, không quyết định
/// xanh (BR-01).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.label});

  final PillStatus status;

  /// Chữ thay cho nhãn mặc định (ví dụ "Còn thiếu 1 viên").
  final String? label;

  @override
  Widget build(BuildContext context) {
    final style = StatusStyle.of(status);
    final text = label ?? style.label;
    final square = status == PillStatus.red
        ? AppSpace.badgeSizeRed
        : AppSpace.badgeSize;

    return Semantics(
      container: true,
      label: text,
      excludeSemantics: true,
      child: CustomPaint(
        painter: _StrokePainter(style),
        child: Container(
          decoration: BoxDecoration(
            color: style.tint,
            borderRadius: BorderRadius.circular(AppSpace.radiusBox),
          ),
          padding: EdgeInsets.all(style.strokeWidth + AppSpace.s / 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: square,
                height: square,
                decoration: BoxDecoration(
                  color: style.color,
                  borderRadius: BorderRadius.circular(AppSpace.s / 2),
                ),
                child: Icon(
                  style.icon,
                  size: AppSpace.iconStatus,
                  color: AppColors.onPrimary,
                ),
              ),
              const SizedBox(width: AppSpace.s),
              Flexible(
                child: Text(
                  text,
                  style: AppText.bodyStrong.copyWith(color: style.color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StrokePainter extends CustomPainter {
  _StrokePainter(this.style);

  final StatusStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final w = style.strokeWidth;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w / 2, w / 2, size.width - w, size.height - w),
      const Radius.circular(AppSpace.radiusBox),
    );
    final paint = Paint()
      ..color = style.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    final path = Path()..addRRect(rrect);
    if (style.stroke != StatusStroke.dashed) {
      canvas.drawPath(path, paint);
      return;
    }
    const dash = 3 * AppSpace.strokeDashed;
    const gap = 2 * AppSpace.strokeDashed;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_StrokePainter old) => old.style != style;
}
