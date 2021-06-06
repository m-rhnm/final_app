import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';

import '../theme.dart';
import 'unit_status.dart';
import '../device_info.dart';

class UnitScreen extends StatefulWidget {
  final Communication _com;
  UnitScreen(this._com);
  @override
  _UnitScreenState createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen> {
  LocalStorage _lastState = LocalStorage('screensLastState.json');
  List<Unit> units = [
    Unit(title: 'fuck', id: 1),
  ];
  @override
  void initState() {
    units = [];
    _lastState.ready.then((value) {
      List<dynamic> lastSensorsState = _lastState.getItem('unitScreen');
      print(lastSensorsState);
      if (lastSensorsState != null) {
        for (int i = 0; i < lastSensorsState.length; i++) units.add(Unit().fromMap(lastSensorsState[i]));
        if (mounted) {
          setState(() {});
        }
      }
    });
    widget._com.getUnitsState().then((value) {
      if (mounted && value.length > 0) {
        setState(() {
          units = value;
        });
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    List<Map> last = [];
    for (int i = 0; i < units.length; i++) last.add(units[i].toMap());
    _lastState.ready.then((value) async {
      await _lastState.setItem('unitScreen', last);
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.only(top: _notificationHeight),
      child: RefreshIndicator(
        color: AppTheme.mainColor,
        onRefresh: () async {
          List<Unit> res = await widget._com.getUnitsState();

          setState(() {
            units = res;
          });
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
              top: _screenHeight * 0.01,
              left: _screenWidth * 0.03,
              right: _screenWidth * 0.03,
              bottom: _screenHeight * 0.1),
          itemBuilder: (ctx, index) {
            return UnitStatus(
              unit: units[index],
              communication: widget._com,
              update: shouldUpdate,
            );
          },
          itemCount: units.length,
        ),
      ),
    );
  }

  void shouldUpdate() {
    widget._com.getUnitsState().then((value) {
      setState(() {
        units = value;
      });
    });
  }
}
