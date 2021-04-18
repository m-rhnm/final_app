import 'package:flutter/material.dart';

import 'aqi_comparison.dart';
import 'health_recom.dart';
import 'control_keys.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AqiComparison(),
        ControlKeys(),
        HealthRecommendation(),
      ],
    );
  }
}
