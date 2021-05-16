import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';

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
  Map devices = {
    '0': 'Livingroom',
    '1': 'Bedroom',
    '2': 'A main',
    '3': 'CT Spawn',
    '4': 'Kitchen',
    '5': 'Palas',
  };

  List<Unit> units = [];
  @override
  void initState() {
    widget._com.getUnitsState(devices).then((value) {
      setState(() {
        units = value;
      });
    });
    super.initState();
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
          List<Unit> res = await widget._com.getUnitsState(devices);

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
    widget._com.getUnitsState(devices).then((value) {
      setState(() {
        units = value;
      });
    });
  }
}
