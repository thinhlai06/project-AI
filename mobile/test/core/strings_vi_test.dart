import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/domain/session.dart';
import 'package:mobile/core/strings_vi.dart';

/// TC-15: không có chuỗi chữ cấm trong `strings_vi.dart` (ui-ux-spec mục 5).
/// Test chạy từ thư mục `mobile/` (mặc định của `flutter test`).
void main() {
  final source = File('lib/core/strings_vi.dart').readAsStringSync();
  final lower = source.toLowerCase();

  group('TC-15 forbidden words in strings_vi.dart', () {
    const phrases = [
      'an toàn',
      'chắc chắn đúng',
      'có thể là thuốc',
      'viên màu',
    ];
    for (final p in phrases) {
      test('no "$p"', () {
        expect(lower.contains(p), isFalse, reason: 'found "$p"');
      });
    }

    // Tên màu của viên: không câu nào được gọi tên màu.
    const colors = [
      'trắng',
      'vàng',
      'đỏ',
      'xanh',
      'hồng',
      'nâu',
      'tím',
      'đen',
      'cam',
    ];
    for (final c in colors) {
      test('no color word "$c"', () {
        final re = RegExp('(?<!\\p{L})$c(?!\\p{L})', unicode: true);
        expect(re.hasMatch(lower), isFalse, reason: 'found "$c"');
      });
    }
  });

  test('Vietnamese string literals live only in strings_vi.dart', () {
    // Ký tự chỉ có trong tiếng Việt (có dấu); chuỗi chứa chúng là câu hiển thị.
    final vi = RegExp(
      '[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ]',
      caseSensitive: false,
    );
    final single = RegExp(r"'([^'\\]|\\.)*'");
    final double = RegExp(r'"([^"\\]|\\.)*"');
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final path = f.path.replaceAll('\\', '/');
      if (path.endsWith('lib/core/strings_vi.dart')) continue;
      for (final line in f.readAsLinesSync()) {
        final code = line.trimLeft().startsWith('//')
            ? ''
            : line.split(' //').first;
        for (final m in [
          ...single.allMatches(code),
          ...double.allMatches(code),
        ]) {
          if (vi.hasMatch(m.group(0)!)) offenders.add('$path: ${m.group(0)}');
        }
      }
    }
    expect(offenders, isEmpty);
  });

  group('messages', () {
    test('MSG-REMIND', () {
      expect(
        StringsVi.msgRemind(Session.sang, 3),
        'Đến giờ uống thuốc sáng, 3 viên.',
      );
    });
    test('MSG-TAKEN-ALREADY', () {
      expect(
        StringsVi.msgTakenAlready(Session.sang, '7:05'),
        'Cữ sáng đã uống lúc 7:05.',
      );
    });
    test('MSG-TAKEN-OK', () {
      expect(
        StringsVi.msgTakenOk(Session.toi, '20:10'),
        'Đã ghi nhận cữ tối lúc 20:10.',
      );
    });
    test('MSG-REPLACE-PRES', () {
      expect(
        StringsVi.msgReplacePres('18/05/2020'),
        'Đơn cũ (kê ngày 18/05/2020) sẽ kết thúc khi bác tạo lịch cho đơn này.',
      );
    });
    test('MSG-ROW-MISSING', () {
      expect(StringsVi.msgRowMissing(1), 'Còn thiếu 1 viên');
    });
    test('session names cover every session', () {
      for (final s in Session.values) {
        expect(StringsVi.sessionTitle(s), isNotEmpty);
        expect(
          StringsVi.sessionLower(s),
          StringsVi.sessionTitle(s).toLowerCase(),
        );
      }
    });
  });

  group('Session', () {
    test('tryParse', () {
      expect(Session.tryParse('sang'), Session.sang);
      expect(Session.tryParse('toi'), Session.toi);
      expect(Session.tryParse('xyz'), isNull);
      expect(Session.tryParse(null), isNull);
    });
  });
}
