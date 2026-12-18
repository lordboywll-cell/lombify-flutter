import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/utils/validators.dart';

void main() {
  test('validateRequired menolak kosong dan spasi saja', () {
    expect(validateRequired('  ', 'Nama lomba'), 'Nama lomba wajib diisi.');
    expect(validateRequired(null, 'Bidang'), 'Bidang wajib diisi.');
    expect(validateRequired('x', 'y'), isNull);
  });

  test('validateEmail', () {
    expect(validateEmail(''), 'Email wajib diisi.');
    expect(validateEmail('abc'), 'Format email tidak valid.');
    expect(validateEmail(' a@b.co '), isNull);
  });

  test('validatePassword', () {
    expect(validatePassword(null), 'Password wajib diisi.');
    expect(validatePassword('12345678'), isNull);
  });
}
