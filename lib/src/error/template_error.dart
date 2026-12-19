import 'application_error.dart';

/// An [ApplicationError] carrying a stable translation/template identifier and
/// optional unmodifiable interpolation [values].
///
/// Equality is strictly symmetric across subclasses: two [TemplateError]
/// instances are equal when they share the same `runtimeType` and
/// [templateMessageCode].
class TemplateError extends ApplicationError {
  /// Creates a [TemplateError].
  ///
  /// If [templateMessageCode] is omitted, it defaults to:
  /// - `errorCode ?? originalErrorMessage` when [externalSource] is `null`.
  /// - `'$externalSource-${errorCode ?? originalErrorMessage}'` otherwise.
  ///
  /// If [values] is provided, it is stored as an unmodifiable list.
  TemplateError(
    super.originalErrorMessage, {
    super.errorCode,
    super.stackTrace,
    super.externalSource,
    String? templateMessageCode,
    List<Object?>? values,
  }) : templateMessageCode =
           templateMessageCode ??
           (externalSource == null
               ? (errorCode ?? originalErrorMessage)
               : '$externalSource-${errorCode ?? originalErrorMessage}'),
       values = values == null ? null : List<Object?>.unmodifiable(values);

  /// Unique identifier for the message template, typically used as a lookup key
  /// for localization utilities.
  final String templateMessageCode;

  /// Optional unmodifiable list of substitution values for the template.
  final List<Object?>? values;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TemplateError &&
        runtimeType == other.runtimeType &&
        templateMessageCode == other.templateMessageCode;
  }

  @override
  int get hashCode => Object.hash(runtimeType, templateMessageCode);

  @override
  String toString() =>
      '$runtimeType(templateCode: $templateMessageCode, code: $errorCode, '
      'source: $externalSource, message: $originalErrorMessage, '
      'values: $values)';
}
