import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TabletNavigation extends StatefulWidget {
  final int currentIndex;
  final Function onTap;

  const TabletNavigation({@required this.currentIndex, @required this.onTap(int idx)});

  @override
  _TabletNavigationState createState() => _TabletNavigationState();
}

class _TabletNavigationState extends State<TabletNavigation> {
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Container(
      width: _screenWidth * 0.2,
      height: _screenHeight * 0.5,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              height: _screenHeight * 0.1,
              width: _screenWidth * 0.18,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(_screenHeight * 0.04),
                  bottomLeft: Radius.circular(_screenHeight * 0.04),
                ),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              tabletNavigationButton(
                  title: 'My Air',
                  iconPath: 'assets/images/home_icon.svg',
                  index: 0,
                  height: _screenHeight,
                  width: _screenWidth),
              tabletNavigationButton(
                  title: 'Sensor',
                  iconPath: 'assets/images/sensor_icon.svg',
                  index: 1,
                  height: _screenHeight,
                  width: _screenWidth),
              tabletNavigationButton(
                  title: 'Unit',
                  iconPath: 'assets/images/unit_icon.svg',
                  index: 2,
                  height: _screenHeight,
                  width: _screenWidth),
              tabletNavigationButton(
                  title: 'Profile',
                  iconPath: 'assets/images/profile_icon.svg',
                  index: 3,
                  height: _screenHeight,
                  width: _screenWidth),
            ],
          ),
        ],
      ),
    );
  }

  Widget tabletNavigationButton({String title, String iconPath, int index, double height, double width}) {
    return Padding(
      padding: EdgeInsets.only(left: width * 0.05),
      child: InkWell(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SvgPicture.asset(
              iconPath,
              color: widget.currentIndex == index ? Colors.black : Colors.white,
              height: height * 0.045,
            ),
            Container(
              width: 15,
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: height * 0.02,
                fontFamily: 'WorkSans',
                fontWeight: FontWeight.w500,
                color: widget.currentIndex == index ? Colors.black : Colors.white,
              ),
            ),
          ],
        ),
        onTap: () {
          widget.onTap(index);
        },
      ),
    );
  }
}
