import 'package:hive/hive.dart';

part 'customer.g.dart';

@HiveType(typeId: 0)
class Customer extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String fName;

  @HiveField(2)
  String lName;

  @HiveField(3)
  String phone;

  @HiveField(4)
  String address;

  @HiveField(5)
  String birthday;

  Customer({
    this.id,
    required this.fName,
    required this.lName,
    required this.phone,
    required this.address,
    required this.birthday,
  });
}