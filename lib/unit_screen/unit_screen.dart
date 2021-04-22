import 'package:flutter/material.dart';

import '../theme.dart';
import 'unit_status.dart';

class UnitScreen extends StatefulWidget {
  @override
  _UnitScreenState createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen> {
  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.only(top: _notificationHeight),
      child: RefreshIndicator(
        color: AppTheme.mainColor,
        onRefresh: () {
          print('refresh');
          return;
        },
        child: ListView.builder(
          padding: EdgeInsets.only(
              top: _screenHeight * 0.01,
              left: _screenWidth * 0.03,
              right: _screenWidth * 0.03,
              bottom: _screenHeight * 0.1),
          itemBuilder: (ctx, index) {
            return UnitStatus();
          },
          itemCount: 5,
        ),
      ),
    );
  }
}
