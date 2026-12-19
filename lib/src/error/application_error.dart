/// Immutable representation of an internal or external application error.
///
/// Equality is strictly symmetric across subclasses (`runtimeType` must match):
/// - When [errorCode] is non-null, two errors are equal if they share the same
///   `runtimeType`, [externalSource], and [errorCode].
/// - When [errorCode] is `null`, two errors are equal if they share the same
///   `runtimeType`, `errorCode == null`, [externalSource], and
///   [originalErrorMessage].
class ApplicationError {
  /// Creates an [ApplicationError].
  const ApplicationError(
    this.originalErrorMessage, {
    this.errorCode,
    this.stackTrace,
    this.externalSource,
  });

  /// The original error message in the default language (for internal errors)
  /// or the message returned by an external service or driver.
  final String originalErrorMessage;

  /// Identifier for the error message.
  ///
  /// For internal errors this should be unique per error message; for external
  /// errors it should be unique per [externalSource].
  final String? errorCode;

  /// The [StackTrace] associated with this error, if available.
  final StackTrace? stackTrace;

  /// Identifier for the source of the error (for example an external driver).
  ///
  /// Each ([externalSource], [errorCode]) pair should be unique.
  final String? externalSource;

  /// Returns `true` when this error originated internally
  /// ([externalSource] is `null`).
  bool get internalError => externalSource == null;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ApplicationError || runtimeType != other.runtimeType) {
      return false;
    }
    if (errorCode == null) {
      return other.errorCode == null &&
          externalSource == other.externalSource &&
          originalErrorMessage == other.originalErrorMessage;
    }
    return externalSource == other.externalSource &&
        errorCode == other.errorCode;
  }

  @override
  int get hashCode => errorCode == null
      ? Object.hash(runtimeType, externalSource, originalErrorMessage)
      : Object.hash(runtimeType, externalSource, errorCode);

  @override
  String toString() =>
      '$runtimeType(code: $errorCode, source: $externalSource, '
      'message: $originalErrorMessage)';
}
