import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:Flutter_project_by_Hongli/dao/car_dao.dart';
import 'package:Flutter_project_by_Hongli/l10n/localization_class.dart';
import 'entity/car.dart';


enum ViewState { list, add, update }


class Cars extends StatefulWidget {
  final String title;
  final CarDAO carDAO;

  const Cars({
    super.key,
    required this.title,
    required this.carDAO,
  });

  @override
  State<Cars> createState() => _CarsState();
}

///
class _CarsState extends State<Cars> {
  ViewState _viewState = ViewState.list;
  Car? _selectedCar;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _passengersController;
  late TextEditingController _tankSizeController;
  EncryptedSharedPreferences carPrefs = EncryptedSharedPreferences();

  @override
  void initState() {
    super.initState();
    _brandController = TextEditingController();
    _modelController = TextEditingController();
    _passengersController = TextEditingController();
    _tankSizeController = TextEditingController();
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _passengersController.dispose();
    _tankSizeController.dispose();
    super.dispose();
  }

  /// This is for determining which widget to display to the user.
  /// THe three views are: List view, Add form, and update form.
  Widget _buildBody() {
    if (_isTablet(context) && (_viewState == ViewState.add || _viewState == ViewState.update)) {
      return Row(
        children: <Widget>[
          Expanded(
            flex: 1,
            child: _buildCarList(),
          ),
          Expanded(
              flex: 2,
              child: Builder(
                  builder: (context) {
                    switch (_viewState) {
                      case ViewState.add:
                        return _buildcarForm();
                      case ViewState.update:
                        return _buildcarForm(isUpdate: true);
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
        return _buildCarList();
      case ViewState.add:
        return _buildcarForm();
      case ViewState.update:
        return _buildcarForm(isUpdate: true);
      default:
        return Container();
    }
  }

  ///
  bool _isTablet(BuildContext context) {
    final data = MediaQuery.of(context);
    return data.size.shortestSide >= 600 || data.orientation == Orientation.landscape;
  }

  ///
  Widget _buildCarList() {
    return StreamBuilder<List<Car>>(
      stream: widget.carDAO.findAllCars(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          // return Center(child: Text('Error: ${snapshot.error}'));
          return Center(child: Text('${AppLocalizations.of(context).translate('Error')}: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text(AppLocalizations.of(context).translate('nocars')));
          // return Center(child: Text(AppLocalizations.of(context)!.emptycarlist),);
        } else {
          final cars = snapshot.data!;
          return ListView.builder(
            itemCount: cars.length,
            itemBuilder: (context, index) {
              final car = cars[index];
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
                        child: Text('${AppLocalizations.of(context).translate('car')} #${car.id}: '),
                      ),
                      Expanded(
                          child: Center(
                              child: Text('${car.brand} ${car.model}')
                          )
                      ),
                    ],
                  ),
                ),
                onTap: () {
                  setState(() {
                    _viewState = ViewState.update;
                    _selectedCar = car;
                    _populateForm(car);
                  });
                },
              );
            },
          );
        }
      },
    );
  }

  ///
  bool _validatecar() {
    if (_brandController.text.isEmpty ||
        _modelController.text.isEmpty ||
        _passengersController.text.isEmpty ||
        _tankSizeController.text.isEmpty)
    {
      return false;
    }
    return true;
  }

  ///
  Future<bool> _addcar() async {
    if (!_validatecar()) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context).translate('pleaseFillForm'))
          )
      );
      return false;
    }

    final newCar = Car(
      id: null,
      brand: _brandController.text,
      model: _modelController.text,
      passengers: _passengersController.text,
      tankSize: _tankSizeController.text,
    );
    await widget.carDAO.insertCar(newCar);
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${AppLocalizations.of(context).translate('car')}: [${_brandController.text}] ${AppLocalizations.of(context).translate('addSuccess')}.')
        )
    );
    return true;
  }

  ///
  void _saveFormData() {
    carPrefs.setString('brand', _brandController.value.text);
    carPrefs.setString('model', _modelController.value.text);
    carPrefs.setString('passengers', _passengersController.value.text);
    carPrefs.setString('tankSize', _tankSizeController.value.text);
  }

  ///
  void _loadPreviouscar() async {
    setState(() {
      carPrefs.getString('brand').then((String value) {
        _brandController.text = value;
      });
      carPrefs.getString('model').then((String value) {
        _modelController.text = value;
      });

      carPrefs.getString('passengers').then((String value) {
        _passengersController.text = value;
      });
      carPrefs.getString('tankSize').then((String value) {
        _tankSizeController.text = value;
      });
    });
  }

  ///
  void _populateForm(Car car) {
    _brandController.text = car.brand;
    _modelController.text = car.model;
    _passengersController.text = car.passengers;
    _tankSizeController.text = car.tankSize;
  }

  ///
  Widget _buildcarForm({bool isUpdate = false}) {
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
                AppLocalizations.of(context).translate('carForm'),
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: bigText
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _brandController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('brand'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _modelController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('model'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            // Padding(
            //   padding: const EdgeInsets.all(8.0),
            //   child: TextField(
            //     controller: _phoneController,
            //     decoration: InputDecoration(
            //       labelText: AppLocalizations.of(context).translate('Phone'),
            //       border: const OutlineInputBorder(),
            //     ),
            //   ),
            // ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _passengersController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('passengers'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _tankSizeController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('tankSize(litres)'),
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
                      addSuccess = await _updatecar();
                    } else {
                      addSuccess = await _addcar();
                    }
                    if (addSuccess) {
                      setState(() {
                        _viewState = ViewState.list;
                      });
                    }
                  },
                  child: Text(isUpdate ? AppLocalizations.of(context).translate('updatecar') : AppLocalizations.of(context).translate('addcar')),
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
                  _showDeleteConfirmation(context, _selectedCar!);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade200),
                child: Text(AppLocalizations.of(context).translate('Delete')),
              ),
          ],
        ),
      ),
    );
  }

  ///
  Future<bool> _updatecar() async {
    if (!_validatecar()) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context).translate('pleaseFillForm'))
          )
      );
      return false;
    }

    if (_selectedCar != null) {
      final updateCar = Car(
        id: _selectedCar!.id,
        brand: _brandController.text,
        model: _modelController.text,
        passengers: _passengersController.text,
        tankSize: _tankSizeController.text,
      );
      await widget.carDAO.updateCar(updateCar);
      return true;
    }
    return false;
  }

  ///
  void _showDeleteConfirmation(BuildContext context, Car car) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('${AppLocalizations.of(context).translate('Recar')}: ${car.brand}?'),
            actions: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      await _deletecar();
                      setState(() {
                        _viewState = ViewState.list;
                      });
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('${AppLocalizations.of(context).translate('car')}: [${car.brand}] ${AppLocalizations.of(context).translate('successDelete')}')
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

  ///
  Future<void> _deletecar() async {
    if (_selectedCar != null) {
      await widget.carDAO.deleteCar(_selectedCar!);
    }
  }

  ///
  void _clearForm() {
    _brandController.clear();
    _modelController.clear();
    _passengersController.clear();
    _tankSizeController.clear();
  }

  ///
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // title: Text(widget.title),
        title: Text(AppLocalizations.of(context).translate('carTitle')),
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
                                _loadPreviouscar();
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
                child: Text(AppLocalizations.of(context).translate('addcar')),
              ),
              // const SizedBox(width: 16,),
            ],
          ),
        ),
      )
          : null,
    );
  }

  ///
  void _interfaceInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).translate('Instructions')),
          content: Text(AppLocalizations.of(context).translate('InstructionsDetails')),
//           content: Text(
//               """Adding car:
//   Click on the "Add car" button
//   to bring up the form.
//   All car information must be
//   provided.
//
// Updating a car:
//   The car list is interactable.
//   To update any car information,
//   simply click on the desired car
//   on the list.
//
// Deleting a car:
//   Click on a car on the list.
//   In the form view, click the
//   "Delete car" button and confirm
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