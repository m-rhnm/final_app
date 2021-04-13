import 'package:flutter/material.dart';

class AqiIndicator extends StatefulWidget {
  @override
  _AqiIndicatorState createState() => _AqiIndicatorState();
}

class _AqiIndicatorState extends State<AqiIndicator> {
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Container(
      height: _screenHeight * 0.35,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                alignment: Alignment(0, 0.75),
                image: const AssetImage('assets/images/city.png'),
                fit: BoxFit.contain,
                colorFilter: new ColorFilter.mode(
                    Colors.black.withOpacity(0.15), BlendMode.dstIn),
              ),
              gradient: LinearGradient(
                begin: Alignment(0.0, -1.0),
                end: Alignment(0.0, 1.0),
                colors: [
                  const Color(0xffffffff),
                  const Color(0xfffb7c27),
                  const Color(0xfffb7c27)
                ],
                stops: [0.0, 0.4, 1.0],
              ),
            ),
          ),
          location(_screenWidth, _screenHeight),
        ],
      ),
    );
  }

  Widget location(double width, double height) {
    return Container(
      padding: EdgeInsets.only(
        top: height * 0.08,
        left: width * 0.05,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.location_on,
            size: height / 15,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tehran',
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: height / 21,
                ),
              ),
              Text(
                'Tehran, Iran',
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: height / 54,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
