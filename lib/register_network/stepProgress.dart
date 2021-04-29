import 'package:final_app/theme.dart';
import 'package:flutter/material.dart';

class StepProgress extends StatelessWidget {
  final BoxConstraints _constraints;
  final int _step;
  StepProgress({int step, BoxConstraints constraints})
      : _step = step,
        _constraints = constraints;
  @override
  Widget build(BuildContext context) {
    return Row(
      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          alignment: Alignment.center,
          height: _constraints.maxHeight,
          width: _constraints.maxHeight,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (_step > 1)
                ? AppTheme.mainColor
                : (_step == 1)
                    ? Colors.white
                    : AppTheme.deactive,
            border: Border.all(
                style: (_step >= 1) ? BorderStyle.solid : BorderStyle.none,
                color: AppTheme.mainColor,
                width: _constraints.maxHeight * 0.07),
          ),
          child: (_step > 1)
              ? Icon(
                  Icons.check,
                  color: Colors.white,
                  size: _constraints.maxHeight * 0.8,
                )
              : Text(
                  '1',
                  style: TextStyle(
                    color: (_step == 1) ? AppTheme.mainColor : Colors.white,
                    fontSize: _constraints.maxHeight * 0.4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        Container(
          width: (_constraints.maxWidth - (4 * _constraints.maxHeight)) / 3,
          height: _constraints.maxHeight / 10,
          color: (_step > 1) ? AppTheme.mainColor : AppTheme.deactive,
        ),
        Container(
          alignment: Alignment.center,
          height: _constraints.maxHeight,
          width: _constraints.maxHeight,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (_step > 2)
                ? AppTheme.mainColor
                : (_step == 2)
                    ? Colors.white
                    : AppTheme.deactive,
            border: Border.all(
                style: (_step >= 2) ? BorderStyle.solid : BorderStyle.none,
                color: AppTheme.mainColor,
                width: _constraints.maxHeight * 0.07),
          ),
          child: (_step > 2)
              ? Icon(
                  Icons.check,
                  color: Colors.white,
                  size: _constraints.maxHeight * 0.8,
                )
              : Text(
                  '2',
                  style: TextStyle(
                    color: (_step == 2) ? AppTheme.mainColor : Colors.white,
                    fontSize: _constraints.maxHeight * 0.4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        Container(
          width: (_constraints.maxWidth - (4 * _constraints.maxHeight)) / 3,
          height: _constraints.maxHeight / 10,
          color: (_step > 2) ? AppTheme.mainColor : AppTheme.deactive,
        ),
        Container(
          alignment: Alignment.center,
          height: _constraints.maxHeight,
          width: _constraints.maxHeight,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (_step > 3)
                ? AppTheme.mainColor
                : (_step == 3)
                    ? Colors.white
                    : AppTheme.deactive,
            border: Border.all(
                style: (_step >= 3) ? BorderStyle.solid : BorderStyle.none,
                color: AppTheme.mainColor,
                width: _constraints.maxHeight * 0.07),
          ),
          child: (_step > 3)
              ? Icon(
                  Icons.check,
                  color: Colors.white,
                  size: _constraints.maxHeight * 0.8,
                )
              : Text(
                  '3',
                  style: TextStyle(
                    color: (_step == 3) ? AppTheme.mainColor : Colors.white,
                    fontSize: _constraints.maxHeight * 0.4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        Container(
          width: (_constraints.maxWidth - (4 * _constraints.maxHeight)) / 3,
          height: _constraints.maxHeight / 10,
          color: (_step > 3) ? AppTheme.mainColor : AppTheme.deactive,
        ),
        Container(
          alignment: Alignment.center,
          height: _constraints.maxHeight,
          width: _constraints.maxHeight,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (_step > 4)
                ? AppTheme.mainColor
                : (_step == 4)
                    ? Colors.white
                    : AppTheme.deactive,
            border: Border.all(
                style: (_step >= 4) ? BorderStyle.solid : BorderStyle.none,
                color: AppTheme.mainColor,
                width: _constraints.maxHeight * 0.07),
          ),
          child: (_step > 4)
              ? Icon(
                  Icons.check,
                  color: Colors.white,
                  size: _constraints.maxHeight * 0.8,
                )
              : Text(
                  '4',
                  style: TextStyle(
                    color: (_step == 4) ? AppTheme.mainColor : Colors.white,
                    fontSize: _constraints.maxHeight * 0.4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ],
    );
  }
}
