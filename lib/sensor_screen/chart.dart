import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../theme.dart';
import '../defines.dart';

class Chart extends StatelessWidget {
  final Defines _defines = Defines();
  final ChartScale _chartScale;
  final List<ChartData> _data;
  final String _sensorType;
  Chart(this._chartScale, this._data, this._sensorType);
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    print(_chartScale);
    return Container(
      height: _screenHeight * 0.35,
      child: SfCartesianChart(
        enableAxisAnimation: true,
        plotAreaBorderWidth: 0,
        primaryXAxis: DateTimeAxis(
          visibleMaximum: DateTime.now(),
          visibleMinimum: (_data.isNotEmpty)
              ? ((_chartScale == ChartScale.hourly)
                  ? DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch - 86400000)
                  : (_chartScale == ChartScale.daily)
                      ? DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch - 2073600000)
                      : DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch - 14515200000))
              : DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch - 86400000),
          majorGridLines: MajorGridLines(width: 0),
          axisLine: AxisLine(width: 0),
          intervalType: (_chartScale == ChartScale.daily)
              ? DateTimeIntervalType.days
              : (_chartScale == ChartScale.hourly)
                  ? DateTimeIntervalType.hours
                  : DateTimeIntervalType.months,
        ),
        primaryYAxis: NumericAxis(minimum: 0, rangePadding: ChartRangePadding.auto),
        zoomPanBehavior: ZoomPanBehavior(enablePanning: true, zoomMode: ZoomMode.x),
        series: <ColumnSeries<ChartData, DateTime>>[
          ColumnSeries<ChartData, DateTime>(
            animationDuration: 10,
            dataSource: _data,
            xValueMapper: (ChartData data, _) => data.time,
            yValueMapper: (ChartData data, _) => data.value,
            pointColorMapper: (ChartData data, _) {
              if (_sensorType == 'AQI') {
                if (data.value < _defines.aqiRefrence['levels']['good']) {
                  return Color(_defines.aqiRefrence['color']['good']);
                } else if (data.value < _defines.aqiRefrence['levels']['moderate']) {
                  return Color(_defines.aqiRefrence['color']['moderate']);
                } else if (data.value < _defines.aqiRefrence['levels']['sensitive']) {
                  return Color(_defines.aqiRefrence['color']['sensitive']);
                } else if (data.value < _defines.aqiRefrence['levels']['unhealthy']) {
                  return Color(_defines.aqiRefrence['color']['unhealthy']);
                } else if (data.value < _defines.aqiRefrence['levels']['veryUnhealthy']) {
                  return Color(_defines.aqiRefrence['color']['veryUnhealthy']);
                } else if (data.value < _defines.aqiRefrence['levels']['hazardous']) {
                  return Color(_defines.aqiRefrence['color']['hazardous']);
                }
              }
              return AppTheme.mainColor;
            },
            color: AppTheme.mainColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10.0),
              topRight: Radius.circular(10.0),
            ),
          )
        ],
        trackballBehavior: TrackballBehavior(enable: true, lineDashArray: [5, 5], hideDelay: 2.0),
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
          args.chartPointInfo.label = '$dateTimeString\n${args.chartPointInfo.chartDataPoint.y}';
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
