# CHANGELOG type_utils

## 0.3.0

Breaking changes and Dart 3 modernization:

- **Builder**: Changed `abstract class Builder` to `abstract interface class Builder<T>` with `T build();` (removed `dynamic` return type and `const` constructor).
- **Implementer**: Changed to `abstract base class Implementer<T>`. Typed `operator ==(Object other)` with `identical` check, `other is Implementer<T>`, and `runtimeType == other.runtimeType`. Switched `hashCode` from string concatenation to `Object.hash(runtimeType, value)`. Added `toString()`.
- **ApplicationError**: Added `const` constructor. Fixed equality asymmetry when `errorCode == null` and enforced symmetric equality across subclasses via `runtimeType == other.runtimeType`. Matched `hashCode` using `Object.hash(...)`. Added `toString()`.
- **TemplateError**: Typed `values` as `final List<Object?>?` wrapped in `List<Object?>.unmodifiable(...)`. Enforced symmetric equality via `runtimeType == other.runtimeType` and matched `hashCode` using `Object.hash(runtimeType, templateMessageCode)`. Added `toString()`.
- **Union types**: Added shared `abstract base class UnionBase` with `Object? get value`, `bool get isNull`, symmetric `operator ==(Object other)`, `hashCode`, and `toString()` across `UnionType`, `MultiUnionType`, and `HugeUnionType`. Added exhaustive `when(...)` methods on all three union classes. Narrowed collection fallback casts to `on TypeError`.
- **Analyzer**: Enabled `strict-casts`, `strict-inference`, and `strict-raw-types`.
- **Docs & Tests**: Added Dartdoc comments, updated `README.md`, and added unit tests for all five modules.

## 0.2.2

- Lints update

## 0.2.1

- GenericError class renamed as ApplicationError

## 0.2.0

- Added Union Base Classes
- Added Error Base Classes

## 0.1.1

- Added `Builder` interface

## 0.1.0

- Initial version.
