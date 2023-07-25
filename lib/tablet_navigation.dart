import 'package:final_app/communication.dart';
import 'package:final_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'home_screen/notification.dart';

class TabletNavigation extends StatefulWidget {
  final int currentIndex;
  final Function onTap;
  final Communication communication;
  const TabletNavigation({@required this.currentIndex, @required this.onTap(int idx), this.communication});

  @override
  _TabletNavigationState createState() => _TabletNavigationState();
}

class _TabletNavigationState extends State<TabletNavigation> {
  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Column(
      children: [
        Container(
          width: _screenWidth * 0.15,
          padding: EdgeInsets.symmetric(vertical: _screenHeight * 0.01),
          alignment: Alignment.topLeft,
          child: ShowNotification(
            communication: widget.communication,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: _screenWidth * 0.1,
              height: _screenWidth * 0.1,
              padding: EdgeInsets.all(_screenHeight * 0.015),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // color: AppTheme.deactive,
                // boxShadow: <BoxShadow>[
                //   BoxShadow(
                //     color: Colors.black.withOpacity(0.1),
                //     blurRadius: 20,
                //   ),
                // ],
              ),
              child: Image.asset(
                'assets/images/app-icon-white.png',
                height: _screenHeight * 0.2,
              ),
            ),
            Container(
              height: _screenHeight * 0.01,
              width: 1,
            ),
            Text(
              widget.communication.getUsername(),
              style: TextStyle(
                color: Colors.white,
                fontSize: _screenHeight * 0.04,
              ),
            ),
            Text(
              widget.communication.getUserRole(),
              style: TextStyle(
                color: AppTheme.deactive,
                fontSize: _screenHeight * 0.02,
              ),
            )
          ],
        ),
        Padding(
          padding: EdgeInsets.only(top: _screenHeight * 0.09),
          child: Container(
            width: _screenWidth * 0.18,
            height: _screenHeight * 0.5,
            child: Stack(
              children: [
                AnimatedPositioned(
                  top: _screenHeight * 0.023 + widget.currentIndex * _screenHeight * 0.118,
                  left: _screenWidth * 0.02,
                  child: Container(
                    height: _screenHeight * 0.1,
                    width: _screenWidth * 0.16,
                    decoration: BoxDecoration(
                      color: AppTheme.mainBackgroud,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(_screenHeight * 0.045),
                        bottomLeft: Radius.circular(_screenHeight * 0.045),
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(-20, 0),
                        ),
                      ],
                    ),
                    child: CustomPaint(
                      painter: CurvePainter(),
                    ),
                  ),
                  duration: Duration(milliseconds: 250),
                  curve: Curves.fastOutSlowIn,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: _screenHeight * 0.05),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      tabletNavigationButton(
                        title: 'My Air',
                        iconPath: 'assets/images/home_icon.svg',
                        index: 0,
                        height: _screenHeight,
                        width: _screenWidth,
                        enable: true,
                      ),
                      tabletNavigationButton(
                        title: 'Sensor',
                        iconPath: 'assets/images/sensor_icon.svg',
                        index: 1,
                        height: _screenHeight,
                        width: _screenWidth,
                        enable: true,
                      ),
                      tabletNavigationButton(
                        title: 'Unit',
                        iconPath: 'assets/images/unit_icon.svg',
                        index: 2,
                        height: _screenHeight,
                        width: _screenWidth,
                        enable: false,
                      ),
                      tabletNavigationButton(
                        title: 'Profile',
                        iconPath: 'assets/images/profile_icon.svg',
                        index: 3,
                        height: _screenHeight,
                        width: _screenWidth,
                        enable: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget tabletNavigationButton({String title, String iconPath, int index, double height, double width, bool enable = true}) {
    return Padding(
      padding: EdgeInsets.only(left: width * 0.05),
      child: InkWell(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SvgPicture.asset(
              iconPath,
              // color: enable
              // ? AppTheme.deactive
              // : widget.currentIndex == index
              //     ? Colors.black
              //     : Colors.white,
              colorFilter: ColorFilter.mode(
                  enable
                      ? AppTheme.deactive
                      : widget.currentIndex == index
                          ? Colors.black
                          : Colors.white,
                  BlendMode.srcIn),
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
                color: enable
                    ? AppTheme.deactive
                    : widget.currentIndex == index
                        ? Colors.black
                        : Colors.white,
              ),
            ),
          ],
        ),
        onTap: enable
            ? () {
                widget.onTap(index);
              }
            : null,
      ),
    );
  }
}

class CurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint();
    paint.color = AppTheme.mainBackgroud;
    paint.style = PaintingStyle.fill;

    var path = Path();

    path.moveTo(0, size.height * 0.35);
    path.quadraticBezierTo(size.height * 0.04, size.height * 0.04, size.height * 0.35, 0);
    path.lineTo(size.width - size.height * 0.35, 0);
    path.quadraticBezierTo(size.width - size.height * 0.04, size.height * -0.04, size.width * 1.0, size.height * -0.35);
    path.lineTo(size.width, size.height * 1.35);
    path.quadraticBezierTo(size.width - size.height * 0.04, size.height * 1.04, size.width - size.height * 0.35, size.height);
    path.lineTo(size.height * 0.35, size.height);
    path.quadraticBezierTo(size.height * 0.04, size.height * 0.96, 0, size.height * 0.65);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}
