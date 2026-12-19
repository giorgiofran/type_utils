import 'package:test/test.dart';
import 'package:type_utils/type_utils.dart';

final class Tin extends Implementer<String> {
  const Tin(super.value);
}

final class Tin2 extends Implementer<String> {
  const Tin2(super.value);
}

void main() {
  group('Implementer', () {
    test('value, call, runtime identity, and equality', () {
      const code = Tin('abc');
      final code2 = Tin('abc');
      const code3 = Tin('abc');
      const code4 = Tin2('abc');

      expect(code(), 'abc');
      expect(code.value, 'abc');
      expect(code.toString(), 'Tin(abc)');

      final dd = code;
      expect(code, isA<Tin>());
      expect(dd, isA<Tin>());

      final c = code;
      expect(c.call(), 'abc');
      expect(Tin('abc'), code);
      expect(Tin('abc').hashCode, code.hashCode);
      expect(code == const Tin2('abc'), isFalse);
      expect(const Tin2('abc') == code, isFalse);

      expect(identical(c, code), isTrue);
      expect(identical(code2, code), isFalse);
      expect(identical(code3, code), isTrue);
      expect(identical(code4, code), isFalse);
      expect(identical(Tin('abc'), code), isFalse);

      expect(Tin('abd') == code, isFalse);
      expect(c, code);
    });

    test('equality returns false for unrelated objects', () {
      const code = Tin('abc');
      expect(code == Object(), isFalse);
    });
  });
}
