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

  DateTime _sleepStart = DateTime.now(), _sleepStop = DateTime.now();
  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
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
          (widget.text == 'Sleep Mode' || widget.text == 'UV Lamp')
              ? showModalBottomSheet(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20.0),
                      topRight: Radius.circular(20.0),
                    ),
                  ),
                  context: context,
                  builder: (BuildContext context) {
                    return Container(
                      height: 270,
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
                                    fontSize:
                                        widget.constraints.maxWidth * 0.11,
                                  ),
                                ),
                              ),
                              Text(
                                'Schedule',
                                style: TextStyle(
                                    fontSize:
                                        widget.constraints.maxWidth * 0.14,
                                    fontWeight: FontWeight.w500),
                              ),
                              TextButton(
                                onPressed: () {
                                  _timer = Timer.periodic(Duration(minutes: 1),
                                      (timer) {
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
                                      fontSize:
                                          widget.constraints.maxWidth * 0.11),
                                ),
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Divider(
                                  color: Colors.grey,
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text(
                                      'Start Time',
                                      style: TextStyle(
                                        fontSize:
                                            widget.constraints.maxWidth * 0.11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    VerticalDivider(color: Colors.white),
                                    Text(
                                      'Stop Time',
                                      style: TextStyle(
                                        fontSize:
                                            widget.constraints.maxWidth * 0.11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )
                                  ],
                                ),
                                Row(
                                  children: [
                                    Container(
                                      alignment: Alignment.topCenter,
                                      width: _screenWidth * 0.49,
                                      height: 200,
                                      child: CupertinoDatePicker(
                                        initialDateTime: DateTime.now(),
                                        use24hFormat: false,
                                        mode: CupertinoDatePickerMode.time,
                                        onDateTimeChanged: scheduleStartChange,
                                      ),
                                    ),
                                    Container(
                                      alignment: Alignment.topCenter,
                                      width: _screenWidth * 0.49,
                                      height: 200,
                                      child: CupertinoDatePicker(
                                        initialDateTime: DateTime.now(),
                                        use24hFormat: false,
                                        mode: CupertinoDatePickerMode.time,
                                        onDateTimeChanged: scheduleStopChange,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                )
              : showModalBottomSheet(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20.0),
                      topRight: Radius.circular(20.0),
                    ),
                  ),
                  context: context,
                  builder: (BuildContext context) {
                    return Container(
                      height: 255,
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
                                    fontSize:
                                        widget.constraints.maxWidth * 0.11,
                                  ),
                                ),
                              ),
                              Text(
                                'Pick Duration',
                                style: TextStyle(
                                    fontSize:
                                        widget.constraints.maxWidth * 0.14,
                                    fontWeight: FontWeight.w500),
                              ),
                              TextButton(
                                onPressed: () {
                                  _timer = Timer.periodic(Duration(minutes: 1),
                                      (timer) {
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
                                      fontSize:
                                          widget.constraints.maxWidth * 0.11),
                                ),
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Divider(
                                  color: Colors.grey,
                                ),
                                Container(
                                  alignment: Alignment.topCenter,
                                  height: 200,
                                  child: CupertinoTimerPicker(
                                    onTimerDurationChanged: change,
                                    mode: CupertinoTimerPickerMode.hm,
                                  ),
                                ),
                              ],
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

  void scheduleStartChange(DateTime time) {
    _sleepStart = time;
  }

  void scheduleStopChange(DateTime time) {
    _sleepStop = time;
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
