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
  bool _isGetting = false;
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
      onCanceled: () {
        widget.com.getNotifications().then((value) {
          setState(() {
            notifList = value;
          });
        });
      },
      onSelected: (value) {
        if (value != '0') {
          widget.com.getNotifications().then((value) {
            setState(() {
              notifList = value;
            });
          });
        } else {
          widget.com.readAllNotifications();
        }
      },
      enabled: true,
      key: _menuKey,
      elevation: 25,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_screenHeight * 0.02)),
      ),
      offset: Offset(0, 0),
      padding: EdgeInsets.symmetric(vertical: _screenHeight),
      child: Container(
        width: _isTablet ? _screenHeight * 0.05 : _screenWidth * 0.09,
        height: _isTablet ? _screenHeight * 0.05 : _screenWidth * 0.09,
        child: _isGetting
            ? Container(
                width: _isTablet ? 10 : 10,
                height: _isTablet ? 10 : 10,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              )
            : Stack(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isGetting = true;
                      });
                      widget.com.getNotifications().then((value) {
                        setState(() {
                          _isGetting = false;
                        });
                        notifList = value;
                        dynamic state = _menuKey.currentState;
                        state.showButtonMenu();
                      });
                    },
                    child: Icon(
                      Icons.notifications_outlined,
                      size: _isTablet ? _screenHeight * 0.05 : _screenWidth * 0.09,
                    ),
                  ),
                  if (notifList.isNotEmpty)
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding:
                            EdgeInsets.only(right: _isTablet ? _screenHeight * 0.008 : _screenWidth * 0.01, top: 5),
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
      itemBuilder: (BuildContext context) => List.generate(
        notifList.length + 1,
        (index) => (index == 0)
            ? PopupMenuItem(
                value: '0',
                child: Container(
                  width: _isTablet ? _screenWidth : _screenWidth * 0.5,
                  height: _screenHeight * 0.05,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: _isTablet ? _screenHeight * 0.02 : _screenHeight * 0.018,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Clear all',
                        style: TextStyle(
                          fontSize: _isTablet ? _screenHeight * 0.018 : _screenHeight * 0.016,
                          color: AppTheme.mainColor,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : PopupMenuItem(
                value: notifList[index - 1]['id'],
                child: Container(
                  width: _isTablet ? _screenWidth : _screenWidth * 0.5,
                  child: (notifList[index - 1]['is_important'] == 'Permanent')
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notifList[index - 1]['title'],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: _isTablet ? _screenHeight * 0.02 : _screenHeight * 0.018,
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  notifList[index - 1]['description'],
                                  style: TextStyle(
                                    fontSize: _isTablet ? _screenHeight * 0.018 : _screenHeight * 0.016,
                                  ),
                                ),
                                if (notifList[index - 1]['is_important'] == 'Permanent')
                                  Icon(
                                    Icons.warning_rounded,
                                    size: _screenHeight * 0.03,
                                    color: AppTheme.mainColor,
                                  )
                              ],
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: _screenHeight * 0.01),
                              child: Divider(
                                height: _screenHeight * 0.03,
                              ),
                            ),
                          ],
                        )
                      : Dismissible(
                          direction: _isTablet ? DismissDirection.endToStart : DismissDirection.startToEnd,
                          key: Key(notifList[index - 1]['id']),
                          onDismissed: (dir) {
                            widget.com.readNotification(notifList[index - 1]['id']).then((value) {
                              setState(() {
                                notifList.removeAt(index - 1);
                              });
                            });
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notifList[index - 1]['title'],
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: _isTablet ? _screenHeight * 0.02 : _screenHeight * 0.018,
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    notifList[index - 1]['description'],
                                    style: TextStyle(
                                      fontSize: _isTablet ? _screenHeight * 0.018 : _screenHeight * 0.016,
                                    ),
                                  ),
                                  if (notifList[index - 1]['is_important'] == 'Permanent')
                                    Icon(
                                      Icons.warning_rounded,
                                      size: _screenHeight * 0.03,
                                      color: AppTheme.mainColor,
                                    )
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: _screenHeight * 0.01),
                                child: Divider(
                                  height: _screenHeight * 0.03,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
      ),
    );
  }
}
