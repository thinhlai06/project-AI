import 'package:material_ui/material_ui.dart';

/// Design tokens của MediCheck (docs/design/design-spec.md mục 3).
/// Màn hình chỉ lấy màu, cỡ chữ, khoảng cách từ đây; không viết số rời.
abstract final class AppColors {
  static const bg = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF4F6F9); // thẻ, ô nhập
  static const text = Color(0xFF111111); // 18,9:1 trên nền trắng
  static const textStrong2 = Color(
    0xFF4A4F57,
  ); // chữ trên nút bị khóa, nhãn tag
  static const muted = Color(0xFF5F6672); // chữ phụ, 5,8:1
  static const outline = Color(0xFF767C86); // viền nút/ô nhập, 4,2:1
  static const divider = Color(0xFFDDE1E7); // chỉ trang trí
  static const primary = Color(0xFF0B57D0); // chữ trắng trên nền này 6,4:1
  static const primaryTint = Color(0xFFE8F0FE);
  static const onPrimary = Color(0xFFFFFFFF);
  static const green = Color(0xFF187038); // chữ trắng 6,2:1
  static const greenTint = Color(0xFFE6F4EA);
  static const yellow = Color(
    0xFF8F5600,
  ); // chữ trắng 6,0:1; trên yellowTint 5,5:1
  static const yellowTint = Color(0xFFFFF4D6);
  static const red = Color(0xFFB3261E); // chữ trắng 6,5:1
  static const redTint = Color(0xFFFCE8E6);
  static const overlayYellow = Color(
    0xFFFFD479,
  ); // CHỈ nét đứt khoanh viên vàng trên ảnh
  static const scrimCamera = Color(0xD1000000); // đen 82%
  static const scrimFrame = Color(0x73000000); // đen 45%
  static const scrimDialog = Color(0x8C000000); // đen 55%
  static const scrimSheet = Color(0x80000000); // đen 50%
  static const scrimGuide = Color(0xB3000000); // đen 70%
}

abstract final class AppText {
  static const _f =
      'Roboto'; // font mặc định của Android; iOS dùng font hệ thống
  static const huge = TextStyle(
    fontFamily: _f,
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w700,
  );
  static const title = TextStyle(
    fontFamily: _f,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
  );
  static const cardTitle = TextStyle(
    fontFamily: _f,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w700,
  );
  static const button = TextStyle(
    fontFamily: _f,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
  );
  static const bodyStrong = TextStyle(
    fontFamily: _f,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w700,
  );
  static const bodyMedium = TextStyle(
    fontFamily: _f,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w500,
  );
  static const body = TextStyle(
    fontFamily: _f,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w400,
  );
}

abstract final class AppSpace {
  static const s = 8.0, m = 16.0, l = 24.0; // lề màn hình = 16
  static const xs = 4.0; // khe nhỏ: icon cạnh chữ ở AppBar, góc huy hiệu
  static const touchMin = 48.0;
  static const primaryButtonHeight = 64.0,
      secondaryButtonHeight = 56.0,
      appBarHeight = 56.0;
  static const radiusButton = 16.0,
      radiusCard = 16.0,
      radiusField = 12.0,
      radiusBox = 10.0;

  // Bổ sung ST-02 (ghi ở design-spec mục 3).
  static const buttonGap = 12.0; // giữa các nút trong BottomBar
  static const iconGap = 10.0; // icon cách chữ trong nút
  static const borderButton = 2.0; // viền nút phụ, nút nguy hiểm
  static const dividerThickness = 1.0;
  static const iconButton = 28.0; // icon trong nút và AppBar
  static const iconStatus = 22.0; // icon trong dòng trạng thái
  static const spinnerSize = 104.0, spinnerStroke = 10.0;
  static const statusCircleSmall = 64.0, statusCircleLarge = 112.0;
  static const statusIconSmall = 38.0, statusIconLarge = 64.0;
  static const strokeSolid = 4.0, strokeDashed = 4.0, strokeThick = 6.0;
  static const badgeSize = 26.0, badgeSizeRed = 28.0; // huy hiệu trạng thái
  static const maxTextScale = 1.5;
}
