import 'package:final_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main_screen.dart';

import 'log_in/signin.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  final bool _isSignin = false;
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor: Colors.transparent));
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppTheme.mainColor,
        accentColor: AppTheme.mainColor,
        primarySwatch: MaterialColor(
          AppTheme.mainColorCode,
          AppTheme.mainColorSwatch,
        ),
      ),
      home: SignIn(), //_isSignin ? MainScreen() : SignIn(),
    );
  }
}
