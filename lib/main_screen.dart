import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bottom_navigation.dart';
import 'home_screen/home_screen.dart';
import 'sensor_screen/sensor_screen.dart';
import 'unit_screen/unit_screen.dart';
import 'profile_screen/profile_screen.dart';
import 'theme.dart';
import 'communication.dart';

class MainScreen extends StatefulWidget {
  final Communication _com;
  MainScreen(this._com);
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
    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
          return false;
        }
        return true;
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: AppTheme.mainBackgroud,
          body: Stack(
            children: [
              (_currentIndex == 0)
                  ? HomeScreen(widget._com)
                  : (_currentIndex == 1)
                      ? SensorScreen()
                      : (_currentIndex == 2)
                          ? UnitScreen(widget._com)
                          : ProfileScreen(),
              Align(
                alignment: Alignment.bottomCenter,
                child: BottomNavigation(
                  currentIndex: _currentIndex,
                  onTap: _bottomNavTapped,
                ),
              ),
            ],
          ),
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
