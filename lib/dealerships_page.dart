import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:Flutter_project_by_Hongli/entity/dealership.dart';
import 'dao/dealership_dao.dart';
import 'package:Flutter_project_by_Hongli/l10n/localization_class.dart';
import 'package:Flutter_project_by_Hongli/l10n/localization_notifier.dart';
import 'package:provider/provider.dart';

enum ViewState { list, add, update }

/**
 * Represents the Dealership page of the app. <br>
 * Displays Dealership information and allows the user to edit their details.
 */
class Dealerships extends StatefulWidget {
  final String title;

  /**
   * The DAO object for interacting with Dealership entities.
   */
  final DealershipDAO dealershipDAO;

/**
 * Constructs a new Dealership page widget.
 */
  const Dealerships({
    super.key,
    required this.title,
    required this.dealershipDAO,
  });

  @override
  State<Dealerships> createState() => _DealershipsState();
}

/**
 * Represents the DealershipState page of the app. <br>
 * Displays Dealership information and allows the user to edit their details.
 */
class _DealershipsState extends State<Dealerships> {
  ViewState _viewState = ViewState.list;
  Dealership? _selectedDealership;
  late TextEditingController _streetNameController;
  late TextEditingController _streetAddressController;
  late TextEditingController _cityController;
  late TextEditingController _postalCodeController;

  /**
   * Encrypted shared preferences for saving and loading dealership data.
   */
  EncryptedSharedPreferences dealershipPrefs = EncryptedSharedPreferences();


  @override
  void initState() {
    super.initState();
    _streetNameController = TextEditingController();
    _streetAddressController = TextEditingController();
    _cityController = TextEditingController();
    _postalCodeController = TextEditingController();
  }

  @override
  void dispose() {
    _streetNameController.dispose();
    _streetAddressController.dispose();
    _cityController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  /**
   *   This is for determining which widget to display to the user. <br>
   *   The three views are: List view, Add form, and update form. <br>
   *    @return the widget to display as the body. <br>
   */
  Widget _buildBody() {
    if (_isTablet(context) && (_viewState == ViewState.add || _viewState == ViewState.update)) {
      return Row(
        children: <Widget>[
          Expanded(
            flex: 1,
            child: _buildDealershipList(),
          ),
          Expanded(
              flex: 2,
              child: Builder(
                  builder: (context) {
                    switch (_viewState) {
                      case ViewState.add:
                        return _buildDealershipForm();
                      case ViewState.update:
                        return _buildDealershipForm(isUpdate: true);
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
        return _buildDealershipList();
      case ViewState.add:
        return _buildDealershipForm();
      case ViewState.update:
        return _buildDealershipForm(isUpdate: true);
      default:
        return Container();
    }
  }

  /**
   * Determines if the current device is a tablet based on screen size. <br>
   *
   * @param context the build context <br>
   * @return true if the device is a tablet, false otherwise <br>
   */
  bool _isTablet(BuildContext context) {
    final data = MediaQuery.of(context);
    return data.size.shortestSide >= 600;
  }

  /**
   * Builds the widget for displaying the list of Dealerships.
   *
   * @return the list widget
   */
  Widget _buildDealershipList() {
    return StreamBuilder<List<Dealership>>(
      stream: widget.dealershipDAO.findAllDealerships(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          // return Center(child: Text('Error: ${snapshot.error}'));
          return Center(child: Text('${AppLocalizations.of(context).translate('Error')}: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text(AppLocalizations.of(context).translate('noDealerships')));
          // return Center(child: Text(AppLocalizations.of(context)!.emptyDealershiplist),);
        } else {
          final dealerships = snapshot.data!;
          return ListView.builder(
            itemCount: dealerships.length,
            itemBuilder: (context, index) {
              final dealership = dealerships[index];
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
                        child: Text('${AppLocalizations.of(context).translate('Dealership')} #${dealership.id}: '),
                      ),
                      Expanded(
                          child: Center(
                              child: Text('${dealership.streetName} ${dealership.postalCode}')
                          )
                      ),
                    ],
                  ),
                ),
                onTap: () {
                  setState(() {
                    _viewState = ViewState.update;
                    _selectedDealership = dealership;
                    _populateForm(dealership);
                  });
                },
              );
            },
          );
        }
      },
    );
  }

  /**
   * Validates the dealership form inputs. <br>
   *
   * @return true if all fields are valid, false otherwise
   */
  bool _validateDealership() {
    if (_streetNameController.text.isEmpty ||
        _streetAddressController.text.isEmpty ||
        _cityController.text.isEmpty ||
        _postalCodeController.text.isEmpty)
    {
      return false;
    }
    return true;
  }

  /**
   * Adds a new Dealership to the database. <br>
   *
   * @return true if the dealership was successfully added, false otherwise
   */
  Future<bool> _addDealership() async {
    if (!_validateDealership()) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context).translate('pleaseFillForm'))
          )
      );
      return false;
    }

    final newDealership = Dealership(
      id: null,
      streetName: _streetNameController.text,
      streetAddress: _streetAddressController.text,
      city: _cityController.text,
      postalCode: _postalCodeController.text,
    );
    await widget.dealershipDAO.insertDealership(newDealership);
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${AppLocalizations.of(context).translate('Dealership')}: [${_streetNameController.text}] ${AppLocalizations.of(context).translate('addSuccess')}.')
        )
    );
    return true;
  }

  /**
   * Saves the current form data to encrypted shared preferences.
   */
  void _saveFormData() {
    dealershipPrefs.setString('streetName', _streetNameController.value.text);
    dealershipPrefs.setString('streetAddress', _streetAddressController.value.text);
    dealershipPrefs.setString('city', _cityController.value.text);
    dealershipPrefs.setString('postalCode', _postalCodeController.value.text);
  }

  /**
   * Loads the previously saved dealership data into the form.
   */
  void _loadPreviousDealership() async {
    setState(() {
      dealershipPrefs.getString('streetName').then((String value) {
        _streetNameController.text = value;
      });
      dealershipPrefs.getString('streetAddress').then((String value) {
        _streetAddressController.text = value;
      });
      dealershipPrefs.getString('city').then((String value) {
        _cityController.text = value;
      });
      dealershipPrefs.getString('postalCode').then((String value) {
        _postalCodeController.text = value;
      });
    });
  }

  /**
   * Populates the form fields with the provided dealership's data. <br>
   *
   * @param dealership the dealership whose data will populate the form
   */
  void _populateForm(Dealership dealership) {
    _streetNameController.text = dealership.streetName;
    _streetAddressController.text = dealership.streetAddress;
    _cityController.text = dealership.city;
    _postalCodeController.text = dealership.postalCode;
  }


  /**
   * Builds the dealership form widget for adding or updating a dealership. <br>
   *
   * @param isUpdate true if the form is for updating, false otherwise. <br>
   * @return the form widget.
   */
  Widget _buildDealershipForm({bool isUpdate = false}) {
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
                AppLocalizations.of(context).translate('dealershipForm'),
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: bigText
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _streetNameController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('streetName'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _streetAddressController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('streetAddress'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _cityController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('city'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _postalCodeController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('postalCode'),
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
                      addSuccess = await _updateDealership();
                    } else {
                      addSuccess = await _addDealership();
                    }
                    if (addSuccess) {
                      setState(() {
                        _viewState = ViewState.list;
                      });
                    }
                  },
                  child: Text(isUpdate ? AppLocalizations.of(context).translate('updateDealership') : AppLocalizations.of(context).translate('addDealership')),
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
                  _showDeleteConfirmation(context, _selectedDealership!);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade200),
                child: Text(AppLocalizations.of(context).translate('delDealership')),
              ),
          ],
        ),
      ),
    );
  }


  /**
   * Updates the selected dealership in the database with the data from the form. <br>
   *
   * @return a Future ---that resolves to true if the update was successful, false otherwise
   */
  Future<bool> _updateDealership() async {
    if (!_validateDealership()) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context).translate('pleaseFillForm'))
          )
      );
      return false;
    }

    if (_selectedDealership != null) {
      final updatedDealership = Dealership(
        id: _selectedDealership!.id,
        streetName: _streetNameController.text,
        streetAddress: _streetAddressController.text,
        city: _cityController.text,
        postalCode: _postalCodeController.text,
      );
      await widget.dealershipDAO.updateDealership(updatedDealership);
      return true;
    }
    return false;
  }

  /**
   * Displays a confirmation dialog for deleting a dealership. <br>
   *
   * @param context ---the build context <br>
   * @param dealership ---the dealership to be deleted
   */
  void _showDeleteConfirmation(BuildContext context, Dealership dealership) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('${AppLocalizations.of(context).translate('ReDealership')}: ${dealership.streetName}?'),
            actions: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      await _deleteDealership();
                      setState(() {
                        _viewState = ViewState.list;
                      });
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('${AppLocalizations.of(context).translate('Dealership')}: [${dealership.streetName}] ${AppLocalizations.of(context).translate('successDelete')}')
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


  /**
   * Deletes the selected dealership from the database.
   */
  Future<void> _deleteDealership() async {
    if (_selectedDealership != null) {
      await widget.dealershipDAO.deleteDealership(_selectedDealership!);
    }
  }

  /**
   * Clears the dealership form inputs.
   */
  void _clearForm() {
    _streetNameController.clear();
    _streetAddressController.clear();
    _cityController.clear();
    _postalCodeController.clear();
  }

  /**
   * Builds the main widget for the Dealership page. <br>
   *
   * @param context the build context. <br>
   * @return ---the widget representing the Dealership page.
   */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // title: Text(widget.title),
        title: Text(AppLocalizations.of(context).translate('dealershipTitle')),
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
                                _loadPreviousDealership();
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
                child: Text(AppLocalizations.of(context).translate('addDealership')),
              ),
              // const SizedBox(width: 16,),
            ],
          ),
        ),
      )
          : null,
    );
  }

  /**
   * Displays instructions for using the Dealership page. <br>
   *
   * @param context ---the build context
   */
  void _interfaceInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).translate('Instructions')),
          content: Text(AppLocalizations.of(context).translate('InstructionsDetails')),
//           content: Text(
//               """Adding Dealership:
//   Click on the "Add Dealership" button
//   to bring up the form.
//   All Dealership information must be
//   provided.
//
// Updating a Dealership:
//   The Dealership list is interactable.
//   To update any Dealership information,
//   simply click on the desired Dealership
//   on the list.
//
// Deleting a Dealership:
//   Click on a Dealership on the list.
//   In the form view, click the
//   "Delete Dealership" button and confirm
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
