import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BottomNavigation extends StatefulWidget {
  final int currentIndex;
  final Function onTap;

  BottomNavigation(
      {@required this.currentIndex, @required this.onTap(int idx)});

  @override
  _BottomNavigationState createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    return Positioned(
      bottom: 0,
      left: 0,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: 15,
          left: _screenWidth * 0.03,
          right: _screenWidth * 0.03,
        ),
        child: Container(
          width: _screenWidth * 0.94,
          height: 55,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.all(Radius.circular(30.0)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
              )
            ],
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                bottomNavogationButton(
                    title: 'My Air',
                    iconPath: 'assets/images/home_icon.svg',
                    index: 0),
                bottomNavogationButton(
                    title: 'Sensor',
                    iconPath: 'assets/images/sensor_icon.svg',
                    index: 1),
                bottomNavogationButton(
                    title: 'Unit',
                    iconPath: 'assets/images/unit_icon.svg',
                    index: 2),
                bottomNavogationButton(
                    title: 'Profile',
                    iconPath: 'assets/images/profile_icon.svg',
                    index: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget bottomNavogationButton({String title, String iconPath, int index}) {
    return IconButton(
      icon: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            iconPath,
            color: widget.currentIndex == index ? Colors.black : Colors.grey,
          ),
          Container(
            height: 2,
          ),
          if (widget.currentIndex == index)
            Text(
              title,
              style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'WorkSans',
                  fontWeight: FontWeight.w800),
            ),
        ],
      ),
      splashRadius: 0.1,
      iconSize: 50,
      onPressed: () {
        widget.onTap(index);
      },
    );
  }
}
