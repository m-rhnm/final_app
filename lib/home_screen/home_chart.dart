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
          : SfCartesianChart(
              enableAxisAnimation: true,
              plotAreaBorderWidth: 0,
              primaryXAxis: DateTimeAxis(
                autoScrollingDelta: 24,
                autoScrollingDeltaType: DateTimeIntervalType.hours,
                autoScrollingMode: AutoScrollingMode.end,
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                intervalType: DateTimeIntervalType.hours,
                isVisible: true,
                enableAutoIntervalOnZooming: true,
                interval: 4.0,
              ),
              primaryYAxis: NumericAxis(
                majorGridLines: MajorGridLines(width: 0.5),
                anchorRangeToVisiblePoints: true,
                autoScrollingMode: AutoScrollingMode.end,
                rangePadding: ChartRangePadding.normal,
              ),
              zoomPanBehavior: ZoomPanBehavior(
                enablePanning: true,
                zoomMode: ZoomMode.x,
              ),
              legend: Legend(
                isVisible: true,
                position: LegendPosition.top,
                height: '0%',
                alignment: ChartAlignment.far,
                orientation: LegendItemOrientation.horizontal,
                isResponsive: true,
                offset: Offset(_screenHeight * 0.17, 10.0),
                toggleSeriesVisibility: true,
              ),
              title: ChartTitle(
                text: 'AQI',
                textStyle: TextStyle(fontSize: _screenHeight * 0.02),
              ),
              series: <SplineAreaSeries<ChartData, DateTime>>[
                SplineAreaSeries<ChartData, DateTime>(
                  dataSource: _data,
                  xValueMapper: (ChartData data, _) => data.time,
                  yValueMapper: (ChartData data, _) => data.secondValue == -1 ? null : data.secondValue,
                  splineType: SplineType.monotonic,
                  cardinalSplineTension: 1,
                  borderColor: AppTheme.invertColor,
                  borderWidth: 2,
                  color: AppTheme.invertColor.withOpacity(0.1),
                  legendIconType: LegendIconType.circle,
                  legendItemText: 'Outdoor',
                  emptyPointSettings: EmptyPointSettings(
                    mode: EmptyPointMode.average,
                  ),
                ),
                SplineAreaSeries<ChartData, DateTime>(
                    dataSource: _data,
                    xValueMapper: (ChartData data, _) => data.time,
                    yValueMapper: (ChartData data, _) => data.value == -1 ? null : data.value,
                    splineType: SplineType.monotonic,
                    cardinalSplineTension: 1,
                    borderColor: AppTheme.mainColor,
                    borderWidth: 2,
                    color: AppTheme.mainColor.withOpacity(0.3),
                    legendIconType: LegendIconType.circle,
                    legendItemText: 'Indoor'),
              ],
              trackballBehavior: TrackballBehavior(
                enable: true,
                lineDashArray: [5, 5],
                hideDelay: 2.0,
              ),
              onTrackballPositionChanging: (args) {
                Jalali j = Jalali.fromDateTime(args.chartPointInfo.chartDataPoint.x);
                String dateTimeString;
                dateTimeString =
                    '${j.year}/${j.month}/${j.day} ${args.chartPointInfo.chartDataPoint.x.hour.toString().padLeft(2, '0')}\u205A${args.chartPointInfo.chartDataPoint.x.minute.toString().padLeft(2, '0')}';
                String valueString = '${args.chartPointInfo.chartDataPoint.y.round()}';
                args.chartPointInfo.label = '$dateTimeString\n$valueString';
                args.chartPointInfo.seriesRendererDetails.seriesColor =
                    args.chartPointInfo.seriesIndex == 1 ? AppTheme.mainColor : AppTheme.invertColor;
              },
            ),
    );
  }
}
