import 'domain/session.dart';

/// Câu chữ tiếng Việt của app. Mọi chuỗi hiển thị chỉ đặt ở đây
/// (AGENTS.md; ui-ux-spec mục 5). Story sau chỉ thêm khối mới ở cuối file.
/// Câu kiểm thuốc (`summary`, `message`) lấy nguyên từ server, không đặt ở đây.
class StringsVi {
  const StringsVi._();

  // --- ST-01.3 / UC-12: kiểm tra kết nối ---
  static const String checkConnection = 'Kiểm tra kết nối';
  static const String notConnected = 'Chưa kết nối được';

  static String connected(String? modelVersion) =>
      modelVersion == null ? 'Đã kết nối' : 'Đã kết nối ($modelVersion)';

  // --- ST-02: chung ---
  static const String appName = 'MediCheck';
  static const String back = 'Quay lại';
  static const String listenAgain = 'Nghe lại';
  static const String retry = 'Thử lại';
  static const String cancel = 'Hủy';
  static const String close = 'Đóng';
  static const String goHome = 'Về màn chính';
  static const String loading = 'Đang tải';
  static const String notBuiltYet = 'Chưa làm';
  static const String notBuiltYetDetail = 'Màn này sẽ có trong bản sau.';

  // --- ST-02: buổi ---
  /// Tên buổi viết hoa chữ đầu: "Sáng".
  static String sessionTitle(Session s) => switch (s) {
    Session.sang => 'Sáng',
    Session.trua => 'Trưa',
    Session.chieu => 'Chiều',
    Session.toi => 'Tối',
  };

  /// Tên buổi trong câu: "sáng".
  static String sessionLower(Session s) => switch (s) {
    Session.sang => 'sáng',
    Session.trua => 'trưa',
    Session.chieu => 'chiều',
    Session.toi => 'tối',
  };

  // --- ST-02: nhãn trạng thái viên thuốc (P3, design-system mục 5) ---
  static const String statusGreen = 'Khớp đơn';
  static const String statusYellow = 'Viên chưa xác nhận';
  static const String statusRed = 'Không đúng cữ';

  // --- ST-02: câu app sở hữu (ui-ux-spec mục 5) ---
  /// MSG-REMIND
  static String msgRemind(Session s, int pills) =>
      'Đến giờ uống thuốc ${sessionLower(s)}, $pills viên.';

  /// MSG-TAKEN-ALREADY
  static String msgTakenAlready(Session s, String time) =>
      'Cữ ${sessionLower(s)} đã uống lúc $time.';

  /// MSG-TAKEN-OK
  static String msgTakenOk(Session s, String time) =>
      'Đã ghi nhận cữ ${sessionLower(s)} lúc $time.';

  /// MSG-READING
  static const String msgReading = 'Đang đọc đơn, xin chờ khoảng 10 giây.';

  /// MSG-CHECKING
  static const String msgChecking = 'Đang kiểm thuốc.';

  /// MSG-NO-SERVER
  static const String msgNoServer =
      'Chưa kết nối được máy kiểm thuốc. Bác thử lại, hoặc tự kiểm theo vỏ hộp.';

  /// MSG-BOX-CHECK
  static const String msgBoxCheck = 'Hãy đối chiếu tên trên vỏ hộp với đơn.';

  /// MSG-NOT-CHECKABLE
  static const String msgNotCheckable =
      'Thuốc của cữ này app chưa kiểm được bằng hình, hãy kiểm theo vỏ hộp.';

  /// MSG-ROW-MATCH
  static const String msgRowMatch = 'Khớp đơn';

  /// MSG-ROW-WRONG
  static const String msgRowWrong = 'Không đúng cữ';
  static const String msgRowWrongHint = 'Bỏ viên này ra.';

  /// MSG-ROW-KEEP
  static const String msgRowKeepHint = 'Để riêng ra.';

  /// MSG-ROW-UNSURE
  static const String msgRowUnsure = 'Viên chưa xác nhận';
  static const String msgRowUnsureHint = 'Hãy kiểm vỏ hộp';

  /// MSG-ROW-MISSING
  static String msgRowMissing(int n) => 'Còn thiếu $n viên';

  /// MSG-DISCLAIMER
  static const String msgDisclaimer =
      'App hỗ trợ đối chiếu với đơn, không thay thế dược sĩ.';

  /// MSG-REPLACE-PRES
  static String msgReplacePres(String date) =>
      'Đơn cũ (kê ngày $date) sẽ kết thúc khi bác tạo lịch cho đơn này.';

  /// MSG-SHARE-WARN
  static const String msgShareWarn =
      'Ảnh đơn có họ tên và số BHYT của bác. Chỉ gửi cho người thân tin cậy.';
}
