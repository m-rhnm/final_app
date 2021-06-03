import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

class NoNetwork extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppTheme.mainBackgroud,
        body: Center(
          child: Text(
            'There is no network that is\nassigned to your account\n\n\n\nPlease close the app and \nsign in again after \nassigning network',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
            ),
          ),
        ),
      ),
    );
  }
}
