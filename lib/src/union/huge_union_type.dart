part of 'union_type.dart';

/// Runtime union wrapper holding a value matching one of nine types:
/// [T1] through [T9].
abstract base class HugeUnionType<T1, T2, T3, T4, T5, T6, T7, T8, T9>
    extends UnionBase {
  /// Creates a [HugeUnionType] by matching [value] against [T1]–[T9].
  HugeUnionType(Object? value)
      : valueOne = _assignValue<T1>(value),
        valueTwo = _assignValue<T2>(value),
        valueThree = _assignValue<T3>(value),
        valueFour = _assignValue<T4>(value),
        valueFive = _assignValue<T5>(value),
        valueSix = _assignValue<T6>(value),
        valueSeven = _assignValue<T7>(value),
        valueEight = _assignValue<T8>(value),
        valueNine = _assignValue<T9>(value);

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

  /// The value if it matched [T6], otherwise `null`.
  final T6? valueSix;

  /// The value if it matched [T7], otherwise `null`.
  final T7? valueSeven;

  /// The value if it matched [T8], otherwise `null`.
  final T8? valueEight;

  /// The value if it matched [T9], otherwise `null`.
  final T9? valueNine;

  @override
  Object? get value =>
      valueOne ??
      valueTwo ??
      valueThree ??
      valueFour ??
      valueFive ??
      valueSix ??
      valueSeven ??
      valueEight ??
      valueNine;

  /// Dispatches to the first non-null slot callback, or [orElse] if all slots
  /// are `null`.
  R when<R>({
    required R Function(T1 value) one,
    required R Function(T2 value) two,
    required R Function(T3 value) three,
    required R Function(T4 value) four,
    required R Function(T5 value) five,
    required R Function(T6 value) six,
    required R Function(T7 value) seven,
    required R Function(T8 value) eight,
    required R Function(T9 value) nine,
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
    final v6 = valueSix;
    if (v6 != null) return six(v6);
    final v7 = valueSeven;
    if (v7 != null) return seven(v7);
    final v8 = valueEight;
    if (v8 != null) return eight(v8);
    final v9 = valueNine;
    if (v9 != null) return nine(v9);
    return orElse();
  }
}
