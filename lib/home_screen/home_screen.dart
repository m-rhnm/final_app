import 'package:flutter/material.dart';
import 'dart:async';
import 'package:localstorage/localstorage.dart';

import 'aqi_comparison.dart';
import 'health_recom.dart';
import 'control_keys.dart';
import '../communication.dart';

class HomeScreen extends StatefulWidget {
  final Communication _com;
  HomeScreen(this._com);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeScreenData _homeData = HomeScreenData();
  Timer _updateInterval;
  String tags = '';

  LocalStorage _lastState = LocalStorage('screensLastState.json');
  @override
  void initState() {
    _lastState.ready.then((value) {
      Map lastHomeState = _lastState.getItem('homeScreen');
      print(lastHomeState);
      if (lastHomeState != null) {
        setState(() {
          _homeData = HomeScreenData().fromMap(lastHomeState);
        });
      }
    });
    if (widget._com.isReady()) {
      widget._com.getHomePageState().then((value) {
        if (value != null) {
          setState(() {
            _homeData = value;
          });
        }
      });
    }
    super.initState();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    if (widget._com.isReady()) {
      widget._com.getHomePageState().then((value) {
        if (value != null) {
          setState(() {
            _homeData = value;
          });
        }
      });
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _lastState.ready.then((value) async {
      await _lastState.setItem('homeScreen', _homeData.toMap());
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        if (widget._com.isReady()) {
          HomeScreenData res = await widget._com.getHomePageState();
          if (res != null) {
            setState(() {
              _homeData = res;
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
          child: Stack(
            children: [
              AqiComparison(widget._com, _homeData),
              ControlKeys(widget._com, _homeData, changeHappen),
              HealthRecommendation(),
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
    widget._com.setHomePageState(data, tags);
    tags = '';
  }
}

class HomeScreenData {
  int aqi, hum, temp;
  Duration sleepDuration, boostDuration, uvDuration, powerSaveDuration;
  bool systemOn, sleepCalender, uvCalender;
  Duration sleepStart, sleepStop, uvStart, uvStop;

  HomeScreenData({
    int aqi = 0,
    int hum = 0,
    int temp = 0,
    bool onOff = false,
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
  })  : this.aqi = aqi,
        this.temp = temp,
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
        this.uvStop = uvStop;

  Map toMap() {
    Map state = {
      'aqi': this.aqi,
      'temp': this.temp,
      'hum': this.hum,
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
    };
    return state;
  }

  HomeScreenData fromMap(Map state) {
    return HomeScreenData(
      aqi: state['aqi'],
      temp: state['temp'],
      hum: state['hum'],
      onOff: state['systemOn'],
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
    );
  }
}
