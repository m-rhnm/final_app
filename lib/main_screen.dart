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
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Communication communication = Communication(nuid: 1234);
  int _currentIndex;
  @override
  void initState() {
    Future.delayed(Duration.zero).then((value) async {
      await communication.checkLocalConnection();
      setState(() {
        communication.setReady();
      });
    });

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
                  ? HomeScreen(communication)
                  : (_currentIndex == 1)
                      ? SensorScreen(communication)
                      : (_currentIndex == 2)
                          ? UnitScreen(communication)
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
