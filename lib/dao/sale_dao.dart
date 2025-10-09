import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import '../entity/sale.dart';

class SaleDAO {
  Box<Sale> get _box => Hive.box<Sale>('sales');

  Future<List<Sale>> getAllSales() async {
    return _box.values.toList();
  }

  Future<int> insertSale(Sale sale) async {
    int key = await _box.add(sale);
    sale.id = key + 1; // 让ID从1开始
    await sale.save();
    return sale.id!;
  }

  Future<void> updateSale(Sale sale) async {
    await sale.save();
  }

  Future<void> deleteSale(Sale sale) async {
    await sale.delete();
  }

  Future<void> deleteSaleById(int id) async {
    await _box.delete(id);
  }
}
