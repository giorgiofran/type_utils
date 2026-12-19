/// Foundation class for creating strongly typed, immutable wrappers around
/// a base value of type [T] (for example [String] or [int]).
///
/// Unlike a Dart 3 `extension type`, subclasses of [Implementer] retain a
/// distinct runtime type, so `is` checks and `runtimeType` comparisons work
/// at runtime. Prefer an `extension type` when you only need a zero-cost
/// compile-time wrapper.
abstract base class Implementer<T> {
  /// Creates an [Implementer] wrapping [value].
  const Implementer(this.value);

  /// The wrapped value.
  final T value;

  /// Returns [value], allowing instances to be invoked like a zero-arg function.
  T call() => value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Implementer<T> &&
          runtimeType == other.runtimeType &&
          value == other.value);

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() => '$runtimeType($value)';
}
