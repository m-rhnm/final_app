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
      tap: sleepTap,
    ),
    Button(
      title: 'Boost Mode',
      image: 'assets/images/boost.svg',
      tap: boostTap,
    ),
    Button(
      title: 'Power Save',
      image: 'assets/images/save-energy.svg',
      tap: homeTap,
    ),
    Button(
      title: 'UV Lamp',
      image: 'assets/images/uv_lamp.svg',
      tap: uvTap,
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
                  onTap: buttons[index].tap,
                  active: widget._com.isLocal(),
                  duration: Duration(minutes: 3),
                  isCalender: true,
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
}

void sleepTap(bool val) {
  print('sleep');
}

void boostTap(bool val) {
  print('boost');
}

void homeTap(bool val) {
  print('home');
}

void uvTap(bool val) {
  print('uv');
}
