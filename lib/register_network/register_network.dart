import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'system_config.dart';
import 'add_device.dart';
import 'wifi_connection.dart';
import 'connect_to_hub.dart';
import '../theme.dart';
import '../device_info.dart';

class RegisterNetwork extends StatefulWidget {
  @override
  _RegisterNetworkState createState() => _RegisterNetworkState();
}

class _RegisterNetworkState extends State<RegisterNetwork> {
  int _step = 1;

  List<DeviceInfo> _devices = [];
  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    return WillPopScope(
      onWillPop: () async {
        if (_step != 1) {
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
            child: (_step == 1)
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
                          )
                        : SystemConfig(
                            next: sysConfNext,
                            back: sysConfBack,
                            devices: _devices,
                          ),
          ),
        ),
      ),
    );
  }

  void selectWifiNext(Map selectedNetwork) {
    print(selectedNetwork);
    setState(() {
      _step = 2;
    });
  }

  void selectWifiBack() {
    Navigator.pop(context);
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
    setState(() {
      _step = 2;
    });
  }

  void sysConfNext(Map<int, int> cfg, String username) {
    print(cfg);
    print(username);
    setState(() {
      _step = 4;
    });
  }

  void sysConfBack() {
    setState(() {
      _step = 3;
    });
  }
}
