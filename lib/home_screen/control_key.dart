import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/cupertino.dart';

class ControlKey extends StatefulWidget {
  final String text, image;
  final Function onTapCallback;
  final BoxConstraints constraints;
  ControlKey(
      {BoxConstraints constraint,
      Function onTap,
      String title,
      String imagePath})
      : constraints = constraint,
        onTapCallback = onTap,
        text = title,
        image = imagePath;
  @override
  _ControlKeyState createState() => _ControlKeyState();
}

class _ControlKeyState extends State<ControlKey> {
  bool _value = false;
  Duration _duration = Duration.zero;
  Timer _timer;
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2.13,
      child: InkWell(
        splashColor: Color(0x1F54D2C3),
        borderRadius: BorderRadius.circular(15.0),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(
              Radius.circular(15.0),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
              ),
            ],
            color: Colors.white,
          ),
          child: Padding(
            padding: EdgeInsets.all(
              widget.constraints.maxWidth * 0.07,
            ),
            child: Stack(
              children: [
                Container(
                  width: widget.constraints.maxWidth * 0.04,
                  decoration: BoxDecoration(
                      color: _value ? Color(0xFF54D2C3) : Color(0xFFBCBCBC),
                      borderRadius: BorderRadius.all(Radius.circular(10.0))),
                ),
                Container(
                  padding: EdgeInsets.only(
                    left: widget.constraints.maxWidth * 0.1,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SvgPicture.asset(
                        widget.image,
                        height: widget.constraints.maxWidth * 0.2,
                      ),
                      Text(
                        widget.text,
                        style: TextStyle(
                          fontFamily: 'WorkSans',
                          fontSize: widget.constraints.maxWidth * 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_value)
                  Container(
                    alignment: Alignment.topRight,
                    child: Text(
                      (_duration.inHours > 9)
                          ? _duration.toString().substring(0, 5)
                          : _duration.toString().substring(0, 4),
                      style: TextStyle(
                        fontFamily: 'WorkSans',
                        fontSize: widget.constraints.maxWidth * 0.1,
                      ),
                    ),
                  )
              ],
            ),
          ),
        ),
        onTap: () {
          setState(() {
            if (!_value) {
              _duration = Duration(hours: 8);
              _timer = Timer.periodic(Duration(minutes: 1), (timer) {
                setState(() {
                  _duration -= Duration(minutes: 1);
                  if (_duration == Duration.zero) {
                    _value = false;
                    timer.cancel();
                  }
                });
              });
            } else {
              _timer.cancel();
              _duration = Duration.zero;
            }
            _value = !_value;
          });
          widget.onTapCallback(_value);
        },
        onLongPress: () {
          showModalBottomSheet(
            context: context,
            builder: (BuildContext context) {
              return Container(
                height: 260,
                width: double.infinity,
                child: Stack(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: Color(0xFFBCBCBC),
                              fontSize: widget.constraints.maxWidth * 0.12,
                            ),
                          ),
                        ),
                        Text(
                          'Pick Duration',
                          style: TextStyle(
                              fontSize: widget.constraints.maxWidth * 0.15,
                              fontWeight: FontWeight.w500),
                        ),
                        TextButton(
                          onPressed: () {
                            _timer =
                                Timer.periodic(Duration(minutes: 1), (timer) {
                              setState(() {
                                _duration -= Duration(minutes: 1);
                                if (_duration == Duration.zero) {
                                  _value = false;
                                  timer.cancel();
                                }
                              });
                            });
                            if (_duration == Duration.zero)
                              _duration = Duration(hours: 8);
                            setState(() {
                              _value = true;
                            });
                            Navigator.pop(context);
                          },
                          child: Text(
                            'Confirm',
                            style: TextStyle(
                                color: Color(0xFF54D2C3),
                                fontSize: widget.constraints.maxWidth * 0.12),
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        alignment: Alignment.topCenter,
                        height: 230,
                        child: CupertinoTimerPicker(
                          onTimerDurationChanged: change,
                          mode: CupertinoTimerPickerMode.hm,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void change(Duration dur) {
    _duration = dur;
  }

  void countDownCallback() {
    setState(() {
      _value = false;
    });
    print('end');
  }
}

class Button {
  String title;
  String image;
  Function tap;
  Button({this.title, this.image, this.tap});
}
