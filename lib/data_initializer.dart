import 'package:Flutter_project_by_Hongli/entity/customer.dart';
import 'package:Flutter_project_by_Hongli/entity/car.dart';
import 'package:Flutter_project_by_Hongli/entity/dealership.dart';
import 'package:Flutter_project_by_Hongli/entity/sale.dart';
import 'package:Flutter_project_by_Hongli/dao/customer_dao.dart';
import 'package:Flutter_project_by_Hongli/dao/car_dao.dart';
import 'package:Flutter_project_by_Hongli/dao/dealership_dao.dart';
import 'package:Flutter_project_by_Hongli/dao/sale_dao.dart';
import 'package:Flutter_project_by_Hongli/dao/neon_dao.dart';

class DataInitializer {
  static Future<void> initializeSampleData() async {
    final customerDAO = CustomerDAO();
    final carDAO = CarDAO();
    final dealershipDAO = DealershipDAO();
    final saleDAO = SaleDAO();
    final neonDAO = NeonDAO();

    // 初始化 Neon 连接
    await neonDAO.initialize();

    // 检查本地 Hive 是否已有数据
    final existingCustomers = await customerDAO.findAllCustomers().first;
    if (existingCustomers.isNotEmpty) {
      return; // 如果本地已有数据，不重复初始化
    }

    // 尝试从 Neon 数据库获取初始数据
    try {
      final neonCustomers = await neonDAO.getInitialCustomers();
      final neonCars = await neonDAO.getInitialCars();
      final neonDealerships = await neonDAO.getInitialDealerships();
      final neonSales = await neonDAO.getInitialSales();

      // 如果从 Neon 获取到数据，使用 Neon 数据
      if (neonCustomers.isNotEmpty) {
        for (final customer in neonCustomers) {
          await customerDAO.insertCustomer(customer);
        }
      }
      
      if (neonCars.isNotEmpty) {
        for (final car in neonCars) {
          await carDAO.insertCar(car);
        }
      }
      
      if (neonDealerships.isNotEmpty) {
        for (final dealership in neonDealerships) {
          await dealershipDAO.insertDealership(dealership);
        }
      }
      
      if (neonSales.isNotEmpty) {
        for (final sale in neonSales) {
          await saleDAO.insertSale(sale);
        }
      }

      // 如果从 Neon 获取到了数据，就不使用本地样例数据
      if (neonCustomers.isNotEmpty || neonCars.isNotEmpty || 
          neonDealerships.isNotEmpty || neonSales.isNotEmpty) {
        return;
      }
    } catch (e) {
      print('Failed to load data from Neon, using local sample data: $e');
    }

    // 如果 Neon 连接失败或没有数据，使用本地样例数据作为后备
    await _initializeLocalSampleData(customerDAO, carDAO, dealershipDAO, saleDAO);
  }

  // 本地样例数据初始化（作为后备方案）
  static Future<void> _initializeLocalSampleData(
    CustomerDAO customerDAO,
    CarDAO carDAO,
    DealershipDAO dealershipDAO,
    SaleDAO saleDAO,
  ) async {
    // 添加样例客户数据
    final customers = [
      Customer(
        id: null,
        fName: "John",
        lName: "Smith",
        phone: "(555) 123-4567",
        address: "123 Main Street, Toronto, ON M5V 3A8",
        birthday: "1990-05-15",
      ),
      Customer(
        id: null,
        fName: "Sarah",
        lName: "Johnson",
        phone: "(416) 987-6543",
        address: "456 Queen Street West, Toronto, ON M5V 2A9",
        birthday: "1985-12-03",
      ),
      Customer(
        id: null,
        fName: "Michael",
        lName: "Brown",
        phone: "(647) 555-0123",
        address: "789 Yonge Street, Toronto, ON M4W 2G8",
        birthday: "1992-08-20",
      ),
      Customer(
        id: null,
        fName: "Emily",
        lName: "Davis",
        phone: "(905) 234-5678",
        address: "321 Bloor Street East, Toronto, ON M4W 1A9",
        birthday: "1988-03-10",
      ),
      Customer(
        id: null,
        fName: "David",
        lName: "Wilson",
        phone: "(416) 345-6789",
        address: "654 King Street West, Toronto, ON M5V 1N9",
        birthday: "1995-11-25",
      ),
    ];

    // 添加样例汽车数据
    final cars = [
      Car(
        id: null,
        brand: "Toyota",
        model: "Camry",
        passengers: "5",
        tankSize: "60L",
      ),
      Car(
        id: null,
        brand: "Honda",
        model: "Accord",
        passengers: "5",
        tankSize: "56L",
      ),
      Car(
        id: null,
        brand: "Ford",
        model: "F-150",
        passengers: "5",
        tankSize: "87L",
      ),
      Car(
        id: null,
        brand: "BMW",
        model: "3 Series",
        passengers: "5",
        tankSize: "59L",
      ),
      Car(
        id: null,
        brand: "Mercedes-Benz",
        model: "C-Class",
        passengers: "5",
        tankSize: "66L",
      ),
    ];

    // 添加样例经销商数据
    final dealerships = [
      Dealership(
        id: null,
        streetName: "Main Street",
        streetAddress: "123",
        city: "Toronto",
        postalCode: "M5V 3A8",
      ),
      Dealership(
        id: null,
        streetName: "Queen Street West",
        streetAddress: "456",
        city: "Toronto",
        postalCode: "M5V 2A9",
      ),
      Dealership(
        id: null,
        streetName: "Yonge Street",
        streetAddress: "789",
        city: "Toronto",
        postalCode: "M4W 2G8",
      ),
      Dealership(
        id: null,
        streetName: "Bloor Street East",
        streetAddress: "321",
        city: "Toronto",
        postalCode: "M4W 1A9",
      ),
      Dealership(
        id: null,
        streetName: "King Street West",
        streetAddress: "654",
        city: "Toronto",
        postalCode: "M5V 1N9",
      ),
    ];

    // 插入数据
    for (final customer in customers) {
      await customerDAO.insertCustomer(customer);
    }

    for (final car in cars) {
      await carDAO.insertCar(car);
    }

    for (final dealership in dealerships) {
      await dealershipDAO.insertDealership(dealership);
    }

    // 添加样例销售数据
    final sales = [
      Sale(
        id: null,
        customerId: 1,
        carId: 1,
        dealershipId: 1,
        purchaseDate: "2024-01-15",
      ),
      Sale(
        id: null,
        customerId: 2,
        carId: 2,
        dealershipId: 2,
        purchaseDate: "2024-02-20",
      ),
      Sale(
        id: null,
        customerId: 3,
        carId: 3,
        dealershipId: 3,
        purchaseDate: "2024-03-10",
      ),
      Sale(
        id: null,
        customerId: 4,
        carId: 4,
        dealershipId: 4,
        purchaseDate: "2024-04-05",
      ),
      Sale(
        id: null,
        customerId: 5,
        carId: 5,
        dealershipId: 5,
        purchaseDate: "2024-05-12",
      ),
    ];

    for (final sale in sales) {
      await saleDAO.insertSale(sale);
    }
  }
}