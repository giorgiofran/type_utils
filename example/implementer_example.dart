import 'package:type_utils/type_utils.dart';

final class Tin extends Implementer<String> {
  const Tin(super.value);
}

void main() {
  const code = Tin('abc');

  print('Value -> ${code.value}'); // abc
  print('Call -> ${code()}'); // abc
  print('RuntimeType -> ${code.runtimeType}'); // Tin
  print('String -> $code'); // Tin(abc)
  // ignore: unnecessary_type_check
  print('Is -> ${code is Tin}'); // true
}
