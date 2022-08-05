import 'package:final_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../sensor_screen/chart.dart';

class HomeChart extends StatelessWidget {
  final List<ChartData> _data;
  final bool _loading;
  const HomeChart(this._data, this._loading);

  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return Container(
      child: _loading || _data.isEmpty
          ? Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.deactive,
                borderRadius: BorderRadius.circular(_screenHeight * 0.03),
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
            )
          : Column(
              children: [
                Container(
                  padding: EdgeInsets.only(top: 5.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: _screenHeight * 0.015,
                        height: _screenHeight * 0.015,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.mainColor),
                      ),
                      VerticalDivider(
                        width: 5.0,
                      ),
                      Text(
                        'Indoor AQI',
                        style: TextStyle(fontSize: _screenHeight * 0.02),
                      ),
                      VerticalDivider(),
                      Container(
                        width: _screenHeight * 0.015,
                        height: _screenHeight * 0.015,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.red[700]),
                      ),
                      VerticalDivider(
                        width: 5.0,
                      ),
                      Text(
                        'Outdoor AQI',
                        style: TextStyle(fontSize: _screenHeight * 0.02),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SfCartesianChart(
                    enableAxisAnimation: true,
                    plotAreaBorderWidth: 0,
                    primaryXAxis: DateTimeAxis(
                      autoScrollingDelta: 24,
                      autoScrollingDeltaType: DateTimeIntervalType.hours,
                      autoScrollingMode: AutoScrollingMode.end,
                      majorGridLines: MajorGridLines(width: 0),
                      axisLine: AxisLine(width: 0),
                      intervalType: DateTimeIntervalType.hours,
                    ),
                    primaryYAxis: NumericAxis(
                      minimum: 0,
                      majorGridLines: MajorGridLines(width: 0.5),
                      axisLine: AxisLine(width: 0),
                      anchorRangeToVisiblePoints: true,
                      rangePadding: ChartRangePadding.normal,
                    ),
                    zoomPanBehavior: ZoomPanBehavior(
                      enablePanning: true,
                      zoomMode: ZoomMode.x,
                    ),
                    series: <SplineAreaSeries<ChartData, DateTime>>[
                      SplineAreaSeries<ChartData, DateTime>(
                        dataSource: _data,
                        xValueMapper: (ChartData data, _) => data.time,
                        yValueMapper: (ChartData data, _) => data.value,
                        splineType: SplineType.monotonic,
                        cardinalSplineTension: 1,
                        borderColor: AppTheme.mainColor,
                        borderWidth: 2,
                        color: AppTheme.mainColor.withOpacity(0.2),
                        isVisible: true,
                        // borderGradient: LinearGradient(colors: [
                        //   Colors.lightBlue,
                        //   Colors.lightBlue.withOpacity(0.1),
                        // ]),
                        // width: 3,
                      ),
                    ],
                    trackballBehavior: TrackballBehavior(enable: true, lineDashArray: [5, 5], hideDelay: 2.0),
                    onTrackballPositionChanging: (args) {
                      Jalali j = Jalali.fromDateTime(args.chartPointInfo.chartDataPoint.x);
                      String dateTimeString;
                      dateTimeString =
                          '${j.year}/${j.month}/${j.day} ${args.chartPointInfo.chartDataPoint.x.hour.toString().padLeft(2, '0')}\u205A${args.chartPointInfo.chartDataPoint.x.minute.toString().padLeft(2, '0')}';
                      String valueString = '${args.chartPointInfo.chartDataPoint.y}';
                      args.chartPointInfo.label = '$dateTimeString\n$valueString';
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
