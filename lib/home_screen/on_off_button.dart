import 'package:final_app/communication.dart';
import 'package:final_app/theme.dart';
import 'package:flutter/material.dart';

class OnOffButton extends StatefulWidget {
  final bool isActive;
  final bool value;
  final Function onTap;
  final Connection connection;
  OnOffButton({this.isActive, this.value = false, this.onTap, this.connection});
  @override
  _OnOffButtonState createState() => _OnOffButtonState();
}

class _OnOffButtonState extends State<OnOffButton> {
  bool _snackBarIsShowing = false;
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return InkWell(
      child: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppTheme.deactive,
            borderRadius: BorderRadius.circular(15.0),
          ),
          alignment: Alignment.center,
          child: Container(
            alignment: Alignment.center,
            child: Text(
              widget.value ? 'System is ON' : 'System is OFF',
              style: TextStyle(color: Colors.white, fontSize: _screenHeight * 0.025, fontWeight: FontWeight.w500),
            ),
          )),
      onTap: null,
      // onTap: () {
      //   if (widget.isActive) {
      //     widget.onTap();
      //     if (widget.connection == Connection.internet) showBottomMessage('The change will be applied in 30 seconds');
      //   } else {
      //     showBottomMessage("Can't change system state");
      //   }
      // },
    );
  }

  void showBottomMessage(String msg) {
    if (!_snackBarIsShowing) {
      _snackBarIsShowing = true;
      ScaffoldMessenger.of(context)
          .showSnackBar(
            SnackBar(
              content: Container(
                height: 18,
                alignment: Alignment.center,
                child: Text(msg),
              ),
              backgroundColor: Colors.black54.withOpacity(0.8),
            ),
          )
          .closed
          .then((value) => _snackBarIsShowing = false);
    }
  }
}
