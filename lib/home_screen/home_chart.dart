import 'package:final_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../sensor_screen/chart.dart';

class HomeChart extends StatelessWidget {
  final List<ChartData> _data;
  const HomeChart(this._data);

  @override
  Widget build(BuildContext context) {
    return Container(
      child: SfCartesianChart(
        plotAreaBorderWidth: 0,
        primaryXAxis: DateTimeAxis(
          visibleMaximum: DateTime.now(),
          visibleMinimum: DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch - 43200000),
          majorGridLines: MajorGridLines(width: 0),
          intervalType: DateTimeIntervalType.hours,
        ),
        title: ChartTitle(text: 'Indoor AQI'),
        primaryYAxis: NumericAxis(
          minimum: 0,
          majorGridLines: MajorGridLines(width: 0.5),
          axisLine: AxisLine(width: 0),
          isVisible: true,
          enableAutoIntervalOnZooming: true,
          anchorRangeToVisiblePoints: true,
          rangePadding: ChartRangePadding.auto,
        ),
        zoomPanBehavior: ZoomPanBehavior(
          enablePanning: true,
          zoomMode: ZoomMode.x,
        ),
        series: <SplineAreaSeries<ChartData, DateTime>>[
          SplineAreaSeries<ChartData, DateTime>(
            animationDuration: 12000000,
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
              '${j.year}/${j.month}/${j.day} ${args.chartPointInfo.chartDataPoint.x.hour}\u205A${args.chartPointInfo.chartDataPoint.x.minute}';
          String valueString = '${args.chartPointInfo.chartDataPoint.y}';
          args.chartPointInfo.label = '$dateTimeString\n$valueString';
        },
      ),
    );
  }
}
