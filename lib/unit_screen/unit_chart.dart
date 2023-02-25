import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../sensor_screen/chart.dart';
import '../theme.dart';

class UnitChart extends StatelessWidget {
  final List<ChartData> _data;
  final bool _loading;
  const UnitChart(this._data, this._loading);

  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return Container(
      child: _loading || _data.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(10.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.deactive,
                  borderRadius: BorderRadius.circular(20.0),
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
                autoScrollingDelta: 12,
                autoScrollingDeltaType: DateTimeIntervalType.hours,
                autoScrollingMode: AutoScrollingMode.end,
                majorGridLines: MajorGridLines(width: 0),
                intervalType: DateTimeIntervalType.hours,
                isVisible: true,
                enableAutoIntervalOnZooming: true,
                interval: 4.0,
              ),
              title: ChartTitle(text: 'Fan Speed', textStyle: TextStyle(fontSize: 12)),
              primaryYAxis: NumericAxis(
                maximum: 12,
                minimum: 0,
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                isVisible: false,
                enableAutoIntervalOnZooming: false,
                anchorRangeToVisiblePoints: false,
                zoomFactor: 1,
              ),
              zoomPanBehavior: ZoomPanBehavior(
                enablePanning: true,
              ),
              series: <SplineSeries<ChartData, DateTime>>[
                SplineSeries<ChartData, DateTime>(
                  dataSource: _data,
                  xValueMapper: (ChartData data, _) => data.time,
                  yValueMapper: (ChartData data, _) => data.value != null
                      ? (data.value == 11)
                          ? 0
                          : data.value + 1
                      : 0,
                  splineType: SplineType.monotonic,
                  color: Colors.lightBlue,
                  isVisible: true,
                  width: 3,
                ),
              ],
              trackballBehavior: TrackballBehavior(enable: true, lineDashArray: [5, 5], hideDelay: 2.0),
              onTrackballPositionChanging: (args) {
                Jalali j = Jalali.fromDateTime(args.chartPointInfo.chartDataPoint.x);
                String dateTimeString;
                dateTimeString =
                    '${j.year}/${j.month}/${j.day} ${args.chartPointInfo.chartDataPoint.x.hour.toString().padLeft(2, '0')}\u205A${args.chartPointInfo.chartDataPoint.x.minute.toString().padLeft(2, '0')}';
                String valueString = (args.chartPointInfo.chartDataPoint.y == 0)
                    ? 'OFF'
                    : (args.chartPointInfo.chartDataPoint.y == 1)
                        ? 'L'
                        : (args.chartPointInfo.chartDataPoint.y < 11)
                            ? (args.chartPointInfo.chartDataPoint.y).toInt().toString()
                            : (args.chartPointInfo.chartDataPoint.y == 11)
                                ? 'H'
                                : '?';
                args.chartPointInfo.label = '$dateTimeString\n$valueString';
              },
            ),
    );
  }
}
