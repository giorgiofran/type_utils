/// Returns the runtime [Type] of [object].
///
/// If [object] is already a [Type], it is returned as-is instead of returning
/// `Type`.
///
/// Unlike [rockBottomType], this returns the concrete runtime class rather than
/// the static type variable (for example, `_Map<K, V>` for a map literal or
/// `SubDateTime` for a subclass stored in a `DateTime` variable).
Type instanceType(Object object) =>
    object is Type ? object : object.runtimeType;
