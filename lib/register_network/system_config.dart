import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme.dart';
import 'stepProgress.dart';
import '../device_info.dart';
import '../communication.dart';
import '../defines.dart';
import 'parameters_page.dart';

class SystemConfig extends StatefulWidget {
  final Function _onNext, _onBack;
  final List<DeviceInfo> _devices;
  final String _nuid;
  SystemConfig({Function next, Function back, List<DeviceInfo> devices, String nuid})
      : _onNext = next,
        _onBack = back,
        _devices = devices,
        _nuid = nuid;
  @override
  _SystemConfigState createState() => _SystemConfigState();
}

class _SystemConfigState extends State<SystemConfig> {
  Communication _com;
  AutovalidateMode _validationMode = AutovalidateMode.disabled;
  final _adminUsernameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int _unMaped;
  List<DeviceInfo> _units = [];
  List<DeviceInfo> _sensors = [];
  List<int> _selectedSensor;
  Map<int, int> _sysCfg = {};
  bool _isSending = false, _isTablet = false, _cityNotSelected = false, _paramConfirmError = false, _returnFromParam = false;
  Map _stateCities = {};
  int _stateId, _cityId;
  List _cityList = [];
  @override
  void initState() {
    _com = Communication(nuid: widget._nuid);
    for (int i = 0; i < widget._devices.length; i++) {
      if (widget._devices[i].type == DeviceType.sensor) {
        _sensors.add(widget._devices[i]);
      } else {
        _units.add(widget._devices[i]);
      }
    }
    _selectedSensor = List.generate(_units.length, (index) => null);
    _com.checkLocalConnection(true).then((value) => setState(() {}));
    _com.getCities().then((value) => setState(() {
          _stateCities = value;
        }));
    super.initState();
  }

  @override
  void dispose() {
    _com.dispose();
    _com = null;
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SystemConfig oldWidget) {
    // _com.checkLocalConnection(true);
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    _isTablet = Defines.checkisTablet(context);
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: _isTablet ? _screenWidth * 0.35 : _screenWidth * 0.05,
          vertical: _screenHeight * 0.03,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              'System Configuration',
              style: TextStyle(fontSize: _screenHeight * 0.035),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.01,
            ),
            Container(
              width: _screenWidth * 0.9,
              height: _screenHeight * 0.07,
              child: LayoutBuilder(
                builder: (ctx, consts) {
                  return StepProgress(
                    constraints: consts,
                    step: 4,
                  );
                },
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.05,
            ),
            Container(
              width: _screenWidth * 0.85,
              height: _screenHeight * 0.4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: AppTheme.mainColor,
                  width: 1,
                ),
                color: Colors.white,
              ),
              child: Column(
                children: [
                  systemConfHeader(_screenHeight),
                  Expanded(child: systemConfList(_screenHeight)),
                ],
              ),
            ),
            TextButton(
              onPressed: (_com.connection == Connection.local)
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ParametersPage(
                            units: _units,
                            sensors: _sensors,
                            communication: _com,
                            nuid: widget._nuid,
                          ),
                        ),
                      ).then((value) => _returnFromParam = true);
                    }
                  : null,
              child: Text(
                'Change system parameter',
                style: TextStyle(
                  color: (_paramConfirmError)
                      ? Colors.red
                      : (_com.connection != Connection.local)
                          ? Colors.grey
                          : AppTheme.mainColor,
                  fontSize: _screenHeight * 0.025,
                ),
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.01,
            ),
            Container(
              width: _screenWidth * 0.85,
              height: _screenHeight * 0.065,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.only(left: _screenHeight * 0.03, right: _screenHeight * 0.01),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: _cityNotSelected ? Colors.red : AppTheme.mainColor,
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.horizontal(left: Radius.circular(20.0)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          style: TextStyle(color: Colors.black),
                          iconEnabledColor: Colors.black,
                          value: _stateId,
                          hint: Text('State'),
                          items: List.generate(
                            _stateCities.keys.length,
                            (index) {
                              return DropdownMenuItem(
                                value: index,
                                child: Text(_stateCities.keys.elementAt(index), overflow: TextOverflow.ellipsis),
                              );
                            },
                          ),
                          onChanged: (value) {
                            setState(() {
                              _stateId = value;
                              _cityList = _stateCities[_stateCities.keys.elementAt(_stateId)];
                              _cityId = 0;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.only(left: _screenHeight * 0.03, right: _screenHeight * 0.01),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: _cityNotSelected ? Colors.red : AppTheme.mainColor,
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.horizontal(right: Radius.circular(20.0)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          style: TextStyle(color: Colors.black),
                          iconEnabledColor: Colors.black,
                          value: _cityId,
                          hint: Text('City'),
                          items: List.generate(
                            _cityList.length,
                            (index) {
                              return DropdownMenuItem(
                                value: index,
                                child: Text(_cityList[index]['En'], overflow: TextOverflow.ellipsis),
                              );
                            },
                          ),
                          onChanged: (value) {
                            setState(() {
                              _cityId = value;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.02,
            ),
            Container(
              width: _screenWidth * 0.85,
              child: Form(
                autovalidateMode: _validationMode,
                key: _formKey,
                child: TextFormField(
                  keyboardType: TextInputType.phone,
                  validator: (value) => value.isEmpty ? 'Phone number can\'t be empty' : null,
                  controller: _adminUsernameController,
                  cursorColor: Colors.grey,
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide: BorderSide(
                        color: AppTheme.mainColor,
                        width: 1.0,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      gapPadding: 3,
                    ),
                    errorStyle: TextStyle(fontSize: (_screenHeight / _screenWidth > 1.8) ? 10 : 0),
                    labelText: 'Admin phone number',
                    contentPadding: EdgeInsets.only(
                      left: 25,
                    ),
                  ),
                ),
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.02,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    _com.resetFactory(false).then((value) {
                      if (value != null) widget._onBack();
                    });
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: _screenHeight * 0.02,
                      color: AppTheme.mainColor,
                    ),
                  ),
                ),
                VerticalDivider(color: AppTheme.mainBackgroud),
                InkWell(
                  splashColor: Colors.white.withOpacity(0.3),
                  child: Ink(
                    height: _screenHeight * 0.05,
                    width: _isTablet ? _screenWidth * 0.15 : _screenWidth * 0.25,
                    decoration: BoxDecoration(
                      color: AppTheme.mainColor,
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: (_isSending)
                          ? Container(
                              height: _screenHeight * 0.03,
                              width: _screenHeight * 0.03,
                              child: CircularProgressIndicator(
                                strokeWidth: 3.0,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Finish',
                              style: TextStyle(
                                fontSize: _screenHeight * 0.025,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  onTap: () {
                    bool _isAllMaped = true;
                    for (int i = 0; i < _units.length; i++) {
                      if (_selectedSensor[i] == null) {
                        _isAllMaped = false;
                        setState(() {
                          _unMaped = i;
                        });
                        break;
                      } else {
                        _sysCfg[_units[i].uadd] = _sensors[_selectedSensor[i]].uadd;
                      }
                    }
                    _paramConfirmError = false;
                    if (!_returnFromParam) {
                      setState(() {
                        _paramConfirmError = true;
                      });
                    }
                    _cityNotSelected = false;
                    if (_cityId == null)
                      setState(() {
                        _cityNotSelected = true;
                      });
                    if (_isAllMaped && _cityId != null && !_paramConfirmError) {
                      setState(() {
                        _validationMode = AutovalidateMode.onUserInteraction;
                      });
                      if (_formKey.currentState.validate()) {
                        setState(() {
                          _isSending = true;
                        });
                        _com.sensorMapping(_sysCfg).then((value) {
                          widget
                              ._onNext(
                            _sysCfg,
                            _adminUsernameController.text,
                            _cityList[_cityId]['Fa'],
                            _cityList[_cityId]['En'],
                          )
                              .then((val) {
                            if (val == false)
                              setState(() {
                                _isSending = false;
                              });
                          });
                        }).onError((error, stackTrace) {
                          print(error);
                          setState(() {
                            _isSending = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.red[700],
                              content: Text(
                                'Faild to send data to HUB.',
                                style: TextStyle(fontSize: MediaQuery.of(context).size.height * 0.02),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        });
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget systemConfHeader(double height) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/unit_icon.svg',
                height: height * 0.04,
              ),
              VerticalDivider(
                color: Colors.white,
                width: 10,
              ),
              Text(
                'Unit',
                style: TextStyle(fontSize: height * 0.022),
              ),
            ],
          ),
          VerticalDivider(
            color: Colors.white,
            width: 20,
          ),
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/sensor_icon.svg',
                height: height * 0.04,
              ),
              VerticalDivider(
                color: Colors.white,
                width: 10,
              ),
              Text(
                'Sensor',
                style: TextStyle(fontSize: height * 0.022),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget systemConfList(double height) {
    return ListView(
      padding: EdgeInsets.zero,
      children: List.generate(_units.length, (index) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: height * 0.02,
            vertical: height * 0.015,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(width: 1.0, color: Colors.grey[300]),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_units[index].name}',
                style: TextStyle(color: Colors.black, fontSize: height * 0.022),
              ),
              Container(
                height: height * 0.05,
                padding: EdgeInsets.symmetric(horizontal: height * 0.01),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: (_unMaped == index) ? Colors.red : Colors.black,
                    width: 1.0,
                  ),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    style: TextStyle(color: Colors.black),
                    iconEnabledColor: Colors.black,
                    value: _selectedSensor[index],
                    hint: Text('Select sensor'),
                    items: List.generate(
                      _sensors.length,
                      (index) {
                        return DropdownMenuItem(
                          value: index,
                          child: Text(_sensors[index].name),
                        );
                      },
                    ),
                    onChanged: (value) {
                      setState(() {
                        _selectedSensor[index] = value;
                        _unMaped = null;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
