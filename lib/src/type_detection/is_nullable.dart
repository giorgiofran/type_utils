/// Returns `true` if the type argument [T] accepts `null`.
///
/// Edge cases:
/// - `isNullable<Null>()` returns `true`.
/// - `isNullable<dynamic>()` returns `true`.
/// - `isNullable<Object?>()` returns `true`.
/// - `isNullable<void>()` returns `true`.
/// - `isNullable<Object>()` returns `false`.
bool isNullable<T>() => null is T;
