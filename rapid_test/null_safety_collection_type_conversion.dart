import 'package:type_utils/type_detection.dart';

void main() {
  final t1 = <dynamic>['abacab'];
  print('t1 - base = ${rockBottomType(t1)}');
  print('t1 - runTime = ${instanceType(t1)}');
  final ts = <String>[for (final el in t1) el as String];
  final ts2 = <String?>[for (final el in t1) el as String?];

  print('ts - base = ${rockBottomType(ts)}');
  print('ts - runTime = ${instanceType(ts)}');
  print(ts2);

  final ty1 = String;
  final ty2 = rockBottomType<String?>();

  print('$ty1 $ty2');
}
