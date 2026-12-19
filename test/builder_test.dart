import 'package:test/test.dart';
import 'package:type_utils/builder.dart';

class _GreetingBuilder implements Builder<String> {
  const _GreetingBuilder(this.name);

  final String name;

  @override
  String build() => 'Hello, $name!';
}

class _ListBuilder<T> implements Builder<List<T>> {
  const _ListBuilder(this.items);

  final List<T> items;

  @override
  List<T> build() => List<T>.of(items);
}

void main() {
  group('Builder', () {
    test('builds strongly typed values', () {
      const builder = _GreetingBuilder('Dart');
      expect(builder.build(), 'Hello, Dart!');
    });

    test('supports generic return types', () {
      const builder = _ListBuilder<int>([1, 2, 3]);
      final built = builder.build();
      expect(built, isA<List<int>>());
      expect(built, [1, 2, 3]);
    });
  });
}
