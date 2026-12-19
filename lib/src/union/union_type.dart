part 'multi_union_type.dart';
part 'huge_union_type.dart';

/// Shared base class for runtime union wrappers.
///
/// Centralizes [value], [isNull], symmetric value equality, [hashCode], and
/// [toString] across [UnionType], [MultiUnionType], and [HugeUnionType].
///
/// For closed domain models defined within your own library, prefer Dart 3
/// `sealed class` hierarchies or records over runtime union wrappers.
abstract base class UnionBase {
  /// Const constructor for subclasses.
  const UnionBase();

  /// The first non-null matched slot value, or `null` if no slot matched.
  Object? get value;

  /// Returns `true` if [value] is `null`.
  bool get isNull => value == null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnionBase &&
          runtimeType == other.runtimeType &&
          value == other.value);

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() => '$runtimeType($value)';
}

/// Runtime union wrapper holding a value matching either [T1] or [T2].
///
/// Each typed slot is populated independently from the input value; [value]
/// returns the first non-null slot in declaration order.
abstract base class UnionType<T1, T2> extends UnionBase {
  /// Creates a [UnionType] by matching [value] against [T1] and [T2].
  UnionType(Object? value)
      : valueOne = _assignValue<T1>(value),
        valueTwo = _assignValue<T2>(value);

  /// The value if it matched [T1], otherwise `null`.
  final T1? valueOne;

  /// The value if it matched [T2], otherwise `null`.
  final T2? valueTwo;

  @override
  Object? get value => valueOne ?? valueTwo;

  /// Dispatches to the first non-null slot callback, or [orElse] if all slots
  /// are `null`.
  R when<R>({
    required R Function(T1 value) one,
    required R Function(T2 value) two,
    required R Function() orElse,
  }) {
    final v1 = valueOne;
    if (v1 != null) return one(v1);
    final v2 = valueTwo;
    if (v2 != null) return two(v2);
    return orElse();
  }
}

T? _assignValue<T>(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is T) {
    return value as T;
  }
  if (value is Map) {
    return _convertMap<T>(value);
  }
  if (value is List) {
    return _convertList<T>(value);
  }
  return null;
}

M? _convertMap<M>(Map<dynamic, dynamic> map) {
  try {
    return map as M;
  } on TypeError {
    return null;
  }
}

L? _convertList<L>(List<dynamic> list) {
  try {
    return list as L;
  } on TypeError {
    return null;
  }
}
