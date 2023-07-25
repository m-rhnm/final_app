import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../device_info.dart';
import '../theme.dart';
import 'stepProgress.dart';
import '../defines.dart';

class AddDeviceScreen extends StatefulWidget {
  final Function _onNext, _onBack;
  final String _nuid;
  AddDeviceScreen({Function next, Function back, String nuid})
      : _onNext = next,
        _onBack = back,
        _nuid = nuid;
  @override
  _AddDeviceScreenState createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen> {
  List<DeviceInfo> _devices = [];

  bool _waitForNewDevice = false;
  Communication _com;
  bool _isSending = false, _isTablet = false;

  @override
  void initState() {
    _com = Communication(nuid: widget._nuid);
    _com.checkLocalConnection(true);
    super.initState();
  }

  @override
  void dispose() {
    _com.dispose();
    _com = null;
    super.dispose();
  }

  // @override
  // void didUpdateWidget(covariant AddDeviceScreen oldWidget) {
  //   setState(() {
  //     _waitForNewDevice = false;
  //   });
  //   super.didUpdateWidget(oldWidget);
  // }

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
              'Add new device',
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
                    step: 3,
                  );
                },
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.05,
            ),
            Container(
              width: _screenWidth * 0.7,
              child: Text(
                'Press add device and then hold device button to enter bind mode.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: _screenHeight * 0.025,
                ),
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.02,
            ),
            InkWell(
              splashColor: Colors.white30,
              onTap: () {
                if (_devices.length > 0) {
                  // newDeviceFound(DeviceInfo(type: DeviceType.sensor, uadd: 2));
                  if (!_waitForNewDevice && (_com.getConnectionType() == Connection.local)) {
                    setState(() {
                      _waitForNewDevice = true;
                    });
                    _com.addDevice().then((value) {
                      if (value != null) {
                        DeviceInfo _newDevice = DeviceInfo(
                          type: (value['type'] == 'unit') ? DeviceType.unit : DeviceType.sensor,
                          uadd: int.parse(value['UAdd']),
                        );
                        newDeviceFound(_newDevice);
                      } else {
                        setState(() {
                          _waitForNewDevice = false;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.red[700],
                            content: Text(
                              'No device found!',
                              style: TextStyle(fontSize: _screenHeight * 0.02),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                    });
                  } else if (!_waitForNewDevice && (_com.getConnectionType() != Connection.local)) {
                    _com.checkLocalConnection(true);
                  }
                } else if (_devices.length == 0) {
                  newDeviceFound(DeviceInfo(name: 'Unit1', uadd: 1, type: DeviceType.unit));
                }
              },
              child: Ink(
                height: _screenHeight * 0.05,
                width: _screenWidth * 0.4,
                decoration: BoxDecoration(
                  color: AppTheme.mainColor,
                  borderRadius: BorderRadius.circular(50.0),
                ),
                child: Align(
                  alignment: Alignment.center,
                  child: (_waitForNewDevice)
                      ? Container(
                          height: _screenHeight * 0.03,
                          width: _screenHeight * 0.03,
                          child: CircularProgressIndicator(
                            strokeWidth: 3.0,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          'Add Device',
                          style: TextStyle(
                            fontSize: _screenHeight * 0.025,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.05,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(left: _screenWidth * 0.15),
                child: Text(
                  'Device List',
                  style: TextStyle(
                    fontSize: _screenHeight * 0.02,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Container(
              width: _screenWidth * 0.7,
              height: _screenHeight * 0.35,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: AppTheme.mainColor,
                  width: 1,
                ),
                color: Colors.white,
              ),
              child: ListView(
                padding: EdgeInsets.zero,
                children: List.generate(
                  _devices.length,
                  (index) {
                    return Container(
                      padding: EdgeInsets.all(_screenHeight * 0.015),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(width: 1.0, color: Colors.grey[300]),
                        ),
                      ),
                      child: Row(
                        children: [
                          (_devices[index].type == DeviceType.unit)
                              ? SvgPicture.asset('assets/images/unit_icon.svg')
                              : SvgPicture.asset('assets/images/sensor_icon.svg'),
                          // Text('${ssidList[index].level} '),
                          Text(
                            '   ${_devices[index].name}',
                          ),
                          Expanded(
                            child: VerticalDivider(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.045,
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
                      child: _isSending
                          ? Container(
                              height: _screenHeight * 0.03,
                              width: _screenHeight * 0.03,
                              child: CircularProgressIndicator(
                                strokeWidth: 3.0,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Next',
                              style: TextStyle(
                                fontSize: _screenHeight * 0.025,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  onTap: () {
                    if (_devices.length > 1) {
                      allAdded();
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

  void removeDevice(int index) {
    showModalBottomSheet(
      backgroundColor: AppTheme.mainBackgroud,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      context: context,
      builder: (BuildContext context) {
        double _modalHeight = MediaQuery.of(context).size.height;
        double _modalWidth = MediaQuery.of(context).size.width;
        return Container(
          padding: EdgeInsets.only(top: _modalHeight * 0.03),
          alignment: Alignment.center,
          height: _modalHeight * 0.2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: _modalHeight * 0.025,
                    color: Colors.black,
                  ),
                  children: <TextSpan>[
                    TextSpan(text: 'Are you sure you want to delete\n'),
                    TextSpan(
                      text: _devices[index].name,
                      style: TextStyle(color: AppTheme.mainColor),
                    ),
                    TextSpan(text: '?'),
                  ],
                ),
              ),
              Divider(
                color: AppTheme.mainBackgroud,
                height: _modalHeight * 0.03,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    splashColor: Colors.white.withOpacity(0.3),
                    child: Ink(
                      height: _modalHeight * 0.05,
                      width: _modalWidth * 0.35,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.mainColor, width: 1.5),
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'No',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: AppTheme.mainColor,
                          ),
                        ),
                      ),
                    ),
                    onTap: () => Navigator.pop(context),
                  ),
                  InkWell(
                    splashColor: Colors.white.withOpacity(0.3),
                    child: Ink(
                      height: _modalHeight * 0.05,
                      width: _modalWidth * 0.35,
                      decoration: BoxDecoration(
                        color: AppTheme.mainColor,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Yes',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _devices.removeAt(index);
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void newDeviceFound(DeviceInfo device) {
    TextEditingController _nameController =
        TextEditingController(text: (device.type == DeviceType.sensor) ? 'Sensor${device.uadd}' : 'Unit${device.uadd}');
    TextEditingController _uaddController = TextEditingController(text: device.uadd.toString());

    var _formKey = GlobalKey<FormState>();
    AutovalidateMode _validationMode = AutovalidateMode.disabled;
    showModalBottomSheet(
      backgroundColor: AppTheme.mainBackgroud,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.0),
          topRight: Radius.circular(30.0),
        ),
      ),
      isDismissible: false,
      isScrollControlled: true,
      enableDrag: false,
      context: context,
      builder: (BuildContext context) {
        double _modalHeight = MediaQuery.of(context).size.height;
        double _modalWidth = MediaQuery.of(context).size.width;
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(FocusNode());
            },
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: _modalWidth * 0.15,
                vertical: _modalHeight * 0.05,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                mainAxisSize: MainAxisSize.min,
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: _modalHeight * 0.035, color: Colors.black, fontWeight: FontWeight.w300),
                      children: <TextSpan>[
                        TextSpan(text: 'New '),
                        TextSpan(
                          text: (device.type == DeviceType.sensor) ? 'Sensor' : 'Unit',
                          style: TextStyle(color: AppTheme.mainColor),
                        ),
                        TextSpan(text: ' found'),
                      ],
                    ),
                  ),
                  Divider(
                    color: AppTheme.mainBackgroud,
                    height: _modalHeight * 0.045,
                  ),
                  SvgPicture.asset(
                    (device.type == DeviceType.sensor) ? 'assets/images/sensor_icon.svg' : 'assets/images/unit_icon.svg',
                    height: _modalHeight * 0.12,
                    // color: AppTheme.mainColor,
                    colorFilter: ColorFilter.mode(AppTheme.mainColor, BlendMode.srcIn),
                  ),
                  Divider(
                    color: AppTheme.mainBackgroud,
                    height: _modalHeight * 0.06,
                  ),
                  Form(
                    key: _formKey,
                    autovalidateMode: _validationMode,
                    child: TextFormField(
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => value.isEmpty ? 'Device name can\'t be empty' : null,
                      controller: _nameController,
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
                        labelText: 'Device name',
                        contentPadding: EdgeInsets.only(
                          left: 25,
                        ),
                      ),
                    ),
                  ),
                  Divider(
                    color: AppTheme.mainBackgroud,
                    height: _modalHeight * 0.045,
                  ),
                  TextField(
                    enabled: false,
                    keyboardType: TextInputType.emailAddress,
                    controller: _uaddController,
                    cursorColor: Colors.grey,
                    style: TextStyle(color: Colors.grey),
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                        borderSide: BorderSide(
                          color: AppTheme.mainColor,
                          width: 1.0,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(50.0),
                        gapPadding: 3,
                      ),
                      labelText: 'UADD',
                      contentPadding: EdgeInsets.only(
                        left: 25,
                      ),
                    ),
                  ),
                  Divider(
                    color: AppTheme.mainBackgroud,
                    height: _modalHeight * 0.045,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        splashColor: Colors.white.withOpacity(0.3),
                        child: Ink(
                          height: _modalHeight * 0.05,
                          width: _modalWidth * 0.25,
                          decoration: BoxDecoration(
                            color: AppTheme.mainColor,
                            borderRadius: BorderRadius.circular(50.0),
                          ),
                          child: Align(
                            alignment: Alignment.center,
                            child: Text(
                              'Save',
                              style: TextStyle(
                                fontSize: _modalHeight * 0.025,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            _validationMode = AutovalidateMode.onUserInteraction;
                          });
                          if (_formKey.currentState.validate()) {
                            bool _isSame = false;
                            List.generate(_devices.length, (index) {
                              if (_nameController.text == _devices[index].name) _isSame = true;
                            });
                            if (!_isSame) {
                              device.name = _nameController.text;
                              setState(() {
                                _devices.add(device);
                                _waitForNewDevice = false;
                              });
                              Navigator.pop(context);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red[700],
                                  content: Text(
                                    'Device name is repetitive!',
                                    style: TextStyle(fontSize: _modalHeight * 0.02),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void allAdded() {
    showModalBottomSheet(
      backgroundColor: AppTheme.mainBackgroud,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      context: context,
      builder: (BuildContext context) {
        double _modalHeight = MediaQuery.of(context).size.height;
        double _modalWidth = MediaQuery.of(context).size.width;
        return Container(
          padding: EdgeInsets.only(top: _modalHeight * 0.03),
          alignment: Alignment.center,
          height: _modalHeight * 0.20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: _modalHeight * 0.025,
                    color: Colors.black,
                  ),
                  children: <TextSpan>[
                    TextSpan(text: 'Are you sure you added all devices?'),
                  ],
                ),
              ),
              Divider(
                color: AppTheme.mainBackgroud,
                height: _modalHeight * 0.03,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    splashColor: Colors.white.withOpacity(0.3),
                    child: Ink(
                      height: _modalHeight * 0.05,
                      width: _modalWidth * 0.35,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.mainColor, width: 1.5),
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'No',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: AppTheme.mainColor,
                          ),
                        ),
                      ),
                    ),
                    onTap: () => Navigator.pop(context),
                  ),
                  InkWell(
                    splashColor: Colors.white.withOpacity(0.3),
                    child: Ink(
                      height: _modalHeight * 0.05,
                      width: _modalWidth * 0.35,
                      decoration: BoxDecoration(
                        color: AppTheme.mainColor,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Yes',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        _isSending = true;
                      });
                      _com.setDevicesName(_devices).then((value) => widget._onNext(_devices)).onError((error, stackTrace) {
                        print(error);
                        if (mounted) {
                          setState(() {
                            _isSending = false;
                          });
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.red[700],
                            content: Text(
                              'Error on sending packet!',
                              style: TextStyle(fontSize: _modalHeight * 0.02),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      });
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
