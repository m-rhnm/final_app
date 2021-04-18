import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../theme.dart';

class Chart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: _screenHeight * 0.35,
      child: SfCartesianChart(
        plotAreaBorderWidth: 0,
        primaryXAxis: CategoryAxis(
          //Hide the gridlines of x-axis
          majorGridLines: MajorGridLines(width: 0),
          //Hide the axis line of x-axis
          axisLine: AxisLine(width: 0),
        ),
        primaryYAxis: NumericAxis(),
        // tooltipBehavior: TooltipBehavior(enable: true),
        trackballBehavior:
            TrackballBehavior(enable: true, lineDashArray: [5, 5]),
        // trackballBehavior: TrackballBehavior(enable: true,),
        series: <ColumnSeries<SalesData, String>>[
          ColumnSeries<SalesData, String>(
            dataSource: <SalesData>[
              SalesData('Jan', 35),
              SalesData('Feb', 28),
              SalesData('Mar', 34),
              SalesData('Apr', 32),
              SalesData('May', 40),
              SalesData('Jun', 34),
              SalesData('Jul', 32),
              SalesData('Aug', 40),
              SalesData('Sep', 34),
              SalesData('Oct', 32),
              SalesData('Nov', 40),
              SalesData('Dec', 34),
              SalesData('Jan1', 40),
              SalesData('Feb1', 34),
              SalesData('Mar1', 32),
              SalesData('Apr1', 40),
              SalesData('May1', 34)
            ],
            xValueMapper: (SalesData sales, _) => sales.year,
            yValueMapper: (SalesData sales, _) => sales.sales,
            color: AppTheme.mainColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10.0),
              topRight: Radius.circular(10.0),
            ),
            // enableTooltip: true,
          )
        ],
      ),
    );
  }
}

class SalesData {
  SalesData(this.year, this.sales);
  final String year;
  final double sales;
}
