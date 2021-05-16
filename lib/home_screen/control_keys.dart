import 'package:flutter/material.dart';

import 'control_key.dart';
import 'on_off_button.dart';
import '../communication.dart';
import '../theme.dart';
import 'home_screen.dart';

class ControlKeys extends StatefulWidget {
  final Communication _com;
  final HomeScreenData homeData;
  final Function onChange;
  ControlKeys(this._com, this.homeData, this.onChange);
  @override
  _ControlKeysState createState() => _ControlKeysState();
}

class _ControlKeysState extends State<ControlKeys> {
  HomeScreenData _homeData = HomeScreenData();

  final List buttons = <Button>[
    Button(
      title: 'Sleep Mode',
      image: 'assets/images/sleep.svg',
    ),
    Button(
      title: 'Boost Mode',
      image: 'assets/images/boost.svg',
    ),
    Button(
      title: 'Power Save',
      image: 'assets/images/save-energy.svg',
    ),
    Button(
      title: 'UV Lamp',
      image: 'assets/images/uv_lamp.svg',
    ),
  ];

  @override
  void didUpdateWidget(covariant ControlKeys oldWidget) {
    setState(() {
      _homeData = widget.homeData;
    });
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.only(
        top: _screenHeight * 0.56,
      ),
      child: Stack(
        children: [
          if (_screenHeight / _screenWidth > 1.8)
            Padding(
              padding: EdgeInsets.only(
                top: _screenHeight * 0.005,
                left: _screenWidth * 0.07,
                right: _screenWidth * 0.07,
              ),
              child: Container(
                height: 20,
                width: (widget._com.isLocal()) ? 140 : 150,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: (widget._com.isLocal()) ? AppTheme.mainColor : AppTheme.deactive,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Text(
                      (widget._com.isLocal()) ? 'Local Connection' : 'Internet Connection',
                      style: TextStyle(
                        fontFamily: 'WorkSans',
                        fontSize: 13,
                      ),
                    )
                  ],
                ),
              ),
            ),
          GridView.count(
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              left: _screenWidth * 0.07,
              right: _screenWidth * 0.07,
              top: (_screenHeight / _screenWidth > 1.8) ? _screenHeight * 0.05 : _screenHeight * 0.01,
            ),
            mainAxisSpacing: _screenHeight * 0.02,
            crossAxisSpacing: _screenWidth * 0.09,
            crossAxisCount: 2,
            childAspectRatio: 2.13,
            children: List.generate(4, (index) {
              return LayoutBuilder(builder: (context, constraints) {
                return ControlKey(
                  constraint: constraints,
                  title: buttons[index].title,
                  imagePath: buttons[index].image,
                  onTap: (index == 0)
                      ? sleepTap
                      : (index == 1)
                          ? boostTap
                          : (index == 2)
                              ? homeTap
                              : uvTap,
                  active: widget._com.isLocal(),
                  duration: (index == 0)
                      ? _homeData.sleepDuration
                      : (index == 1)
                          ? _homeData.boostDuration
                          : (index == 2)
                              ? _homeData.powerSaveDuration
                              : _homeData.uvDuration,
                  isCalender: (index == 0)
                      ? _homeData.sleepCalender
                      : (index == 1)
                          ? false
                          : (index == 2)
                              ? false
                              : _homeData.uvCalender,
                  onCalenderSet: (index == 0)
                      ? sleepCalender
                      : (index == 1)
                          ? null
                          : (index == 2)
                              ? null
                              : uvCalender,
                  calenderStart: (index == 0)
                      ? _homeData.sleepStart
                      : (index == 3)
                          ? _homeData.uvStart
                          : Duration.zero,
                  calenderStop: (index == 0)
                      ? _homeData.sleepStop
                      : (index == 3)
                          ? _homeData.uvStop
                          : Duration.zero,
                );
              });
            }),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: (_screenHeight / _screenWidth > 1.8) ? _screenHeight * 0.27 : _screenHeight * 0.265,
              left: _screenWidth * 0.07,
              right: _screenWidth * 0.07,
              bottom: _screenHeight * 0.11,
            ),
            child: OnOffButton(
              isActive: widget._com.isLocal(),
              value: _homeData.systemOn,
              onTap: turnOnOffTap,
            ),
          ),
        ],
      ),
    );
  }

  void turnOnOffTap() {
    setState(() {
      _homeData.systemOn = !_homeData.systemOn;
    });
    widget.onChange(_homeData);
  }

  void sleepTap(Duration dur) {
    setState(() {
      _homeData.sleepDuration = dur;
      _homeData.boostDuration = Duration.zero;
    });
    widget.onChange(_homeData);
  }

  void sleepCalender(Duration start, Duration stop) {
    setState(() {
      _homeData.sleepCalender = true;
      if (start == Duration.zero && stop == Duration.zero) _homeData.sleepCalender = false;
      _homeData.sleepStart = start;
      _homeData.sleepStop = stop;
    });
    widget._com.setCalender(start, stop, 'SLC');
  }

  void boostTap(Duration dur) {
    setState(() {
      _homeData.boostDuration = dur;
      _homeData.sleepDuration = Duration.zero;
    });
    widget.onChange(_homeData);
  }

  void homeTap(Duration dur) {
    print('home');
  }

  void uvTap(Duration dur) {
    setState(() {
      _homeData.uvDuration = dur;
    });
    widget.onChange(_homeData);
  }

  void uvCalender(Duration start, Duration stop) {
    setState(() {
      _homeData.uvCalender = true;
      if (start == Duration.zero && stop == Duration.zero) _homeData.uvCalender = false;
      _homeData.uvStart = start;
      _homeData.uvStop = stop;
    });
    widget._com.setCalender(start, stop, 'UVC');
  }
}
