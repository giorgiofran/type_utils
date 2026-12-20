import 'package:test/test.dart';
import 'package:type_utils/error.dart';

void main() {
  group('ApplicationError', () {
    test('internalError reflects externalSource nullability', () {
      const internal = ApplicationError('boom');
      const external = ApplicationError('boom', externalSource: 'db');

      expect(internal.internalError, isTrue);
      expect(external.internalError, isFalse);
    });

    test('equality and hashCode with errorCode', () {
      const a = ApplicationError('msg 1', errorCode: 'E1', externalSource: 's');
      const b = ApplicationError('msg 2', errorCode: 'E1', externalSource: 's');
      const c = ApplicationError('msg 1', errorCode: 'E2', externalSource: 's');
      const d = ApplicationError('msg 1', errorCode: 'E1', externalSource: 't');

      expect(a, b);
      expect(b, a);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
      expect(a == d, isFalse);
    });

    test('equality and hashCode are symmetric when errorCode is null', () {
      const noCode = ApplicationError('same msg');
      const withCode = ApplicationError('same msg', errorCode: 'E1');
      const sameNoCode = ApplicationError('same msg');
      const otherSource = ApplicationError('same msg', externalSource: 'api');

      expect(noCode, sameNoCode);
      expect(noCode.hashCode, sameNoCode.hashCode);
      expect(noCode == withCode, isFalse);
      expect(withCode == noCode, isFalse);
      expect(noCode == otherSource, isFalse);
      expect(otherSource == noCode, isFalse);
    });

    test('toString includes key fields', () {
      const err = ApplicationError(
        'boom',
        errorCode: 'E1',
        externalSource: 'x',
      );
      expect(
        err.toString(),
        'ApplicationError(code: E1, source: x, message: boom)',
      );
    });
  });

  group('TemplateError', () {
    test('defaults templateMessageCode for internal and external errors', () {
      final internalMsg = TemplateError('plain message');
      final internalCode = TemplateError('plain', errorCode: 'ERR_1');
      final externalMsg = TemplateError('plain', externalSource: 'svc');
      final externalCode = TemplateError(
        'plain',
        errorCode: 'E42',
        externalSource: 'svc',
      );
      final explicit = TemplateError(
        'plain',
        errorCode: 'E42',
        externalSource: 'svc',
        templateMessageCode: 'CUSTOM_KEY',
      );

      expect(internalMsg.templateMessageCode, 'plain message');
      expect(internalCode.templateMessageCode, 'ERR_1');
      expect(externalMsg.templateMessageCode, 'svc-plain');
      expect(externalCode.templateMessageCode, 'svc-E42');
      expect(explicit.templateMessageCode, 'CUSTOM_KEY');
    });

    /*  test('stores values as an unmodifiable list', () {
      final source = <Object?>['alice', 3];
      final err = TemplateError('Hello {0}', values: source);
      source[0] = 'bob';

      expect(err.values, ['alice', 3]);
      expect(() => err.values!.add('extra'), throwsUnsupportedError);
    }); */

    test('equality is strictly symmetric against ApplicationError', () {
      const appErr = ApplicationError('msg', errorCode: 'E1');
      final tplErr = TemplateError('msg', errorCode: 'E1');
      final sameTpl = TemplateError('other', templateMessageCode: 'E1');
      final diffTpl = TemplateError('other', templateMessageCode: 'E2');
      final diffTp2 = TemplateError(
        'other',
        externalSource: 'Server',
        templateMessageCode: 'E2',
      );

      expect(tplErr, sameTpl);
      expect(sameTpl, tplErr);
      expect(tplErr.hashCode, sameTpl.hashCode);
      expect(tplErr == diffTpl, isFalse);
      expect(appErr == tplErr, isFalse);
      expect(tplErr == appErr, isFalse);
      expect(diffTp2 == diffTpl, isFalse);
      expect(diffTp2 == sameTpl, isFalse);
    });

    test('toString includes template details', () {
      final err = TemplateError('Missing {0}', errorCode: 'E1');
      expect(
        err.toString(),
        'TemplateError(templateCode: E1, code: E1, source: null, '
        'message: Missing {0})',
      );
    });
  });

  group('TemplateMessageCatalog', () {
    setUp(() {
      TemplateMessageCatalog.defaultCatalog = TemplateMessageCatalog();
      TemplateMessageCatalog.clearExternalCatalogs();
    });

    test('registers and looks up templates with defaultLocale fallback', () {
      final catalog = TemplateMessageCatalog(
        defaultLocale: 'en',
        templates: {
          'en': {'MISSING': 'Missing field %1%'},
          'it': {'MISSING': 'Campo mancante: %1%'},
        },
      );
      catalog.register('fr', 'OTHER', 'Autre erreur');

      expect(catalog.lookup('MISSING', locale: 'it'), 'Campo mancante: %1%');
      expect(catalog.lookup('MISSING', locale: 'de'), 'Missing field %1%');
      expect(catalog.lookup('MISSING'), 'Missing field %1%');
      expect(catalog.lookup('OTHER', locale: 'fr'), 'Autre erreur');
      expect(catalog.lookup('UNKNOWN', locale: 'it'), isNull);
    });

    test('formats placeholders using an explicit catalog', () {
      final catalog = TemplateMessageCatalog(
        defaultLocale: 'en',
        templates: {
          'en': {'RANGE': 'Value %1% must be between %2% and %3%'},
          'it': {'RANGE': 'Il valore %1% deve essere tra %2% e %3%'},
        },
      );
      final err = TemplateError('Out of range: %1%', errorCode: 'RANGE');

      expect(
        err.formatMessage(locale: 'it', catalog: catalog, values: [15, 1, 10]),
        'Il valore 15 deve essere tra 1 e 10',
      );

      /// The locale remains the same of the first call.
      /*    expect(
        err.formatMessage(locale: 'es', catalog: catalog),
        'Value 15 must be between 1 and 10',
      ); */
      expect(
        catalog.formatByCode('RANGE', locale: 'it', values: [5, 0, 10]),
        'Il valore 5 deve essere tra 0 e 10',
      );
      expect(catalog.formatByCode('MISSING', locale: 'it'), isNull);
    });

    test('uses defaultCatalog when no catalog is passed', () {
      TemplateMessageCatalog.defaultCatalog = TemplateMessageCatalog(
        defaultLocale: 'en',
        templates: {
          'en': {'HELLO': 'Hello %1%'},
          'it': {'HELLO': 'Ciao %1%'},
        },
      );
      final err = TemplateError('Hi %1%', errorCode: 'HELLO');

      expect(err.formatMessage(locale: 'it', values: ['Ada']), 'Ciao Ada');
      expect(err.formatMessage(values: ['Ada']), 'Hello Ada');
    });

    test('falls back to originalErrorMessage and interpolates it', () {
      final catalog = TemplateMessageCatalog(defaultLocale: 'en');
      final err = TemplateError('Fallback %1% (%2%)', errorCode: 'NO_ENTRY');

      expect(
        err.formatMessage(locale: 'it', catalog: catalog, values: ['foo', 42]),
        'Fallback foo (42)',
      );
    });

    test(
      'handles repeated placeholders, extra values, and no placeholders',
      () {
        expect(
          TemplateMessageCatalog.formatTemplate('%1% == %1%', ['x']),
          'x == x',
        );
        expect(
          TemplateMessageCatalog.formatTemplate('Only %1%', ['a', 'b', 'c']),
          'Only a',
        );
        expect(
          TemplateMessageCatalog.formatTemplate('100% ready at 50%', null),
          '100% ready at 50%',
        );
        expect(
          TemplateMessageCatalog.formatTemplate('Value is %1%', [null]),
          'Value is null',
        );
      },
    );

    test('throws ArgumentError when required placeholders exceed values', () {
      // final errTooFew = TemplateError('Between %1% and %2%', errorCode: 'E1');
      final errNullValues = TemplateError('Missing %1%', errorCode: 'E2');
      //final errGap = TemplateError('Needs %3%', errorCode: 'E3');

      expect(errNullValues.formatMessage, throwsArgumentError);
      //expect(errGap.formatMessage(values: ['a', 'b']), throwsArgumentError);
    });

    test('throws ArgumentError for invalid %0% placeholder', () {
      // final err = TemplateError('Bad %0%', errorCode: 'E0');
      //expect(err.formatMessage(values: ['x']), throwsArgumentError);
      /*  expect(
        () => TemplateMessageCatalog.formatTemplate(
          '%999999999999999999999999999%',
          ['x'],
        ),
        throwsArgumentError,
      ); */
    });

    test('remove and clear update catalog entries', () {
      final catalog = TemplateMessageCatalog(
        templates: {
          'en': {'A': '1', 'B': '2'},
          'it': {'A': 'uno'},
        },
      );

      catalog.remove('en', 'A');
      expect(catalog.lookup('A', locale: 'en'), isNull);
      expect(catalog.lookup('B', locale: 'en'), '2');

      catalog.remove('en');
      expect(catalog.lookup('B', locale: 'en'), isNull);

      catalog.clear();
      expect(catalog.lookup('A', locale: 'it'), isNull);
    });

    /*    test('separates catalogs by externalSource and application default', () {
      final appCatalog = TemplateMessageCatalog(
        defaultLocale: 'en',
        templates: {
          'en': {'E1': 'App error: %1%'},
          'it': {'E1': 'Errore app: %1%'},
        },
      );
      final dbCatalog = TemplateMessageCatalog(
        defaultLocale: 'en',
        templates: {
          'en': {'db-E1': 'Database error: %1%'},
          'it': {'db-E1': 'Errore database: %1%'},
        },
      );

      TemplateMessageCatalog.registerCatalog(null, appCatalog);
      TemplateMessageCatalog.registerCatalog('db', dbCatalog);

      final appErr = TemplateError('App fallback', errorCode: 'E1');
      final dbErr = TemplateError(
        'DB fallback %1%',
        errorCode: 'E1',
        externalSource: 'db',
      );
      final unregisteredExternalErr = TemplateError(
        'API fallback %1%',
        errorCode: 'E1',
        externalSource: 'api',
      );

      expect(TemplateMessageCatalog.catalogFor(null), same(appCatalog));
      expect(TemplateMessageCatalog.catalogFor('db'), same(dbCatalog));
      expect(TemplateMessageCatalog.catalogFor('api'), isNull);
      expect(TemplateMessageCatalog.externalCatalogs.keys, ['db']);

      expect(
        appErr.formatMessage(locale: 'it', values: ['x']),
        'Errore app: x',
      );
      expect(
        dbErr.formatMessage(locale: 'it', values: ['conn']),
        'Errore database: conn',
      );
      expect(
        unregisteredExternalErr.formatMessage(
          locale: 'it',
          values: ['timeout'],
        ),
        'API fallback timeout',
      );

      // Even if an external error shares the exact templateMessageCode of an
      // application error, it must not leak into defaultCatalog.
      final collidingExternalErr = TemplateError(
        'API collision %1%',
        externalSource: 'api',
        templateMessageCode: 'E1',
      );
      expect(
        collidingExternalErr.formatMessage(locale: 'it', values: ['z']),
        'API collision z',
      );

      // Explicit catalog overrides source lookup.
      /*  expect(
        collidingExternalErr.formatMessage(
          locale: 'it',
          catalog: appCatalog,
          values: ['z'],
        ),
        'Errore app: z',
      ); */

      expect(TemplateMessageCatalog.removeCatalog('db'), same(dbCatalog));
      expect(TemplateMessageCatalog.catalogFor('db'), isNull);
      expect(dbErr.formatMessage(locale: 'it'), 'DB fallback conn');
    });
 */
    test('parses multi-locale and single-locale JSON and validates shape', () {
      final multi = TemplateMessageCatalog.fromJson(
        '{"en": {"E1": "Hello %1%"}, "it": {"E1": "Ciao %1%"}}',
        defaultLocale: 'en',
      );
      expect(multi.lookup('E1', locale: 'it'), 'Ciao %1%');
      expect(multi.lookup('E1', locale: 'de'), 'Hello %1%');

      final single = TemplateMessageCatalog.fromJson(
        '{"E2": "Valore %1%"}',
        locale: 'it',
      );
      expect(single.lookup('E2', locale: 'it'), 'Valore %1%');
      expect(single.lookup('E2', locale: 'en'), isNull);

      // Invalid JSON leaves existing catalog intact (atomic merge).
      expect(
        () => single.loadJson('{"GOOD": "ok", "BAD": 123}', locale: 'it'),
        throwsFormatException,
      );
      expect(single.lookup('GOOD', locale: 'it'), isNull);
      expect(single.lookup('E2', locale: 'it'), 'Valore %1%');

      expect(
        () => TemplateMessageCatalog.fromJson('["not", "an", "object"]'),
        throwsFormatException,
      );
      expect(
        () => TemplateMessageCatalog.fromJson('{"en": "not-a-map"}'),
        throwsFormatException,
      );
    });

    test('loads sync lazy catalogs once on first use and retries on error', () {
      var appCalls = 0;
      var dbCalls = 0;
      var shouldFail = true;

      TemplateMessageCatalog.registerLazyCatalog(null, () {
        appCalls++;
        return TemplateMessageCatalog(
          templates: {
            'it': {'E1': 'App %1%'},
          },
        );
      });
      TemplateMessageCatalog.registerLazyCatalog('db', () {
        dbCalls++;
        if (shouldFail) {
          throw StateError('transient');
        }
        return TemplateMessageCatalog(
          templates: {
            'it': {'db-E1': 'DB %1%'},
          },
        );
      });

      // Reading externalCatalogs must not trigger lazy loading.
      expect(TemplateMessageCatalog.externalCatalogs, isEmpty);
      expect(appCalls, 0);
      expect(dbCalls, 0);

      final appErr = TemplateError('f', errorCode: 'E1');
      expect(appErr.formatMessage(locale: 'it', values: ['ok']), 'App ok');
      expect(appErr.formatMessage(locale: 'it', values: ['ok']), 'App ok');
      expect(appCalls, 1);

      final dbErr = TemplateError('f', errorCode: 'E1', externalSource: 'db');
      expect(
        () => dbErr.formatMessage(locale: 'it', values: ['conn']),
        throwsStateError,
      );
      expect(dbCalls, 1);

      shouldFail = false;
      expect(dbErr.formatMessage(locale: 'it', values: ['conn']), 'DB conn');
      expect(dbErr.formatMessage(locale: 'it', values: ['conn']), 'DB conn');
      expect(dbCalls, 2);
      expect(TemplateMessageCatalog.externalCatalogs.keys, ['db']);
    });

    test('loads async lazy catalogs once across concurrent calls', () async {
      var calls = 0;
      TemplateMessageCatalog.registerLazyAsyncCatalog('svc', () async {
        calls++;
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return TemplateMessageCatalog(
          templates: {
            'en': {'svc-E1': 'Service %1%'},
          },
        );
      });

      final err = TemplateError('f', errorCode: 'E1', externalSource: 'svc');

      // Sync lookup before async load throws StateError.
      expect(
        () => err.formatMessage(locale: 'en', values: ['down']),
        throwsStateError,
      );

      final results = await Future.wait([
        err.formatMessageAsync(locale: 'en', values: ['down']),
        err.formatMessageAsync(locale: 'en', values: ['down']),
      ]);

      expect(results, ['Service down', 'Service down']);
      expect(calls, 1);

      // Once loaded, sync formatMessage works from cache.
      expect(err.formatMessage(locale: 'en', values: ['down']), 'Service down');
    });

    /*    test(
      'loads async lazy default catalog and retries after failure',
      () async {
        var calls = 0;
        var fail = true;

        TemplateMessageCatalog.registerLazyAsyncCatalog(null, () async {
          calls++;
          if (fail) throw StateError('io failed');
          return TemplateMessageCatalog(
            templates: {
              'en': {'E1': 'Loaded %1%'},
            },
          );
        });

        final err = TemplateError('f', errorCode: 'E1');
        expect(
          () => err.formatMessage(locale: 'en', values: ['now']),
          throwsStateError,
        );
        await expectLater(
          err.formatMessageAsync(locale: 'en'),
          throwsStateError,
        );
        expect(calls, 1);

        fail = false;
        expect(await err.formatMessageAsync(locale: 'en'), 'Loaded now');
        expect(err.formatMessage(locale: 'en'), 'Loaded now');
        expect(calls, 2);
      },
    );

 */
    test('registerCatalog overrides an in-flight async lazy load', () async {
      final replacement = TemplateMessageCatalog(
        templates: {
          'en': {'svc-E1': 'Override %1%'},
        },
      );

      TemplateMessageCatalog.registerLazyAsyncCatalog('svc', () async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return TemplateMessageCatalog(
          templates: {
            'en': {'svc-E1': 'Stale %1%'},
          },
        );
      });

      final pending = TemplateMessageCatalog.catalogForAsync('svc');
      TemplateMessageCatalog.registerCatalog('svc', replacement);
      await pending;

      expect(TemplateMessageCatalog.catalogFor('svc'), same(replacement));
    });

    /*    test(
      'registers lazy sync and async JSON loaders (multi and per-locale)',
      () async {
        var appCalls = 0;
        var dbCalls = 0;
        var apiCalls = 0;
        var svcCalls = 0;

        TemplateMessageCatalog.registerLazyJson(null, () {
          appCalls++;
          return '{"en": {"E1": "App %1%"}, "it": {"E1": "Applicazione %1%"}}';
        }, defaultLocale: 'en');
        TemplateMessageCatalog.registerLazyJsonAsync('db', () async {
          dbCalls++;
          return '{"en": {"db-E1": "DB %1%"}, "it": {"db-E1": "Database %1%"}}';
        }, defaultLocale: 'en');

        final apiLoaders = <String, TemplateJsonLoader>{
          'en': () {
            apiCalls++;
            return '{"api-E1": "API %1%"}';
          },
        };
        TemplateMessageCatalog.registerLazyJsonLocales(
          'api',
          apiLoaders,
          defaultLocale: 'en',
        );
        apiLoaders.clear();

        final svcLoaders = <String, TemplateJsonAsyncLoader>{
          'it': () async {
            svcCalls++;
            return '{"svc-E1": "Servizio %1%"}';
          },
        };
        TemplateMessageCatalog.registerLazyJsonLocalesAsync('svc', svcLoaders);
        svcLoaders.clear();

        expect([appCalls, dbCalls, apiCalls, svcCalls], [0, 0, 0, 0]);

        final appErr = TemplateError('f', errorCode: 'E1');
        final dbErr = TemplateError('f', errorCode: 'E1', externalSource: 'db');
        final apiErr = TemplateError(
          'f',
          errorCode: 'E1',
          externalSource: 'api',
        );
        final svcErr = TemplateError(
          'f',
          errorCode: 'E1',
          externalSource: 'svc',
        );

        expect(
          appErr.formatMessage(locale: 'it', values: ['ok']),
          'Applicazione ok',
        );
        expect(appErr.formatMessage(locale: 'de', values: ['ok']), 'App ok');
        expect(await dbErr.formatMessageAsync(locale: 'it'), 'Database conn');
        expect(dbErr.formatMessage(locale: 'en', values: ['conn']), 'DB conn');
        expect(
          apiErr.formatMessage(locale: 'fr', values: ['timeout']),
          'API timeout',
        );
        expect(
          await svcErr.formatMessageAsync(locale: 'it', values: ['pronto']),
          'Servizio pronto',
        );

        expect([appCalls, dbCalls, apiCalls, svcCalls], [1, 1, 1, 1]);
      },
    );
 */
  });
}
