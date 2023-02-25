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
  bool _isTablet = false, _loading = true, _loadingFailed = false, _loadingChart = false;

  Map<String, List<ChartData>> unitsChart = {};

  Timer updateTimer, chartTimer;
  @override
  void initState() {
    _lastState.ready.then((value) {
      List<dynamic> lastSensorsState = _lastState.getItem('unitScreen');
      if (lastSensorsState != null) {
        for (int i = 0; i < lastSensorsState.length; i++) units.add(Unit().fromMap(lastSensorsState[i]));
        if (mounted) setState(() {});
      }
    });
    updateTimerCallback(updateTimer);
    Future.delayed(Duration(seconds: 2)).then((value) => updateChartTimerCallback(chartTimer));
    super.initState();
  }

  @override
  void dispose() {
    updateTimer.cancel();
    chartTimer.cancel();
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
          await refreshData();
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
              chartData: unitsChart.isEmpty | _loadingChart | _loading
                  ? []
                  : (unitsChart[units[index].getUnitTitle()] == null)
                      ? []
                      : unitsChart[units[index].getUnitTitle()],
              loading: _loading,
              loadingFailed: _loadingFailed,
              loadingChart: _loadingChart,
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

  Future<void> refreshData() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _loadingFailed = false;
      });
    }
    bool _failed = true;
    List<Unit> uintData = await widget._com.getUnitsState();
    if (uintData.length > 0) {
      units = uintData;
      _failed = false;
      _loading = false;
      _loadingFailed = _failed;
      if (mounted) setState(() {});
    }
    _loading = false;
    _loadingFailed = _failed;
    if (mounted) setState(() {});
  }

  Future<void> refreshChartData() async {
    if (mounted) {
      setState(() {
        _loadingChart = true;
      });
    }

    unitsChart = {};
    if (units.length > 0 && widget.isTablet) {
      Map<String, List<ChartData>> chart = await widget._com.getUnitsChart();
      unitsChart = chart;
    }

    _loadingChart = false;
    if (mounted) setState(() {});
  }

  void updateTimerCallback(Timer timer) {
    if (timer != null) timer.cancel();
    updateTimer = Timer.periodic(Duration(seconds: widget._com.connection == Connection.local ? 30 : 3600), updateTimerCallback);
    refreshData();
  }

  void updateChartTimerCallback(Timer timer) {
    if (timer != null) timer.cancel();
    chartTimer = Timer.periodic(Duration(seconds: 3600), updateChartTimerCallback);
    refreshChartData();
  }
}
