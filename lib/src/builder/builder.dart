/// Generic builder interface for constructing instances of type [T].
abstract interface class Builder<T> {
  /// Builds and returns an instance of [T].
  T build();
}
