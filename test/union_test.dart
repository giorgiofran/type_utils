import 'package:test/test.dart';
import 'package:type_utils/union.dart';

final class _StringOrInt extends UnionType<String, int> {
  _StringOrInt(super.value);
}

final class _OtherStringOrInt extends UnionType<String, int> {
  _OtherStringOrInt(super.value);
}

final class _ListOrMap extends UnionType<List<String>, Map<String, int>> {
  _ListOrMap(super.value);
}

final class _FiveUnion
    extends MultiUnionType<String, int, double, bool, List<int>> {
  _FiveUnion(super.value);
}

final class _NineUnion
    extends
        HugeUnionType<
          String,
          int,
          double,
          bool,
          List<int>,
          Map<String, int>,
          Set<String>,
          DateTime,
          Duration
        > {
  _NineUnion(super.value);
}

void main() {
  group('UnionType', () {
    test('matches T1, T2, and null/unmatched values', () {
      final str = _StringOrInt('hello');
      final num = _StringOrInt(42);
      final empty = _StringOrInt(3.14);
      final nul = _StringOrInt(null);

      expect(str.valueOne, 'hello');
      expect(str.valueTwo, isNull);
      expect(str.value, 'hello');
      expect(str.isNull, isFalse);

      expect(num.valueOne, isNull);
      expect(num.valueTwo, 42);
      expect(num.value, 42);
      expect(num.isNull, isFalse);

      expect(empty.isNull, isTrue);
      expect(empty.value, isNull);
      expect(nul.isNull, isTrue);
      expect(nul.value, isNull);
    });

    test('handles typed List and Map casts safely', () {
      final validList = _ListOrMap(<String>['a', 'b']);
      final wrongList = _ListOrMap(<int>[1, 2]);
      final validMap = _ListOrMap(<String, int>{'a': 1});
      final wrongMap = _ListOrMap(<String, String>{'a': 'x'});

      expect(validList.valueOne, ['a', 'b']);
      expect(wrongList.isNull, isTrue);
      expect(validMap.valueTwo, {'a': 1});
      expect(wrongMap.isNull, isTrue);
    });

    test('equality, hashCode, and toString', () {
      final a = _StringOrInt(10);
      final b = _StringOrInt(10);
      final c = _StringOrInt(20);
      final other = _OtherStringOrInt(10);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
      expect(a == other, isFalse);
      expect(other == a, isFalse);
      expect(a.toString(), '_StringOrInt(10)');
    });

    test('when dispatches exhaustively', () {
      expect(
        _StringOrInt('hi')
            .when(one: (s) => 's:$s', two: (i) => 'i:$i', orElse: () => 'none'),
        's:hi',
      );
      expect(
        _StringOrInt(7)
            .when(one: (s) => 's:$s', two: (i) => 'i:$i', orElse: () => 'none'),
        'i:7',
      );
      expect(
        _StringOrInt(false)
            .when(one: (s) => 's:$s', two: (i) => 'i:$i', orElse: () => 'none'),
        'none',
      );
    });
  });

  group('MultiUnionType', () {
    test('shares equality, hashCode, and exhaustive when', () {
      final a = _FiveUnion(true);
      final b = _FiveUnion(true);
      final c = _FiveUnion(3.5);

      expect(a, isA<UnionBase>());
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
      expect(
        c.when(
          one: (_) => '1',
          two: (_) => '2',
          three: (d) => '3:$d',
          four: (_) => '4',
          five: (_) => '5',
          orElse: () => 'none',
        ),
        '3:3.5',
      );
    });
  });

  group('HugeUnionType', () {
    test('shares equality, hashCode, and exhaustive when', () {
      const duration = Duration(seconds: 5);
      final a = _NineUnion(duration);
      final b = _NineUnion(duration);
      final c = _NineUnion(DateTime(2025));

      expect(a, isA<UnionBase>());
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
      expect(
        a.when(
          one: (_) => '1',
          two: (_) => '2',
          three: (_) => '3',
          four: (_) => '4',
          five: (_) => '5',
          six: (_) => '6',
          seven: (_) => '7',
          eight: (_) => '8',
          nine: (d) => '9:${d.inSeconds}',
          orElse: () => 'none',
        ),
        '9:5',
      );
    });
  });
}
