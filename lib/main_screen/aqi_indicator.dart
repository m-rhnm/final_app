import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';

class AqiIndicator extends StatelessWidget {
  final BoxConstraints _constraints;
  final int _aqi;
  final String _image;
  final String _title;
  AqiIndicator(
      {BoxConstraints constraints, int aqi, String image, String title})
      : _constraints = constraints,
        _aqi = aqi,
        _image = image,
        _title = title;

  @override
  Widget build(BuildContext context) {
    double _height = _constraints.maxHeight;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Image.asset(
          _image,
          height: _height * 0.65,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AutoSizeText(
              _title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'WorkSans',
                fontSize: _height / 10,
                fontWeight: FontWeight.w400,
              ),
              minFontSize: 8,
            ),
            Text(
              '$_aqi',
              style: TextStyle(
                fontFamily: 'WorkSans',
                fontSize: _height / 3,
              ),
            ),
            Text(
              'US AQI',
              style: TextStyle(
                fontFamily: 'WorkSans',
                fontSize: _height / 9.5,
                fontWeight: FontWeight.w400,
              ),
            )
          ],
        )
      ],
    );
  }
}
