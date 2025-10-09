import 'package:hive_flutter/hive_flutter.dart';
import 'package:Flutter_project_by_Hongli/entity/customer.dart';
import 'package:Flutter_project_by_Hongli/entity/car.dart';
import 'package:Flutter_project_by_Hongli/entity/dealership.dart';
import 'package:Flutter_project_by_Hongli/entity/sale.dart';
import 'package:Flutter_project_by_Hongli/dao/customer_dao.dart';
import 'package:Flutter_project_by_Hongli/dao/car_dao.dart';
import 'package:Flutter_project_by_Hongli/dao/dealership_dao.dart';
import 'package:Flutter_project_by_Hongli/dao/sale_dao.dart';

class DatabaseProvider {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (!_initialized) {
      await Hive.initFlutter();
      
      // Register adapters
      Hive.registerAdapter(CustomerAdapter());
      Hive.registerAdapter(CarAdapter());
      Hive.registerAdapter(DealershipAdapter());
      Hive.registerAdapter(SaleAdapter());
      
      // Open boxes
      await Hive.openBox<Customer>('customers');
      await Hive.openBox<Car>('cars');
      await Hive.openBox<Dealership>('dealerships');
      await Hive.openBox<Sale>('sales');
      
      _initialized = true;
    }
  }

  static CustomerDAO get customerDAO => CustomerDAO();
  static CarDAO get carDAO => CarDAO();
  static DealershipDAO get dealershipDAO => DealershipDAO();
  static SaleDAO get saleDAO => SaleDAO();
}