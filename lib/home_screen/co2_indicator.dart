import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

import '../theme.dart';

class CO2Indicator extends StatelessWidget {
  final int _value;
  const CO2Indicator({int value}) : _value = value;

  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    return Stack(
      children: [
        Align(
          alignment: Alignment.center,
          child: Container(
            width: _screenHeight * 0.14,
            height: _screenHeight * 0.14,
            child: SfRadialGauge(
              animationDuration: 1000,
              enableLoadingAnimation: false,
              axes: [
                RadialAxis(
                  maximum: 4000,
                  minimum: 0,
                  interval: 1.0,
                  axisLineStyle: AxisLineStyle(
                    cornerStyle: CornerStyle.bothCurve,
                  ),
                  showLabels: false,
                  showTicks: false,
                  pointers: <GaugePointer>[
                    RangePointer(
                      animationDuration: 3000,
                      enableAnimation: true,
                      value: _value.toDouble(),
                      cornerStyle: CornerStyle.bothCurve,
                      color: Colors.green,
                      gradient: SweepGradient(
                        colors: <Color>[
                          Colors.green,
                          if (_value > 400) Colors.lightGreen,
                          if (_value > 800) Colors.yellow,
                          if (_value > 1500) Colors.orange,
                          if (_value > 2500) Colors.red,
                        ],
                        stops: <double>[
                          400 / _value,
                          if (_value > 400) 800 / _value,
                          if (_value > 800) 1500 / _value,
                          if (_value > 1500) 2500 / _value,
                          if (_value > 2500) 4000 / _value,
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: _screenHeight * 0.01),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Column(
                  children: [
                    Text(
                      'ppm',
                      style: TextStyle(
                        fontSize: _screenHeight * 0.015,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    Text(
                      '$_value',
                      style: TextStyle(
                        fontSize: _screenHeight * 0.03,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
                Divider(
                  height: _screenHeight * 0.015,
                  color: Colors.transparent,
                ),
                Text(
                  'CO₂',
                  style: TextStyle(
                    fontSize: _screenHeight * 0.025,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
