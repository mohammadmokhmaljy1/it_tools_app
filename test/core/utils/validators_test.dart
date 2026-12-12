import 'package:flutter_test/flutter_test.dart';
import 'package:it_tools_app/core/utils/validators.dart';

void main() {
  group('Validators.password (BR-03)', () {
    test('يرفض كلمة المرور الفارغة', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password(null), isNotNull);
    });

    test('يرفض كلمة المرور الأقل من 8 أحرف', () {
      expect(Validators.password('abc1234'), isNotNull);
    });

    test('يرفض كلمة المرور التي تحتوي أرقاماً فقط بدون حروف', () {
      expect(Validators.password('12345678'), isNotNull);
    });

    test('يرفض كلمة المرور التي تحتوي حروفاً فقط بدون أرقام', () {
      expect(Validators.password('abcdefgh'), isNotNull);
    });

    test('يقبل كلمة المرور الصحيحة (8+ أحرف وحرف ورقم)', () {
      expect(Validators.password('pass1234'), isNull);
    });
  });

  group('Validators.optionalSyrianPhone', () {
    test('يقبل الحقل الفارغ لأنه اختياري', () {
      expect(Validators.optionalSyrianPhone(''), isNull);
      expect(Validators.optionalSyrianPhone(null), isNull);
    });

    test('يقبل الرقم السوري الصحيح 09xxxxxxxx', () {
      expect(Validators.optionalSyrianPhone('0912345678'), isNull);
    });

    test('يرفض الصيغة غير الصحيحة', () {
      expect(Validators.optionalSyrianPhone('0812345678'), isNotNull);
      expect(Validators.optionalSyrianPhone('0912345'), isNotNull);
    });
  });
}
