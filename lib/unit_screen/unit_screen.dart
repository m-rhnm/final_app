import 'package:flutter/material.dart';

class UnitScreen extends StatefulWidget {
  @override
  _UnitScreenState createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen> {
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: _screenHeight,
      child: Stack(
        children: [
          Center(
            child: Text('unit screen'),
          ),
        ],
      ),
    );
  }
}
