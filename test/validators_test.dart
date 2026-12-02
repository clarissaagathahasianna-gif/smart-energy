import 'package:flutter_test/flutter_test.dart';
import 'package:smartenergy/core/validators.dart';

void main() {
  test('email', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('bukan-email'), isNotNull);
    expect(Validators.email('a@b.id'), isNull);
  });

  test('password minimal 6 karakter', () {
    expect(Validators.password('12345'), isNotNull);
    expect(Validators.password('123456'), isNull);
  });

  test('parseNumber menerima format Indonesia', () {
    expect(Validators.parseNumber('1.200'), 1200);
    expect(Validators.parseNumber('2.5'), 2.5);
    expect(Validators.parseNumber('1.200,5'), 1200.5);
    expect(Validators.parseNumber('2,5'), 2.5);
    expect(Validators.parseNumber('840'), 840);
    expect(Validators.parseNumber('abc'), isNull);
  });

  test('daya dan durasi', () {
    expect(Validators.power('0'), isNotNull);
    expect(Validators.power('840'), isNull);
    expect(Validators.duration('25'), isNotNull);
    expect(Validators.duration('24'), isNull);
    expect(Validators.duration('0,5'), isNull);
  });
}
