import 'package:final_app/main_screen/on_off_button.dart';
import 'package:flutter/material.dart';

import 'control_key.dart';
import 'on_off_button.dart';

class ControlKeys extends StatefulWidget {
  @override
  _ControlKeysState createState() => _ControlKeysState();
}

class _ControlKeysState extends State<ControlKeys> {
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
      title: 'Home/Away',
      image: 'assets/images/home_away.svg',
      tap: homeTap,
    ),
    Button(
      title: 'UV Lamp',
      image: 'assets/images/uv_lamp.svg',
      tap: uvTap,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: _screenHeight * 0.56,
            bottom: _screenHeight * 0.1,
          ),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  top: _screenHeight * 0.005,
                  left: _screenWidth * 0.07,
                  right: _screenWidth * 0.07,
                ),
                child: Container(
                  height: 20,
                  width: 140, //150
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
                          color: Color(0xFF54D2C3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      Text(
                        'Local Connection',
                        style: TextStyle(
                            fontFamily: 'WorkSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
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
                  top: (_screenHeight / _screenWidth > 1.8)
                      ? _screenHeight * 0.05
                      : _screenHeight * 0.01,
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
                    );
                  });
                }),
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: (_screenHeight / _screenWidth > 1.8)
                      ? _screenHeight * 0.27
                      : _screenHeight * 0.265,
                  left: _screenWidth * 0.07,
                  right: _screenWidth * 0.07,
                  bottom: _screenHeight * 0.01,
                ),
                child: OnOffButton(),
              ),
            ],
          ),
        ),
      ],
    );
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

void turnOnOffTap() {
  print('turn On Off');
}
