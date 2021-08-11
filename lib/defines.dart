import 'package:flutter/material.dart';

class Defines {
  Map aqiRefrence = {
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

  static bool checkisTablet(BuildContext context) {
    // The equivalent of the "smallestWidth" qualifier on Android.
    var shortestSide = MediaQuery.of(context).size.shortestSide;

    // Determine if we should use mobile layout or not, 600 here is
    // a common breakpoint for a typical 7-inch tablet.
    return shortestSide > 600;
  }
}
