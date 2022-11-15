import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localstorage/localstorage.dart';
import 'package:wakelock/wakelock.dart';
import 'package:kiosk_mode/kiosk_mode.dart';
import 'package:auto_start_flutter/auto_start_flutter.dart';

import 'main_screen.dart';
import 'log_in/signin.dart';
import 'register_network/register_network.dart';
import 'defines.dart';
import 'theme.dart';
import 'local_notification.dart';

Future<void> notificationBgHandler(RemoteMessage message) async {
  if (message.notification != null) {
    print(message.notification.title);
    print(message.notification.body);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LocalNotification.initialize();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(notificationBgHandler);

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  // This widget is the root of your application.
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  LocalStorage storage = LocalStorage('userAuth.json');
  bool _isReady = false;
  @override
  void initState() {
    Future.delayed(Duration(seconds: 3)).then((value) {
      setState(() {
        _isReady = true;
      });
    });
    initAutoStart();
    super.initState();
  }

  //initializing the autoStart with the first build.
  Future<void> initAutoStart() async {
    try {
      //check auto-start availability.
      var test = await isAutoStartAvailable;
      print(test);
      //if available then navigate to auto-start setting page.
      if (test) await getAutoStartPermission();
    } on PlatformException catch (e) {
      print(e);
    }
    if (!mounted) return;
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(statusBarColor: Colors.transparent));
    return MaterialApp(
      title: 'iCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppTheme.mainColor,
        primarySwatch: MaterialColor(
          AppTheme.mainColorCode,
          AppTheme.mainColorSwatch,
        ),
      ),
      home: FutureBuilder(
          future: Future<bool>.value(_isReady),
          builder: (BuildContext context, snapshot) {
            bool isTablet = false;
            isTablet = Defines.checkisTablet(context);
            if (!isTablet) {
              SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
              // SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top]);
            } else {
              SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeRight, DeviceOrientation.landscapeLeft]);
              SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
              Wakelock.enable();
            }

            if (snapshot.data == true) {
              // startKioskMode();
              try {
                Map user = storage.getItem('user');
                if (user != null) {
                  if (user['role'] == 'setup')
                    return RegisterNetwork(
                      user: user,
                      isNew: true,
                    );
                  else
                    return MainScreen(user);
                } else {
                  return SignIn();
                }
              } catch (e) {
                print(e);
                return CircularProgressIndicator();
              }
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
          }),
    );
  }
}
