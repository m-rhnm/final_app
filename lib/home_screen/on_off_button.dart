import 'package:flutter/material.dart';

class OnOffButton extends StatefulWidget {
  @override
  _OnOffButtonState createState() => _OnOffButtonState();
}

class _OnOffButtonState extends State<OnOffButton> {
  bool _value = false;
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return InkWell(
      child: Ink(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _value ? Color(0xFF54D2C3) : Color(0xFFF73A61),
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Container(
          alignment: Alignment.center,
          child: Text(
            _value ? 'System ON' : 'System OFF',
            style: TextStyle(
                color: Colors.white,
                fontSize: _screenHeight * 0.025,
                fontWeight: FontWeight.w500),
          ),
        ),
      ),
      onTap: () {
        setState(() {
          _value = !_value;
        });
      },
    );
  }
}
