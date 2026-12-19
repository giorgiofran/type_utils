/// Returns a [Type] representing the static (or inferred) type [T], or
/// [object] itself when a [Type] literal is passed directly.
///
/// This allows capturing generic type literals (for example
/// `rockBottomType<Map<String, dynamic>>()`) and resolving the static type of
/// an instance without leaking internal implementation classes such as `_Map`.
///
/// For example:
/// - `rockBottomType<Map>()` returns `Map<dynamic, dynamic>`.
/// - `rockBottomType({})` returns `Map<dynamic, dynamic>`.
/// - Given `DateTime d = SubDateTime(2020);`, `rockBottomType(d)` returns
///   `DateTime`, whereas `instanceType(d)` returns `SubDateTime`.
Type rockBottomType<T>([T? object]) => object is Type ? object : T;
