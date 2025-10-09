import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/foundation.dart';

import 'package:Flutter_project_by_Hongli/dao/customer_dao.dart';
import 'package:Flutter_project_by_Hongli/dao/dealership_dao.dart';
import 'package:Flutter_project_by_Hongli/dao/sale_dao.dart';
import 'package:Flutter_project_by_Hongli/database_provider.dart';
import 'package:Flutter_project_by_Hongli/l10n/localization_class.dart';
import 'package:Flutter_project_by_Hongli/l10n/localization_notifier.dart';
import 'package:Flutter_project_by_Hongli/sales_page.dart';
import 'package:Flutter_project_by_Hongli/data_initializer.dart';
import 'package:provider/provider.dart';

import 'cars_page.dart';
import 'customers_page.dart';
import 'dao/car_dao.dart';
import 'dealerships_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Hive database
    await DatabaseProvider.initialize();

    // Initialize sample data
    await DataInitializer.initializeSampleData();
  } catch (e) {
    if (kDebugMode) {
      print('Database initialization error: $e');
    }
    // 在Web环境中，如果数据库初始化失败，继续运行应用
  }

  final customerDAO = DatabaseProvider.customerDAO;
  final dealershipDAO = DatabaseProvider.dealershipDAO;
  final carDAO = DatabaseProvider.carDAO;
  final saleDAO = DatabaseProvider.saleDAO;

  runApp(
      MyApp(
        customerDAO: customerDAO,
        dealershipDAO: dealershipDAO,
        carDAO: carDAO,
        saleDAO: saleDAO,
      )
  );
}

class MyApp extends StatelessWidget {
  final CustomerDAO customerDAO;
  final DealershipDAO dealershipDAO;
  final CarDAO carDAO;
  final SaleDAO saleDAO;

  const MyApp(
      {
        super.key,
        required this.customerDAO,
        required this.dealershipDAO,
        required this.carDAO,
        required this.saleDAO,
      }
      );

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LocalizationNotifier>(
      create: (_) => LocalizationNotifier(),
      child: Consumer<LocalizationNotifier>(
        builder: (context, localizationNotifier, child) {
          return MaterialApp(
            title: 'CST2335 Group Project',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
              useMaterial3: true,
            ),
            home: const MyHomePage(title: 'CST2335 Group Project'),
            routes: {
              '/Home': (context) => const MyHomePage(title: 'CST2335 Group Project'),
              '/Customers': (context) => Customers(title: 'Customers List', customerDAO: customerDAO,),
              '/Dealerships': (context) => Dealerships(title: 'Car Dealerships List', dealershipDAO: dealershipDAO,),
              '/Cars': (context) => Cars(title: 'Cars List', carDAO: carDAO,),
              '/Sales': (context) => SalesPage(title: 'Sales List', saleDAO: saleDAO,)
            },
            debugShowCheckedModeBanner: false,
            locale: localizationNotifier.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''),
              Locale('zh', ''),
            ],
          );
        },
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  @override
  Widget build(BuildContext context) {
    // Obtain logical pixel dimensions
    final logicalWidth = MediaQuery.of(context).size.width;
    final logicalHeight = MediaQuery.of(context).size.height;

    // Get the device pixel ratio
    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;

    // Calculate physical pixel dimensions
    final physicalWidth = logicalWidth * devicePixelRatio;
    final physicalHeight = logicalHeight * devicePixelRatio;

    bool isTablet(BuildContext context) {
      final data = MediaQuery.of(context);
      return data.size.shortestSide >= 1000;
    }

    bool isLandscape = false;
    var iconSize = physicalHeight * 0.1;
    var smallText = 16.0;
    var bigText = 46.0;

    if (isTablet(context) && (physicalWidth > physicalHeight) && (physicalWidth > 720)) {
      isLandscape = true;
      iconSize = physicalHeight * 0.1;
    } else if ((physicalWidth > physicalHeight) && (physicalWidth > 720)) {
      isLandscape = true;
      bigText = 16;
      iconSize = physicalHeight * 0.1;
    } else {
      iconSize = physicalHeight * 0.04;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme
            .of(context)
            .colorScheme
            .inversePrimary,
        // title: Text(widget.title),
        title: Text(AppLocalizations.of(context).translate('header')),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.language_outlined),
            onPressed: () {
              _showLanguageDialog(context);
            },
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(
                top: isLandscape ? 10 : 50, bottom: isLandscape ? 10 : 10),
            child: Column(
              children: <Widget>[
                Text(
                  AppLocalizations.of(context).translate('welcome'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: bigText,
                  ),
                ),
                Text(
                  AppLocalizations.of(context).translate('subtitle'),
                  style: TextStyle(
                    fontSize: smallText,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: GridView.count(
                crossAxisCount: isLandscape ? 4 : 2,
                shrinkWrap: true,
                children: <Widget>[
                  _buildInkWell(
                      context,
                      Icons.person,
                      Colors.lightBlue,
                      iconSize,
                      smallText,
                      'Customers',                      
                      '/Customers'),
                  _buildInkWell(
                      context,
                      Icons.add_business_outlined,
                      Colors.lightGreen,
                      iconSize,
                      smallText,
                      'Dealerships',                      
                      '/Dealerships'),
                  _buildInkWell(
                      context,
                      Icons.directions_car_filled,
                      Colors.blueGrey,
                      iconSize,
                      smallText,
                      'Cars',                      
                      '/Cars'),
                  _buildInkWell(
                      context,
                      Icons.sell_sharp,
                      Colors.red,
                      iconSize,
                      smallText,
                      'Sales',                      
                      '/Sales'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInkWell(BuildContext context, IconData icon, MaterialColor iColor,
      double iconSize, double textFontSize, String title, String route, {String? subtitle}) {
    return InkWell(
      splashColor: Colors.white,
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Container(
        padding: const EdgeInsets.all(1),
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(
            color: Colors.blueAccent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: iColor, size: iconSize),
            Text(
                AppLocalizations.of(context).translate(title),
                style: TextStyle(fontWeight: FontWeight.bold,
                    fontSize: textFontSize,
                    color: Colors.black)
            ),
            if (subtitle != null && subtitle.isNotEmpty)
              Text(subtitle,
                  style: TextStyle(fontSize: textFontSize, color: Colors.black)),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
              AppLocalizations.of(context).translate('Select Language')),
          content: Column(mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                title: const Text('English'),
                onTap: () {
                  Provider.of<LocalizationNotifier>(context, listen: false).setLocalization(const Locale('en'));
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: const Text('简体中文'),
                onTap: () {
                  Provider.of<LocalizationNotifier>(context, listen: false).setLocalization(const Locale('zh'));
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
