import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../theme.dart';
import '../defines.dart';

class Chart extends StatelessWidget {
  final Defines _defines = Defines();
  final ChartScale _chartScale;

  Chart(this._chartScale);
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: _screenHeight * 0.35,
      child: SfCartesianChart(
        plotAreaBorderWidth: 0,
        primaryXAxis: DateTimeAxis(
          majorGridLines: MajorGridLines(width: 0),
          axisLine: AxisLine(width: 0),
          intervalType: (_chartScale == ChartScale.daily)
              ? DateTimeIntervalType.days
              : (_chartScale == ChartScale.hourly)
                  ? DateTimeIntervalType.hours
                  : DateTimeIntervalType.months,
        ),
        primaryYAxis: NumericAxis(),
        zoomPanBehavior: ZoomPanBehavior(
          enablePanning: true,
        ),
        series: <ColumnSeries<ChartData, DateTime>>[
          ColumnSeries<ChartData, DateTime>(
            dataSource: <ChartData>[
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618903120000), 35),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618906120000), 45),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618908120000), 65),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618909120000), 80),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618912120000), 105),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618915120000), 28),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618918120000), 69),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618921120000), 120),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618924120000), 180),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618927120000), 230),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618936120000), 245),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618939120000), 300),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618942120000), 250),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618945120000), 221),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618948120000), 150),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618951120000), 110),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618954120000), 80),
              ChartData(
                  DateTime.fromMillisecondsSinceEpoch(1618957120000), 168),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618960120000), 53),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618963120000), 34),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618966120000), 40),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618969120000), 34),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618972120000), 36),
              ChartData(DateTime.fromMillisecondsSinceEpoch(1618975120000), 80),
            ],
            xValueMapper: (ChartData data, _) => data.time,
            yValueMapper: (ChartData data, _) => data.value,
            pointColorMapper: (ChartData data, _) {
              if (data.value < _defines.aqiRefrence['levels']['good']) {
                return Color(_defines.aqiRefrence['color']['good']);
              } else if (data.value <
                  _defines.aqiRefrence['levels']['moderate']) {
                return Color(_defines.aqiRefrence['color']['moderate']);
              } else if (data.value <
                  _defines.aqiRefrence['levels']['sensitive']) {
                return Color(_defines.aqiRefrence['color']['sensitive']);
              } else if (data.value <
                  _defines.aqiRefrence['levels']['unhealthy']) {
                return Color(_defines.aqiRefrence['color']['unhealthy']);
              } else if (data.value <
                  _defines.aqiRefrence['levels']['veryUnhealthy']) {
                return Color(_defines.aqiRefrence['color']['veryUnhealthy']);
              } else if (data.value <
                  _defines.aqiRefrence['levels']['hazardous']) {
                return Color(_defines.aqiRefrence['color']['hazardous']);
              }
              return Colors.grey;
            },
            color: AppTheme.mainColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10.0),
              topRight: Radius.circular(10.0),
            ),
          )
        ],
        trackballBehavior: TrackballBehavior(
            enable: true, lineDashArray: [5, 5], hideDelay: 2.0),
        onTrackballPositionChanging: (args) {
          Jalali j = Jalali.fromDateTime(args.chartPointInfo.chartDataPoint.x);
          String dateTimeString;
          if (_chartScale == ChartScale.daily) {
            dateTimeString = '${j.year}/${j.month}/${j.day}';
          } else if (_chartScale == ChartScale.hourly) {
            dateTimeString =
                '${j.year}/${j.month}/${j.day} ${args.chartPointInfo.chartDataPoint.x.hour}\u205A${args.chartPointInfo.chartDataPoint.x.minute}';
          } else if (_chartScale == ChartScale.weekly) {
            dateTimeString = '${j.year}/${j.month}/${j.day}';
          }
          args.chartPointInfo.label =
              '$dateTimeString\n${args.chartPointInfo.chartDataPoint.y}';
        },
      ),
    );
  }
}

class ChartData {
  ChartData(this.time, this.value);
  final DateTime time;
  final int value;
}

enum ChartScale { weekly, daily, hourly }
