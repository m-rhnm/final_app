import 'package:flutter/material.dart';

import 'bottom_navigation.dart';
import 'aqi_indicator.dart';
import 'health_recom.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex;
  @override
  void initState() {
    _currentIndex = 0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(1, 240, 240, 240),
      body: Stack(
        children: [
          AqiIndicator(),
          HealthRecommendation(),
          BottomNavigation(
            currentIndex: _currentIndex,
            onTap: _bottomNavTapped,
          ),
          Container(
            color: Color.fromARGB(1, 240, 240, 240),
          )
        ],
      ),
    );
  }

  void _bottomNavTapped(int idx) {
    setState(() {
      _currentIndex = idx;
    });
  }
}
