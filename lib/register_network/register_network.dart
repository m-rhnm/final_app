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

class RegisterNetwork extends StatefulWidget {
  final int _step;
  final bool _isNew;
  final Map _user;
  RegisterNetwork({int step, bool isNew, Map user})
      : _step = step,
        _isNew = isNew,
        _user = user;
  @override
  _RegisterNetworkState createState() => _RegisterNetworkState();
}

class _RegisterNetworkState extends State<RegisterNetwork> {
  int _step = 0;
  String _nuid;
  List<DeviceInfo> _devices = [];

  @override
  void initState() {
    if (!widget._isNew) {
      _step = widget._step;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    return WillPopScope(
      onWillPop: () async {
        if (_step != 0 && widget._isNew) {
          setState(() {
            _step--;
          });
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
                      )
                    : (_step == 2)
                        ? HubConnectScreen(
                            next: connectHubNext,
                            back: connectHubBack,
                          )
                        : (_step == 3)
                            ? AddDeviceScreen(
                                next: addDeviceNext,
                                back: addDeviceBack,
                                isNew: widget._isNew,
                              )
                            : SystemConfig(
                                next: sysConfNext,
                                back: sysConfBack,
                                devices: _devices,
                                isNew: widget._isNew,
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
    // Navigator.pushAndRemoveUntil(
    //     context,
    //     MaterialPageRoute(builder: (context) => MainScreen()),
    //     (route) => false);
  }

  void selectWifiNext(Map selectedNetwork) {
    print(selectedNetwork);
    setState(() {
      _step = 2;
    });
  }

  void selectWifiBack() {
    setState(() {
      _step = 0;
    });
  }

  void connectHubNext(selectedNetwork) {
    print(selectedNetwork);
    setState(() {
      _step = 3;
    });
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
    if (widget._isNew) {
      setState(() {
        _step = 2;
      });
    } else {
      Navigator.pop(context);
    }
  }

  void sysConfNext(Map<int, int> cfg, String phone) async {
    print(cfg);
    //print(username);
    try {
      await Communication(user: widget._user).sendAdminUser(phone);
      setState(() {
        _step = 0;
      });
    } catch (e) {
      print(e);
    }
  }

  void sysConfBack() {
    if (widget._isNew) {
      setState(() {
        _step = 3;
      });
    } else {
      Navigator.pop(context);
    }
  }
}
