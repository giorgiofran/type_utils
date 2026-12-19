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

    test('stores values as an unmodifiable list', () {
      final source = <Object?>['alice', 3];
      final err = TemplateError('Hello {0}', values: source);
      source[0] = 'bob';

      expect(err.values, ['alice', 3]);
      expect(() => err.values!.add('extra'), throwsUnsupportedError);
    });

    test('equality is strictly symmetric against ApplicationError', () {
      const appErr = ApplicationError('msg', errorCode: 'E1');
      final tplErr = TemplateError('msg', errorCode: 'E1');
      final sameTpl = TemplateError('other', templateMessageCode: 'E1');
      final diffTpl = TemplateError('other', templateMessageCode: 'E2');

      expect(tplErr, sameTpl);
      expect(sameTpl, tplErr);
      expect(tplErr.hashCode, sameTpl.hashCode);
      expect(tplErr == diffTpl, isFalse);
      expect(appErr == tplErr, isFalse);
      expect(tplErr == appErr, isFalse);
    });

    test('toString includes template details', () {
      final err = TemplateError(
        'Missing {0}',
        errorCode: 'E1',
        values: ['name'],
      );
      expect(
        err.toString(),
        'TemplateError(templateCode: E1, code: E1, source: null, '
        'message: Missing {0}, values: [name])',
      );
    });
  });
}
