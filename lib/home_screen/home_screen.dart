import 'package:flutter/material.dart';
import 'dart:async';
import 'package:localstorage/localstorage.dart';

import 'aqi_comparison.dart';
import 'health_recom.dart';
import 'control_keys.dart';
import '../communication.dart';
import '../defines.dart';
import 'home_chart.dart';
import 'co2_indicator.dart';
import '../sensor_screen/chart.dart';
import 'temp_hum_indicator.dart';

class HomeScreen extends StatefulWidget {
  final Communication _com;
  final Function update;
  final bool isTablet;
  HomeScreen(this._com, this.update, this.isTablet);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeScreenData _homeData = HomeScreenData();
  Timer _updateInterval;
  String tags = '';
  Map city;
  bool _isOnOff, _isTablet = false, _loading = true;
  double _screenWidth, _screenHeight;
  List<ChartData> chartData = [];

  Timer updateTimer;

  LocalStorage _lastState = LocalStorage('screensLastState.json');
  @override
  void initState() {
    _lastState.ready.then((value) {
      Map lastHomeState = _lastState.getItem('homeScreen');
      if (lastHomeState != null && mounted) {
        setState(() {
          _homeData = HomeScreenData().fromMap(lastHomeState);
        });
      }
      Map lastCity = _lastState.getItem('cityCondition');
      if (lastCity != null && mounted) {
        setState(() {
          city = lastCity;
        });
      }
    });
    timerCallback(updateTimer);
    super.initState();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    // if (widget._com.isReady()) {
    //   widget._com.getHomePageState().then((value) {
    //     if (value != null && mounted) {
    //       setState(() {
    //         _homeData = value;
    //       });
    //       if (widget.isTablet && _screenInit) {
    //         widget._com.getHomeChart().then((value) {
    //           if (value != null && mounted) {
    //             setState(() {
    //               chartData = value;
    //             });
    //             _screenInit = false;
    //           }
    //         });
    //       }
    //     }
    //   });
    // }
    // widget._com.getCityCondition().then((value) {
    //   if (value != null && mounted) {
    //     setState(() {
    //       city = value;
    //     });
    //   }
    // });

    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    updateTimer.cancel();
    _lastState.ready.then((value) async {
      await _lastState.setItem('homeScreen', _homeData.toMap());
      await _lastState.setItem('cityCondition', city);
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _isTablet = Defines.checkisTablet(context);
    _screenWidth = MediaQuery.of(context).size.width;
    _screenHeight = MediaQuery.of(context).size.height;
    return RefreshIndicator(
      onRefresh: () async {
        if (widget._com.isReady()) {
          if (mounted) {
            setState(() {
              _loading = true;
            });
          }
          HomeScreenData res = await widget._com.getHomePageState();
          if (res != null && mounted) {
            setState(() {
              _homeData = res;
            });
          }
          Map cityRes = await widget._com.getCityCondition();
          if (cityRes != null && mounted) {
            setState(() {
              city = cityRes;
              _loading = false;
            });
          }

          return;
        }
      },
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: !_isTablet
              ? Stack(
                  children: [
                    AqiComparison(_homeData, city, widget._com),
                    ControlKeys(widget._com, _homeData, changeHappen, _loading),
                    HealthRecommendation(
                      aqi: (city == null) ? 85 : city['data']['current']['pollution']['aqius'],
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(
                      height: _screenHeight * 0.25,
                      width: double.infinity,
                      child: AqiComparison(_homeData, city, widget._com),
                    ),
                    Container(
                      height: _screenHeight * 0.6,
                      width: double.infinity,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: _screenWidth * 0.35,
                                height: _screenHeight * 0.4,
                                // padding: EdgeInsets.all(_screenHeight * 0.02),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(_screenHeight * 0.03),
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: ControlKeys(widget._com, _homeData, changeHappen, _loading),
                              ),
                              Container(
                                width: _screenWidth * 0.35,
                                height: _screenHeight * 0.16,
                                child: HealthRecommendation(
                                  aqi: (city == null) ? 85 : city['data']['current']['pollution']['aqius'],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: _screenWidth * 0.35,
                            height: double.infinity,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: _screenHeight * 0.17,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Container(
                                        width: _screenWidth * 0.23,
                                        height: _screenHeight * 0.16,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(_screenHeight * 0.03),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.1),
                                              blurRadius: 10,
                                            ),
                                          ],
                                        ),
                                        child: TempHumIndicator(_homeData.hum, _homeData.temp),
                                      ),
                                      Container(
                                        width: _screenWidth * 0.1,
                                        height: _screenHeight * 0.16,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(_screenHeight * 0.03),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.1),
                                              blurRadius: 10,
                                            ),
                                          ],
                                        ),
                                        child: CO2Indicator(
                                          value: _homeData.co2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  height: _screenHeight * 0.39,
                                  padding: EdgeInsets.only(right: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(_screenHeight * 0.03),
                                    boxShadow: <BoxShadow>[
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: HomeChart(chartData),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
        ),
      ),
    );
  }

  void changeHappen(HomeScreenData data, String tag) {
    tags = tags + tag;
    if (_updateInterval != null) _updateInterval.cancel();
    _updateInterval = Timer.periodic(Duration(seconds: 3), (timer) {
      timer.cancel();
      intervalCallback(data);
    });
  }

  void intervalCallback(HomeScreenData data) {
    _isOnOff = tags.contains('onOff');
    widget._com.setHomePageState(data, tags).then((value) {
      if (!_isOnOff) widget.update();
    });
    tags = '';
  }

  void timerCallback(Timer timer) {
    if (mounted) {
      setState(() {
        _loading = true;
      });
    }
    if (timer != null) timer.cancel();
    updateTimer = Timer.periodic(Duration(hours: 1), timerCallback);
    if (widget._com.isReady()) {
      widget._com.getHomePageState().then((value) {
        if (value != null && mounted) {
          setState(() {
            _homeData = value;
            _loading = false;
          });
          if (widget.isTablet) {
            widget._com.getHomeChart().then((value) {
              if (value != null && mounted) {
                setState(() {
                  chartData = value;
                });
              }
            });
          }
        }
      });
    }
    widget._com.getCityCondition().then((value) {
      if (value != null && mounted) {
        setState(() {
          city = value;
        });
      }
    });
  }
}

class HomeScreenData {
  int aqi, hum, temp;
  Duration sleepDuration, boostDuration, uvDuration, powerSaveDuration;
  bool systemOn, sleepCalender, uvCalender;
  Duration sleepStart, sleepStop, uvStart, uvStop;
  DateTime lastUpdate;
  int co2;

  HomeScreenData({
    int aqi = 0,
    int hum = 0,
    int temp = 0,
    bool onOff = false,
    int co2 = 0,
    Duration sleepDuration = Duration.zero,
    Duration boostDuration = Duration.zero,
    Duration uvDuration = Duration.zero,
    Duration powerSaveDuration = Duration.zero,
    bool sleepCalender = false,
    bool uvCalender = false,
    Duration sleepStart = Duration.zero,
    Duration sleepStop = Duration.zero,
    Duration uvStart = Duration.zero,
    Duration uvStop = Duration.zero,
    DateTime lastUpdate,
  })  : this.aqi = aqi,
        this.temp = temp,
        this.co2 = co2,
        this.hum = hum,
        this.systemOn = onOff,
        this.sleepDuration = sleepDuration,
        this.boostDuration = boostDuration,
        this.uvDuration = uvDuration,
        this.powerSaveDuration = powerSaveDuration,
        this.sleepCalender = sleepCalender,
        this.uvCalender = uvCalender,
        this.sleepStart = sleepStart,
        this.sleepStop = sleepStop,
        this.uvStart = uvStart,
        this.uvStop = uvStop,
        this.lastUpdate = lastUpdate ?? DateTime.now();

  Map toMap() {
    Map state = {
      'aqi': this.aqi,
      'temp': this.temp,
      'hum': this.hum,
      'co2': this.co2,
      'systemOn': this.systemOn,
      'sleepDuration': this.sleepDuration.inSeconds,
      'boostDuration': this.boostDuration.inSeconds,
      'uvDuration': this.uvDuration.inSeconds,
      'powerSaveDuration': this.powerSaveDuration.inSeconds,
      'sleepCalender': this.sleepCalender,
      'uvCalender': this.uvCalender,
      'sleepStart': this.sleepStart.inSeconds,
      'sleepStop': this.sleepStop.inSeconds,
      'uvStart': this.uvStart.inSeconds,
      'uvStop': this.uvStop.inSeconds,
      'lastUpdate': this.lastUpdate.toString(),
    };
    return state;
  }

  HomeScreenData fromMap(Map state) {
    return HomeScreenData(
      aqi: state['aqi'],
      temp: state['temp'],
      hum: state['hum'],
      onOff: state['systemOn'],
      co2: state['co2'],
      sleepDuration: Duration(seconds: state['sleepDuration']),
      boostDuration: Duration(seconds: state['boostDuration']),
      uvDuration: Duration(seconds: state['uvDuration']),
      powerSaveDuration: Duration(seconds: state['powerSaveDuration']),
      sleepCalender: state['sleepCalender'],
      uvCalender: state['uvCalender'],
      sleepStart: Duration(seconds: state['sleepStart']),
      sleepStop: Duration(seconds: state['sleepStop']),
      uvStart: Duration(seconds: state['uvStart']),
      uvStop: Duration(seconds: state['uvStop']),
      lastUpdate: DateTime.parse(state['lastUpdate']),
    );
  }
}
