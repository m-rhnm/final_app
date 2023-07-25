import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

import '../theme.dart';

class TempHumIndicator extends StatelessWidget {
  final int inHum, inTemp;
  const TempHumIndicator(this.inHum, this.inTemp);

  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.01, vertical: _screenHeight * 0.01),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SvgPicture.asset(
                'assets/images/temperature.svg',
                // color: Colors.black,
                colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
                height: _screenHeight / 35,
              ),
              Text('$inTemp °C'),
              Container(
                width: _screenWidth * 0.15,
                child: SfLinearGauge(
                  minimum: -20,
                  maximum: 60,
                  majorTickStyle: LinearTickStyle(thickness: 1),
                  // minorTickStyle: LinearTickStyle(thickness: 0),
                  // showLabels: false,
                  // showTicks: false,
                  axisTrackStyle: LinearAxisTrackStyle(thickness: 1),
                  axisLabelStyle: TextStyle(fontSize: _screenHeight * 0.012, color: Colors.black),
                  barPointers: [
                    LinearBarPointer(
                      value: inTemp.toDouble(),
                      edgeStyle: LinearEdgeStyle.endCurve,
                      color: AppTheme.mainColor,
                      thickness: 10,
                      enableAnimation: true,
                      animationDuration: 3000,
                      // shaderCallback: (Rect bounds) {
                      //   return LinearGradient(colors: [
                      //     Colors.lightBlue[300],
                      //     Colors.red[300],
                      //   ], stops: <double>[
                      //     25 / inTemp,
                      //     1.5,
                      //   ]).createShader(bounds);
                      // },
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SvgPicture.asset(
                'assets/images/water.svg',
                // color: Colors.black,
                colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
                height: _screenHeight / 43,
              ),
              Text('$inHum %'),
              Container(
                width: _screenWidth * 0.15,
                child: SfLinearGauge(
                  minimum: 0,
                  maximum: 99,
                  majorTickStyle: LinearTickStyle(thickness: 1),
                  // minorTickStyle: LinearTickStyle(thickness: 0),
                  // showLabels: false,
                  // showTicks: false,
                  axisTrackStyle: LinearAxisTrackStyle(thickness: 1),
                  axisLabelStyle: TextStyle(fontSize: _screenHeight * 0.012, color: Colors.black),
                  barPointers: [
                    LinearBarPointer(
                      value: inHum.toDouble(),
                      edgeStyle: LinearEdgeStyle.endCurve,
                      color: AppTheme.mainColor,
                      thickness: 10,
                      enableAnimation: true,
                      animationDuration: 3000,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
