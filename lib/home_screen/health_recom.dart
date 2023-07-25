import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../defines.dart';

class HealthRecommendation extends StatefulWidget {
  final int aqi;
  HealthRecommendation({this.aqi});
  @override
  _HealthRecommendationState createState() => _HealthRecommendationState();
}

class _HealthRecommendationState extends State<HealthRecommendation> {
  bool _isTablet = false;
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    double _containerHeight = _screenHeight * 0.17;
    double _containerWidth = _screenWidth;
    _isTablet = Defines.checkisTablet(context);
    return Container(
      padding: EdgeInsets.only(top: _isTablet ? 0 : _screenHeight * 0.38),
      child: Container(
        height: _containerHeight,
        width: _containerWidth,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: _isTablet
              ? BorderRadius.circular(_screenHeight * 0.03)
              : BorderRadius.only(topLeft: Radius.circular(30.0), topRight: Radius.circular(30.0)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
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
                  fontSize: _isTablet ? _containerHeight * 0.13 : _containerHeight * 0.15,
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                      (widget.aqi < 50)
                          ? goodRecom.length
                          : (widget.aqi < 100)
                              ? moderateRecom.length
                              : (widget.aqi < 150)
                                  ? sensitiveRecom.length
                                  : unhealthyRecom.length, (index) {
                    return healthRecomItem(
                        _containerHeight,
                        (widget.aqi < 50)
                            ? goodRecom[index]
                            : (widget.aqi < 100)
                                ? moderateRecom[index]
                                : (widget.aqi < 150)
                                    ? sensitiveRecom[index]
                                    : unhealthyRecom[index]);
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget healthRecomItem(double totalHeight, Map data) {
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
                  padding: EdgeInsets.all((data['image'] == 'assets/images/unit_icon.svg') ? 5 : 0),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: SvgPicture.asset(
                      data['image'],
                      // color: Colors.black,
                      colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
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
                      data['text'],
                      style: TextStyle(
                        fontSize: _isTablet ? totalHeight / 2.75 / 3.8 : totalHeight / 2.75 / 3.6,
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

List<Map> unhealthyRecom = [
  {'image': 'assets/images/health_mask.svg', 'text': 'Wear a mask\noutdoors.'},
  {'image': 'assets/images/unit_icon.svg', 'text': 'Run an\nair purifier.'},
  {'image': 'assets/images/close_window.svg', 'text': 'Close your\nwindows to avoid\ndirty outdoor air.'},
  {'image': 'assets/images/no_excercise.svg', 'text': 'Avoid outdoor\nexercise.'},
];

List<Map> sensitiveRecom = [
  {'image': 'assets/images/health_mask.svg', 'text': 'Sensitive groups\nshould wear\na mask outdoors.'},
  {'image': 'assets/images/unit_icon.svg', 'text': 'Run an\nair purifier.'},
  {'image': 'assets/images/close_window.svg', 'text': 'Close your\nwindows to avoid\ndirty outdoor air.'},
  {'image': 'assets/images/no_excercise.svg', 'text': 'Everyone should\nreduce outdoor\nexercise.'},
];

List<Map> moderateRecom = [
  {'image': 'assets/images/close_window.svg', 'text': 'Close your\nwindows to avoid\ndirty outdoor air.'},
  {'image': 'assets/images/health_sport.svg', 'text': 'Sensitive groups\nshould reduce\noutdoor exercise.'},
];

List<Map> goodRecom = [
  {'image': 'assets/images/open_window.svg', 'text': 'Open windows\nto bring clean,\nfresh air indoors.'},
  {'image': 'assets/images/health_sport.svg', 'text': 'Enjoy outdoor\nactivities'},
];
