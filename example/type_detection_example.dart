import 'package:type_utils/type_detection.dart';

class SubDateTime extends DateTime {
  SubDateTime(super.year);
}

void main() {
  final instance = SubDateTime(2020);
  print(rockBottomType(instance)); // SubDateTime
  final DateTime instance1 = SubDateTime(2020);
  print(rockBottomType(instance1)); // DateTime
  print(instanceType(instance1)); // SubDateTime
}
