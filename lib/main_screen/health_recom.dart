import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HealthRecommendation extends StatefulWidget {
  @override
  _HealthRecommendationState createState() => _HealthRecommendationState();
}

class _HealthRecommendationState extends State<HealthRecommendation> {
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    double _containerHeight = _screenHeight * 0.17;
    double _containerWidth = _screenWidth;
    return Container(
      padding: EdgeInsets.only(top: _screenHeight * 0.38),
      child: Container(
        height: _containerHeight,
        width: _containerWidth,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30.0), topRight: Radius.circular(30.0)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 10,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                'Health Recommendations',
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: _containerHeight * 0.15,
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    healthRecomItem(_containerHeight),
                    healthRecomItem(_containerHeight),
                    healthRecomItem(_containerHeight),
                    healthRecomItem(_containerHeight),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget healthRecomItem(double totalHeight) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 5,
        right: 5,
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(width: 1.0, color: Colors.black),
          borderRadius: const BorderRadius.all(Radius.circular(10.0)),
        ),
        height: totalHeight * 0.55,
        child: AspectRatio(
          aspectRatio: 2.75,
          child: Padding(
            padding: EdgeInsets.all(5.0),
            child: Row(
              children: [
                Container(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: SvgPicture.asset(
                      'assets/images/health_sport.svg',
                      color: Colors.black,
                    ),
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(12.0)),
                    color: Color(0x2454D2C3),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: totalHeight * 0.05),
                  child: FittedBox(
                    child: Text(
                      'Sensitive Group\nshould reduce\noutdoor exercise.',
                      style: TextStyle(
                        fontFamily: 'WorkSans',
                        fontSize: totalHeight / 2.75 / 3.6,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
