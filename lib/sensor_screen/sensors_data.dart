import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme.dart';
import '../device_info.dart';
import '../defines.dart';

class SensorsData extends StatefulWidget {
  final Sensor sensor;
  final Function selectionCallback;
  final bool isLoading;
  SensorsData({this.sensor, this.selectionCallback, this.isLoading});
  @override
  _SensorsDataState createState() => _SensorsDataState();
}

class _SensorsDataState extends State<SensorsData> {
  int _selectedSensor;
  bool _isTablet = false;
  @override
  void initState() {
    _selectedSensor = 0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    _isTablet = Defines.checkisTablet(context);
    return !_isTablet
        ? Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.04, vertical: 0.0),
              child: widget.isLoading
                  ? Shimmer.fromColors(
                      baseColor: Colors.grey[200],
                      highlightColor: Colors.white,
                      child: GridView.count(
                        padding: EdgeInsets.only(
                          left: _screenWidth * 0.03,
                          right: _screenWidth * 0.03,
                          bottom: _screenHeight * 0.1,
                        ),
                        crossAxisCount: 2,
                        childAspectRatio: 2.4,
                        crossAxisSpacing: _screenWidth * 0.03,
                        children: List.generate(
                          8,
                          (index) => Padding(
                            padding: EdgeInsets.only(
                              bottom: _screenWidth * 0.01,
                              top: _screenWidth * 0.015,
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.02),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15.0),
                                border: Border.all(
                                  color: (_selectedSensor == index) ? AppTheme.mainColor : Colors.white,
                                  width: 1,
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: (_selectedSensor == index) ? AppTheme.mainColor : Colors.black.withOpacity(0.1),
                                    blurRadius: 5,
                                  ),
                                ],
                              ),
                              child: sensorNameValue(index, _screenHeight),
                            ),
                          ),
                        ),
                      ),
                    )
                  : GridView.count(
                      padding: EdgeInsets.only(
                        left: _screenWidth * 0.03,
                        right: _screenWidth * 0.03,
                        bottom: _screenHeight * 0.1,
                      ),
                      crossAxisCount: 2,
                      childAspectRatio: 2.4,
                      crossAxisSpacing: _screenWidth * 0.03,
                      children: List.generate(
                        8,
                        (index) => Padding(
                          padding: EdgeInsets.only(
                            bottom: _screenWidth * 0.01,
                            top: _screenWidth * 0.015,
                          ),
                          child: InkWell(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.02),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15.0),
                                border: Border.all(
                                  color: (_selectedSensor == index) ? AppTheme.mainColor : Colors.white,
                                  width: 1,
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: (_selectedSensor == index) ? AppTheme.mainColor : Colors.black.withOpacity(0.1),
                                    blurRadius: 5,
                                  ),
                                ],
                              ),
                              child: sensorNameValue(index, _screenHeight),
                            ),
                            onTap: () {
                              setState(() {
                                _selectedSensor = index;
                                widget.selectionCallback((_selectedSensor == 0)
                                    ? 'AQI'
                                    : (_selectedSensor == 1)
                                        ? 'Pm2.5'
                                        : (_selectedSensor == 2)
                                            ? 'Pm10'
                                            : (_selectedSensor == 3)
                                                ? 'Pm1'
                                                : (_selectedSensor == 4)
                                                    ? 'Temp'
                                                    : (_selectedSensor == 5)
                                                        ? 'Hum'
                                                        : (_selectedSensor == 6)
                                                            ? 'Co2'
                                                            : 'VOC');
                              });
                            },
                          ),
                        ),
                      ),
                    ),
            ),
          )
        : widget.isLoading
            ? Shimmer.fromColors(
                baseColor: Colors.grey[200],
                highlightColor: Colors.white,
                child: ListView(
                  padding: EdgeInsets.all(_screenHeight * 0.01),
                  children: List.generate(
                    8,
                    (index) => Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: _screenWidth * 0.005,
                        vertical: _screenHeight * 0.013,
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.02),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                        child: AspectRatio(
                          aspectRatio: 2.4,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : ListView(
                padding: EdgeInsets.all(_screenHeight * 0.01),
                children: List.generate(
                  8,
                  (index) => Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _screenWidth * 0.005,
                      vertical: _screenHeight * 0.013,
                    ),
                    child: InkWell(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.02),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15.0),
                          border: Border.all(
                            color: (_selectedSensor == index) ? AppTheme.mainColor : Colors.white,
                            width: 1,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: (_selectedSensor == index) ? AppTheme.mainColor : Colors.black.withOpacity(0.1),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: AspectRatio(aspectRatio: 2.4, child: sensorNameValue(index, _screenHeight)),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedSensor = index;
                          widget.selectionCallback((_selectedSensor == 0)
                              ? 'AQI'
                              : (_selectedSensor == 1)
                                  ? 'Pm2.5'
                                  : (_selectedSensor == 2)
                                      ? 'Pm10'
                                      : (_selectedSensor == 3)
                                          ? 'Pm1'
                                          : (_selectedSensor == 4)
                                              ? 'Temp'
                                              : (_selectedSensor == 5)
                                                  ? 'Hum'
                                                  : (_selectedSensor == 6)
                                                      ? 'Co2'
                                                      : 'VOC');
                        });
                      },
                    ),
                  ),
                ),
              );
  }

  Widget sensorNameValue(int idx, double height) {
    String value = (idx == 0)
        ? widget.sensor.aqi.toString()
        : (idx == 1)
            ? widget.sensor.pm25.toString()
            : (idx == 2)
                ? widget.sensor.pm10.toString()
                : (idx == 3)
                    ? widget.sensor.pm1.toString()
                    : (idx == 4)
                        ? widget.sensor.temp.toString()
                        : (idx == 5)
                            ? widget.sensor.hum.toString()
                            : (idx == 6)
                                ? widget.sensor.co2.toString()
                                : widget.sensor.aq.toString();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        (idx == 0)
            ? Text(
                'US AQI',
                style: TextStyle(
                  fontSize: height * 0.018,
                  fontFamily: 'WorkSans',
                ),
              )
            : (idx == 1)
                ? Text(
                    'PM2.5',
                    style: TextStyle(
                      fontSize: height * 0.018,
                      fontFamily: 'WorkSans',
                    ),
                  )
                : (idx == 2)
                    ? Text(
                        'PM10',
                        style: TextStyle(
                          fontSize: height * 0.018,
                          fontFamily: 'WorkSans',
                        ),
                      )
                    : (idx == 3)
                        ? Text(
                            'PM1',
                            style: TextStyle(
                              fontSize: height * 0.018,
                              fontFamily: 'WorkSans',
                            ),
                          )
                        : (idx == 4)
                            ? Text(
                                'Temperature',
                                style: TextStyle(
                                  fontSize: height * 0.018,
                                  fontFamily: 'WorkSans',
                                ),
                              )
                            : (idx == 5)
                                ? Text(
                                    'Humidity',
                                    style: TextStyle(
                                      fontSize: height * 0.018,
                                      fontFamily: 'WorkSans',
                                    ),
                                  )
                                : (idx == 6)
                                    ? Text(
                                        'CO\u2082',
                                        style: TextStyle(
                                          fontSize: height * 0.018,
                                          fontFamily: 'WorkSans',
                                        ),
                                      )
                                    : Text(
                                        'VOC',
                                        style: TextStyle(
                                          fontSize: height * 0.018,
                                          fontFamily: 'WorkSans',
                                        ),
                                      ),
        (value == '-1')
            ? Icon(
                CupertinoIcons.clear_circled,
                size: height * 0.025,
              )
            : Row(
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: height * 0.025,
                      fontFamily: 'WorkSans',
                    ),
                  ),
                  (idx == 0)
                      ? Text(
                          ' ',
                          style: TextStyle(
                            fontSize: height * 0.012,
                            fontFamily: 'WorkSans',
                          ),
                        )
                      : (idx == 1)
                          ? Text(
                              ' \u00b5g/m\u00b3',
                              style: TextStyle(
                                fontSize: height * 0.012,
                                fontFamily: 'WorkSans',
                              ),
                            )
                          : (idx == 2)
                              ? Text(
                                  ' \u00b5g/m\u00b3',
                                  style: TextStyle(
                                    fontSize: height * 0.012,
                                    fontFamily: 'WorkSans',
                                  ),
                                )
                              : (idx == 3)
                                  ? Text(
                                      ' \u00b5g/m\u00b3',
                                      style: TextStyle(
                                        fontSize: height * 0.012,
                                        fontFamily: 'WorkSans',
                                      ),
                                    )
                                  : (idx == 4)
                                      ? Text(
                                          ' \u00b0C',
                                          style: TextStyle(
                                            fontSize: height * 0.012,
                                            fontFamily: 'WorkSans',
                                          ),
                                        )
                                      : (idx == 5)
                                          ? Text(
                                              ' %',
                                              style: TextStyle(
                                                fontSize: height * 0.012,
                                                fontFamily: 'WorkSans',
                                              ),
                                            )
                                          : (idx == 6)
                                              ? Text(
                                                  ' ppm',
                                                  style: TextStyle(
                                                    fontSize: height * 0.012,
                                                    fontFamily: 'WorkSans',
                                                  ),
                                                )
                                              : Text(
                                                  ' ',
                                                  style: TextStyle(
                                                    fontSize: height * 0.012,
                                                    fontFamily: 'WorkSans',
                                                  ),
                                                ),
                ],
              )
      ],
    );
  }
}
