import 'package:flutter/material.dart';

import '../theme.dart';

class ChartScaleKey extends StatelessWidget {
  final String _title;
  final bool _value;
  final Function() _onTap;

  ChartScaleKey(
      {String title, @required bool value, @required Function() onTap})
      : _title = title,
        _value = value,
        _onTap = onTap;
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return InkWell(
        splashColor: Colors.grey,
        child: Container(
          height: _screenHeight * 0.04,
          width: _screenHeight * 0.11,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50.0),
            border: Border.all(
              color: AppTheme.mainColor,
              width: 2,
            ),
            color: _value ? AppTheme.mainColor : Colors.white,
          ),
          child: Center(
            child: Text(
              _title,
              style: TextStyle(
                fontFamily: 'WorkSans',
                fontSize: _screenHeight * 0.02,
                color: _value ? Colors.white : AppTheme.mainColor,
              ),
            ),
          ),
        ),
        onTap: _onTap);
  }
}
