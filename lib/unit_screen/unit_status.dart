import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:marquee_widget/marquee_widget.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:shimmer/shimmer.dart';

import '../theme.dart';
import '../device_info.dart';
import '../defines.dart';
import '../communication.dart';
import 'unit_chart.dart';
import '../sensor_screen/chart.dart';

class UnitStatus extends StatefulWidget {
  final Unit _unit;
  final Communication _com;
  final Function _update;
  final List<ChartData> _chartData;
  final bool _loading;
  final bool _loadingFailed;
  final bool _loadingChart;
  UnitStatus(
      {Unit unit,
      Communication communication,
      Function update,
      List<ChartData> chartData,
      bool loading,
      bool loadingFailed,
      bool loadingChart})
      : _unit = unit,
        _com = communication,
        _update = update,
        _chartData = chartData,
        _loading = loading,
        _loadingFailed = loadingFailed,
        _loadingChart = loadingChart;
  @override
  _UnitStatusState createState() => _UnitStatusState();
}

class _UnitStatusState extends State<UnitStatus> {
  bool _auto, _isOn, _sleep, _boost, _uv;
  int _fanSpeed;

  Duration _sleepDuration = Duration.zero, _boostDuration = Duration.zero, _uvDuration = Duration.zero;
  Timer _sleepTimer, _boostTimer, _uvTimer;

  Timer _updateTimer;

  String tags = '';

  bool _isTablet = false, _isShowingBottomMsg = false;

  @override
  void initState() {
    _auto = (widget._unit.mode == 1) | (widget._unit.boost != Duration.zero) | (widget._unit.sleep != Duration.zero);
    _isOn = (widget._unit.mode != 0);
    _sleep = (widget._unit.sleep != Duration.zero);
    _boost = (widget._unit.boost != Duration.zero);
    _uv = (widget._unit.uv != Duration.zero);
    _sleepDuration = widget._unit.sleep;
    _boostDuration = widget._unit.boost;
    _uvDuration = widget._unit.uv;
    _fanSpeed = (_boost)
        ? 10
        : (_sleep)
            ? 0
            : widget._unit.fanSpeed;
    handleSleepTimer();
    handleBoostTimer();
    handleUvTimer();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant UnitStatus oldWidget) {
    setState(() {
      _auto = (widget._unit.mode == 1) | (widget._unit.boost != Duration.zero) | (widget._unit.sleep != Duration.zero);
      _isOn = (widget._unit.mode != 0);
      _sleep = (widget._unit.sleep != Duration.zero);
      _boost = (widget._unit.boost != Duration.zero);
      _uv = (widget._unit.uv != Duration.zero);
      _sleepDuration = widget._unit.sleep;
      _boostDuration = widget._unit.boost;
      _uvDuration = widget._unit.uv;
      _fanSpeed = (_boost)
          ? 10
          : (_sleep)
              ? 0
              : widget._unit.fanSpeed;
      handleSleepTimer();
      handleBoostTimer();
      handleUvTimer();
    });
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    if (_updateTimer != null) _updateTimer.cancel();
    if (_sleepTimer != null) _sleepTimer.cancel();
    if (_boostTimer != null) _boostTimer.cancel();
    if (_uvTimer != null) _uvTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _isTablet = Defines.checkisTablet(context);
    double _screenWidth = MediaQuery.of(context).size.width * (_isTablet ? 0.4 : 1.0);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: _screenWidth * 0.03),
      child: widget._loading
          ? Container(
              width: _screenWidth * 0.94,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20.0), color: Colors.grey[300]),
              child: AspectRatio(
                aspectRatio: _isTablet ? 3.2 : 2,
                child: Shimmer.fromColors(
                  baseColor: Colors.grey[200],
                  highlightColor: Colors.white,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: _screenWidth * 0.02),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Column(
                                children: [
                                  filterContainer(_screenWidth, 'Dust Fil', widget._unit.filter1),
                                  filterContainer(_screenWidth, 'Gas Fil', widget._unit.filter2),
                                  filterContainer(_screenWidth, 'HEPA Fil', widget._unit.filter3),
                                  filterContainer(_screenWidth, 'UV Life', widget._unit.uvLife),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(vertical: _screenWidth * 0.05),
                        width: _screenWidth * 0.9 * 0.73,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(20.0),
                            bottomRight: Radius.circular(20.0),
                          ),
                        ),
                        child: LayoutBuilder(builder: actuators),
                      ),
                      if (_isTablet)
                        Container(
                          width: _screenWidth * 0.5,
                          // color: Colors.red,
                          child: UnitChart(widget._chartData.isNotEmpty ? widget._chartData : [], widget._loadingChart),
                        ),
                    ],
                  ),
                ),
              ),
            )
          : Container(
              width: _screenWidth * 0.94,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.0),
                gradient: LinearGradient(colors: [
                  AppTheme.mainColor,
                  Colors.white,
                ], stops: [
                  0.0,
                  0.7,
                ], tileMode: TileMode.clamp),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: AspectRatio(
                aspectRatio: _isTablet ? 3.2 : 2,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: _screenWidth * 0.02),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            (widget._com.getUserRole() != 'user')
                                ? PopupMenuButton(
                                    child: Container(
                                      width: _screenWidth * 0.24,
                                      height: _screenWidth * 0.06,
                                      alignment: Alignment.center,
                                      child: Marquee(
                                        child: Row(
                                          children: [
                                            if (widget._loadingFailed)
                                              Container(
                                                width: _screenWidth * 0.02,
                                                height: _screenWidth * 0.02,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Color(0xFFF73A61),
                                                ),
                                              ),
                                            if (widget._loadingFailed)
                                              VerticalDivider(
                                                color: Colors.transparent,
                                                width: _screenWidth * 0.02,
                                              ),
                                            Text(
                                              widget._unit.getUnitTitle(),
                                              style: TextStyle(
                                                fontFamily: 'WorkSans',
                                                fontSize: _isTablet ? _screenWidth * 0.04 : _screenWidth * 0.045,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                        animationDuration: Duration(seconds: 3),
                                        pauseDuration: Duration(seconds: 1),
                                        directionMarguee: DirectionMarguee.oneDirection,
                                        autoRepeat: true,
                                        forwardAnimation: Curves.easeInOut,
                                      ),
                                    ),
                                    icon: null,
                                    onSelected: (value) {
                                      if (widget._com.getConnectionType() == Connection.local)
                                        widget._com.resetUnitfilter(widget._unit, value);
                                      else
                                        isNotLocalMassage();
                                    },
                                    itemBuilder: (BuildContext context) => [
                                      PopupMenuItem(
                                        padding: EdgeInsets.all(5),
                                        value: 'Filter1',
                                        child: Text('Reset Dust Filter'),
                                      ),
                                      PopupMenuItem(
                                        padding: EdgeInsets.all(5),
                                        value: 'Filter2',
                                        child: Text('Reset Gas Filter'),
                                      ),
                                      PopupMenuItem(
                                        padding: EdgeInsets.all(5),
                                        value: 'Filter3',
                                        child: Text('Reset HEPA Filter'),
                                      ),
                                      PopupMenuItem(
                                        padding: EdgeInsets.all(5),
                                        value: 'UV',
                                        child: Text('Reset UV Life'),
                                      ),
                                    ],
                                  )
                                : Container(
                                    width: _screenWidth * 0.24,
                                    height: _screenWidth * 0.06,
                                    alignment: Alignment.center,
                                    child: Marquee(
                                      child: Row(
                                        children: [
                                          if (widget._loadingFailed)
                                            Container(
                                              width: _screenWidth * 0.02,
                                              height: _screenWidth * 0.02,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Color(0xFFF73A61),
                                              ),
                                            ),
                                          if (widget._loadingFailed)
                                            VerticalDivider(
                                              color: Colors.transparent,
                                              width: _screenWidth * 0.02,
                                            ),
                                          Text(
                                            widget._unit.getUnitTitle(),
                                            style: TextStyle(
                                              fontFamily: 'WorkSans',
                                              fontSize: _isTablet ? _screenWidth * 0.04 : _screenWidth * 0.045,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                      animationDuration: Duration(seconds: 3),
                                      pauseDuration: Duration(seconds: 1),
                                      directionMarguee: DirectionMarguee.oneDirection,
                                      autoRepeat: true,
                                      forwardAnimation: Curves.easeInOut,
                                    ),
                                  ),
                            Column(
                              children: [
                                filterContainer(_screenWidth, 'Dust Fil', widget._unit.filter1),
                                filterContainer(_screenWidth, 'Gas Fil', widget._unit.filter2),
                                filterContainer(_screenWidth, 'HEPA Fil', widget._unit.filter3),
                                filterContainer(_screenWidth, 'UV Life', widget._unit.uvLife),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(vertical: _screenWidth * 0.05),
                      width: _screenWidth * 0.9 * 0.73,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(20.0),
                          bottomRight: Radius.circular(20.0),
                        ),
                        color: Colors.white,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: LayoutBuilder(builder: actuators),
                    ),
                    if (_isTablet)
                      Container(
                        width: _screenWidth * 0.5,
                        // color: Colors.red,
                        child: UnitChart(widget._chartData.isNotEmpty ? widget._chartData : [], widget._loadingChart),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget filterContainer(double width, String name, int value) {
    return Tooltip(
      message: name + ((value == -1) ? ': Inactive' : ': $value%'),
      verticalOffset: 0,
      margin: EdgeInsets.only(left: width * 0.9 * 0.3 * 0.8),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10.0),
        child: Container(
          width: width * 0.9 * 0.3 * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.0),
          ),
          child: AspectRatio(
            aspectRatio: 4.5,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: width * 0.9 * 0.3 * 0.8 * 0.13,
                    height: width * 0.9 * 0.3 * 0.8 * 0.13,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.0),
                      color: (value == -1)
                          ? AppTheme.deactive
                          : (value > 50)
                              ? Color.fromARGB(255, (255 / 50 * (100 - value)).toInt(), 255, 0)
                              : Color.fromARGB(255, 255, (255 / 50 * value).toInt(), 0),
                    ),
                  ),
                  Text(
                    '$name',
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: width * (_isTablet ? 0.028 : 0.035),
                      color: (value == -1) ? AppTheme.deactive : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget actuators(BuildContext ctx, BoxConstraints constraints) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        controlKeys(constraints),
        speedIndicator(constraints),
        speedController(constraints),
      ],
    );
  }

  Widget speedController(BoxConstraints constraints) {
    return Container(
      width: constraints.maxHeight * 0.25,
      height: constraints.maxHeight * 0.9,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.0),
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            splashColor: Colors.grey,
            onTap: () {
              if (_isOn) {
                if (widget._com.getConnectionType() == Connection.local) {
                  if (!_auto && _fanSpeed < 10) {
                    setState(() {
                      if (_updateTimer != null) _updateTimer.cancel();
                      tags = tags + 'manual';
                      _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);
                      _fanSpeed++;
                    });
                  }
                } else
                  isNotLocalMassage();
              }
            },
            child: Ink(
              height: constraints.maxHeight * 0.25,
              width: constraints.maxHeight * 0.25,
              child: Text(
                '+',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: constraints.maxWidth * 0.12,
                  color: (!_auto && _isOn) ? Colors.black : AppTheme.deactive,
                  fontWeight: FontWeight.w100,
                  // color: _auto ? AppTheme.deactive : Colors.black,
                ),
              ),
            ),
          ),
          Divider(
            height: 1,
          ),
          TextButton(
            style: ButtonStyle(
              overlayColor: MaterialStateColor.resolveWith((states) => _isOn ? AppTheme.mainColor : Colors.transparent),
            ),
            onPressed: () {
              if (_isOn) {
                if (widget._com.getConnectionType() == Connection.local) {
                  setState(() {
                    if (_updateTimer != null) _updateTimer.cancel();
                    tags = tags + 'manual' + 'sleep' + 'boost';
                    _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);
                    if (_auto) {
                      _auto = false;
                      _sleep = false;
                      _boost = false;
                      _sleepDuration = Duration.zero;
                      _boostDuration = Duration.zero;
                    } else {
                      _auto = true;
                    }
                  });
                } else
                  isNotLocalMassage();
              }
            },
            child: Text(
              _auto ? 'A' : 'M',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: _auto ? constraints.maxWidth * 0.13 * 0.8 : constraints.maxWidth * 0.13 * 0.6,
                  color: _isOn ? Colors.black : AppTheme.deactive,
                  fontWeight: FontWeight.w100),
            ),
          ),
          Divider(
            height: 1.0,
          ),
          InkWell(
            splashColor: Colors.grey,
            onTap: () {
              if (_isOn) {
                if (widget._com.getConnectionType() == Connection.local) {
                  if (!_auto && _fanSpeed > 1) {
                    setState(() {
                      if (_updateTimer != null) _updateTimer.cancel();
                      tags = tags + 'manual';
                      _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);
                      _fanSpeed--;
                      print(_fanSpeed);
                    });
                  }
                } else
                  isNotLocalMassage();
              }
            },
            child: Ink(
              height: constraints.maxHeight * 0.25,
              width: constraints.maxHeight * 0.25,
              child: Text(
                '-',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: constraints.maxWidth * 0.12,
                  color: (!_auto && _isOn) ? Colors.black : AppTheme.deactive,
                  fontWeight: FontWeight.w100,
                  // color: _auto ? AppTheme.deactive : Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget controlKeys(BoxConstraints constraints) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: _isOn
              ? () {
                  if (widget._com.getConnectionType() == Connection.local) {
                    setState(() {
                      if (_updateTimer != null) _updateTimer.cancel();
                      tags = tags + 'sleep';
                      _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);
                      if (_sleep) {
                        _sleep = false;
                        _sleepDuration = Duration.zero;
                      } else {
                        _boost = false;
                        _sleepDuration = Duration(hours: 8);
                        _boostDuration = Duration.zero;
                        _sleep = true;
                        _auto = true;
                        handleSleepTimer();
                        handleBoostTimer();
                      }
                    });
                  } else
                    isNotLocalMassage();
                }
              : null,
          onLongPress: _isOn
              ? () {
                  if (widget._com.getConnectionType() == Connection.local) {
                    pickSleepDuration();
                  } else
                    isNotLocalMassage();
                }
              : null,
          child: Container(
            padding: EdgeInsets.all(constraints.maxHeight * 0.03),
            width: constraints.maxHeight * 0.22,
            height: constraints.maxHeight * 0.22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7.0),
              color: (_sleep && _isOn) ? AppTheme.mainColor : Colors.white,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: SvgPicture.asset(
              'assets/images/sleep.svg',
              // color: !_isOn
              //     ? AppTheme.deactive
              //     : _sleep
              //         ? Colors.white
              //         : Colors.black,
              colorFilter: ColorFilter.mode(
                  !_isOn
                      ? AppTheme.deactive
                      : _sleep
                          ? Colors.white
                          : Colors.black,
                  BlendMode.srcIn),
            ),
          ),
        ),
        InkWell(
          onTap: _isOn
              ? () {
                  if (widget._com.getConnectionType() == Connection.local) {
                    setState(() {
                      if (_updateTimer != null) _updateTimer.cancel();
                      tags = tags + 'boost';
                      _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);
                      if (_boost) {
                        _boost = false;
                        _boostDuration = Duration.zero;
                      } else {
                        _boostDuration = Duration(hours: 8);
                        _sleepDuration = Duration.zero;
                        _sleep = false;
                        _boost = true;
                        _auto = true;
                        handleSleepTimer();
                        handleBoostTimer();
                      }
                    });
                  } else
                    isNotLocalMassage();
                }
              : null,
          onLongPress: _isOn
              ? () {
                  if (widget._com.getConnectionType() == Connection.local) {
                    pickBoostDuration();
                  } else
                    isNotLocalMassage();
                }
              : null,
          child: Container(
            padding: EdgeInsets.all(constraints.maxHeight * 0.03),
            width: constraints.maxHeight * 0.22,
            height: constraints.maxHeight * 0.22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7.0),
              color: (_boost && _isOn) ? AppTheme.mainColor : Colors.white,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: SvgPicture.asset(
              'assets/images/boost.svg',
              // color: !_isOn
              //     ? AppTheme.deactive
              //     : _boost
              //         ? Colors.white
              //         : Colors.black,
              colorFilter: ColorFilter.mode(
                  !_isOn
                      ? AppTheme.deactive
                      : _boost
                          ? Colors.white
                          : Colors.black,
                  BlendMode.srcIn),
            ),
          ),
        ),
        InkWell(
          onTap: (_isOn && widget._unit.uvLife != -1)
              ? () {
                  if (widget._com.getConnectionType() == Connection.local) {
                    setState(() {
                      if (_updateTimer != null) _updateTimer.cancel();
                      tags = tags + 'uv';
                      _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);

                      if (_uv) {
                        _uv = false;
                        _uvDuration = Duration.zero;
                      } else {
                        _uvDuration = Duration(minutes: 30);
                        _uv = true;
                      }
                    });
                    handleUvTimer();
                  } else
                    isNotLocalMassage();
                }
              : null,
          onLongPress: (_isOn && widget._unit.uvLife != -1)
              ? () {
                  if (widget._com.getConnectionType() == Connection.local) {
                    pickUVDuration();
                  } else
                    isNotLocalMassage();
                }
              : null,
          child: Container(
            padding: EdgeInsets.all(constraints.maxHeight * 0.03),
            width: constraints.maxHeight * 0.22,
            height: constraints.maxHeight * 0.22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7.0),
              color: (_uv && _isOn && widget._unit.uvLife != -1) ? AppTheme.mainColor : Colors.white,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: SvgPicture.asset(
              'assets/images/uv_lamp.svg',
              // color: (!_isOn || widget._unit.uvLife == -1)
              //     ? AppTheme.deactive
              //     : _uv
              //         ? Colors.white
              //         : Colors.black,
              colorFilter: ColorFilter.mode(
                  (!_isOn || widget._unit.uvLife == -1)
                      ? AppTheme.deactive
                      : _uv
                          ? Colors.white
                          : Colors.black,
                  BlendMode.srcIn),
            ),
          ),
        ),
      ],
    );
  }

  Widget speedIndicator(BoxConstraints constraints) {
    return Container(
      width: constraints.maxHeight * 0.9,
      height: constraints.maxHeight * 0.9,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Stack(
        children: [
          SfRadialGauge(
            animationDuration: 1000,
            enableLoadingAnimation: false,
            axes: [
              RadialAxis(
                maximum: 11,
                minimum: 0,
                interval: 1.0,
                axisLineStyle: AxisLineStyle(
                  cornerStyle: CornerStyle.bothCurve,
                ),
                showLabels: false,
                showTicks: false,
                pointers: <GaugePointer>[
                  RangePointer(
                    enableAnimation: true,
                    value: (_isOn) ? _fanSpeed.toDouble() + 1 : 0,
                    cornerStyle: CornerStyle.bothCurve,
                    color: AppTheme.mainColor,
                  ),
                ],
              ),
            ],
          ),
          Center(
            child: InkWell(
              onTap: () {
                if (widget._com.getConnectionType() == Connection.local) {
                  if (_updateTimer != null) _updateTimer.cancel();
                  tags = tags + 'onOff' + 'uv' + 'boost' + 'sleep';
                  _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);
                  setState(() {
                    _isOn ? _isOn = false : _isOn = true;
                    _isOn ? _fanSpeed = 1 : _fanSpeed = 0;
                    _boost = false;
                    _sleep = false;
                    _uv = false;
                    _auto = true;
                    _sleepDuration = Duration.zero;
                    _boostDuration = Duration.zero;
                    _uvDuration = Duration.zero;
                  });
                  handleSleepTimer();
                  handleBoostTimer();
                  handleUvTimer();
                } else
                  isNotLocalMassage();
              },
              child: Icon(
                Icons.power_settings_new_outlined,
                size: constraints.maxHeight * 0.3,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Text(
              (!_isOn)
                  ? 'OFF'
                  : (_fanSpeed == 0)
                      ? 'L'
                      : (_fanSpeed < 10)
                          ? (_fanSpeed).toInt().toString()
                          : (_fanSpeed == 10)
                              ? 'H'
                              : '?',
              style: TextStyle(
                fontFamily: 'WorkSans',
                fontSize: constraints.maxWidth * 0.15 * 0.6,
                fontWeight: FontWeight.w100,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void pickSleepDuration() {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      backgroundColor: Colors.transparent,
      context: context,
      builder: (BuildContext context) {
        double _screenWidth = MediaQuery.of(context).size.width;
        return Container(
          padding: EdgeInsets.symmetric(horizontal: _isTablet ? _screenWidth * 0.3 : 0),
          height: 260,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.01),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.0),
                topRight: Radius.circular(20.0),
              ),
              color: Colors.white,
            ),
            child: Stack(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFFBCBCBC),
                          fontSize: _isTablet ? _screenWidth * 0.012 : _screenWidth * 0.04,
                        ),
                      ),
                    ),
                    Text(
                      'Pick Duration',
                      style: TextStyle(
                          fontSize: _isTablet ? _screenWidth * 0.015 : _screenWidth * 0.05, fontWeight: FontWeight.w500),
                    ),
                    TextButton(
                      onPressed: () {
                        if (_sleepDuration == Duration.zero) _sleepDuration = Duration(hours: 8);
                        if (_updateTimer != null) _updateTimer.cancel();
                        tags = tags + 'sleep';
                        _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);
                        setState(() {
                          _boost = false;
                          _boostDuration = Duration.zero;
                          _sleep = true;
                          _auto = true;
                        });
                        handleSleepTimer();
                        handleBoostTimer();
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Confirm',
                        style: TextStyle(
                            color: AppTheme.mainColor, fontSize: _isTablet ? _screenWidth * 0.012 : _screenWidth * 0.04),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    alignment: Alignment.topCenter,
                    height: 230,
                    child: CupertinoTimerPicker(
                      onTimerDurationChanged: (dur) => _sleepDuration = dur,
                      mode: CupertinoTimerPickerMode.hm,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void pickBoostDuration() {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      backgroundColor: Colors.transparent,
      context: context,
      builder: (BuildContext context) {
        double _screenWidth = MediaQuery.of(context).size.width;
        return Container(
          padding: EdgeInsets.symmetric(horizontal: _isTablet ? _screenWidth * 0.3 : 0),
          height: 260,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.01),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.0),
                topRight: Radius.circular(20.0),
              ),
              color: Colors.white,
            ),
            child: Stack(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFFBCBCBC),
                          fontSize: _isTablet ? _screenWidth * 0.012 : _screenWidth * 0.04,
                        ),
                      ),
                    ),
                    Text(
                      'Pick Duration',
                      style: TextStyle(
                          fontSize: _isTablet ? _screenWidth * 0.015 : _screenWidth * 0.05, fontWeight: FontWeight.w500),
                    ),
                    TextButton(
                      onPressed: () {
                        if (_boostDuration == Duration.zero) _boostDuration = Duration(hours: 8);
                        if (_updateTimer != null) _updateTimer.cancel();
                        tags = tags + 'boost';
                        _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);
                        setState(() {
                          _sleepDuration = Duration.zero;
                          _sleep = false;
                          _boost = true;
                          _auto = true;
                        });
                        handleSleepTimer();
                        handleBoostTimer();
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Confirm',
                        style: TextStyle(
                            color: AppTheme.mainColor, fontSize: _isTablet ? _screenWidth * 0.012 : _screenWidth * 0.04),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    alignment: Alignment.topCenter,
                    height: 230,
                    child: CupertinoTimerPicker(
                      onTimerDurationChanged: (dur) => _boostDuration = dur,
                      mode: CupertinoTimerPickerMode.hm,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void pickUVDuration() {
    showModalBottomSheet(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      backgroundColor: Colors.transparent,
      context: context,
      builder: (BuildContext context) {
        double _screenWidth = MediaQuery.of(context).size.width;
        return Container(
          padding: EdgeInsets.symmetric(horizontal: _isTablet ? _screenWidth * 0.3 : 0),
          height: 260,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.01),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.0),
                topRight: Radius.circular(20.0),
              ),
              color: Colors.white,
            ),
            child: Stack(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFFBCBCBC),
                          fontSize: _isTablet ? _screenWidth * 0.012 : _screenWidth * 0.04,
                        ),
                      ),
                    ),
                    Text(
                      'Pick Duration',
                      style: TextStyle(
                          fontSize: _isTablet ? _screenWidth * 0.015 : _screenWidth * 0.05, fontWeight: FontWeight.w500),
                    ),
                    TextButton(
                      onPressed: () {
                        if (_uvDuration == Duration.zero) _uvDuration = Duration(hours: 8);
                        if (_updateTimer != null) _updateTimer.cancel();
                        tags = tags + 'uv';
                        _updateTimer = Timer.periodic(Duration(seconds: 3), intervalCallback);
                        setState(() {
                          _uv = true;
                        });
                        print(_uvDuration);
                        handleUvTimer();
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Confirm',
                        style: TextStyle(
                            color: AppTheme.mainColor, fontSize: _isTablet ? _screenWidth * 0.012 : _screenWidth * 0.04),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    alignment: Alignment.topCenter,
                    height: 230,
                    child: CupertinoTimerPicker(
                      onTimerDurationChanged: (dur) => _uvDuration = dur,
                      mode: CupertinoTimerPickerMode.hm,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void intervalCallback(Timer timer) {
    Unit unit = Unit(id: widget._unit.getUnitID());
    unit.setUnitStatus(
      boost: _boostDuration,
      sleep: _sleepDuration,
      uv: _uvDuration,
      fanSpeed: _fanSpeed,
      mode: (!_isOn)
          ? 0
          : (!_auto || _boostDuration != Duration.zero || _sleepDuration != Duration.zero)
              ? 2
              : 1,
    );
    widget._com.setUnitState(unit, tags).then((value) {
      if (mounted) {
        tags = '';
        setState(() {
          _fanSpeed = value;
        });
      }
    });
    timer.cancel();
  }

  void handleSleepTimer() {
    if (_sleepTimer != null) _sleepTimer.cancel();
    if (_sleepDuration != Duration.zero) {
      _sleepTimer = Timer.periodic(_sleepDuration, (timer) {
        _sleepDuration = Duration.zero;
        if (mounted) {
          setState(() {
            _sleep = false;
            Future.delayed(Duration(seconds: 5)).then((value) => widget._update());
          });
        }
        timer.cancel();
      });
    }
  }

  void handleBoostTimer() {
    if (_boostTimer != null) _boostTimer.cancel();
    if (_boostDuration != Duration.zero) {
      _boostTimer = Timer.periodic(_boostDuration, (timer) {
        _boostDuration = Duration.zero;
        if (mounted) {
          setState(() {
            _boost = false;
            Future.delayed(Duration(seconds: 5)).then((value) => widget._update());
          });
        }
        timer.cancel();
      });
    }
  }

  void handleUvTimer() {
    if (_uvTimer != null) _uvTimer.cancel();
    if (_uvDuration != Duration.zero) {
      _uvTimer = Timer.periodic(_uvDuration, (timer) {
        _uvDuration = Duration.zero;
        if (mounted) {
          setState(() {
            _uv = false;
          });
        }
        timer.cancel();
      });
    }
  }

  void isNotLocalMassage() {
    if (!_isShowingBottomMsg) {
      _isShowingBottomMsg = true;
      ScaffoldMessenger.of(context)
          .showSnackBar(
            SnackBar(
              content: Container(
                height: 18,
                alignment: Alignment.center,
                child: Text("Can't change system state"),
              ),
              backgroundColor: Colors.black54.withOpacity(0.8),
            ),
          )
          .closed
          .then((value) => _isShowingBottomMsg = false);
    }
  }
}
