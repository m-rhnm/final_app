import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'dart:async';

import '../theme.dart';
import 'unit_status.dart';
import '../device_info.dart';
import '../defines.dart';
import '../sensor_screen/chart.dart';

class UnitScreen extends StatefulWidget {
  final Communication _com;
  final bool isTablet;
  UnitScreen(this._com, this.isTablet);
  @override
  _UnitScreenState createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen> {
  LocalStorage _lastState = LocalStorage('screensLastState.json');
  List<Unit> units = [];
  bool _isTablet = false, _loading = true;

  List<List<ChartData>> unitsChart = [];

  Timer updateTimer;
  @override
  void initState() {
    _lastState.ready.then((value) {
      List<dynamic> lastSensorsState = _lastState.getItem('unitScreen');
      // print(lastSensorsState);
      if (lastSensorsState != null) {
        for (int i = 0; i < lastSensorsState.length; i++) units.add(Unit().fromMap(lastSensorsState[i]));
        if (mounted) {
          setState(() {});
        }
      }
    });
    updateTimerCallback(updateTimer);
    super.initState();
  }

  @override
  void dispose() {
    updateTimer.cancel();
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
    _isTablet = Defines.checkisTablet(context);
    return Padding(
      padding: EdgeInsets.only(top: _notificationHeight),
      child: RefreshIndicator(
        color: AppTheme.mainColor,
        onRefresh: () async {
          setState(() {
            _loading = true;
          });
          List<Unit> res = await widget._com.getUnitsState();

          if (mounted) {
            setState(() {
              units = res;
              _loading = false;
            });
          }
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
              top: _screenHeight * 0.01,
              left: _isTablet ? _screenWidth * 0.12 : _screenWidth * 0.03,
              right: _isTablet ? _screenWidth * 0.12 : _screenWidth * 0.03,
              bottom: _screenHeight * 0.1),
          itemBuilder: (ctx, index) {
            return UnitStatus(
              unit: _loading ? Unit() : units[index],
              communication: widget._com,
              update: shouldUpdate,
              chartData: unitsChart.isEmpty ? [] : unitsChart[index],
              loading: _loading,
            );
          },
          itemCount: _loading ? 5 : units.length,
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

  void updateTimerCallback(Timer timer) {
    if (mounted) {
      setState(() {
        _loading = true;
      });
    }
    if (timer != null) timer.cancel();
    updateTimer = Timer.periodic(Duration(hours: 1), updateTimerCallback);
    widget._com.getUnitsState().then((value) {
      if (mounted && value.length > 0) {
        setState(() {
          units = value;
          _loading = false;
        });
        if (widget.isTablet) {
          widget._com.getUnitsChart().then((value) {
            if (mounted && value.length > 0) {
              setState(() {
                unitsChart = value;
              });
            }
          });
        }
      }
    });
  }
}
