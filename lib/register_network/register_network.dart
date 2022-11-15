import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'register_edit.dart';
import 'system_config.dart';
import 'add_device.dart';
import 'wifi_connection.dart';
import 'connect_to_hub.dart';
import '../theme.dart';
import '../device_info.dart';
import '../main_screen.dart';

class RegisterNetwork extends StatefulWidget {
  final Map _user;
  final int _step;
  final bool _isNew;
  RegisterNetwork({Map user, int step, @required bool isNew})
      : _user = user,
        _step = step,
        _isNew = isNew;
  @override
  _RegisterNetworkState createState() => _RegisterNetworkState();
}

class _RegisterNetworkState extends State<RegisterNetwork> {
  int _step = 0;
  String _nuid;
  Map _selectedNetwork;
  List<DeviceInfo> _devices = [];
  // bool _isTablet = false;
  @override
  void initState() {
    if (widget._step != null) _step = widget._step;
    _devices.add(DeviceInfo(uadd: 1, name: 'sdfsdf', type: DeviceType.unit));
    _devices.add(DeviceInfo(uadd: 2, name: 'hjkhjkhjk', type: DeviceType.sensor));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    // _isTablet = Defines.checkisTablet(context);
    // double _screenWidth = MediaQuery.of(context).size.width;
    return WillPopScope(
      onWillPop: () async {
        if (_step != 0 && widget._isNew) {
          return false;
        }
        return true;
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: AppTheme.mainBackgroud,
          body: Padding(
            padding: EdgeInsets.only(
              top: _notificationHeight,
            ),
            child: (_step == 0)
                ? RegisterOrEdit(
                    onRegisterTap: onRegisterNewTap,
                    onNUIDEnter: onNUIDEnterTap,
                    user: widget._user,
                  )
                : (_step == 1)
                    ? WifiConnectionScreen(
                        next: selectWifiNext,
                        back: selectWifiBack,
                        nuid: (widget._isNew) ? _nuid : widget._user['data']['network']['nuid'],
                        isNew: widget._isNew,
                      )
                    : (_step == 2)
                        ? HubConnectScreen(
                            next: connectHubNext,
                            back: connectHubBack,
                            selectedNetwork: _selectedNetwork,
                            nuid: (widget._isNew) ? _nuid : widget._user['data']['network']['nuid'],
                            isNew: widget._isNew,
                          )
                        : (_step == 3)
                            ? AddDeviceScreen(
                                next: addDeviceNext,
                                back: addDeviceBack,
                                nuid: _nuid,
                              )
                            : SystemConfig(
                                next: sysConfNext,
                                back: sysConfBack,
                                devices: _devices,
                                nuid: _nuid,
                              ),
          ),
        ),
      ),
    );
  }

  void onRegisterNewTap(String nuid) {
    _nuid = nuid;
    setState(() {
      _step = 1;
    });
  }

  void onNUIDEnterTap() {
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => MainScreen(widget._user)), (route) => false);
  }

  void selectWifiNext(Map selectedNetwork) {
    _selectedNetwork = selectedNetwork;
    setState(() {
      _step = 2;
    });
  }

  void selectWifiBack() {
    if (widget._isNew) {
      setState(() {
        _step = 0;
      });
    } else {
      Navigator.pop(context);
    }
  }

  void connectHubNext() {
    if (widget._isNew) {
      setState(() {
        _step = 3;
      });
    } else {
      Navigator.pop(context);
    }
  }

  void connectHubBack() {
    setState(() {
      _step = 1;
    });
  }

  void addDeviceNext(List<DeviceInfo> list) {
    _devices = list;
    setState(() {
      _step = 4;
    });
  }

  void addDeviceBack() {
    setState(() {
      _step = 0;
    });
  }

  Future<bool> sysConfNext(Map<int, int> cfg, String phone, String city, String cityEn) async {
    try {
      bool res = await Communication(user: widget._user).sendAdminUser(phone, city, cityEn);
      if (res) {
        setState(() {
          _step = 0;
        });
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red[700],
            content: Text(
              'Faild to send data to server.',
              style: TextStyle(fontSize: MediaQuery.of(context).size.height * 0.02),
              textAlign: TextAlign.center,
            ),
          ),
        );
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  void sysConfBack() {
    setState(() {
      _step = 0;
    });
  }
}
