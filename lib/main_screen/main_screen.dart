import 'package:final_app/main_screen/control_keys.dart';
import 'package:flutter/material.dart';

import 'bottom_navigation.dart';
import 'aqi_comparison.dart';
import 'health_recom.dart';
import 'control_keys.dart';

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
    double _screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Color(0xFFF2F2F2),
      body: Container(
        height: _screenHeight,
        child: Stack(
          children: [
            AqiComparison(),
            ControlKeys(),
            HealthRecommendation(),
            BottomNavigation(
              currentIndex: _currentIndex,
              onTap: _bottomNavTapped,
            ),
          ],
        ),
      ),
    );
  }

  void _bottomNavTapped(int idx) {
    setState(() {
      _currentIndex = idx;
    });
  }
}
