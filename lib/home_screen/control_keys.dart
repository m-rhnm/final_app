import 'package:flutter/material.dart';

import 'control_key.dart';
import 'on_off_button.dart';
import '../communication.dart';
import '../theme.dart';
import 'home_screen.dart';
import '../defines.dart';

class ControlKeys extends StatefulWidget {
  final Communication _com;
  final HomeScreenData homeData;
  final Function onChange;
  final bool loading;
  final bool loadingFailed;
  ControlKeys(this._com, this.homeData, this.onChange, this.loading, this.loadingFailed);
  @override
  _ControlKeysState createState() => _ControlKeysState();
}

class _ControlKeysState extends State<ControlKeys> {
  HomeScreenData _homeData = HomeScreenData();
  Duration time2LastUpdate = Duration.zero;

  final List buttons = <Button>[
    Button(
      title: 'Sleep',
      image: 'assets/images/sleep.svg',
    ),
    Button(
      title: 'Boost',
      image: 'assets/images/boost.svg',
    ),
    Button(
      title: 'UV',
      image: 'assets/images/uv_lamp.svg',
    ),
    Button(
      title: 'Power',
      image: 'assets/images/save-energy.svg',
    ),
  ];

  bool forceBoostZero = false, forceSleepZero = false, _isTablet = false;
  @override
  void didUpdateWidget(covariant ControlKeys oldWidget) {
    setState(() {
      _homeData = widget.homeData;
      time2LastUpdate = DateTime.now().difference(_homeData.lastUpdate);
    });
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    _isTablet = Defines.checkisTablet(context);
    return Padding(
      padding: EdgeInsets.only(
        top: _isTablet ? 0 : _screenHeight * 0.55,
      ),
      child: Stack(
        children: [
          if (widget.loading | widget.loadingFailed)
            _isTablet
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: _screenHeight * 0.03),
                    child: LinearProgressIndicator(
                      color: widget.loadingFailed ? Color(0xFFF73A61) : AppTheme.mainColor,
                      backgroundColor: Colors.white,
                      value: widget.loadingFailed ? 100 : null,
                    ),
                  )
                : LinearProgressIndicator(
                    color: widget.loadingFailed ? Color(0xFFF73A61) : AppTheme.mainColor,
                    backgroundColor: AppTheme.mainBackgroud,
                    value: widget.loadingFailed ? 100 : null,
                  ),
          Padding(
            padding: EdgeInsets.only(
              top: _screenHeight * 0.018,
              left: _isTablet ? _screenWidth * 0.02 : _screenWidth * 0.07,
              right: _isTablet ? _screenWidth * 0.02 : _screenWidth * 0.07,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 20,
                  width: (widget._com.getConnectionType() == Connection.internet) ? 170 : 160,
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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: (widget._com.getConnectionType() == Connection.local)
                              ? AppTheme.mainColor
                              : (widget._com.getConnectionType() == Connection.internet)
                                  ? AppTheme.deactive
                                  : Color(0xFFF73A61),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      Text(
                        (widget._com.getConnectionType() == Connection.local)
                            ? 'Local Connection'
                            : (widget._com.getConnectionType() == Connection.internet)
                                ? 'Internet Connection'
                                : 'No Connection',
                        style: TextStyle(
                          fontFamily: 'WorkSans',
                          fontSize: 13,
                        ),
                      )
                    ],
                  ),
                ),
                if (widget._com.getConnectionType() == Connection.internet)
                  Text(
                    time2LastUpdate > Duration(hours: 24)
                        ? 'Last update ${time2LastUpdate.inDays} days ago'
                        : 'Last update at ${_homeData.lastUpdate.hour.toString().padLeft(2, '0')}:${_homeData.lastUpdate.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          GridView.count(
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              left: _isTablet ? _screenWidth * 0.02 : _screenWidth * 0.07,
              right: _isTablet ? _screenWidth * 0.02 : _screenWidth * 0.07,
              top: _isTablet ? _screenHeight * 0.09 : _screenHeight * 0.073,
            ),
            mainAxisSpacing: _screenHeight * 0.02,
            crossAxisSpacing: _isTablet ? _screenWidth * 0.04 : _screenWidth * 0.05,
            crossAxisCount: 3,
            childAspectRatio: (_screenHeight / _screenWidth < 1.8) ? 0.85 : 0.75,
            children: List.generate(3, (index) {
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
                              ? uvTap
                              : homeTap,
                  active: (widget._com.getConnectionType() == Connection.local) & _homeData.systemOn,
                  duration: (index == 0)
                      ? _homeData.sleepDuration
                      : (index == 1)
                          ? _homeData.boostDuration
                          : (index == 2)
                              ? _homeData.uvDuration
                              : _homeData.powerSaveDuration,
                  isCalender: (index == 0)
                      ? _homeData.sleepCalender
                      : (index == 1)
                          ? false
                          : (index == 2)
                              ? _homeData.uvCalender
                              : false,
                  onCalenderSet: (index == 0)
                      ? sleepCalender
                      : (index == 1)
                          ? null
                          : (index == 2)
                              ? uvCalender
                              : null,
                  calenderStart: (index == 0)
                      ? _homeData.sleepStart
                      : (index == 2)
                          ? _homeData.uvStart
                          : Duration.zero,
                  calenderStop: (index == 0)
                      ? _homeData.sleepStop
                      : (index == 2)
                          ? _homeData.uvStop
                          : Duration.zero,
                  forceZero: (index == 0)
                      ? forceSleepZero
                      : (index == 1)
                          ? forceBoostZero
                          : false,
                );
              });
            }),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: _isTablet ? _screenHeight * 0.29 : _screenHeight * 0.27,
              left: _isTablet ? _screenWidth * 0.02 : _screenWidth * 0.07,
              right: _isTablet ? _screenWidth * 0.02 : _screenWidth * 0.07,
              bottom: _isTablet ? _screenHeight * 0.04 : _screenHeight * 0.11,
            ),
            child: OnOffButton(
              isActive: (widget._com.getConnectionType() != Connection.noConnection),
              connection: widget._com.getConnectionType(),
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
    widget.onChange(_homeData, 'onOff');
  }

  void sleepTap(Duration dur) {
    setState(() {
      forceBoostZero = true;
      forceSleepZero = false;
    });
    _homeData.sleepDuration = dur;
    _homeData.boostDuration = Duration.zero;
    widget.onChange(_homeData, 'sleep');
  }

  void sleepCalender(Duration start, Duration stop) {
    _homeData.sleepCalender = true;
    if (start == Duration.zero && stop == Duration.zero) _homeData.sleepCalender = false;
    _homeData.sleepStart = start;
    _homeData.sleepStop = stop;
    widget._com.setCalender(start, stop, 'SLC');
  }

  void boostTap(Duration dur) {
    setState(() {
      forceSleepZero = true;
      forceBoostZero = false;
    });
    _homeData.boostDuration = dur;
    _homeData.sleepDuration = Duration.zero;
    widget.onChange(_homeData, 'boost');
  }

  void homeTap(Duration dur) {
    print('home');
  }

  void uvTap(Duration dur) {
    _homeData.uvDuration = dur;
    widget.onChange(_homeData, 'uv');
  }

  void uvCalender(Duration start, Duration stop) {
    _homeData.uvCalender = true;
    if (start == Duration.zero && stop == Duration.zero) _homeData.uvCalender = false;
    _homeData.uvStart = start;
    _homeData.uvStop = stop;
    widget._com.setCalender(start, stop, 'UVC');
  }
}
