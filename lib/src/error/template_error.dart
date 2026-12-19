import 'application_error.dart';
import 'template_message_catalog.dart';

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
  })  : templateMessageCode = templateMessageCode ??
            (externalSource == null
                ? (errorCode ?? originalErrorMessage)
                : '$externalSource-${errorCode ?? originalErrorMessage}'),
        values = values == null ? null : List<Object?>.unmodifiable(values);

  /// Unique identifier for the message template, typically used as a lookup key
  /// for localization utilities such as [TemplateMessageCatalog].
  final String templateMessageCode;

  /// Optional unmodifiable list of substitution values for the template.
  ///
  /// Values are matched with 1-based `%N%` placeholders (for example `%1%`
  /// maps to `values[0]`).
  final List<Object?>? values;

  /// Resolves the localized template for [templateMessageCode] and substitutes
  /// 1-based `%N%` placeholders using [values].
  ///
  /// When [catalog] is omitted, selects the catalog for [externalSource] via
  /// [TemplateMessageCatalog.catalogFor] (using
  /// [TemplateMessageCatalog.defaultCatalog] when [externalSource] is `null`,
  /// i.e. for application errors). Looks up [templateMessageCode] for [locale],
  /// falling back to the catalog's `defaultLocale` if configured, and finally
  /// to [originalErrorMessage].
  ///
  /// An external error never falls back to [TemplateMessageCatalog.defaultCatalog]
  /// when no catalog is registered for its [externalSource].
  ///
  /// Throws a [StateError] if the source catalog is registered with an unloaded
  /// asynchronous lazy loader. Throws an [ArgumentError] if a placeholder index
  /// is invalid (such as `%0%`) or exceeds the number of items available in
  /// [values].
  String formatMessage({
    String? locale,
    TemplateMessageCatalog? catalog,
  }) {
    final activeCatalog =
        catalog ?? TemplateMessageCatalog.catalogFor(externalSource);
    final template =
        activeCatalog?.lookup(templateMessageCode, locale: locale) ??
            originalErrorMessage;
    return TemplateMessageCatalog.formatTemplate(template, values);
  }

  /// Asynchronous counterpart to [formatMessage] that also supports catalogs
  /// registered with [TemplateMessageCatalog.registerLazyAsyncCatalog].
  Future<String> formatMessageAsync({
    String? locale,
    TemplateMessageCatalog? catalog,
  }) async {
    final activeCatalog =
        catalog ?? await TemplateMessageCatalog.catalogForAsync(externalSource);
    final template =
        activeCatalog?.lookup(templateMessageCode, locale: locale) ??
            originalErrorMessage;
    return TemplateMessageCatalog.formatTemplate(template, values);
  }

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
