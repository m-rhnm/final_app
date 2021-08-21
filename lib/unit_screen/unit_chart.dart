import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../sensor_screen/chart.dart';

class UnitChart extends StatelessWidget {
  final List<ChartData> _data;
  const UnitChart(this._data);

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
            animationDuration: 12000000,
            dataSource: _data,
            xValueMapper: (ChartData data, _) => data.time,
            yValueMapper: (ChartData data, _) => (data.value == 11) ? 0 : data.value + 1,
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
              '${j.year}/${j.month}/${j.day} ${args.chartPointInfo.chartDataPoint.x.hour}\u205A${args.chartPointInfo.chartDataPoint.x.minute}';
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
