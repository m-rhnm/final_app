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
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Color(0xFFF2F2F2),
      body: Container(
        height: _screenHeight,
        child: Stack(
          children: [
            AqiIndicator(),
            Padding(
              padding: EdgeInsets.only(
                top: _screenHeight * 0.54,
                left: _screenWidth * 0.1,
                right: _screenWidth * 0.1,
              ),
              child: Container(
                child: Text('data'),
              ),
            ),
            if (_screenHeight > 850) HealthRecommendation(),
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
