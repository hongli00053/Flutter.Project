import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:Flutter_project_by_Hongli/entity/customer.dart';

class CustomerDAO {
  Box<Customer> get _box => Hive.box<Customer>('customers');

  Stream<List<Customer>> findAllCustomers() {
    return Stream.value(_box.values.toList());
  }

  Stream<Customer?> findCustomerById(int id) {
    return Stream.value(_box.get(id));
  }

  Future<int> insertCustomer(Customer customer) async {
    int key = await _box.add(customer);
    customer.id = key + 1; // 让ID从1开始
    await customer.save();
    return customer.id!;
  }

  Future<void> deleteCustomer(Customer customer) async {
    await customer.delete();
  }

  Future<void> updateCustomer(Customer customer) async {
    await customer.save();
  }
}