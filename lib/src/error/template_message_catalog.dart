import 'dart:convert';

/// Synchronous factory that creates a [TemplateMessageCatalog] on first use.
typedef TemplateCatalogLoader = TemplateMessageCatalog Function();

/// Asynchronous factory that creates a [TemplateMessageCatalog] on first use.
typedef TemplateCatalogAsyncLoader = Future<TemplateMessageCatalog> Function();

/// Synchronous factory that returns a JSON string for a catalog on first use.
typedef TemplateJsonLoader = String Function();

/// Asynchronous factory that returns a JSON string for a catalog on first use.
typedef TemplateJsonAsyncLoader = Future<String> Function();

/// Stores localized message templates indexed by locale and
/// `templateMessageCode`, and interpolates 1-based `%N%` placeholders.
///
/// Catalogs are Web-safe (no `dart:io` dependency) and can be populated in
/// memory, parsed from JSON strings managed inside the project, or registered
/// lazily via [registerLazyCatalog], [registerLazyAsyncCatalog],
/// [registerLazyJson], and [registerLazyJsonAsync].
///
/// ```dart
/// final catalog = TemplateMessageCatalog(
///   defaultLocale: 'en',
///   templates: {
///     'en': {'MISSING_FIELD': 'Missing field %1%'},
///     'it': {'MISSING_FIELD': 'Campo mancante: %1%'},
///   },
/// );
/// ```
class TemplateMessageCatalog {
  /// Creates a [TemplateMessageCatalog].
  ///
  /// When [defaultLocale] is provided, [lookup] falls back to that locale if
  /// the requested locale does not define a template for the code.
  ///
  /// Any entries in [templates] are copied into this catalog.
  TemplateMessageCatalog({
    this.defaultLocale,
    Map<String, Map<String, String>>? templates,
  }) {
    if (templates != null) {
      for (final entry in templates.entries) {
        registerAll(entry.key, entry.value);
      }
    }
  }

  /// Creates a [TemplateMessageCatalog] by parsing [jsonSource].
  ///
  /// When [locale] is omitted, [jsonSource] must be a JSON object mapping
  /// locale identifiers to `{templateMessageCode: template}` objects:
  /// ```json
  /// {
  ///   "en": {"MISSING": "Missing field %1%"},
  ///   "it": {"MISSING": "Campo mancante: %1%"}
  /// }
  /// ```
  ///
  /// When [locale] is provided, [jsonSource] must be a JSON object mapping
  /// `templateMessageCode` keys directly to template strings for that locale:
  /// ```json
  /// {
  ///   "MISSING": "Campo mancante: %1%"
  /// }
  /// ```
  ///
  /// Throws a [FormatException] if [jsonSource] is invalid JSON or does not
  /// match the expected structure.
  factory TemplateMessageCatalog.fromJson(
    String jsonSource, {
    String? defaultLocale,
    String? locale,
  }) {
    final catalog = TemplateMessageCatalog(defaultLocale: defaultLocale);
    catalog.loadJson(jsonSource, locale: locale);
    return catalog;
  }

  static TemplateMessageCatalog _defaultCatalog = TemplateMessageCatalog();
  static TemplateCatalogLoader? _defaultSyncLoader;
  static TemplateCatalogAsyncLoader? _defaultAsyncLoader;
  static Future<TemplateMessageCatalog>? _defaultInFlight;

  /// Global catalog for application (internal) errors, used when
  /// `externalSource` is `null` and no explicit catalog is passed to
  /// `TemplateError.formatMessage`.
  ///
  /// Assigning a new catalog replaces any lazy loader previously registered for
  /// `source == null`.
  static TemplateMessageCatalog get defaultCatalog => _defaultCatalog;

  static set defaultCatalog(TemplateMessageCatalog catalog) {
    _defaultCatalog = catalog;
    _defaultSyncLoader = null;
    _defaultAsyncLoader = null;
    _defaultInFlight = null;
  }

  static final Map<String, TemplateMessageCatalog> _externalCatalogs = {};
  static final Map<String, TemplateCatalogLoader> _externalSyncLoaders = {};
  static final Map<String, TemplateCatalogAsyncLoader> _externalAsyncLoaders =
      {};
  static final Map<String, Future<TemplateMessageCatalog>> _externalInFlight =
      {};

  /// Unmodifiable view of the already-loaded catalogs for external error
  /// sources. Does not trigger lazy loaders.
  static Map<String, TemplateMessageCatalog> get externalCatalogs =>
      Map<String, TemplateMessageCatalog>.unmodifiable(_externalCatalogs);

  /// Registers [catalog] for [source].
  ///
  /// When [source] is `null`, replaces [defaultCatalog] (the application
  /// catalog). Otherwise, registers or replaces the catalog associated with the
  /// given external source identifier. Replaces any lazy loader previously
  /// registered for [source].
  static void registerCatalog(String? source, TemplateMessageCatalog catalog) {
    if (source == null) {
      defaultCatalog = catalog;
    } else {
      _externalCatalogs[source] = catalog;
      _externalSyncLoaders.remove(source);
      _externalAsyncLoaders.remove(source);
      _externalInFlight.remove(source);
    }
  }

  /// Registers a synchronous lazy [loader] for [source].
  ///
  /// The [loader] is invoked the first time [catalogFor] (or
  /// [catalogForAsync] / `TemplateError.formatMessage`) accesses [source].
  /// The resulting catalog is cached for subsequent lookups. If [loader]
  /// throws, it remains registered so a later attempt can retry.
  static void registerLazyCatalog(
    String? source,
    TemplateCatalogLoader loader,
  ) {
    if (source == null) {
      _defaultSyncLoader = loader;
      _defaultAsyncLoader = null;
      _defaultInFlight = null;
    } else {
      _externalCatalogs.remove(source);
      _externalSyncLoaders[source] = loader;
      _externalAsyncLoaders.remove(source);
      _externalInFlight.remove(source);
    }
  }

  /// Registers an asynchronous lazy [loader] for [source].
  ///
  /// The [loader] is invoked the first time [catalogForAsync] (or
  /// `TemplateError.formatMessageAsync`) accesses [source]. Concurrent calls
  /// share the same in-flight future, and the resulting catalog is cached for
  /// subsequent synchronous and asynchronous lookups. If [loader] fails, the
  /// loader remains registered so a later attempt can retry.
  static void registerLazyAsyncCatalog(
    String? source,
    TemplateCatalogAsyncLoader loader,
  ) {
    if (source == null) {
      _defaultSyncLoader = null;
      _defaultAsyncLoader = loader;
      _defaultInFlight = null;
    } else {
      _externalCatalogs.remove(source);
      _externalSyncLoaders.remove(source);
      _externalAsyncLoaders[source] = loader;
      _externalInFlight.remove(source);
    }
  }

  /// Registers a synchronous lazy JSON [loader] for [source].
  ///
  /// The [loader] is invoked the first time [source] is accessed and its JSON
  /// string is parsed with [TemplateMessageCatalog.fromJson]. Ideal for JSON
  /// catalogs managed inside the project (for example string constants or
  /// generated resources).
  static void registerLazyJson(
    String? source,
    TemplateJsonLoader loader, {
    String? defaultLocale,
    String? locale,
  }) {
    registerLazyCatalog(
      source,
      () => TemplateMessageCatalog.fromJson(
        loader(),
        defaultLocale: defaultLocale,
        locale: locale,
      ),
    );
  }

  /// Registers an asynchronous lazy JSON [loader] for [source].
  ///
  /// The [loader] is invoked the first time [source] is accessed
  /// asynchronously and its JSON string is parsed with
  /// [TemplateMessageCatalog.fromJson]. Ideal for JSON catalogs bundled as
  /// project assets (for example via Flutter's `rootBundle.loadString`).
  static void registerLazyJsonAsync(
    String? source,
    TemplateJsonAsyncLoader loader, {
    String? defaultLocale,
    String? locale,
  }) {
    registerLazyAsyncCatalog(
      source,
      () async => TemplateMessageCatalog.fromJson(
        await loader(),
        defaultLocale: defaultLocale,
        locale: locale,
      ),
    );
  }

  /// Registers a synchronous lazy catalog for [source] composed of one
  /// single-locale JSON [loader] per entry in [loadersByLocale].
  static void registerLazyJsonLocales(
    String? source,
    Map<String, TemplateJsonLoader> loadersByLocale, {
    String? defaultLocale,
  }) {
    final snapshot =
        Map<String, TemplateJsonLoader>.unmodifiable(loadersByLocale);
    registerLazyCatalog(source, () {
      final catalog = TemplateMessageCatalog(defaultLocale: defaultLocale);
      for (final entry in snapshot.entries) {
        catalog.loadJson(entry.value(), locale: entry.key);
      }
      return catalog;
    });
  }

  /// Registers an asynchronous lazy catalog for [source] composed of one
  /// single-locale JSON [loader] per entry in [loadersByLocale].
  static void registerLazyJsonLocalesAsync(
    String? source,
    Map<String, TemplateJsonAsyncLoader> loadersByLocale, {
    String? defaultLocale,
  }) {
    final snapshot =
        Map<String, TemplateJsonAsyncLoader>.unmodifiable(loadersByLocale);
    registerLazyAsyncCatalog(source, () async {
      final catalog = TemplateMessageCatalog(defaultLocale: defaultLocale);
      for (final entry in snapshot.entries) {
        catalog.loadJson(await entry.value(), locale: entry.key);
      }
      return catalog;
    });
  }

  /// Returns the catalog registered for [source], invoking a synchronous lazy
  /// loader on first access if one is registered.
  ///
  /// Returns [defaultCatalog] when [source] is `null` (application error), or
  /// the registered external catalog for [source] (`null` if none has been
  /// registered for that external source).
  ///
  /// Throws a [StateError] if [source] is registered only with an unloaded
  /// asynchronous lazy loader. Call [catalogForAsync] or
  /// `TemplateError.formatMessageAsync` to load it first.
  static TemplateMessageCatalog? catalogFor(String? source) {
    if (source == null) {
      final syncLoader = _defaultSyncLoader;
      if (syncLoader != null) {
        final loaded = syncLoader();
        _defaultCatalog = loaded;
        _defaultSyncLoader = null;
        _defaultAsyncLoader = null;
        _defaultInFlight = null;
        return loaded;
      }
      if (_defaultAsyncLoader != null) {
        throw StateError(
          'The application catalog is registered with an async lazy loader and '
          'has not been loaded yet. Call catalogForAsync(null) or '
          'formatMessageAsync() first.',
        );
      }
      return _defaultCatalog;
    }

    final existing = _externalCatalogs[source];
    if (existing != null) return existing;

    final syncLoader = _externalSyncLoaders[source];
    if (syncLoader != null) {
      final loaded = syncLoader();
      _externalCatalogs[source] = loaded;
      _externalSyncLoaders.remove(source);
      _externalAsyncLoaders.remove(source);
      _externalInFlight.remove(source);
      return loaded;
    }

    if (_externalAsyncLoaders.containsKey(source)) {
      throw StateError(
        'Catalog for external source "$source" is registered with an async '
        'lazy loader and has not been loaded yet. Call '
        'catalogForAsync("$source") or formatMessageAsync() first.',
      );
    }

    return null;
  }

  /// Returns the catalog registered for [source], invoking an asynchronous or
  /// synchronous lazy loader on first access if one is registered.
  ///
  /// Concurrent calls for the same [source] share a single in-flight load.
  /// Returns [defaultCatalog] when [source] is `null`, or `null` when no
  /// catalog or loader is registered for an external [source].
  static Future<TemplateMessageCatalog?> catalogForAsync(String? source) {
    if (source == null) {
      final inFlight = _defaultInFlight;
      if (inFlight != null) return inFlight;

      final asyncLoader = _defaultAsyncLoader;
      if (asyncLoader != null) {
        late final Future<TemplateMessageCatalog> tracked;
        tracked = Future<TemplateMessageCatalog>.sync(asyncLoader).then(
          (catalog) {
            if (identical(_defaultInFlight, tracked)) {
              _defaultCatalog = catalog;
              _defaultAsyncLoader = null;
              _defaultSyncLoader = null;
              _defaultInFlight = null;
            }
            return catalog;
          },
          onError: (Object error, StackTrace stackTrace) {
            if (identical(_defaultInFlight, tracked)) {
              _defaultInFlight = null;
            }
            Error.throwWithStackTrace(error, stackTrace);
          },
        );
        _defaultInFlight = tracked;
        return tracked;
      }

      return Future<TemplateMessageCatalog>.sync(() => catalogFor(null)!);
    }

    final existing = _externalCatalogs[source];
    if (existing != null) {
      return Future<TemplateMessageCatalog>.value(existing);
    }

    final inFlight = _externalInFlight[source];
    if (inFlight != null) return inFlight;

    final asyncLoader = _externalAsyncLoaders[source];
    if (asyncLoader != null) {
      late final Future<TemplateMessageCatalog> tracked;
      tracked = Future<TemplateMessageCatalog>.sync(asyncLoader).then(
        (catalog) {
          if (identical(_externalInFlight[source], tracked)) {
            _externalCatalogs[source] = catalog;
            _externalAsyncLoaders.remove(source);
            _externalSyncLoaders.remove(source);
            _externalInFlight.remove(source);
          }
          return catalog;
        },
        onError: (Object error, StackTrace stackTrace) {
          if (identical(_externalInFlight[source], tracked)) {
            _externalInFlight.remove(source);
          }
          Error.throwWithStackTrace(error, stackTrace);
        },
      );
      _externalInFlight[source] = tracked;
      return tracked;
    }

    return Future<TemplateMessageCatalog?>.sync(() => catalogFor(source));
  }

  /// Removes and returns the already-loaded catalog registered for external
  /// [source], if any, and clears any lazy loaders registered for it.
  static TemplateMessageCatalog? removeCatalog(String source) {
    _externalSyncLoaders.remove(source);
    _externalAsyncLoaders.remove(source);
    _externalInFlight.remove(source);
    return _externalCatalogs.remove(source);
  }

  /// Removes all registered catalogs and lazy loaders for external error
  /// sources.
  static void clearExternalCatalogs() {
    _externalCatalogs.clear();
    _externalSyncLoaders.clear();
    _externalAsyncLoaders.clear();
    _externalInFlight.clear();
  }

  static final RegExp _placeholderPattern = RegExp(r'%(\d+)%');

  /// Optional fallback locale used when a template is missing for the
  /// requested locale.
  String? defaultLocale;

  final Map<String, Map<String, String>> _templates = {};

  /// Registers or replaces [template] for [locale] and [templateMessageCode].
  void register(String locale, String templateMessageCode, String template) {
    final localeTemplates = _templates.putIfAbsent(locale, () => {});
    localeTemplates[templateMessageCode] = template;
  }

  /// Registers or replaces all [templates] for [locale].
  void registerAll(String locale, Map<String, String> templates) {
    final localeTemplates = _templates.putIfAbsent(locale, () => {});
    localeTemplates.addAll(templates);
  }

  /// Parses [jsonSource] and merges its templates into this catalog.
  ///
  /// When [locale] is omitted, [jsonSource] must be a JSON object mapping
  /// locale keys to `{templateMessageCode: template}` objects. When [locale]
  /// is provided, [jsonSource] must be a JSON object mapping
  /// `templateMessageCode` keys directly to template strings for [locale].
  ///
  /// Validation completes before any entry is mutated, so a [FormatException]
  /// leaves this catalog unchanged.
  void loadJson(String jsonSource, {String? locale}) {
    final Object? decoded = jsonDecode(jsonSource);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException(
        'Expected a JSON object for template catalog.',
      );
    }

    if (locale != null) {
      final parsed = _parseTemplateMap(decoded, locale);
      registerAll(locale, parsed);
      return;
    }

    final parsedByLocale = <String, Map<String, String>>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is! Map<String, Object?>) {
        throw FormatException(
          'Templates for locale "${entry.key}" must be a JSON object.',
        );
      }
      parsedByLocale[entry.key] = _parseTemplateMap(value, entry.key);
    }

    for (final entry in parsedByLocale.entries) {
      registerAll(entry.key, entry.value);
    }
  }

  static Map<String, String> _parseTemplateMap(
    Map<String, Object?> raw,
    String locale,
  ) {
    final result = <String, String>{};
    for (final entry in raw.entries) {
      final value = entry.value;
      if (value is! String) {
        throw FormatException(
          'Template for "${entry.key}" in locale "$locale" must be a string.',
        );
      }
      result[entry.key] = value;
    }
    return result;
  }

  /// Looks up the template for [templateMessageCode] in [locale].
  ///
  /// If not found in [locale] (or if [locale] is `null`), falls back to
  /// [defaultLocale] when configured. Returns `null` if no template is found.
  String? lookup(String templateMessageCode, {String? locale}) {
    if (locale != null) {
      final localized = _templates[locale]?[templateMessageCode];
      if (localized != null) return localized;
    }

    final fallbackLocale = defaultLocale;
    if (fallbackLocale != null && fallbackLocale != locale) {
      return _templates[fallbackLocale]?[templateMessageCode];
    }

    return null;
  }

  /// Removes a single [templateMessageCode] from [locale], or removes the
  /// entire [locale] map when [templateMessageCode] is omitted.
  void remove(String locale, [String? templateMessageCode]) {
    if (templateMessageCode == null) {
      _templates.remove(locale);
      return;
    }
    final localeTemplates = _templates[locale];
    if (localeTemplates == null) return;
    localeTemplates.remove(templateMessageCode);
    if (localeTemplates.isEmpty) {
      _templates.remove(locale);
    }
  }

  /// Removes all registered templates from this catalog.
  void clear() {
    _templates.clear();
  }

  /// Looks up [templateMessageCode] in [locale] (with [defaultLocale]
  /// fallback) and substitutes `%N%` placeholders with [values].
  ///
  /// Returns `null` when no template is found. Throws an [ArgumentError] if a
  /// placeholder index is invalid (`0` or out of integer range) or exceeds the
  /// length of [values].
  String? formatByCode(
    String templateMessageCode, {
    String? locale,
    List<Object?>? values,
  }) {
    final template = lookup(templateMessageCode, locale: locale);
    if (template == null) return null;
    return formatTemplate(template, values);
  }

  /// Replaces 1-based `%N%` placeholders in [template] with entries from
  /// [values] (so `%1%` corresponds to `values[0]`).
  ///
  /// Extra entries in [values] beyond the highest referenced placeholder are
  /// ignored. Repeated placeholders (for example `%1% ... %1%`) reuse the same
  /// value and count only up to their index.
  ///
  /// Throws an [ArgumentError] if any placeholder index is less than `1`,
  /// cannot be parsed as an integer, or is greater than the number of items
  /// available in [values].
  static String formatTemplate(
    String template, [
    List<Object?>? values,
  ]) {
    final matches = _placeholderPattern.allMatches(template).toList();
    if (matches.isEmpty) return template;

    final availableCount = values?.length ?? 0;
    var maxIndex = 0;

    for (final match in matches) {
      final rawIndex = match.group(1)!;
      final index = int.tryParse(rawIndex);
      if (index == null || index < 1) {
        throw ArgumentError.value(
          rawIndex,
          'template',
          'Placeholder %$rawIndex% is invalid; placeholders must be 1-based '
              'positive integers in template "$template".',
        );
      }
      if (index > maxIndex) {
        maxIndex = index;
      }
    }

    if (maxIndex > availableCount) {
      throw ArgumentError(
        'Template "$template" requires at least $maxIndex value(s), '
        'but only $availableCount provided.',
      );
    }

    return template.replaceAllMapped(_placeholderPattern, (match) {
      final index = int.parse(match.group(1)!);
      return values![index - 1].toString();
    });
  }
}
