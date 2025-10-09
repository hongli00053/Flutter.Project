import 'package:Flutter_project_by_Hongli/entity/customer.dart';
import 'package:Flutter_project_by_Hongli/entity/car.dart';
import 'package:Flutter_project_by_Hongli/entity/dealership.dart';
import 'package:Flutter_project_by_Hongli/entity/sale.dart';

class NeonDAO {
  static const String _connectionString = String.fromEnvironment('NETLIFY_DATABASE_URL');
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // 暂时禁用 Neon 连接，直接返回成功
      _isInitialized = true;
      print('Neon connection disabled for now');
    } catch (e) {
      print('Failed to connect to Neon database: $e');
    }
  }

  // 返回空列表，让应用使用本地数据
  Future<List<Customer>> getInitialCustomers() async {
    return [];
  }

  Future<List<Car>> getInitialCars() async {
    return [];
  }

  Future<List<Dealership>> getInitialDealerships() async {
    return [];
  }

  Future<List<Sale>> getInitialSales() async {
    return [];
  }

  void dispose() {
    _isInitialized = false;
  }
}