import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:Flutter_project_by_Hongli/entity/car.dart';

class CarDAO {
  Box<Car> get _box => Hive.box<Car>('cars');

  Stream<List<Car>> findAllCars() {
    return Stream.value(_box.values.toList());
  }

  Stream<Car?> findCarById(int id) {
    return Stream.value(_box.get(id));
  }

  Future<int> insertCar(Car car) async {
    int key = await _box.add(car);
    car.id = key + 1; // 让ID从1开始
    await car.save();
    return car.id!;
  }

  Future<void> deleteCar(Car car) async {
    await car.delete();
  }

  Future<void> updateCar(Car car) async {
    await car.save();
  }
}