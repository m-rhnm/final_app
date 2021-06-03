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
  RegisterNetwork({Map user}) : _user = user;
  @override
  _RegisterNetworkState createState() => _RegisterNetworkState();
}

class _RegisterNetworkState extends State<RegisterNetwork> {
  int _step = 0;
  String _nuid;
  Map _selectedNetwork;
  List<DeviceInfo> _devices = [];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    return WillPopScope(
      onWillPop: () async {
        if (_step != 0) {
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
                            selectedNetwork: _selectedNetwork,
                            nuid: _nuid,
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
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (context) => MainScreen(widget._user)), (route) => false);
  }

  void selectWifiNext(Map selectedNetwork) {
    _selectedNetwork = selectedNetwork;
    setState(() {
      _step = 2;
    });
  }

  void selectWifiBack() {
    setState(() {
      _step = 0;
    });
  }

  void connectHubNext() {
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
    setState(() {
      _step = 1;
    });
  }

  void sysConfNext(Map<int, int> cfg, String phone) async {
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
    setState(() {
      _step = 1;
    });
  }
}
