/// Buổi uống thuốc (docs/glossary.md: `session` = sang, trua, chieu, toi).
enum Session {
  sang,
  trua,
  chieu,
  toi;

  /// Mã dùng trong database, route và payload.
  String get code => name;

  /// Đọc mã buổi; trả null khi mã không hợp lệ.
  static Session? tryParse(String? code) {
    for (final s in Session.values) {
      if (s.code == code) {
        return s;
      }
    }
    return null;
  }
}
