import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:localstorage/localstorage.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:async';

import 'sensor_selector.dart';
import '../theme.dart';
import 'chart_scale_key.dart';
import 'chart.dart';
import 'sensors_data.dart';
import '../communication.dart';
import '../device_info.dart';
import '../defines.dart';

class SensorScreen extends StatefulWidget {
  final Communication _com;
  SensorScreen(this._com);
  @override
  _SensorScreenState createState() => _SensorScreenState();
}

class _SensorScreenState extends State<SensorScreen> {
  ChartScale _chartScale;
  int selectedSensor;
  List<ChartData> _chartData = [];
  String sensorType = 'AQI';
  bool _isTablet = false, _loading = true, _chartLoading = true, _loadingFailed = false;

  LocalStorage _lastState = LocalStorage('screensLastState.json');
  List<Sensor> sensors = [];

  Timer updateTimer, chartUpdateTimer;
  @override
  void initState() {
    selectedSensor = 0;
    _lastState.ready.then((value) {
      List<dynamic> lastSensorsState = _lastState.getItem('sensorScreen');
      // print(lastSensorsState);
      if (lastSensorsState != null) {
        for (int i = 0; i < lastSensorsState.length; i++) sensors.add(Sensor().fromMap(lastSensorsState[i]));
        if (mounted) setState(() {});
      }
    });
    _chartScale = ChartScale.hourly;

    timerUpdateCallback(updateTimer);
    Future.delayed(Duration(seconds: 2)).then(
      (value) => chartTimerUpdateCallback(chartUpdateTimer),
    );
    super.initState();
  }

  @override
  void dispose() {
    updateTimer.cancel();
    chartUpdateTimer.cancel();
    List<Map> last = [];
    for (int i = 0; i < sensors.length; i++) last.add(sensors[i].toMap());
    _lastState.ready.then((value) async {
      await _lastState.setItem('sensorScreen', last);
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    _isTablet = Defines.checkisTablet(context);
    return Scaffold(
      backgroundColor: _isTablet ? Colors.transparent : AppTheme.darkenBackground,
      body: RefreshIndicator(
        color: AppTheme.mainColor,
        onRefresh: () async {
          await refreshData();
          updateChartData();
        },
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Container(
            width: _screenWidth,
            height: _screenHeight,
            padding: EdgeInsets.only(top: _notificationHeight + 5),
            child: !_isTablet
                ? Stack(
                    children: [
                      Container(
                        width: _screenWidth,
                        child: SvgPicture.string(
                          _bgShape,
                          allowDrawingOutsideViewBox: true,
                          fit: BoxFit.fill,
                        ),
                      ),
                      Column(
                        children: [
                          SensorSelector(
                            indexChanged: sensorSelectorChanged,
                            sensor: sensors,
                            communication: widget._com,
                            loadingFailed: _loadingFailed,
                          ),
                          if (sensors.isNotEmpty) chartScaleSelector(_screenHeight, _chartLoading),
                          if (sensors.isNotEmpty) Chart(_chartScale, _chartData, sensorType, _chartLoading),
                          if (sensors.isNotEmpty)
                            SensorsData(
                              sensor: sensors[selectedSensor],
                              selectionCallback: sensorSelectionCallback,
                              isLoading: _loading,
                            ),
                        ],
                      ),
                    ],
                  )
                : (sensors.isNotEmpty)
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Container(
                            height: _screenHeight * 0.15,
                            width: _screenWidth * 0.7,
                            padding: EdgeInsets.all(_screenHeight * 0.01),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(_screenHeight * 0.03),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: SensorSelector(
                              indexChanged: sensorSelectorChanged,
                              sensor: sensors,
                              communication: widget._com,
                              loadingFailed: _loadingFailed,
                            ),
                          ),
                          Container(
                            height: _screenHeight * 0.75,
                            width: _screenWidth * 0.75,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(_screenHeight * 0.03),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  height: _screenHeight * 0.7,
                                  width: _screenWidth * 0.17,
                                  child: SensorsData(
                                    sensor: sensors[selectedSensor],
                                    selectionCallback: sensorSelectionCallback,
                                    isLoading: _loading,
                                  ),
                                ),
                                Column(
                                  children: [
                                    Container(
                                      height: _screenHeight * 0.1,
                                      width: _screenWidth * 0.55,
                                      child: chartScaleSelector(_screenHeight, _chartLoading),
                                    ),
                                    Container(
                                      height: _screenHeight * 0.65,
                                      width: _screenWidth * 0.55,
                                      child: Chart(_chartScale, _chartData, sensorType, _chartLoading),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Container(),
          ),
        ),
      ),
    );
  }

  Widget chartScaleSelector(double height, bool loading) {
    return Padding(
      padding: const EdgeInsets.only(top: 15.0, left: 10.0, right: 10.0),
      child: loading
          ? Shimmer.fromColors(
              baseColor: Colors.grey[200],
              highlightColor: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ChartScaleKey(title: '', value: false, onTap: null),
                  ChartScaleKey(title: '', value: false, onTap: null),
                  ChartScaleKey(title: '', value: false, onTap: null),
                ],
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ChartScaleKey(
                  title: 'Weekly',
                  value: (_chartScale == ChartScale.weekly),
                  onTap: () {
                    setState(() {
                      _chartScale = ChartScale.weekly;
                    });
                    updateChartData();
                  },
                ),
                ChartScaleKey(
                  title: 'Daily',
                  value: (_chartScale == ChartScale.daily),
                  onTap: () {
                    setState(() {
                      _chartScale = ChartScale.daily;
                    });
                    updateChartData();
                  },
                ),
                ChartScaleKey(
                  title: 'Hourly',
                  value: (_chartScale == ChartScale.hourly),
                  onTap: () {
                    setState(() {
                      _chartScale = ChartScale.hourly;
                    });
                    updateChartData();
                  },
                ),
              ],
            ),
    );
  }

  void sensorSelectorChanged(int idx) {
    selectedSensor = idx;
    updateChartData();
  }

  void sensorSelectionCallback(String sen) {
    sensorType = sen;
    updateChartData();
  }

  void updateChartData() {
    if (mounted) {
      setState(() {
        _chartLoading = true;
      });
    }

    if (sensors.length > 0) {
      widget._com.getChartData(sensors[selectedSensor], _chartScale, sensorType).then((value) {
        if (mounted) {
          setState(() {
            _chartData = value;
            _chartLoading = false;
          });
        }
      });
    }
  }

  Future<void> refreshData() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _loadingFailed = false;
      });
    }
    bool _failed = true;
    List<Sensor> data = await widget._com.getSensorsState();
    if (data.length > 0) {
      sensors = data;
      _failed = false;
    }

    _loading = false;
    _loadingFailed = _failed;
    if (mounted) setState(() {});
  }

  void timerUpdateCallback(Timer timer) {
    if (timer != null) timer.cancel();
    updateTimer = Timer.periodic(Duration(seconds: widget._com.connection == Connection.local ? 30 : 3600), timerUpdateCallback);
    refreshData();
  }

  void chartTimerUpdateCallback(Timer timer) {
    if (timer != null) timer.cancel();
    chartUpdateTimer = Timer.periodic(Duration(seconds: 3600), chartTimerUpdateCallback);
    updateChartData();
  }
}

const String _bgShape =
    '<svg viewBox="0.0 29.0 360.0 726.0" ><defs><linearGradient id="gradient" x1="0.5" y1="0.0" x2="0.5" y2="1.0"><stop offset="0.0" stop-color="#ffffffff"  /><stop offset="0.294534" stop-color="#ffffffff"  /><stop offset="0.579027" stop-color="#fff6f6f6"  /><stop offset="1.0" stop-color="#fff2f2f2"  /></linearGradient></defs><path transform="translate(711.0, -31.0)" d="M -711 785.9996948242188 L -711 179.0001068115234 C -711 166.85009765625 -701.150390625 156.9996032714844 -689.0004272460938 156.9996032714844 L -626.0346069335938 156.9996032714844 C -604.1558837890625 156.9996032714844 -604.0009765625 135.1983489990234 -603.9999389648438 134.9428558349609 L -603.9999389648438 81.99990081787109 C -603.9999389648438 69.84989929199219 -594.1503295898438 60.00030136108398 -582.0003051757813 60.00030136108398 L -478.9998168945313 60.00030136108398 C -466.8498229980469 60.00030136108398 -457.0002136230469 69.84989929199219 -457.0002136230469 81.99990081787109 L -457.0002136230469 135.8039855957031 C -456.7480773925781 139.6334075927734 -454.6377868652344 155.8858795166016 -436.9514770507813 156.9996032714844 L -372.9996032714844 156.9996032714844 C -360.849609375 156.9996032714844 -351 166.85009765625 -351 179.0001068115234 L -351 785.9996948242188 L -711 785.9996948242188 Z" fill="url(#gradient)" stroke="none" stroke-width="1" stroke-miterlimit="4" stroke-linecap="butt" /></svg>';
