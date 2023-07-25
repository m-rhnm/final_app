import 'dart:async';

import 'package:final_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/cupertino.dart';

class ControlKey extends StatefulWidget {
  final String text, image;
  final Function onTapCallback, calenderSet;
  final BoxConstraints constraints;
  final bool isActive, calender, zero;
  final Duration dur;
  final Duration start, stop;
  ControlKey(
      {BoxConstraints constraint,
      Function onTap,
      String title,
      String imagePath,
      bool active,
      bool forceZero,
      Duration duration,
      bool isCalender,
      Function onCalenderSet,
      Duration calenderStart,
      Duration calenderStop})
      : constraints = constraint,
        onTapCallback = onTap,
        text = title,
        image = imagePath,
        isActive = active,
        calender = isCalender,
        dur = duration,
        calenderSet = onCalenderSet,
        start = calenderStart,
        stop = calenderStop,
        zero = forceZero;

  @override
  _ControlKeyState createState() => _ControlKeyState();
}

class _ControlKeyState extends State<ControlKey> {
  Duration _duration, _durationSelector = Duration.zero;
  Timer _durationTimer, _calendarTimer;
  // bool _calendar;
  Duration _calendarStartSet = Duration.zero, _calendarStopSet = Duration.zero;

  Duration _calenderStart, _calenderStop;
  bool _snackBarIsShowing = false;
  @override
  void initState() {
    _duration = widget.dur;
    _calenderStart = widget.start;
    _calenderStop = widget.stop;
    // _calendar = widget.calender;
    handleTimer(true);
    super.initState();
  }

  @override
  void didUpdateWidget(covariant ControlKey oldWidget) {
    setState(() {
      _duration = widget.dur;
      _calenderStart = widget.start;
      _calenderStop = widget.stop;
      // _calendar = widget.calender;
      if (widget.zero) _duration = Duration.zero;
    });
    handleTimer(true);
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    if (_durationTimer != null) _durationTimer.cancel();
    if (_calendarTimer != null) _calendarTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    return InkWell(
      splashColor: Color(0x1F54D2C3),
      borderRadius: BorderRadius.circular(15.0),
      child: Container(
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
          padding: EdgeInsets.symmetric(
            horizontal: widget.constraints.maxWidth * 0.1,
            vertical: widget.constraints.maxHeight * 0.1,
          ),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: widget.constraints.maxHeight * 0.06,
                  decoration: BoxDecoration(
                    color: AppTheme.deactive,
                    borderRadius: BorderRadius.all(Radius.circular(10.0)),
                  ),
                ),
              ),
              Container(
                // padding: EdgeInsets.only(
                //   left: widget.constraints.maxWidth * 0.13,
                // ),
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      widget.image,
                      height: widget.constraints.maxWidth * 0.35,
                      // color: _duration.inSeconds == -1 ? AppTheme.deactive : Colors.black,
                      colorFilter: ColorFilter.mode(AppTheme.deactive, BlendMode.srcIn),
                    ),
                    Container(
                      height: widget.constraints.maxHeight * 0.07,
                    ),
                    Text(
                      widget.text,
                      style: TextStyle(
                        fontFamily: 'WorkSans',
                        fontSize: widget.constraints.maxWidth * 0.15,
                        color: AppTheme.deactive,
                      ),
                    ),
                  ],
                ),
              ),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     if (_calenderStart != Duration.zero || _calenderStop != Duration.zero)
              //       Icon(
              //         Icons.access_time_rounded,
              //         size: widget.constraints.maxWidth * 0.18,
              //       ),
              //     Container(
              //       width: 5,
              //       height: 5,
              //     ),
              //     if (_duration > Duration.zero)
              //       Text(
              //         (_duration.inHours > 9) ? _duration.toString().substring(0, 5) : _duration.toString().substring(0, 4),
              //         style: TextStyle(
              //           fontFamily: 'WorkSans',
              //           fontSize: widget.constraints.maxWidth * 0.13,
              //         ),
              //       ),
              //   ],
              // )
            ],
          ),
        ),
      ),
      onTap: null,
      onLongPress: null,
      // onTap: _duration.inSeconds == -1
      //     ? null
      //     : () {
      //         if (widget.isActive) {
      //           setState(() {
      //             if (_duration <= Duration.zero) {
      //               _duration = widget.text == 'Sleep'
      //                   ? Duration(hours: 8)
      //                   : _duration = widget.text == 'Boost' ? Duration(hours: 1) : Duration(minutes: 30);
      //               handleTimer(false);
      //             } else {
      //               if (_durationTimer != null) _durationTimer.cancel();
      //               if (_calendarTimer != null) _calendarTimer.cancel();
      //               _duration = Duration.zero;
      //             }
      //           });
      //           widget.onTapCallback(_duration);
      //         } else {
      //           showBottomMessage("Can't change system state");
      //         }
      //       },
      // onLongPress: _duration.inSeconds == -1
      //     ? null
      //     : () {
      //         if (widget.isActive) {
      //           (widget.text == 'Sleep' || widget.text == 'UV')
      //               ? showModalBottomSheet(
      //                   shape: RoundedRectangleBorder(
      //                     borderRadius: BorderRadius.only(
      //                       topLeft: Radius.circular(20.0),
      //                       topRight: Radius.circular(20.0),
      //                     ),
      //                   ),
      //                   context: context,
      //                   builder: (BuildContext context) {
      //                     _calendarStartSet = Duration.zero;
      //                     _calendarStopSet = Duration.zero;
      //                     return Container(
      //                       height: (_calenderStart != Duration.zero || _calenderStop != Duration.zero) ? 320 : 270,
      //                       width: double.infinity,
      //                       child: Stack(
      //                         children: [
      //                           Row(
      //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //                             crossAxisAlignment: CrossAxisAlignment.center,
      //                             children: [
      //                               TextButton(
      //                                 onPressed: () {
      //                                   Navigator.pop(context);
      //                                 },
      //                                 child: Text(
      //                                   'Cancel',
      //                                   style: TextStyle(
      //                                     color: Color(0xFFBCBCBC),
      //                                     fontSize: widget.constraints.maxWidth * 0.18,
      //                                   ),
      //                                 ),
      //                               ),
      //                               Text(
      //                                 'Schedule',
      //                                 style: TextStyle(fontSize: widget.constraints.maxWidth * 0.23, fontWeight: FontWeight.w500),
      //                               ),
      //                               TextButton(
      //                                 onPressed: () {
      //                                   if (_calendarStartSet == Duration.zero) {
      //                                     if (_calenderStart == Duration.zero)
      //                                       _calenderStart = Duration(
      //                                         hours: DateTime.now().hour,
      //                                         minutes: DateTime.now().minute,
      //                                       );
      //                                   } else
      //                                     _calenderStart = _calendarStartSet;
      //                                   if (_calendarStopSet == Duration.zero) {
      //                                     if (_calenderStop == Duration.zero) {
      //                                       _calenderStop = Duration(
      //                                         hours: DateTime.now().hour,
      //                                         minutes: DateTime.now().minute,
      //                                       );
      //                                     }
      //                                   } else
      //                                     _calenderStop = _calendarStopSet;
      //                                   widget.calenderSet(_calenderStart, _calenderStop);
      //                                   handleTimer(false);
      //                                   setState(() {});
      //                                   Navigator.pop(context);
      //                                 },
      //                                 child: Text(
      //                                   'Confirm',
      //                                   style: TextStyle(color: Color(0xFF54D2C3), fontSize: widget.constraints.maxWidth * 0.18),
      //                                 ),
      //                               ),
      //                             ],
      //                           ),
      //                           Align(
      //                             alignment: Alignment.bottomCenter,
      //                             child: Column(
      //                               mainAxisAlignment: MainAxisAlignment.end,
      //                               children: [
      //                                 Divider(
      //                                   color: Colors.grey,
      //                                 ),
      //                                 Row(
      //                                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      //                                   children: [
      //                                     Text(
      //                                       'Start Time',
      //                                       style: TextStyle(
      //                                         fontSize: widget.constraints.maxWidth * 0.18,
      //                                         fontWeight: FontWeight.w500,
      //                                       ),
      //                                     ),
      //                                     VerticalDivider(color: Colors.white),
      //                                     Text(
      //                                       'Stop Time',
      //                                       style: TextStyle(
      //                                         fontSize: widget.constraints.maxWidth * 0.18,
      //                                         fontWeight: FontWeight.w500,
      //                                       ),
      //                                     )
      //                                   ],
      //                                 ),
      //                                 Row(
      //                                   children: [
      //                                     Container(
      //                                       alignment: Alignment.topCenter,
      //                                       width: _screenWidth * 0.49,
      //                                       height: 200,
      //                                       child: CupertinoDatePicker(
      //                                         initialDateTime: (_calenderStart == Duration.zero && _calenderStop == Duration.zero)
      //                                             ? DateTime.now()
      //                                             : DateTime.parse(
      //                                                 "2012-02-27 ${_calenderStart.toString().split('.').first.padLeft(8, "0")}"),
      //                                         use24hFormat: false,
      //                                         mode: CupertinoDatePickerMode.time,
      //                                         onDateTimeChanged: scheduleStartChange,
      //                                       ),
      //                                     ),
      //                                     Container(
      //                                       alignment: Alignment.topCenter,
      //                                       width: _screenWidth * 0.49,
      //                                       height: 200,
      //                                       child: CupertinoDatePicker(
      //                                         initialDateTime: (_calenderStart == Duration.zero && _calenderStop == Duration.zero)
      //                                             ? DateTime.now()
      //                                             : DateTime.parse(
      //                                                 "2012-02-27 ${_calenderStop.toString().split('.').first.padLeft(8, "0")}"),
      //                                         use24hFormat: false,
      //                                         mode: CupertinoDatePickerMode.time,
      //                                         onDateTimeChanged: scheduleStopChange,
      //                                       ),
      //                                     ),
      //                                   ],
      //                                 ),
      //                                 if (_calenderStart != Duration.zero || _calenderStop != Duration.zero)
      //                                   TextButton(
      //                                     onPressed: () {
      //                                       setState(() {
      //                                         _duration = Duration.zero;
      //                                         _calenderStart = Duration.zero;
      //                                         _calenderStop = Duration.zero;
      //                                       });
      //                                       if (_durationTimer != null) _durationTimer.cancel();
      //                                       if (_calendarTimer != null) _calendarTimer.cancel();
      //                                       widget.calenderSet(_calenderStart, _calenderStop);
      //                                       handleTimer(false);
      //                                       Navigator.pop(context);
      //                                     },
      //                                     child: Text(
      //                                       'Remove Calendar',
      //                                       style: TextStyle(
      //                                         color: Colors.red,
      //                                         fontSize: widget.constraints.maxWidth * 0.18,
      //                                       ),
      //                                     ),
      //                                   ),
      //                               ],
      //                             ),
      //                           ),
      //                         ],
      //                       ),
      //                     );
      //                   },
      //                 )
      //               : showModalBottomSheet(
      //                   shape: RoundedRectangleBorder(
      //                     borderRadius: BorderRadius.only(
      //                       topLeft: Radius.circular(20.0),
      //                       topRight: Radius.circular(20.0),
      //                     ),
      //                   ),
      //                   context: context,
      //                   builder: (BuildContext context) {
      //                     return Container(
      //                       height: 255,
      //                       width: double.infinity,
      //                       child: Stack(
      //                         children: [
      //                           Row(
      //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //                             crossAxisAlignment: CrossAxisAlignment.center,
      //                             children: [
      //                               TextButton(
      //                                 onPressed: () {
      //                                   Navigator.pop(context);
      //                                 },
      //                                 child: Text(
      //                                   'Cancel',
      //                                   style: TextStyle(
      //                                     color: Color(0xFFBCBCBC),
      //                                     fontSize: widget.constraints.maxWidth * 0.18,
      //                                   ),
      //                                 ),
      //                               ),
      //                               Text(
      //                                 'Pick Duration',
      //                                 style: TextStyle(fontSize: widget.constraints.maxWidth * 0.23, fontWeight: FontWeight.w500),
      //                               ),
      //                               TextButton(
      //                                 onPressed: () {
      //                                   setState(() {
      //                                     _duration = _durationSelector;
      //                                   });
      //                                   if (_durationSelector == Duration.zero) {
      //                                     setState(() {
      //                                       _duration = Duration(hours: 8);
      //                                     });
      //                                   }
      //                                   widget.onTapCallback(_duration);
      //                                   handleTimer(false);
      //                                   Navigator.pop(context);
      //                                 },
      //                                 child: Text(
      //                                   'Confirm',
      //                                   style: TextStyle(color: Color(0xFF54D2C3), fontSize: widget.constraints.maxWidth * 0.18),
      //                                 ),
      //                               ),
      //                             ],
      //                           ),
      //                           Align(
      //                             alignment: Alignment.bottomCenter,
      //                             child: Column(
      //                               mainAxisAlignment: MainAxisAlignment.end,
      //                               children: [
      //                                 Divider(
      //                                   color: Colors.grey,
      //                                 ),
      //                                 Container(
      //                                   alignment: Alignment.topCenter,
      //                                   height: 200,
      //                                   child: CupertinoTimerPicker(
      //                                     onTimerDurationChanged: change,
      //                                     mode: CupertinoTimerPickerMode.hm,
      //                                   ),
      //                                 ),
      //                               ],
      //                             ),
      //                           ),
      //                         ],
      //                       ),
      //                     );
      //                   },
      //                 );
      //         } else {
      //           showBottomMessage("Can't change system state");
      //         }
      //       },
    );
  }

  void change(Duration dur) {
    _durationSelector = dur;
  }

  void scheduleStartChange(DateTime time) {
    _calendarStartSet = Duration(
      hours: time.hour,
      minutes: time.minute,
    );
  }

  void scheduleStopChange(DateTime time) {
    _calendarStopSet = Duration(
      hours: time.hour,
      minutes: time.minute,
    );
  }

  void handleTimer(bool isUpdated) {
    if (_duration > Duration.zero) {
      if (_durationTimer != null) _durationTimer.cancel();
      _durationTimer = Timer.periodic(Duration(minutes: 1), (timer) {
        if (mounted) {
          setState(() {
            _duration -= Duration(minutes: 1);
            if (_duration <= Duration.zero) {
              _duration = Duration.zero;
              timer.cancel();
            }
          });
        }
      });
    } else if (_calenderStart != Duration.zero || _calenderStop != Duration.zero) {
      _duration = Duration.zero;
      Duration now = Duration(
        hours: DateTime.now().hour,
        minutes: DateTime.now().minute,
        seconds: DateTime.now().second,
      );
      if (!isUpdated) {
        if (_calenderStart > _calenderStop) {
          if (_calenderStart < now) {
            setState(() {
              _duration = _calenderStop - now + Duration(hours: 24);
            });
          } else if (_calenderStop > now) {
            setState(() {
              _duration = _calenderStop - now;
            });
          }
        } else {
          if (_calenderStart < now && _calenderStop > now) {
            setState(() {
              _duration = _calenderStop - now;
            });
          }
        }
      }
      if (_duration == Duration.zero) {
        if (_calendarTimer != null) _calendarTimer.cancel();
        _calendarTimer =
            Timer.periodic(_calenderStart > now ? _calenderStart - now : _calenderStart - now + Duration(hours: 24), (timer) {
          timer.cancel();
          if (mounted) {
            setState(() {
              _duration = (_calenderStart > _calenderStop)
                  ? _calenderStop - _calenderStart + Duration(hours: 24)
                  : _calenderStop - _calenderStart;
            });
          }
          if (_durationTimer != null) _durationTimer.cancel();
          _durationTimer = Timer.periodic(Duration(minutes: 1), (timer) {
            if (mounted) {
              setState(() {
                _duration -= Duration(minutes: 1);
                if (_duration <= Duration.zero) {
                  _duration = Duration.zero;
                  timer.cancel();
                }
              });
            }
          });
        });
      } else {
        if (_durationTimer != null) _durationTimer.cancel();
        _durationTimer = Timer.periodic(Duration(minutes: 1), (timer) {
          if (mounted) {
            setState(() {
              _duration -= Duration(minutes: 1);
              if (_duration <= Duration.zero) {
                _duration = Duration.zero;
                timer.cancel();
              }
            });
          }
        });
      }
    }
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

class Button {
  String title;
  String image;
  Function tap;
  Button({this.title, this.image, this.tap});
}
