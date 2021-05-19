import 'package:flutter/material.dart';
import 'dart:async';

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

  @override
  void initState() {
    if (widget._com.isReady()) {
      widget._com.getHomePageState().then((value) {
        setState(() {
          _homeData = value;
        });
      });
    }
    super.initState();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    if (widget._com.isReady()) {
      widget._com.getHomePageState().then((value) {
        setState(() {
          _homeData = value;
        });
      });
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        if (widget._com.isReady()) {
          HomeScreenData res = await widget._com.getHomePageState();
          setState(() {
            _homeData = res;
          });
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
    if (_updateInterval != null) _updateInterval.cancel();
    _updateInterval = Timer.periodic(Duration(seconds: 3), (timer) {
      timer.cancel();
      intervalCallback(data, tag);
    });
  }

  void intervalCallback(HomeScreenData data, String tag) {
    widget._com.setHomePageState(data, tag);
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
}
