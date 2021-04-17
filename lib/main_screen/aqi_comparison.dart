import 'package:final_app/main_screen/aqi_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weather_icons/weather_icons.dart';

class AqiComparison extends StatefulWidget {
  @override
  _AqiComparisonState createState() => _AqiComparisonState();
}

class _AqiComparisonState extends State<AqiComparison> {
  Map _aqiRefrence = {
    'levels': {
      'good': 50,
      'moderate': 100,
      'sensitive': 150,
      'unhealthy': 200,
      'veryUnhealthy': 300,
      'hazardous': 500,
    },
    'color': {
      'good': 0xFF76D250,
      'moderate': 0xFFFFDF2F,
      'sensitive': 0xFFFB7C27,
      'unhealthy': 0xFFEA1B1B,
      'veryUnhealthy': 0xFFB14691,
      'hazardous': 0xFF994444,
    },
    'text': {
      'good': 'Good',
      'moderate': 'Moderate',
      'sensitive': 'Unhealthy for\nsensitive group',
      'unhealthy': 'Unhealthy',
      'veryUnhealthy': 'Very unhealthy',
      'hazardous': 'Hazardous',
    },
    'image': {
      'good': 'assets/images/good.png',
      'moderate': 'assets/images/modarate.png',
      'sensitive': 'assets/images/sensitive.png',
      'unhealthy': 'assets/images/unhealthy.png',
      'veryUnhealthy': 'assets/images/very_unhealthy.png',
      'hazardous': 'assets/images/hazardous.png',
    },
  };

  @override
  Widget build(BuildContext context) {
    double _containerWidth = MediaQuery.of(context).size.width;
    double _containerHeight = MediaQuery.of(context).size.height * 0.43;

    return Container(
      height: _containerHeight,
      width: _containerWidth,
      child: Stack(
        children: [
          outdoorSituation(_containerWidth, _containerHeight, 102),
          location(_containerWidth, _containerHeight),
          indoorSituation(_containerWidth, _containerHeight, 43, 23, 51),
          LayoutBuilder(builder: (context, constraints) {
            return weather(constraints);
          }),
        ],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.location_on,
            size: height / 7,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tehran',
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: height / 12,
                ),
              ),
              Text(
                'Tehran, Iran',
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: height / 24,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget outdoorSituation(double width, double height, int aqi) {
    String _aqilevel;
    if (aqi < _aqiRefrence['levels']['good'])
      _aqilevel = 'good';
    else if (aqi < _aqiRefrence['levels']['moderate'])
      _aqilevel = 'moderate';
    else if (aqi < _aqiRefrence['levels']['sensitive'])
      _aqilevel = 'sensitive';
    else if (aqi < _aqiRefrence['levels']['unhealthy'])
      _aqilevel = 'unhealthy';
    else if (aqi < _aqiRefrence['levels']['veryUnhealthy'])
      _aqilevel = 'veryUnhealthy';
    else if (aqi < _aqiRefrence['levels']['hazardous']) _aqilevel = 'hazardous';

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
                Color(_aqiRefrence['color'][_aqilevel]),
                Color(_aqiRefrence['color'][_aqilevel])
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
                colorFilter: new ColorFilter.mode(
                    Colors.black.withOpacity(0.25), BlendMode.dstIn),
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
                  aqi: 105,
                  image: _aqiRefrence['image'][_aqilevel],
                  title: _aqiRefrence['text'][_aqilevel],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget indoorSituation(
      double width, double height, int aqi, int temp, int hum) {
    String _aqilevel;
    if (aqi < _aqiRefrence['levels']['good'])
      _aqilevel = 'good';
    else if (aqi < _aqiRefrence['levels']['moderate'])
      _aqilevel = 'moderate';
    else if (aqi < _aqiRefrence['levels']['sensitive'])
      _aqilevel = 'sensitive';
    else if (aqi < _aqiRefrence['levels']['unhealthy'])
      _aqilevel = 'unhealthy';
    else if (aqi < _aqiRefrence['levels']['veryUnhealthy'])
      _aqilevel = 'veryUnhealthy';
    else if (aqi < _aqiRefrence['levels']['hazardous']) _aqilevel = 'hazardous';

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
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20.0),
                    topRight: Radius.circular(20.0)),
                color: Color(_aqiRefrence['color'][_aqilevel]),
              ),
            ),
            Container(
              height: height * 0.42,
              padding: EdgeInsets.only(top: height * 0.08),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return AqiIndicator(
                    constraints: constraints,
                    aqi: 40,
                    image: _aqiRefrence['image'][_aqilevel],
                    title: _aqiRefrence['text'][_aqilevel],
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
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20.0),
                    topRight: Radius.circular(20.0)),
                color: Color(0xFF76D250 - 0x001A1A1A),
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
                            '$temp°',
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
                            '$hum%',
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
      padding: EdgeInsets.only(
          left: constraints.maxWidth * 0.02, top: constraints.maxHeight * 0.69),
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
                  WeatherIcons.day_sunny,
                  size: constraints.maxHeight * 0.69 * 0.12,
                ),
                Container(
                  width: 10,
                ),
                Center(
                  child: Text(
                    '23°',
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
                  width: 10,
                ),
              ],
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Icon(
                  WeatherIcons.windy,
                  size: constraints.maxHeight * 0.69 * 0.07,
                ),
                Text(
                  '8.2',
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
                  '12%',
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
}
