import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:Flutter_project_by_Hongli/entity/dealership.dart';

/**
 * DAO for managing Dealership entities. <br>
 * Provides an interface for database queries and edits
 */
class DealershipDAO {
  Box<Dealership> get _box => Hive.box<Dealership>('dealerships');

  /**
   * @return stream ---with all dealership entities
   */
  Stream<List<Dealership>> findAllDealerships() {
    return Stream.value(_box.values.toList());
  }

  /**
   * @param id the unique identifier of the entity <br>
   * @return stream ---with entity with the specified id
   */
  Stream<Dealership?> findDealershipsById(int id) {
    return Stream.value(_box.get(id));
  }

  /**
   * @param entity ---the dealership to insert
   */
  Future<int> insertDealership(Dealership dealership) async {
    int key = await _box.add(dealership);
    dealership.id = key + 1; // 让ID从1开始
    await dealership.save();
    return dealership.id!;
  }

  /**
   * @param entity ---the dealership to delete
   */
  Future<void> deleteDealership(Dealership dealership) async {
    await dealership.delete();
  }

  /**
   * @param entity ---the dealership to update
   */
  Future<void> updateDealership(Dealership dealership) async {
    await dealership.save();
  }
}