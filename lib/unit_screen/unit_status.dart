import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'dart:async';
import 'package:flutter/cupertino.dart';

import '../theme.dart';
import '../device_info.dart';

class UnitStatus extends StatefulWidget {
  final Unit _unit;
  final Communication _com;
  UnitStatus({Unit unit, Communication communication})
      : _unit = unit,
        _com = communication;
  @override
  _UnitStatusState createState() => _UnitStatusState();
}

class _UnitStatusState extends State<UnitStatus> {
  bool _auto, _isOn, _sleep, _boost, _uv;
  int _fanSpeed;

  Duration _sleepDuration = Duration.zero,
      _boostDuration = Duration.zero,
      _uvDuration = Duration.zero;
  Timer _sleepTimer, _boostTimer, _uvTimer;

  Timer _updateTimer;

  @override
  void initState() {
    _auto = (widget._unit.mode == 1);
    _isOn = (widget._unit.mode != 0);
    _sleep = (widget._unit.sleep != Duration.zero);
    _boost = (widget._unit.boost != Duration.zero);
    _uv = (widget._unit.uv != Duration.zero);
    _sleepDuration = widget._unit.sleep;
    _boostDuration = widget._unit.boost;
    _uvDuration = widget._unit.uv;
    _fanSpeed = widget._unit.fanSpeed;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant UnitStatus oldWidget) {
    setState(() {
      _auto = (widget._unit.mode == 0);
      _isOn = (widget._unit.fanSpeed != 0);
      _sleep = (widget._unit.sleep != Duration.zero);
      _boost = (widget._unit.boost != Duration.zero);
      _uv = (widget._unit.uv != Duration.zero);
      _sleepDuration = widget._unit.sleep;
      _boostDuration = widget._unit.boost;
      _uvDuration = widget._unit.uv;
      _fanSpeed = widget._unit.fanSpeed;
    });
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    if (_updateTimer != null) _updateTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: _screenWidth * 0.03),
      child: Container(
        width: _screenWidth * 0.94,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.0),
          color: AppTheme.mainColor,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: AspectRatio(
          aspectRatio: 2,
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
                      AutoSizeText(
                        widget._unit.getUnitTitle(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'WorkSans',
                          fontSize: _screenWidth * 0.045,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Column(
                        children: [
                          filterContainer(
                              _screenWidth, 'Filter1', widget._unit.filter1),
                          filterContainer(
                              _screenWidth, 'Filter2', widget._unit.filter2),
                          filterContainer(
                              _screenWidth, 'Filter3', widget._unit.filter3),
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
                ),
                child: LayoutBuilder(builder: actuators),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget filterContainer(double width, String name, int value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Container(
        width: width * 0.9 * 0.3 * 0.7,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.0),
        ),
        child: AspectRatio(
          aspectRatio: 4,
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
                    color: Color(0xFF000000 +
                        (((100 - value) * 2.55).toInt() << 16) +
                        ((value * 2.55).toInt() << 8)),
                  ),
                ),
                Text(
                  '$name',
                  style: TextStyle(
                    fontFamily: 'WorkSans',
                    fontSize: width * 0.035,
                  ),
                ),
              ],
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
        speedController(constraints),
        speedIndicator(constraints),
        controlKeys(constraints),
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
              if (!_auto && _fanSpeed < 11) {
                setState(() {
                  if (_updateTimer != null) _updateTimer.cancel();
                  _updateTimer =
                      Timer.periodic(Duration(seconds: 3), intervalCallback);
                  _fanSpeed++;
                });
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
              overlayColor: MaterialStateColor.resolveWith(
                  (states) => AppTheme.mainColor),
            ),
            onPressed: _isOn
                ? () {
                    setState(() {
                      if (_updateTimer != null) _updateTimer.cancel();
                      _updateTimer = Timer.periodic(
                          Duration(seconds: 3), intervalCallback);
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
                  }
                : null,
            child: Text(
              _auto ? 'A' : 'M',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: _auto
                      ? constraints.maxWidth * 0.15 * 0.8
                      : constraints.maxWidth * 0.15 * 0.6,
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
              if (!_auto && _fanSpeed > 1) {
                setState(() {
                  if (_updateTimer != null) _updateTimer.cancel();
                  _updateTimer =
                      Timer.periodic(Duration(seconds: 3), intervalCallback);
                  _fanSpeed--;
                  print(_fanSpeed);
                });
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
          onTap: () {
            if (_isOn) {
              setState(() {
                if (_updateTimer != null) _updateTimer.cancel();
                _updateTimer =
                    Timer.periodic(Duration(seconds: 3), intervalCallback);
                if (_sleep) {
                  _sleep = false;
                  _sleepDuration = Duration.zero;
                } else {
                  _boost = false;
                  _fanSpeed = 1;
                  _sleepDuration = Duration(hours: 8);
                  _sleep = true;
                  _auto = true;
                }
              });
            }
          },
          onLongPress: () {
            if (_isOn) {
              pickSleepDuration();
            }
          },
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
              color: !_isOn
                  ? AppTheme.deactive
                  : _sleep
                      ? Colors.white
                      : Colors.black,
            ),
          ),
        ),
        InkWell(
          onTap: () {
            if (_isOn) {
              setState(() {
                if (_updateTimer != null) _updateTimer.cancel();
                _updateTimer =
                    Timer.periodic(Duration(seconds: 3), intervalCallback);
                if (_boost) {
                  _boost = false;
                  _boostDuration = Duration.zero;
                } else {
                  _boostDuration = Duration(hours: 8);
                  _sleep = false;
                  _fanSpeed = 11;
                  _boost = true;
                  _auto = true;
                }
              });
            }
          },
          onLongPress: () {
            if (_isOn) {
              pickBoostDuration();
            }
          },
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
              color: !_isOn
                  ? AppTheme.deactive
                  : _boost
                      ? Colors.white
                      : Colors.black,
            ),
          ),
        ),
        InkWell(
          onTap: () {
            if (_isOn) {
              setState(() {
                if (_updateTimer != null) _updateTimer.cancel();
                _updateTimer =
                    Timer.periodic(Duration(seconds: 3), intervalCallback);

                if (_uv) {
                  _uv = false;
                  _uvDuration = Duration.zero;
                } else {
                  _uvDuration = Duration(minutes: 8);
                  _uv = true;
                }
              });
            }
          },
          onLongPress: () {
            if (_isOn) {
              pickUVDuration();
            }
          },
          child: Container(
            padding: EdgeInsets.all(constraints.maxHeight * 0.03),
            width: constraints.maxHeight * 0.22,
            height: constraints.maxHeight * 0.22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7.0),
              color: (_uv && _isOn) ? AppTheme.mainColor : Colors.white,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: SvgPicture.asset(
              'assets/images/uv_lamp.svg',
              color: !_isOn
                  ? AppTheme.deactive
                  : _uv
                      ? Colors.white
                      : Colors.black,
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
                setState(() {
                  if (_updateTimer != null) _updateTimer.cancel();
                  _updateTimer =
                      Timer.periodic(Duration(seconds: 3), intervalCallback);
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
                          : 'H',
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
      context: context,
      builder: (BuildContext context) {
        double _screenWidth = MediaQuery.of(context).size.width;
        return Container(
          height: 260,
          width: double.infinity,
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
                        fontSize: _screenWidth * 0.04,
                      ),
                    ),
                  ),
                  Text(
                    'Pick Duration',
                    style: TextStyle(
                        fontSize: _screenWidth * 0.05,
                        fontWeight: FontWeight.w500),
                  ),
                  TextButton(
                    onPressed: () {
                      _sleepTimer =
                          Timer.periodic(Duration(minutes: 1), (timer) {
                        setState(() {
                          _sleepDuration -= Duration(minutes: 1);
                          if (_sleepDuration == Duration.zero) {
                            _sleep = false;
                            timer.cancel();
                          }
                        });
                      });
                      if (_sleepDuration == Duration.zero)
                        _sleepDuration = Duration(hours: 8);
                      setState(() {
                        if (_updateTimer != null) _updateTimer.cancel();
                        _updateTimer = Timer.periodic(
                            Duration(seconds: 3), intervalCallback);
                        _sleep = true;
                      });
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Confirm',
                      style: TextStyle(
                          color: Color(0xFF54D2C3),
                          fontSize: _screenWidth * 0.04),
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
      context: context,
      builder: (BuildContext context) {
        double _screenWidth = MediaQuery.of(context).size.width;
        return Container(
          height: 260,
          width: double.infinity,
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
                        fontSize: _screenWidth * 0.04,
                      ),
                    ),
                  ),
                  Text(
                    'Pick Duration',
                    style: TextStyle(
                        fontSize: _screenWidth * 0.05,
                        fontWeight: FontWeight.w500),
                  ),
                  TextButton(
                    onPressed: () {
                      _boostTimer =
                          Timer.periodic(Duration(minutes: 1), (timer) {
                        setState(() {
                          _boostDuration -= Duration(minutes: 1);
                          if (_boostDuration == Duration.zero) {
                            _boost = false;
                            timer.cancel();
                          }
                        });
                      });
                      if (_boostDuration == Duration.zero)
                        _boostDuration = Duration(hours: 8);
                      setState(() {
                        if (_updateTimer != null) _updateTimer.cancel();
                        _updateTimer = Timer.periodic(
                            Duration(seconds: 3), intervalCallback);
                        _boost = true;
                      });
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Confirm',
                      style: TextStyle(
                          color: Color(0xFF54D2C3),
                          fontSize: _screenWidth * 0.04),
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
      context: context,
      builder: (BuildContext context) {
        double _screenWidth = MediaQuery.of(context).size.width;
        return Container(
          height: 260,
          width: double.infinity,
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
                        fontSize: _screenWidth * 0.04,
                      ),
                    ),
                  ),
                  Text(
                    'Pick Duration',
                    style: TextStyle(
                        fontSize: _screenWidth * 0.05,
                        fontWeight: FontWeight.w500),
                  ),
                  TextButton(
                    onPressed: () {
                      _uvTimer = Timer.periodic(Duration(minutes: 1), (timer) {
                        setState(() {
                          _uvDuration -= Duration(minutes: 1);
                          if (_uvDuration == Duration.zero) {
                            _uv = false;
                            timer.cancel();
                          }
                        });
                      });
                      if (_uvDuration == Duration.zero)
                        _uvDuration = Duration(hours: 8);
                      setState(() {
                        if (_updateTimer != null) _updateTimer.cancel();
                        _updateTimer = Timer.periodic(
                            Duration(seconds: 3), intervalCallback);
                        _uv = true;
                      });
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Confirm',
                      style: TextStyle(
                          color: Color(0xFF54D2C3),
                          fontSize: _screenWidth * 0.04),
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
      mode: (_auto) ? 0 : 1,
    );
    widget._com.setUnitState(unit);
    timer.cancel();
  }
}
