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
  final bool _loading;
  Chart(this._chartScale, this._data, this._sensorType, this._loading);
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: _screenHeight * 0.35,
      child: _loading || _data.isEmpty
          ? Padding(
              padding: EdgeInsets.all(_screenHeight * 0.02),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(_screenHeight * 0.02),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: _screenHeight * 0.03,
                      width: _screenHeight * 0.03,
                      child: _data.isEmpty && !_loading
                          ? Icon(
                              Icons.warning_rounded,
                              color: Colors.white,
                            )
                          : CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: _screenHeight * 0.005,
                            ),
                    ),
                    VerticalDivider(color: AppTheme.deactive),
                    Text(
                      _data.isEmpty && !_loading ? 'Failed to load chart!' : 'Loading...',
                      style: TextStyle(color: Colors.white, fontSize: _screenHeight * 0.02),
                    ),
                  ],
                ),
              ),
            )
          : SfCartesianChart(
              enableAxisAnimation: true,
              plotAreaBorderWidth: 0,
              primaryXAxis: DateTimeAxis(
                autoScrollingDelta: (_chartScale == ChartScale.hourly)
                    ? 24
                    : (_chartScale == ChartScale.daily)
                        ? 576
                        : 4032,
                autoScrollingDeltaType: DateTimeIntervalType.hours,
                autoScrollingMode: AutoScrollingMode.end,
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                intervalType: (_chartScale == ChartScale.daily)
                    ? DateTimeIntervalType.days
                    : (_chartScale == ChartScale.hourly)
                        ? DateTimeIntervalType.hours
                        : DateTimeIntervalType.months,
                isVisible: true,
                enableAutoIntervalOnZooming: true,
                interval: 4.0,
              ),
              primaryYAxis: NumericAxis(
                rangePadding: ChartRangePadding.normal,
                anchorRangeToVisiblePoints: true,
                autoScrollingMode: AutoScrollingMode.end,
              ),
              zoomPanBehavior: ZoomPanBehavior(enablePanning: true, zoomMode: ZoomMode.x),
              series: (_sensorType == 'AQI' ||
                      _sensorType == 'Pm2.5' ||
                      _sensorType == 'Pm10' ||
                      _sensorType == 'Pm1' ||
                      _sensorType == 'VOC')
                  ? <ColumnSeries<ChartData, DateTime>>[
                      ColumnSeries<ChartData, DateTime>(
                        dataSource: _data,
                        xValueMapper: (ChartData data, _) => data.time,
                        yValueMapper: (ChartData data, _) => (_sensorType == 'VOC')
                            ? data.value + 1
                            : (data.value == -1)
                                ? null
                                : data.value,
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
                          } else if (_sensorType == 'VOC') {
                            if (data.value == 0) {
                              return Color(_defines.aqiRefrence['color']['good']);
                            } else if (data.value == 1) {
                              return Color(_defines.aqiRefrence['color']['moderate']);
                            } else if (data.value == 2) {
                              return Color(_defines.aqiRefrence['color']['sensitive']);
                            } else if (data.value == 3) {
                              return Color(_defines.aqiRefrence['color']['unhealthy']);
                            }
                          }
                          return AppTheme.mainColor;
                        },
                        color: AppTheme.mainColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(10.0),
                          topRight: Radius.circular(10.0),
                        ),
                        emptyPointSettings: EmptyPointSettings(
                          borderWidth: 1,
                          borderColor: AppTheme.deactive,
                          mode: EmptyPointMode.zero,
                          color: AppTheme.deactive,
                        ),
                      )
                    ]
                  : <SplineSeries<ChartData, DateTime>>[
                      SplineSeries<ChartData, DateTime>(
                        dataSource: _data,
                        xValueMapper: (ChartData data, _) => data.time,
                        // ignore: missing_return
                        yValueMapper: (ChartData data, _) => (data.value == -1) ? null : data.value,
                        color: AppTheme.mainColor,
                        markerSettings: MarkerSettings(
                          isVisible: true,
                          color: AppTheme.mainColor,
                          borderWidth: 0,
                        ),
                        splineType: SplineType.monotonic,
                        emptyPointSettings: EmptyPointSettings(
                          borderWidth: 1,
                          borderColor: AppTheme.deactive,
                          mode: EmptyPointMode.average,
                          color: AppTheme.deactive,
                        ),
                      ),
                    ],
              trackballBehavior: TrackballBehavior(enable: true, lineDashArray: [5, 5], hideDelay: 2.0),
              onTrackballPositionChanging: (args) {
                Jalali j = Jalali.fromDateTime(args.chartPointInfo.chartDataPoint.x);
                String dateTimeString;
                if (_chartScale == ChartScale.daily) {
                  dateTimeString = '${j.year}/${j.month}/${j.day}';
                } else if (_chartScale == ChartScale.hourly) {
                  dateTimeString =
                      '${j.year}/${j.month}/${j.day} ${args.chartPointInfo.chartDataPoint.x.hour.toString().padLeft(2, '0')}\u205A${args.chartPointInfo.chartDataPoint.x.minute.toString().padLeft(2, '0')}';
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
  ChartData(this.time, this.value, {this.secondValue});
  final DateTime time;
  final int value;
  final int secondValue;
}

enum ChartScale { weekly, daily, hourly }
