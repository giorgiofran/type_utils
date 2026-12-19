part of 'union_type.dart';

/// Runtime union wrapper holding a value matching one of five types:
/// [T1], [T2], [T3], [T4], or [T5].
abstract base class MultiUnionType<T1, T2, T3, T4, T5> extends UnionBase {
  /// Creates a [MultiUnionType] by matching [value] against [T1]–[T5].
  MultiUnionType(Object? value)
      : valueOne = _assignValue<T1>(value),
        valueTwo = _assignValue<T2>(value),
        valueThree = _assignValue<T3>(value),
        valueFour = _assignValue<T4>(value),
        valueFive = _assignValue<T5>(value);

  /// The value if it matched [T1], otherwise `null`.
  final T1? valueOne;

  /// The value if it matched [T2], otherwise `null`.
  final T2? valueTwo;

  /// The value if it matched [T3], otherwise `null`.
  final T3? valueThree;

  /// The value if it matched [T4], otherwise `null`.
  final T4? valueFour;

  /// The value if it matched [T5], otherwise `null`.
  final T5? valueFive;

  @override
  Object? get value =>
      valueOne ?? valueTwo ?? valueThree ?? valueFour ?? valueFive;

  /// Dispatches to the first non-null slot callback, or [orElse] if all slots
  /// are `null`.
  R when<R>({
    required R Function(T1 value) one,
    required R Function(T2 value) two,
    required R Function(T3 value) three,
    required R Function(T4 value) four,
    required R Function(T5 value) five,
    required R Function() orElse,
  }) {
    final v1 = valueOne;
    if (v1 != null) return one(v1);
    final v2 = valueTwo;
    if (v2 != null) return two(v2);
    final v3 = valueThree;
    if (v3 != null) return three(v3);
    final v4 = valueFour;
    if (v4 != null) return four(v4);
    final v5 = valueFive;
    if (v5 != null) return five(v5);
    return orElse();
  }
}
