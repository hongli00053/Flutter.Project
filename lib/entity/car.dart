import 'package:hive/hive.dart';

part 'car.g.dart';

@HiveType(typeId: 1)
class Car extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String brand;

  @HiveField(2)
  String model;

  @HiveField(3)
  String passengers;

  @HiveField(4)
  String tankSize;

  Car({
    this.id,
    required this.brand,
    required this.model,
    required this.passengers,
    required this.tankSize,
  });
}