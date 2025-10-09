import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:Flutter_project_by_Hongli/entity/customer.dart';  
import 'dao/customer_dao.dart';
import 'package:Flutter_project_by_Hongli/l10n/localization_class.dart';
import 'package:Flutter_project_by_Hongli/l10n/localization_notifier.dart';
import 'package:provider/provider.dart';

/// ViewState enums are used as conditions for determining which
/// widget is built.
enum ViewState { list, add, update }

/// A stateful that manages a list of Customers objects
class Customers extends StatefulWidget {
  final String title;
  final CustomerDAO customerDAO;

  const Customers({
    super.key,
    required this.title,
    required this.customerDAO,
  });

  @override
  State<Customers> createState() => _CustomersState();
}

/// State class for the Customers widget
class _CustomersState extends State<Customers> {
  /// _viewState vairable used for holding the enum
  ViewState _viewState = ViewState.list;
  /// _selectedCustomer defines the current customer object that is selected.
  Customer? _selectedCustomer;
  /// TextEditingController object for holding customer's first name input
  late TextEditingController _fNameController;
  /// TextEditingController object for holding customer's last name input
  late TextEditingController _lNameController;
  /// TextEditingController object for holding customer's phone input
  late TextEditingController _phoneController;
  /// TextEditingController object for holding customer's address input
  late TextEditingController _addressController;
  /// TExtEditingController object for holding customer's birthday input
  late TextEditingController _birthdayController;
  /// SharedPreferences object used for holding customer form data
  EncryptedSharedPreferences customerPrefs = EncryptedSharedPreferences();

  /// Initilization method for initializing the TextEditingControllers and the super class
  @override
  void initState() {
    super.initState();
    _fNameController = TextEditingController();
    _lNameController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _birthdayController = TextEditingController();
  }

  /// Disposes all TextEditingControllers and super class
  @override
  void dispose() {
    _fNameController.dispose();
    _lNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _birthdayController.dispose();
    super.dispose();
  }

  /// This is for determining which widget to display to the user.
  /// The three views are: List view, Add form, and update form.
  Widget _buildBody() {
    if (_isTablet(context) && (_viewState == ViewState.add || _viewState == ViewState.update)) {
      return Row(
        children: <Widget>[
          Expanded(
            flex: 1,
            child: _buildCustomerList(), 
          ),
          Expanded(
            flex: 2,
            child: Builder(
              builder: (context) {
                switch (_viewState) {
                  case ViewState.add:
                    return _buildCustomerForm();
                  case ViewState.update:
                    return _buildCustomerForm(isUpdate: true);
                  default: return Container();
                }
              }
            )
          )
        ],
      );
    }
    switch (_viewState) {
      case ViewState.list:
        return _buildCustomerList();
      case ViewState.add:
        return _buildCustomerForm();
      case ViewState.update:
        return _buildCustomerForm(isUpdate: true);
      default:
        return Container();
    }
  }

  /// Checks the display size and current orientation of the device.
  bool _isTablet(BuildContext context) {
    final data = MediaQuery.of(context);
    /// Checks if the width of the screen is greater than or equal to 600 pixels
    /// and checks if the orientation of the device is in landscape mode
    return data.size.shortestSide >= 600 || data.orientation == Orientation.landscape;
  }

  /// Widget for displaying all Customers in a list view
  ///
  /// Uses a StreamBuilder to recieve data from the findAllCustomers() query
  /// in the customerDAO class.
  ///
  /// @return A widget displaying customers in a list view
  Widget _buildCustomerList() {
    return StreamBuilder<List<Customer>>(
      stream: widget.customerDAO.findAllCustomers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          // return Center(child: Text('Error: ${snapshot.error}'));
          return Center(child: Text('${AppLocalizations.of(context).translate('Error')}: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text(AppLocalizations.of(context).translate('noCustomers')));
          // return Center(child: Text(AppLocalizations.of(context)!.emptyCustomerlist),);
        } else {
          final customers = snapshot.data!;
          return ListView.builder(
            itemCount: customers.length,
            itemBuilder: (context, index) {
              final customer = customers[index];
              return InkWell(
                splashColor: Colors.white54,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.black,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.transparent,
                  ),
                  height: 48.0,
                  margin: const EdgeInsets.all(5.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 10.0, top: 5.0, bottom: 5.0,
                        ),
                        child: Text('${AppLocalizations.of(context).translate('Customer')} #${customer.id}: '),
                      ),
                      Expanded(
                          child: Center(
                              child: Text('${customer.fName} ${customer.lName}')
                          )
                      ),
                    ],
                  ),
                ),
                onTap: () {
                  setState(() {
                    _viewState = ViewState.update;
                    _selectedCustomer = customer;
                    _populateForm(customer);
                  });
                },
              );
            },
          );
        }
      },
    );
  }

  /// Method for data validation.
  /// Checks if any text fields in the input form is empty.
  bool _validateCustomer() {
    if (_fNameController.text.isEmpty ||
        _lNameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _addressController.text.isEmpty ||
        _birthdayController.text.isEmpty)
    {
      return false;
    }
    return true;
  }

  /// Checks that the customer was added successfully and shows a snackbar
  /// if addition was successful
  Future<bool> _addCustomer() async {
    if (!_validateCustomer()) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context).translate('pleaseFillForm'))
          )
      );
      return false;
    }
    /// Creates a Customer object, if user inputs are value, to be inserted
    /// into the Customer table
    final newCustomer = Customer(
      id: null,
      fName: _fNameController.text,
      lName: _lNameController.text,
      phone: _phoneController.text,
      address: _addressController.text,
      birthday: _birthdayController.text,
    );
    await widget.customerDAO.insertCustomer(newCustomer);
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${AppLocalizations.of(context).translate('Customer')}: [${_fNameController.text}] ${AppLocalizations.of(context).translate('addSuccess')}.')
        )
    );
    return true;
  }

  /// Saves user input from the text controllers to a SavedPreferences project
  void _saveFormData() {
    customerPrefs.setString('fName', _fNameController.value.text);
    customerPrefs.setString('lName', _lNameController.value.text);
    customerPrefs.setString('phone', _phoneController.value.text);
    customerPrefs.setString('address', _addressController.value.text);
    customerPrefs.setString('birthday', _birthdayController.value.text);
  }

  /// Loads previous form data into the current Customer form with values saved
  /// in the EncryptedSharedPreferences object
  void _loadPreviousCustomer() async {
    setState(() {
      customerPrefs.getString('fName').then((String value) {
        _fNameController.text = value;
      });
      customerPrefs.getString('lName').then((String value) {
        _lNameController.text = value;
      });
      customerPrefs.getString('phone').then((String value) {
        _phoneController.text = value;
      });
      customerPrefs.getString('address').then((String value) {
        _addressController.text = value;
      });
      customerPrefs.getString('birthday').then((String value) {
        _birthdayController.text = value;
      });
    });
  }

  /// Retrieves Customer information from a customer object and populates the
  /// current Customer form.
  /// Used for the update function.
  void _populateForm(Customer customer) {
    _fNameController.text = customer.fName;
    _lNameController.text = customer.lName;
    _phoneController.text = customer.phone;
    _addressController.text = customer.address;
    _birthdayController.text = customer.birthday;
  }

  /// Form Widget that allows the user to add a Customer using the customer's
  /// first name, last name, phone number, address, and birthday.
  ///
  /// The widget takes a parameter to determine if the form is to be used for
  /// adding, updating, or deleting a customer. For adding, only the add button
  /// and cancel buttons will be present. For updating or deleting, the update,
  /// delete and cancel buttons will be present.
  ///
  /// @param boolean
  Widget _buildCustomerForm({bool isUpdate = false}) {
    bool isLandscape = false;
    var screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    var screenHeight = MediaQuery
        .of(context)
        .size
        .height;
    var smallText = 16.0;
    var bigText = 46.0;

    if (screenWidth > screenHeight && screenHeight < 500) {
      isLandscape = true;
      smallText = 16;
      bigText = 16;
    }
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: isLandscape? bigText : smallText),
              child: Text(
                AppLocalizations.of(context).translate('customerForm'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: bigText
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _fNameController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('fName'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _lNameController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('lName'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('Phone'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('Address'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _birthdayController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('Birthday'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    bool addSuccess;
                    if (isUpdate) {
                      addSuccess = await _updateCustomer();
                    } else {
                      addSuccess = await _addCustomer();
                    }
                    if (addSuccess) {
                      setState(() {
                        _viewState = ViewState.list;
                      });
                    }
                  },
                  child: Text(isUpdate ? AppLocalizations.of(context).translate('updateCustomer') : AppLocalizations.of(context).translate('addCustomer')),
                ),
                const SizedBox(width: 16,),
                ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _viewState = ViewState.list;
                      });
                    },
                    child: Text(AppLocalizations.of(context).translate('Cancel'))
                ),
              ],
            ),
            if (isUpdate)
              ElevatedButton(
                onPressed: () {
                  _showDeleteConfirmation(context, _selectedCustomer!);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade200),
                child: Text(AppLocalizations.of(context).translate('delCustomer')),
              ),
          ],
        ),
      ),
    );
  }

  /// Takes user inputs from the customer form and performs an update
  Future<bool> _updateCustomer() async {
    if (!_validateCustomer()) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context).translate('pleaseFillForm'))
          )
      );
      return false;
    }

    /// Stores updated customer information into a Customer object to be passed
    /// to the customerDAO update method
    if (_selectedCustomer != null) {
      final updatedCustomer = Customer(
        id: _selectedCustomer!.id,
        fName: _fNameController.text,
        lName: _lNameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        birthday: _birthdayController.text,
      );
      await widget.customerDAO.updateCustomer(updatedCustomer);
      return true;
    }
    return false;
  }

  /// Shows delete confirmation alert when user attempts to delete a Customer.
  void _showDeleteConfirmation(BuildContext context, Customer customer) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('${AppLocalizations.of(context).translate('ReCustomer')}: ${customer.fName}?'),
            actions: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      await _deleteCustomer();
                      setState(() {
                        _viewState = ViewState.list;
                      });
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('${AppLocalizations.of(context).translate('Customer')}: [${customer.fName}] ${AppLocalizations.of(context).translate('successDelete')}')
                          )
                      );
                    },
                    child: Text(AppLocalizations.of(context).translate('Yes')),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(AppLocalizations.of(context).translate('No')),
                  ),
                ],
              ),
            ],
          );
        }
    );
  }

  /// Calls the delete query to delete the current Customer.
  Future<void> _deleteCustomer() async {
    if (_selectedCustomer != null) {
      await widget.customerDAO.deleteCustomer(_selectedCustomer!);
    }
  }

  /// Clears the Customer form data.
  void _clearForm() {
    _fNameController.clear();
    _lNameController.clear();
    _phoneController.clear();
    _addressController.clear();
    _birthdayController.clear();
  }

  /// Main widget that displays the proper widget (list, add, update) based on
  /// the _viewState variable.
  ///
  /// @return Scaffold widget
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // title: Text(widget.title),
        title: Text(AppLocalizations.of(context).translate('customerTitle')),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              _interfaceInstructions(context);
            },
            icon: const Icon(Icons.info),
          )
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _viewState == ViewState.list
          ? Padding(
        padding: const EdgeInsets.all(8.0),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _viewState = ViewState.add;
                    _saveFormData();
                    _clearForm();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Text(AppLocalizations.of(context).translate('reloadData')),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _loadPreviousCustomer();
                              });
                            },
                            child: Text(AppLocalizations.of(context).translate('reload')),
                          ),
                          TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            },
                            child: Text(AppLocalizations.of(context).translate('No')),
                          ),
                        ],
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: Text(AppLocalizations.of(context).translate('addCustomer')),
              ),
              // const SizedBox(width: 16,),
            ],
          ),
        ),
      )
          : null,
    );
  }

  /// Displays an AlertDialogue to the user with instructions on how to use the forms.
  void _interfaceInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).translate('Instructions')),
          content: Text(AppLocalizations.of(context).translate('InstructionsDetails')),
//           content: Text(
//               """Adding Customer:
//   Click on the "Add Customer" button
//   to bring up the form.
//   All customer information must be
//   provided.
//
// Updating a Customer:
//   The customer list is interactable.
//   To update any customer information,
//   simply click on the desired customer
//   on the list.
//
// Deleting a Customer:
//   Click on a customer on the list.
//   In the form view, click the
//   "Delete Customer" button and confirm
//   deletion."""
//           ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(AppLocalizations.of(context).translate('Close')),
            ),
          ],
        );
      },
    );
  }
}
