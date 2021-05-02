import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../device_info.dart';
import '../theme.dart';
import 'stepProgress.dart';

class AddDeviceScreen extends StatefulWidget {
  final Function _onNext, _onBack;
  final bool _isNew;
  AddDeviceScreen({Function next, Function back, bool isNew})
      : _onNext = next,
        _onBack = back,
        _isNew = isNew;
  @override
  _AddDeviceScreenState createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen> {
  List<DeviceInfo> _devices = [
    DeviceInfo(type: DeviceType.unit, name: 'Bedroom', uadd: 1),
    DeviceInfo(type: DeviceType.unit, name: 'Kitchen', uadd: 2),
    DeviceInfo(type: DeviceType.sensor, name: 'Livingroom', uadd: 3),
  ];

  bool _waitForNewDevice = false;

  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: _screenWidth * 0.05,
          vertical: _screenHeight * 0.03,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              widget._isNew ? 'Add new device' : 'Registered Devices',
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
                  return (widget._isNew)
                      ? StepProgress(
                          constraints: consts,
                          step: 3,
                        )
                      : Container();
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
                'Hold device button to enter bind mode and then press add device.',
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
                if (!_waitForNewDevice) {
                  setState(() {
                    _waitForNewDevice = true;
                  });
                  Timer.periodic(
                    Duration(seconds: 5),
                    (timer) {
                      DeviceInfo _newDevice = DeviceInfo(
                        type: DeviceType.unit,
                        uadd: 4,
                      );
                      newDeviceFound(_newDevice);
                      timer.cancel();
                      setState(() {
                        _waitForNewDevice = false;
                      });
                    },
                  );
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
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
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
                          bottom:
                              BorderSide(width: 1.0, color: Colors.grey[300]),
                        ),
                      ),
                      child: Row(
                        children: [
                          (_devices[index].type == DeviceType.unit)
                              ? SvgPicture.asset('assets/images/unit_icon.svg')
                              : SvgPicture.asset(
                                  'assets/images/sensor_icon.svg'),
                          // Text('${ssidList[index].level} '),
                          Text(
                            '   ${_devices[index].name}',
                          ),
                          Expanded(
                            child: VerticalDivider(
                              color: Colors.white,
                            ),
                          ),
                          InkWell(
                            child: Ink(child: Icon(Icons.remove)),
                            onTap: () => removeDevice(index),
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
                  onPressed: widget._onBack,
                  child: Text(
                    widget._isNew ? 'Back' : 'Cancel',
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
                    width: _screenWidth * 0.25,
                    decoration: BoxDecoration(
                      color: AppTheme.mainColor,
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        widget._isNew ? 'Next' : 'Save',
                        style: TextStyle(
                          fontSize: _screenHeight * 0.025,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  onTap: () => widget._onNext(_devices),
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
          topLeft: Radius.circular(30.0),
          topRight: Radius.circular(30.0),
        ),
      ),
      context: context,
      builder: (BuildContext context) {
        double _modalHeight = MediaQuery.of(context).size.height;
        double _modalWidth = MediaQuery.of(context).size.width;
        return Container(
          padding: EdgeInsets.only(top: _modalHeight * 0.03),
          alignment: Alignment.center,
          height: _modalHeight * 0.23,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: _modalHeight * 0.027,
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
                height: _modalHeight * 0.045,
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
                        border:
                            Border.all(color: AppTheme.mainColor, width: 1.5),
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
    TextEditingController _nameController = TextEditingController(
        text: (device.type == DeviceType.sensor)
            ? 'Sensor${device.uadd}'
            : 'Unit${device.uadd}');
    TextEditingController _uaddController =
        TextEditingController(text: device.uadd.toString());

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
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        double _modalHeight = MediaQuery.of(context).size.height;
        double _modalWidth = MediaQuery.of(context).size.width;
        return GestureDetector(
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
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                        fontSize: _modalHeight * 0.035,
                        color: Colors.black,
                        fontWeight: FontWeight.w300),
                    children: <TextSpan>[
                      TextSpan(text: 'New '),
                      TextSpan(
                        text: (device.type == DeviceType.sensor)
                            ? 'Sensor'
                            : 'Unit',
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
                  (device.type == DeviceType.sensor)
                      ? 'assets/images/sensor_icon.svg'
                      : 'assets/images/unit_icon.svg',
                  height: _modalHeight * 0.12,
                  color: AppTheme.mainColor,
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
                    validator: (value) =>
                        value.isEmpty ? 'Device name can\'t be empty' : null,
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
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: _modalHeight * 0.02,
                          color: AppTheme.mainColor,
                        ),
                      ),
                    ),
                    VerticalDivider(color: AppTheme.mainBackgroud),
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
                          device.name = _nameController.text;
                          setState(() {
                            _devices.add(device);
                          });
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
