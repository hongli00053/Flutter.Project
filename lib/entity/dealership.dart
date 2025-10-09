import 'package:hive/hive.dart';

part 'dealership.g.dart';

/**
 * Represents a Dealership entity in the application. <br>
 * Maps to the `Dealership` table in the database.
 */
@HiveType(typeId: 2)
class Dealership extends HiveObject {

  /**
   * The unique identifier for the Dealership.
   */
  @HiveField(0)
  int? id;

  @HiveField(1)
  String streetName;

  @HiveField(2)
  String streetAddress;

  @HiveField(3)
  String city;

  @HiveField(4)
  String postalCode;

  /**
   * The constructor for the Dealership.
   */
  Dealership({
    this.id,
    required this.streetName,
    required this.streetAddress,
    required this.city,
    required this.postalCode,
  });
}
