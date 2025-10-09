import 'package:hive/hive.dart';

part 'sale.g.dart';

@HiveType(typeId: 3)
class Sale extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  int customerId;

  @HiveField(2)
  int carId;

  @HiveField(3)
  int dealershipId;

  @HiveField(4)
  String purchaseDate;

  Sale({
    this.id,
    required this.customerId,
    required this.carId,
    required this.dealershipId,
    required this.purchaseDate,
  });

  Sale copyWith({
    int? id,
    int? customerId,
    int? carId,
    int? dealershipId,
    String? purchaseDate,
  }) {
    return Sale(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      carId: carId ?? this.carId,
      dealershipId: dealershipId ?? this.dealershipId,
      purchaseDate: purchaseDate ?? this.purchaseDate,
    );
  }
}
