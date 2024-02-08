import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bottom_navigation.dart';
import 'home_screen/home_screen.dart';
import 'sensor_screen/sensor_screen.dart';
import 'unit_screen/unit_screen.dart';
import 'profile_screen/profile_screen.dart';
import 'theme.dart';
import 'communication.dart';
import 'defines.dart';
import 'tablet_navigation.dart';
// import 'local_notification.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';

class MainScreen extends StatefulWidget {
  final Map user;
  MainScreen(this.user);
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Communication communication;
  int _currentIndex;
  bool _isTablet = false;
  double _screenWidth, _screenHeight;
  @override
  void initState() {
    // FirebaseMessaging.instance.getInitialMessage().then((message) {
    //   // if (message.notification != null) {
    //   //   print(message.notification.title);
    //   //   print(message.notification.body);
    //   // }
    // });
    // FirebaseMessaging.onMessage.listen((event) {
    //   if (event.notification != null) {
    //     LocalNotification.display(event);
    //   }
    // });

    // FirebaseMessaging.onMessageOpenedApp.listen((event) {
    //   Navigator.pushReplacement(
    //     context,
    //     MaterialPageRoute(builder: (context) {
    //       return MainScreen(widget.user);
    //     }),
    //   );
    // });
    communication = Communication(nuid: widget.user['data']['network']['nuid'], user: widget.user);
    communication.checkLocalConnection(true).then((value) => setState(() {}));
    _currentIndex = 0;
    super.initState();
  }

  @override
  void dispose() {
    communication.dispose();
    communication = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _isTablet = Defines.checkisTablet(context);
    _screenWidth = MediaQuery.of(context).size.width;
    _screenHeight = MediaQuery.of(context).size.height;
    return FutureBuilder(
      future: Future<bool>.value(communication.isReady()),
      builder: (BuildContext context, snapshot) {
        if (snapshot.data == true) {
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
                backgroundColor: _isTablet ? AppTheme.mainColor : AppTheme.mainBackgroud,
                body: !_isTablet
                    ? Stack(
                        children: [
                          (_currentIndex == 0)
                              ? HomeScreen(communication, update, _isTablet)
                              : (_currentIndex == 1)
                                  ? SensorScreen(communication)
                                  : (_currentIndex == 2)
                                      ? UnitScreen(communication, _isTablet)
                                      : ProfileScreen(communication),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: BottomNavigation(
                              currentIndex: _currentIndex,
                              onTap: _navigationTap,
                            ),
                          ),
                        ],
                      )
                    : Stack(
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              width: _screenWidth * 0.82,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(_screenHeight * 0.06),
                                  bottomLeft: Radius.circular(_screenHeight * 0.06),
                                ),
                                color: AppTheme.mainBackgroud,
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: (_currentIndex == 0)
                                  ? HomeScreen(communication, update, _isTablet)
                                  : (_currentIndex == 1)
                                      ? SensorScreen(communication)
                                      : (_currentIndex == 2)
                                          ? UnitScreen(communication, _isTablet)
                                          : (_currentIndex == 3)
                                              ? ProfileScreen(communication)
                                              : Container(),
                            ),
                          ),
                          TabletNavigation(
                            currentIndex: _currentIndex,
                            onTap: _navigationTap,
                            communication: communication,
                          ),
                        ],
                      ),
              ),
            ),
          );
        } else {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Container(
                height: MediaQuery.of(context).size.height * 0.31,
                child: Image.asset(
                  'assets/images/splash.png',
                  fit: BoxFit.fitHeight,
                ),
              ),
            ),
          );
        }
      },
    );
  }

  void _navigationTap(int idx) async {
    setState(() {
      _currentIndex = idx;
    });
  }

  void update() {
    setState(() {
      communication.update();
    });
  }
}
