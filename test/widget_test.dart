// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Flutter_project_by_Hongli/database_provider.dart';

import 'package:Flutter_project_by_Hongli/main.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    // Initialize Hive database
    await DatabaseProvider.initialize();

    final customerDAO = DatabaseProvider.customerDAO;
    final dealershipDAO = DatabaseProvider.dealershipDAO;
    final carDAO = DatabaseProvider.carDAO;
    final saleDAO = DatabaseProvider.saleDAO;
    
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(
      customerDAO: customerDAO,
      dealershipDAO: dealershipDAO,
      carDAO: carDAO,
      saleDAO: saleDAO,
    ));

    // Verify that the app loads with the main page
    expect(find.text('CST2335 Group Project'), findsOneWidget);
  });
}
