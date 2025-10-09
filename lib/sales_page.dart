import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import '../dao/sale_dao.dart';
import '../entity/sale.dart';
import 'package:Flutter_project_by_Hongli/l10n/localization_class.dart';

/// SalesPage displays a list of sales records and allows adding, updating, and deleting records.
class SalesPage extends StatefulWidget {
  /// Page title.
  final String title;

  /// Data Access Object for sales records.
  final SaleDAO saleDAO;

  /// Constructor accepting a title and a DAO.
  const SalesPage({
    super.key,
    required this.title,
    required this.saleDAO});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

/// State class for SalesPage.
class _SalesPageState extends State<SalesPage> {
  // Controllers for input fields.
  final TextEditingController _customerIdController = TextEditingController();
  final TextEditingController _carIdController = TextEditingController();
  final TextEditingController _dealershipIdController = TextEditingController();
  final TextEditingController _purchaseDateController = TextEditingController();

  /// List of sales records.
  List<Sale> _salesRecords = [];

  /// Currently editing sale record.
  Sale? _editingSale;

  /// Encrypted shared preferences for storing last input.
  final EncryptedSharedPreferences _prefs = EncryptedSharedPreferences();

  /// Last deleted sale record for undo functionality.
  Sale? _lastDeletedSale;

  @override
  void initState() {
    super.initState();
    _loadSalesRecords().then((_) {
      // Show welcome message after loading records.
      _showWelcomeSnackBar();
    });
  }

  /// Loads sales records from the database.
  Future<void> _loadSalesRecords() async {
    // final records = await widget.saleDAO.getAllSales();
    final records = await widget.saleDAO.getAllSales();
    setState(() {
      _salesRecords = records;
    });
  }

  /// Adds a new sale record or updates an existing one.
  Future<void> _addOrUpdateSaleRecord() async {
    final customerId = int.tryParse(_customerIdController.text);
    final carId = int.tryParse(_carIdController.text);
    final dealershipId = int.tryParse(_dealershipIdController.text);
    final purchaseDate = _purchaseDateController.text;

    if (customerId == null ||
        carId == null ||
        dealershipId == null ||
        purchaseDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text(AppLocalizations.of(context).translate('fillAllFields')),
        ),
      );
      return;
    }

    final sale = Sale(
      id: _editingSale?.id,
      customerId: customerId,
      carId: carId,
      dealershipId: dealershipId,
      purchaseDate: purchaseDate,
    );

    if (_editingSale == null) {
      // Add new record.
      await widget.saleDAO.insertSale(sale);
      await _saveLastSaleToPrefs(sale);
    } else {
      // Update existing record.
      await widget.saleDAO.updateSale(sale);
    }

    await _loadSalesRecords();
    _clearFields();
  }

  /// Saves the last sale record to shared preferences.
  Future<void> _saveLastSaleToPrefs(Sale sale) async {
    await _prefs.setString('customerId', sale.customerId.toString());
    await _prefs.setString('carId', sale.carId.toString());
    await _prefs.setString('dealershipId', sale.dealershipId.toString());
    await _prefs.setString('purchaseDate', sale.purchaseDate);
  }

  /// Loads the last sale record from shared preferences.
  Future<void> _loadLastSaleFromPrefs() async {
    final customerIdStr = await _prefs.getString('customerId');
    final carIdStr = await _prefs.getString('carId');
    final dealershipIdStr = await _prefs.getString('dealershipId');
    final purchaseDate = await _prefs.getString('purchaseDate');

    if (customerIdStr != null &&
        carIdStr != null &&
        dealershipIdStr != null &&
        purchaseDate != null) {
      setState(() {
        _customerIdController.text = customerIdStr;
        _carIdController.text = carIdStr;
        _dealershipIdController.text = dealershipIdStr;
        _purchaseDateController.text = purchaseDate;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text(AppLocalizations.of(context).translate('noPreviousRecord')),
        ),
      );
    }
  }

  /// Clears input fields and resets editing state.
  void _clearFields() {
    _customerIdController.clear();
    _carIdController.clear();
    _dealershipIdController.clear();
    _purchaseDateController.clear();
    setState(() {
      _editingSale = null;
    });
  }

  /// Displays a date picker for selecting purchase date.
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDateController.text.isNotEmpty
          ? DateTime.parse(_purchaseDateController.text)
          : DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _purchaseDateController.text = picked.toIso8601String().split('T')[0];
      });
    }
  }

  /// Shows a confirmation dialog before deleting a sale record.
  void _confirmDelete(Sale sale) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:
          Text(AppLocalizations.of(context).translate('confirmDelete')),
          content: Text(
              AppLocalizations.of(context).translate('deleteConfirmation')),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog.
              },
              child: Text(AppLocalizations.of(context).translate('cancel')),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog.
                await _deleteSale(sale);
              },
              child: Text(AppLocalizations.of(context).translate('delete')),
            ),
          ],
        );
      },
    );
  }

  /// Deletes a sale record and shows an undo option.
  Future<void> _deleteSale(Sale sale) async {
    _lastDeletedSale = sale; // Save the deleted record.
    await widget.saleDAO.deleteSale(sale);
    await _loadSalesRecords();
    _showUndoSnackBar();
  }

  /// Shows a SnackBar with an undo option after deletion.
  void _showUndoSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).translate('saleDeleted')),
        action: SnackBarAction(
          label: AppLocalizations.of(context).translate('undo'),
          onPressed: () {
            _undoDelete();
          },
        ),
      ),
    );
  }

  /// Restores the last deleted sale record.
  Future<void> _undoDelete() async {
    if (_lastDeletedSale != null) {
      await widget.saleDAO.insertSale(_lastDeletedSale!);
      await _loadSalesRecords();
      _lastDeletedSale = null;
    }
  }

  /// Shows a welcome message when the page loads.
  void _showWelcomeSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
        Text(AppLocalizations.of(context).translate('welcomeMessage')),
      ),
    );
  }

  /// Handles tap on a sale record to edit it.
  void _onSaleTap(Sale sale) {
    setState(() {
      _editingSale = sale;
      _customerIdController.text = sale.customerId.toString();
      _carIdController.text = sale.carId.toString();
      _dealershipIdController.text = sale.dealershipId.toString();
      _purchaseDateController.text = sale.purchaseDate;
    });
  }

  /// Shows options to copy from last record or start fresh.
  void _showCopyOptions() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:
          Text(AppLocalizations.of(context).translate('addNewSaleRecord')),
          content: Text(AppLocalizations.of(context).translate('copyOrBlank')),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog.
                _clearFields();
              },
              child: Text(AppLocalizations.of(context).translate('blankPage')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog.
                _loadLastSaleFromPrefs();
              },
              child:
              Text(AppLocalizations.of(context).translate('copyLastRecord')),
            ),
          ],
        );
      },
    );
  }

  /// Shows instructions in an AlertDialog.
  void _showInstructions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title:
        Text(AppLocalizations.of(context).translate('instructionsTitle')),
        content:
        Text(AppLocalizations.of(context).translate('instructionsContent')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context).translate('ok')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editingSale != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).translate('salesPage')),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: _showInstructions,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            // Mobile layout.
            return _buildMobileLayout(isEditing);
          } else {
            // Tablet or desktop layout.
            return _buildTabletLayout(isEditing);
          }
        },
      ),
    );
  }

  /// Builds the mobile layout.
  Widget _buildMobileLayout(bool isEditing) {
    return Column(
      children: [
        Expanded(
          child: _buildListView(),
        ),
        const Divider(),
        _buildForm(isEditing),
      ],
    );
  }

  /// Builds the tablet or desktop layout.
  Widget _buildTabletLayout(bool isEditing) {
    return Row(
      children: [
        Expanded(
          child: _buildListView(),
        ),
        VerticalDivider(),
        Expanded(
          child: SingleChildScrollView(
            child: _buildForm(isEditing),
          ),
        ),
      ],
    );
  }

  /// Builds the list view of sales records.
  Widget _buildListView() {
    return ListView.builder(
      itemCount: _salesRecords.length,
      itemBuilder: (context, index) {
        final sale = _salesRecords[index];
        return ListTile(
          title: Text(
              '${AppLocalizations.of(context).translate('customerId')}: ${sale.customerId}'),
          subtitle: Text(
              '${AppLocalizations.of(context).translate('carId')}: ${sale.carId} - ${AppLocalizations.of(context).translate('date')}: ${sale.purchaseDate}'),
          onTap: () => _onSaleTap(sale),
          trailing: IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(sale),
          ),
        );
      },
    );
  }

  /// Builds the input form for adding or editing sales records.
  Widget _buildForm(bool isEditing) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          ElevatedButton(
            onPressed: _showCopyOptions,
            child: Text(AppLocalizations.of(context).translate('addSaleRecord')),
          ),
          SizedBox(height: 10),
          TextField(
            controller: _customerIdController,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).translate('customerId'),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 10),
          TextField(
            controller: _carIdController,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).translate('carId'),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 10),
          TextField(
            controller: _dealershipIdController,
            decoration: InputDecoration(
              labelText:
              AppLocalizations.of(context).translate('dealershipId'),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 10),
          TextField(
            controller: _purchaseDateController,
            decoration: InputDecoration(
              labelText:
              AppLocalizations.of(context).translate('purchaseDate'),
              border: OutlineInputBorder(),
            ),
            readOnly: true,
            onTap: () => _selectDate(context),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _addOrUpdateSaleRecord,
            child: Text(isEditing
                ? AppLocalizations.of(context).translate('update')
                : AppLocalizations.of(context).translate('submit')),
          ),
          if (isEditing)
            TextButton(
              onPressed: _clearFields,
              child: Text(AppLocalizations.of(context).translate('cancel')),
            ),
        ],
      ),
    );
  }
}
