import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:marquee/marquee.dart';
import 'package:weather_icons/weather_icons.dart';

import '../defines.dart';
import 'aqi_indicator.dart';
import 'home_screen.dart';
import 'notification.dart';

class AqiComparison extends StatefulWidget {
  final HomeScreenData homeScreenData;
  final Map city;
  final Communication communication;
  AqiComparison(this.homeScreenData, this.city, this.communication);
  @override
  _AqiComparisonState createState() => _AqiComparisonState();
}

class _AqiComparisonState extends State<AqiComparison> {
  Defines _defines = Defines();
  bool _isTablet = false;
  double _screenWidth, _screenHeight;
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double _containerWidth = MediaQuery.of(context).size.width;
    double _containerHeight = MediaQuery.of(context).size.height * 0.43;

    _isTablet = Defines.checkisTablet(context);
    _screenWidth = MediaQuery.of(context).size.width;
    _screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: _containerHeight,
      width: _containerWidth,
      child: !_isTablet
          ? Stack(
              children: [
                outdoorSituation(
                  _containerWidth,
                  _containerHeight,
                  (widget.city == null) ? 85 : widget.city['data']['current']['pollution']['aqius'],
                ),
                location(_containerWidth, _containerHeight),
                notification(_containerWidth, _containerHeight),
                indoorSituation(_containerWidth, _containerHeight, widget.homeScreenData.aqi, widget.homeScreenData.temp,
                    widget.homeScreenData.hum),
                LayoutBuilder(builder: (context, constraints) {
                  return weather(constraints);
                }),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                tabletWeatherAndClock(
                  _screenWidth * 0.35,
                  _screenHeight * 0.25,
                ),
                tabletIndoorOutdoorAQI(
                  _screenWidth * 0.35,
                  _screenHeight * 0.25,
                  widget.homeScreenData.aqi,
                  (widget.city == null) ? 85 : widget.city['data']['current']['pollution']['aqius'],
                  widget.homeScreenData.temp,
                  widget.homeScreenData.hum,
                )
              ],
            ),
    );
  }

  Widget notification(double width, double height) {
    return Padding(
      padding: EdgeInsets.only(
        top: height * 0.12,
        right: width * 0.03,
      ),
      child: Align(
        alignment: Alignment.topRight,
        child: ShowNotification(
          communication: widget.communication,
        ),
      ),
    );
  }

  Widget location(double width, double height) {
    return Container(
      padding: EdgeInsets.only(
        top: height * 0.15,
        left: width * 0.05,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.location_on,
            size: height / 7,
          ),
          Container(
            width: width * 0.4,
            height: height / 7,
            alignment: Alignment.centerLeft,
            child: widget.city != null && widget.city['data']['city'].length < 10
                ? Text(
                    (widget.city == null) ? 'Tehran' : '${widget.city['data']['city']}',
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: height / 12,
                    ),
                  )
                : Marquee(
                    text: (widget.city == null) ? 'Tehran' : '${widget.city['data']['city']}',
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: height / 12,
                    ),
                    blankSpace: 50.0,
                    velocity: 50.0,
                    pauseAfterRound: Duration(seconds: 1),
                    startAfter: Duration(seconds: 3),
                  ),
          )
        ],
      ),
    );
  }

  Widget outdoorSituation(double width, double height, int aqi) {
    String _aqilevel;
    if (aqi < _defines.aqiRefrence['levels']['good'])
      _aqilevel = 'good';
    else if (aqi < _defines.aqiRefrence['levels']['moderate'])
      _aqilevel = 'moderate';
    else if (aqi < _defines.aqiRefrence['levels']['sensitive'])
      _aqilevel = 'sensitive';
    else if (aqi < _defines.aqiRefrence['levels']['unhealthy'])
      _aqilevel = 'unhealthy';
    else if (aqi < _defines.aqiRefrence['levels']['veryUnhealthy'])
      _aqilevel = 'veryUnhealthy';
    else if (aqi < _defines.aqiRefrence['levels']['hazardous']) _aqilevel = 'hazardous';

    return Stack(
      children: [
        Container(
          padding: EdgeInsets.only(top: height * 0.5),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(0.0, -1.0),
              end: Alignment(0.0, 1.0),
              colors: [
                Color(0xffffffff),
                Color(_defines.aqiRefrence['color'][_aqilevel]),
                Color(_defines.aqiRefrence['color'][_aqilevel])
              ],
              stops: [0.0, 0.4, 1.0],
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                alignment: Alignment(0, 0.78),
                image: const AssetImage('assets/images/city.png'),
                fit: BoxFit.fitHeight,
                colorFilter: new ColorFilter.mode(Colors.black.withOpacity(0.25), BlendMode.dstIn),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: width * 0.05, top: height * 0.35),
          child: Container(
            height: height * 0.35,
            width: width * 0.4,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return AqiIndicator(
                  constraints: constraints,
                  aqi: aqi,
                  image: _defines.aqiRefrence['image'][_aqilevel],
                  title: _defines.aqiRefrence['text'][_aqilevel],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget indoorSituation(double width, double height, int aqi, int temp, int hum) {
    String _aqilevel;
    if (aqi < _defines.aqiRefrence['levels']['good'])
      _aqilevel = 'good';
    else if (aqi < _defines.aqiRefrence['levels']['moderate'])
      _aqilevel = 'moderate';
    else if (aqi < _defines.aqiRefrence['levels']['sensitive'])
      _aqilevel = 'sensitive';
    else if (aqi < _defines.aqiRefrence['levels']['unhealthy'])
      _aqilevel = 'unhealthy';
    else if (aqi < _defines.aqiRefrence['levels']['veryUnhealthy'])
      _aqilevel = 'veryUnhealthy';
    else if (aqi < _defines.aqiRefrence['levels']['hazardous'])
      _aqilevel = 'hazardous';
    else
      _aqilevel = 'hazardous';

    return Padding(
      padding: EdgeInsets.only(left: width * 0.5, top: height * 0.3),
      child: Container(
        width: width * 0.45,
        height: height * 0.5,
        padding: EdgeInsets.all(3.0),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(22.0)),
          color: Colors.white,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
            ),
          ],
        ),
        child: Stack(
          children: [
            Container(
              height: height * 0.38,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(20.0), topRight: Radius.circular(20.0)),
                color: Color(_defines.aqiRefrence['color'][_aqilevel]),
              ),
            ),
            Container(
              height: height * 0.42,
              padding: EdgeInsets.only(top: height * 0.08),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return AqiIndicator(
                    constraints: constraints,
                    aqi: aqi,
                    image: _defines.aqiRefrence['image'][_aqilevel],
                    title: _defines.aqiRefrence['text'][_aqilevel],
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.only(
                left: 10.0,
                right: 10.0,
              ),
              height: height * 0.12,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(20.0), topRight: Radius.circular(20.0)),
                color: Color(_defines.aqiRefrence['color'][_aqilevel] - 0x001A1A1A),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Indoor',
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: height / 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Icon(
                    Icons.home,
                    size: height / 10,
                  )
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: height * 0.5 * 0.76),
              child: Container(
                padding: EdgeInsets.all(5.0),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/images/temperature.svg',
                            color: Colors.black,
                          ),
                          Container(
                            width: 10,
                          ),
                          Text(
                            (temp < 100) ? '$temp°' : '100°',
                            style: TextStyle(
                              fontFamily: 'WorkSans',
                              fontSize: height / 18,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/images/water.svg',
                            color: Colors.black,
                          ),
                          Container(
                            width: 10,
                          ),
                          Text(
                            (hum < 100) ? '$hum%' : '100%',
                            style: TextStyle(
                              fontFamily: 'WorkSans',
                              fontSize: height / 18,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget weather(BoxConstraints constraints) {
    return Padding(
      padding: EdgeInsets.only(left: constraints.maxWidth * 0.02, top: constraints.maxHeight * 0.69),
      child: Container(
        width: constraints.maxWidth * 0.45,
        height: constraints.maxHeight * 0.11,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(150),
          borderRadius: BorderRadius.all(Radius.circular(30.0)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  (widget.city == null)
                      ? WeatherIcons.day_sunny
                      : (widget.city['data']['current']['weather']['ic'] == '01d')
                          ? WeatherIcons.day_sunny
                          : (widget.city['data']['current']['weather']['ic'] == '01n')
                              ? WeatherIcons.night_clear
                              : (widget.city['data']['current']['weather']['ic'] == '02d')
                                  ? WeatherIcons.day_cloudy
                                  : (widget.city['data']['current']['weather']['ic'] == '02n')
                                      ? WeatherIcons.night_cloudy
                                      : (widget.city['data']['current']['weather']['ic'] == '03d')
                                          ? WeatherIcons.cloud
                                          : (widget.city['data']['current']['weather']['ic'] == '03n')
                                              ? WeatherIcons.cloud
                                              : (widget.city['data']['current']['weather']['ic'] == '04d')
                                                  ? WeatherIcons.cloudy
                                                  : (widget.city['data']['current']['weather']['ic'] == '04n')
                                                      ? WeatherIcons.cloudy
                                                      : (widget.city['data']['current']['weather']['ic'] == '09d')
                                                          ? WeatherIcons.showers
                                                          : (widget.city['data']['current']['weather']['ic'] == '09n')
                                                              ? WeatherIcons.showers
                                                              : (widget.city['data']['current']['weather']['ic'] == '10d')
                                                                  ? WeatherIcons.day_showers
                                                                  : (widget.city['data']['current']['weather']['ic'] == '10n')
                                                                      ? WeatherIcons.night_showers
                                                                      : (widget.city['data']['current']['weather']['ic'] == '11d')
                                                                          ? WeatherIcons.thunderstorm
                                                                          : (widget.city['data']['current']['weather']['ic'] ==
                                                                                  '11n')
                                                                              ? WeatherIcons.thunderstorm
                                                                              : (widget.city['data']['current']['weather']
                                                                                          ['ic'] ==
                                                                                      '13d')
                                                                                  ? WeatherIcons.snow
                                                                                  : (widget.city['data']['current']['weather']
                                                                                              ['ic'] ==
                                                                                          '13n')
                                                                                      ? WeatherIcons.snow
                                                                                      : (widget.city['data']['current']['weather']
                                                                                                  ['ic'] ==
                                                                                              '50d')
                                                                                          ? WeatherIcons.dust
                                                                                          : (widget.city['data']['current']
                                                                                                      ['weather']['ic'] ==
                                                                                                  '50n')
                                                                                              ? WeatherIcons.dust
                                                                                              : WeatherIcons.alien,
                  size: constraints.maxHeight * 0.69 * 0.12,
                ),
                Container(
                  width: 15,
                ),
                Center(
                  child: Text(
                    (widget.city == null) ? '' : '${widget.city['data']['current']['weather']['tp']}°',
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: constraints.maxHeight / 18,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                VerticalDivider(
                  indent: 3,
                  endIndent: 3,
                  color: Color(0xFF707070),
                  thickness: 2,
                  width: 5,
                ),
              ],
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Icon(
                  WeatherIcons.strong_wind,
                  size: constraints.maxHeight * 0.69 * 0.07,
                ),
                Text(
                  (widget.city == null) ? '' : '${widget.city['data']['current']['weather']['ws']}',
                  style: TextStyle(
                    fontFamily: 'WorkSans',
                    fontSize: constraints.maxHeight / 25,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Icon(
                  WeatherIcons.humidity,
                  size: constraints.maxHeight * 0.69 * 0.07,
                ),
                Text(
                  (widget.city == null) ? '' : '${widget.city['data']['current']['weather']['hu']}%',
                  style: TextStyle(
                    fontFamily: 'WorkSans',
                    fontSize: constraints.maxHeight / 25,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget tabletIndoorOutdoorAQI(double width, double height, int indoorAqi, int outdoorAqi, int temp, int hum) {
    String _outAqilevel;
    if (outdoorAqi < _defines.aqiRefrence['levels']['good'])
      _outAqilevel = 'good';
    else if (outdoorAqi < _defines.aqiRefrence['levels']['moderate'])
      _outAqilevel = 'moderate';
    else if (outdoorAqi < _defines.aqiRefrence['levels']['sensitive'])
      _outAqilevel = 'sensitive';
    else if (outdoorAqi < _defines.aqiRefrence['levels']['unhealthy'])
      _outAqilevel = 'unhealthy';
    else if (outdoorAqi < _defines.aqiRefrence['levels']['veryUnhealthy'])
      _outAqilevel = 'veryUnhealthy';
    else if (outdoorAqi < _defines.aqiRefrence['levels']['hazardous'])
      _outAqilevel = 'hazardous';
    else
      _outAqilevel = 'hazardous';

    String _inAqilevel;
    if (indoorAqi < _defines.aqiRefrence['levels']['good'])
      _inAqilevel = 'good';
    else if (indoorAqi < _defines.aqiRefrence['levels']['moderate'])
      _inAqilevel = 'moderate';
    else if (indoorAqi < _defines.aqiRefrence['levels']['sensitive'])
      _inAqilevel = 'sensitive';
    else if (indoorAqi < _defines.aqiRefrence['levels']['unhealthy'])
      _inAqilevel = 'unhealthy';
    else if (indoorAqi < _defines.aqiRefrence['levels']['veryUnhealthy'])
      _inAqilevel = 'veryUnhealthy';
    else if (indoorAqi < _defines.aqiRefrence['levels']['hazardous'])
      _inAqilevel = 'hazardous';
    else
      _inAqilevel = 'hazardous';
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Color(_defines.aqiRefrence['color'][_outAqilevel]),
        borderRadius: BorderRadius.circular(_screenHeight * 0.03),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(_defines.aqiRefrence['color'][_outAqilevel]).withOpacity(0.5),
            blurRadius: 20,
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(top: height * 0.4),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_screenHeight * 0.03),
                image: DecorationImage(
                  alignment: Alignment(0, 0.78),
                  image: const AssetImage('assets/images/city.png'),
                  fit: BoxFit.fitHeight,
                  colorFilter: new ColorFilter.mode(Colors.black.withOpacity(0.15), BlendMode.dstIn),
                ),
              ),
            ),
          ),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              mainAxisSize: MainAxisSize.max,
              children: [
                Container(
                  height: height * 0.7,
                  width: width * 0.4,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return AqiIndicator(
                        constraints: constraints,
                        aqi: outdoorAqi,
                        image: _defines.aqiRefrence['image'][_outAqilevel],
                        title: _defines.aqiRefrence['text'][_outAqilevel],
                      );
                    },
                  ),
                ),
                Container(
                  width: width * 0.45,
                  height: height * 0.8,
                  padding: EdgeInsets.all(3.0),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(22.0)),
                    color: Colors.white,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Container(
                        height: double.infinity,
                        width: width * 0.45,
                        padding: EdgeInsets.only(top: width * 0.08),
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20.0),
                            bottomLeft: Radius.circular(20.0),
                            topRight: Radius.circular(20.0),
                            bottomRight: Radius.circular(20.0),
                          ),
                          color: Color(_defines.aqiRefrence['color'][_inAqilevel]),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return AqiIndicator(
                              constraints: constraints,
                              aqi: indoorAqi,
                              image: _defines.aqiRefrence['image'][_inAqilevel],
                              title: _defines.aqiRefrence['text'][_inAqilevel],
                            );
                          },
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.only(
                          left: 10.0,
                          right: 10.0,
                        ),
                        height: height * 0.2,
                        width: width * 0.45,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(20.0), topRight: Radius.circular(20.0)),
                          color: Color(_defines.aqiRefrence['color'][_inAqilevel] - 0x001A1A1A),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Indoor',
                              style: TextStyle(
                                fontFamily: 'WorkSans',
                                fontSize: height / 11,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Icon(
                              Icons.home,
                              size: height / 7,
                            )
                          ],
                        ),
                      ),
                      // Padding(
                      //   padding: EdgeInsets.only(left: width * 0.39),
                      //   child: Container(
                      //     padding: EdgeInsets.symmetric(vertical: 25),
                      //     child: Center(
                      //       child: Column(
                      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //         crossAxisAlignment: CrossAxisAlignment.center,
                      //         children: [
                      //           Column(
                      //             children: [
                      //               SvgPicture.asset(
                      //                 'assets/images/temperature.svg',
                      //                 color: Colors.black,
                      //                 height: height / 11,
                      //               ),
                      //               Container(
                      //                 height: 3,
                      //               ),
                      //               Text(
                      //                 (temp < 100) ? '$temp°' : '100°',
                      //                 style: TextStyle(
                      //                   fontFamily: 'WorkSans',
                      //                   fontSize: height / 13,
                      //                   fontWeight: FontWeight.w400,
                      //                 ),
                      //               ),
                      //             ],
                      //           ),
                      //           Column(
                      //             children: [
                      //               SvgPicture.asset(
                      //                 'assets/images/water.svg',
                      //                 color: Colors.black,
                      //                 height: height / 11,
                      //               ),
                      //               Container(
                      //                 height: 3,
                      //               ),
                      //               Text(
                      //                 (hum < 100) ? '$hum%' : '100%',
                      //                 style: TextStyle(
                      //                   fontFamily: 'WorkSans',
                      //                   fontSize: height / 13,
                      //                   fontWeight: FontWeight.w400,
                      //                 ),
                      //               ),
                      //             ],
                      //           ),
                      //           // Column(
                      //           //   children: [
                      //           //     Text(
                      //           //       'CO₂',
                      //           //       style: TextStyle(
                      //           //         fontFamily: 'WorkSans',
                      //           //         fontSize: height / 15,
                      //           //         fontWeight: FontWeight.w400,
                      //           //       ),
                      //           //     ),
                      //           //     Container(
                      //           //       height: 0,
                      //           //     ),
                      //           //     Text(
                      //           //       '665',
                      //           //       style: TextStyle(
                      //           //         fontFamily: 'WorkSans',
                      //           //         fontSize: height / 15,
                      //           //         fontWeight: FontWeight.w400,
                      //           //       ),
                      //           //     ),
                      //           //   ],
                      //           // ),
                      //         ],
                      //       ),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget tabletWeatherAndClock(double width, double height) {
    return Container(
      width: width,
      height: height,
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StreamBuilder(
                stream: Stream.periodic(const Duration(seconds: 1)),
                builder: (context, snapshot) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${DateTime.now().hour > 12 ? DateTime.now().hour - 12 : DateTime.now().hour}'.padLeft(2, '0') +
                            ':' +
                            '${DateTime.now().minute}'.padLeft(2, '0'),
                        style: TextStyle(fontSize: height / 2.4, fontWeight: FontWeight.w100),
                      ),
                      VerticalDivider(
                        color: Colors.transparent,
                        width: 5.0,
                      ),
                      Text(
                        DateTime.now().hour > 11 ? 'PM' : 'AM',
                        style: TextStyle(fontSize: height / 7, fontWeight: FontWeight.w300),
                      ),
                    ],
                  );
                },
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        (widget.city == null) ? '' : '${widget.city['data']['city']}',
                        style: TextStyle(
                          fontFamily: 'WorkSans',
                          fontSize: height / 8,
                        ),
                      ),
                      Text(
                        (widget.city == null) ? '' : '${widget.city['data']['country']}',
                        style: TextStyle(
                          fontFamily: 'WorkSans',
                          fontSize: height / 15,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.location_on,
                    size: height / 6,
                  ),
                ],
              ),
            ],
          ),
          VerticalDivider(
            color: Colors.black,
            width: 30,
            thickness: 1,
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      (widget.city == null)
                          ? WeatherIcons.day_sunny
                          : (widget.city['data']['current']['weather']['ic'] == '01d')
                              ? WeatherIcons.day_sunny
                              : (widget.city['data']['current']['weather']['ic'] == '01n')
                                  ? WeatherIcons.night_clear
                                  : (widget.city['data']['current']['weather']['ic'] == '02d')
                                      ? WeatherIcons.day_cloudy
                                      : (widget.city['data']['current']['weather']['ic'] == '02n')
                                          ? WeatherIcons.night_cloudy
                                          : (widget.city['data']['current']['weather']['ic'] == '03d')
                                              ? WeatherIcons.cloud
                                              : (widget.city['data']['current']['weather']['ic'] == '03n')
                                                  ? WeatherIcons.cloud
                                                  : (widget.city['data']['current']['weather']['ic'] == '04d')
                                                      ? WeatherIcons.cloudy
                                                      : (widget.city['data']['current']['weather']['ic'] == '04n')
                                                          ? WeatherIcons.cloudy
                                                          : (widget.city['data']['current']['weather']['ic'] == '09d')
                                                              ? WeatherIcons.showers
                                                              : (widget.city['data']['current']['weather']['ic'] == '09n')
                                                                  ? WeatherIcons.showers
                                                                  : (widget.city['data']['current']['weather']['ic'] == '10d')
                                                                      ? WeatherIcons.day_showers
                                                                      : (widget.city['data']['current']['weather']['ic'] == '10n')
                                                                          ? WeatherIcons.night_showers
                                                                          : (widget.city['data']['current']['weather']['ic'] ==
                                                                                  '11d')
                                                                              ? WeatherIcons.thunderstorm
                                                                              : (widget.city['data']['current']['weather']
                                                                                          ['ic'] ==
                                                                                      '11n')
                                                                                  ? WeatherIcons.thunderstorm
                                                                                  : (widget.city['data']['current']['weather']
                                                                                              ['ic'] ==
                                                                                          '13d')
                                                                                      ? WeatherIcons.snow
                                                                                      : (widget.city['data']['current']['weather']
                                                                                                  ['ic'] ==
                                                                                              '13n')
                                                                                          ? WeatherIcons.snow
                                                                                          : (widget.city['data']['current']
                                                                                                      ['weather']['ic'] ==
                                                                                                  '50d')
                                                                                              ? WeatherIcons.dust
                                                                                              : (widget.city['data']['current']
                                                                                                          ['weather']['ic'] ==
                                                                                                      '50n')
                                                                                                  ? WeatherIcons.dust
                                                                                                  : WeatherIcons.alien,
                      size: height / 3.5,
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: width * 0.06),
                      child: Column(
                        children: [
                          Text(
                            (widget.city == null) ? '' : '${widget.city['data']['current']['weather']['tp']}°C',
                            style: TextStyle(
                              fontFamily: 'WorkSans',
                              fontSize: height / 7,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                Divider(
                  color: Colors.transparent,
                  height: height * 0.2,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          WeatherIcons.strong_wind,
                          size: height / 12,
                        ),
                        VerticalDivider(color: Colors.transparent, width: 10),
                        Text(
                          (widget.city == null) ? '' : '${widget.city['data']['current']['weather']['ws']}',
                          style: TextStyle(
                            fontFamily: 'WorkSans',
                            fontSize: height / 12,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          WeatherIcons.humidity,
                          size: height / 12,
                        ),
                        VerticalDivider(color: Colors.transparent, width: 5),
                        Text(
                          (widget.city == null) ? '' : '${widget.city['data']['current']['weather']['hu']}%',
                          style: TextStyle(
                            fontFamily: 'WorkSans',
                            fontSize: height / 12,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
