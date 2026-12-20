# type_utils

Zero-dependency Dart 3 utilities for type inspection, strongly typed value wrappers, structured error models, builder interfaces, and runtime union base classes.

## Modules

Import everything from `package:type_utils/type_utils.dart`, or import individual barrel libraries:

- `package:type_utils/builder.dart` — `Builder<T>`
- `package:type_utils/implementer.dart` — `Implementer<T>`
- `package:type_utils/type_detection.dart` — `instanceType`, `rockBottomType`, `isNullable`
- `package:type_utils/error.dart` — `ApplicationError`, `TemplateError`, `TemplateMessageCatalog`
- `package:type_utils/union.dart` — `UnionBase`, `UnionType`, `MultiUnionType`, `HugeUnionType`

## Usage

### Builder

```dart
import 'package:type_utils/builder.dart';

class GreetingBuilder implements Builder<String> {
  const GreetingBuilder(this.name);

  final String name;

  @override
  String build() => 'Hello, $name!';
}
```

### Implementer

Use `Implementer<T>` when you need a callable immutable wrapper with true runtime identity (`is` checks and distinct `runtimeType`). If you only need a zero-cost compile-time wrapper with no runtime identity, prefer a Dart 3 `extension type` instead.

```dart
import 'package:type_utils/implementer.dart';

final class Tin extends Implementer<String> {
  const Tin(super.value);
}

void main() {
  const code = Tin('abc');
  print(code()); // abc
  print(code.value); // abc
}
```

### Type detection

```dart
import 'package:type_utils/type_detection.dart';

class SubDateTime extends DateTime {
  SubDateTime(super.year);
}

void main() {
  DateTime value = SubDateTime(2020);
  print(rockBottomType(value)); // DateTime (static type)
  print(instanceType(value)); // SubDateTime (runtime type)
  print(rockBottomType<Map<String, dynamic>>()); // Map<String, dynamic>
  print(isNullable<String?>()); // true
  print(isNullable<String>()); // false
}
```

### Error models

```dart
import 'package:type_utils/error.dart';

const internalErr = ApplicationError(
  'Not found',
  errorCode: 'ERR_404',
);

final appCatalog = TemplateMessageCatalog(
  defaultLocale: 'en',
  templates: {
    'en': {'VALIDATION_MISSING': 'Missing field %1%'},
    'it': {'VALIDATION_MISSING': 'Campo mancante: %1%'},
  },
);
TemplateMessageCatalog.registerCatalog(null, appCatalog);

final dbCatalog = TemplateMessageCatalog(
  defaultLocale: 'en',
  templates: {
    'en': {'db-CONN': 'Database connection failed: %1%'},
    'it': {'db-CONN': 'Connessione al database fallita: %1%'},
  },
);
TemplateMessageCatalog.registerCatalog('db', dbCatalog);

final templateErr = TemplateError(
  'Missing field %1%',
  errorCode: 'VALIDATION_MISSING',
 
);
final dbErr = TemplateError(
  'Connection failed: %1%',
  errorCode: 'CONN',
  externalSource: 'db',
 
);

print(templateErr.formatMessage(locale: 'it', values: ['email'])); 
// Campo mancante: email
print(dbErr.formatMessage(locale: 'it',  values: ['timeout'])); 
// Connessione al database fallita: timeout
```

To register catalogs lazily from JSON strings managed inside your project (single multi-locale JSON or one JSON per locale, sync or async — e.g. Dart constants or Flutter `rootBundle.loadString`):

```dart
import 'package:type_utils/error.dart';

const appErrorsJson = '''
{
  "en": {"VALIDATION_MISSING": "Missing field %1%"},
  "it": {"VALIDATION_MISSING": "Campo mancante: %1%"}
}
''';

TemplateMessageCatalog.registerLazyJson(
  null,
  () => appErrorsJson,
  defaultLocale: 'en',
);
TemplateMessageCatalog.registerLazyJsonAsync(
  'db',
  () => loadDbErrorsJsonAsset(),
  defaultLocale: 'en',
);

final err = TemplateError('Fallback', errorCode: 'CONN', externalSource: 'db');
final message = await err.formatMessageAsync(locale: 'it');
```

### Union types

For closed domain models inside your own library, prefer Dart 3 `sealed class` hierarchies or records. When you need lightweight runtime union wrappers over existing unrelated types, extend `UnionType`, `MultiUnionType`, or `HugeUnionType`:

```dart
import 'package:type_utils/union.dart';

final class StringOrInt extends UnionType<String, int> {
  StringOrInt(super.value);
}

void main() {
  final value = StringOrInt(42);
  final label = value.when(
    one: (s) => 'String: $s',
    two: (i) => 'Int: $i',
    orElse: () => 'Empty',
  );
  print(label); // Int: 42
}
```

## Migrating from 0.2.2 to 0.3.0

1. **`Builder` is now `abstract interface class Builder<T>`**: update `extends Builder` to `implements Builder<YourType>` and narrow `dynamic build()` to `YourType build()`.
2. **`Implementer<T>` is now `abstract base class Implementer<T>`**: mark concrete subclasses `base`, `final`, or `sealed`. `hashCode` now uses `Object.hash(runtimeType, value)`.
3. **`ApplicationError` / `TemplateError` equality is now strictly symmetric**: instances with different `runtimeType` (including `ApplicationError` vs `TemplateError`) are never equal, and `errorCode == null` only matches `other.errorCode == null` with the same `externalSource` and `originalErrorMessage`.
4. **`TemplateError.values` is now `List<Object?>?`**: passed lists are stored as unmodifiable lists.
5. **Union types share `UnionBase`**: `value` is now typed `Object?` instead of `dynamic`, `==` and `hashCode` apply consistently to `UnionType`, `MultiUnionType`, and `HugeUnionType` (matching on `runtimeType` and `value`), and all three provide exhaustive `when(...)`.
