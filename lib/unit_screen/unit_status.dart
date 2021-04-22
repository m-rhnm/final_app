import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

import '../theme.dart';

class UnitStatus extends StatefulWidget {
  @override
  _UnitStatusState createState() => _UnitStatusState();
}

class _UnitStatusState extends State<UnitStatus> {
  bool _auto, _isOn, _sleep, _boost, _uv;
  double _fanSpeed;
  @override
  void initState() {
    _auto = true;
    _isOn = false;
    _sleep = false;
    _boost = false;
    _uv = false;
    _fanSpeed = 0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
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
                        'Unit',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'WorkSans',
                          fontSize: _screenWidth * 0.045,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Column(
                        children: [
                          filterContainer(_screenWidth, 'Filter1', 100),
                          filterContainer(_screenWidth, 'Filter2', 50),
                          filterContainer(_screenWidth, 'Filter3', 0),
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
                  name,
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
                      _auto ? _auto = false : _auto = true;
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
                  _fanSpeed--;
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
                _sleep ? _sleep = false : _sleep = true;
              });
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
                _boost ? _boost = false : _boost = true;
              });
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
                _uv ? _uv = false : _uv = true;
              });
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
                    value: _fanSpeed,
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
                  _isOn ? _isOn = false : _isOn = true;
                  _isOn ? _fanSpeed = 1 : _fanSpeed = 0;
                  _boost = false;
                  _sleep = false;
                  _uv = false;
                  _auto = true;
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
              (_fanSpeed == 0)
                  ? 'OFF'
                  : (_fanSpeed == 1)
                      ? 'L'
                      : (_fanSpeed < 11)
                          ? (_fanSpeed - 1).toInt().toString()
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
}
