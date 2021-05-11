import 'package:flutter/material.dart';

import 'aqi_comparison.dart';
import 'health_recom.dart';
import 'control_keys.dart';
import '../communication.dart';

class HomeScreen extends StatelessWidget {
  final Communication _com;
  HomeScreen(this._com);
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AqiComparison(_com),
        ControlKeys(_com),
        HealthRecommendation(),
      ],
    );
  }
}
