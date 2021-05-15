import 'package:flutter/material.dart';

class OnOffButton extends StatefulWidget {
  final bool isActive;
  final bool value;
  final Function onTap;
  OnOffButton({this.isActive, this.value = false, this.onTap});
  @override
  _OnOffButtonState createState() => _OnOffButtonState();
}

class _OnOffButtonState extends State<OnOffButton> {
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return InkWell(
      child: Ink(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          color: widget.value ? Color(0xFF54D2C3) : Color(0xFFF73A61),
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Container(
          alignment: Alignment.center,
          child: Text(
            widget.value ? 'System ON' : 'System OFF',
            style: TextStyle(color: Colors.white, fontSize: _screenHeight * 0.025, fontWeight: FontWeight.w500),
          ),
        ),
      ),
      onTap: () {
        if (widget.isActive) {
          widget.onTap();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Container(
              height: 18,
              alignment: Alignment.center,
              child: Text("Can't change system state through internet"),
            ),
          ));
        }
      },
    );
  }
}
