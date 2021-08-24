import 'package:flutter/material.dart';
import 'package:icon_badge/icon_badge.dart';

import '../defines.dart';
import '../communication.dart';
import '../theme.dart';

class ShowNotification extends StatefulWidget {
  final Communication com;
  const ShowNotification({Communication communication}) : com = communication;

  @override
  _ShowNotificationState createState() => _ShowNotificationState();
}

class _ShowNotificationState extends State<ShowNotification> {
  final GlobalKey _menuKey = new GlobalKey();
  List<dynamic> notifList = [];
  @override
  void initState() {
    widget.com.getNotifications().then((value) {
      setState(() {
        notifList = value;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool _isTablet = Defines.checkisTablet(context);
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return PopupMenuButton(
      onCanceled: () {},
      onSelected: (value) {
        widget.com.readNotification(value).then((value) {
          widget.com.getNotifications().then((value) {
            setState(() {
              notifList = value;
            });
          });
        });
      },
      enabled: true,
      key: _menuKey,
      elevation: 25,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_screenHeight * 0.02)),
      ),
      offset: Offset(0, 0),
      padding: EdgeInsets.symmetric(vertical: _screenHeight),
      child: _isTablet
          ? IconBadge(
              right: 0,
              hideZero: true,
              itemCount: notifList.length,
              badgeColor: Colors.red,
              icon: Icon(
                Icons.notifications_outlined,
                size: _isTablet ? _screenHeight * 0.06 : _screenWidth * 0.09,
              ),
            )
          : Icon(
              Icons.notifications_outlined,
              size: _isTablet ? _screenHeight * 0.06 : _screenWidth * 0.09,
            ),
      itemBuilder: (BuildContext context) => List.generate(
        notifList.length,
        (index) => PopupMenuItem(
          value: notifList[index]['id'],
          child: Container(
            width: _isTablet ? _screenWidth : _screenWidth * 0.5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notifList[index]['title'],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: _isTablet ? _screenHeight * 0.02 : _screenHeight * 0.018,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      notifList[index]['description'],
                      style: TextStyle(
                        fontSize: _isTablet ? _screenHeight * 0.018 : _screenHeight * 0.016,
                      ),
                    ),
                    Container(
                      width: _isTablet ? _screenWidth * 0.01 : _screenWidth * 0.02,
                      height: _isTablet ? _screenHeight * 0.01 : _screenWidth * 0.02,
                      decoration: BoxDecoration(
                        color: AppTheme.mainColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                Divider(
                  height: _screenHeight * 0.04,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
