import 'package:flutter/material.dart';
import 'package:marquee_widget/marquee_widget.dart';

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
  List<dynamic> notifList = [];
  bool _isGetting = false;
  @override
  void initState() {
    widget.com.getNotifications().then((value) {
      if (mounted) {
        setState(() {
          notifList = value;
        });
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool _isTablet = Defines.checkisTablet(context);
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Container(
      width: _isTablet ? _screenHeight * 0.05 : _screenWidth * 0.09,
      height: _isTablet ? _screenHeight * 0.05 : _screenWidth * 0.09,
      child: _isGetting
          ? Container(
              width: _isTablet ? 10 : 10,
              height: _isTablet ? 10 : 10,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 4,
              ),
            )
          : Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    if (mounted) {
                      setState(() {
                        _isGetting = true;
                      });
                    }
                    widget.com.getNotifications().then((value) {
                      if (mounted) {
                        setState(() {
                          _isGetting = false;
                        });
                      }
                      notifList = value;
                      Navigator.of(context)
                          .push(PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) {
                              return NotificationPopupCard(
                                notifList: notifList,
                                communication: widget.com,
                              );
                            },
                            barrierColor: Colors.black54,
                            opaque: false,
                            barrierDismissible: true,
                            maintainState: true,
                            transitionDuration: const Duration(milliseconds: 300),
                            transitionsBuilder: (context, animation, anotherAnimation, child) {
                              animation = CurvedAnimation(curve: Curves.easeOut, parent: animation);
                              return ScaleTransition(
                                scale: animation,
                                child: child,
                                alignment: _isTablet ? Alignment.topLeft : Alignment.topRight,
                              );
                            },
                          ))
                          .then(
                            (value) => widget.com.getNotifications().then(
                              (value) {
                                if (mounted) {
                                  setState(() {
                                    notifList = value;
                                  });
                                }
                              },
                            ),
                          );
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
                      padding: EdgeInsets.only(right: _isTablet ? _screenHeight * 0.008 : _screenWidth * 0.01, top: 5),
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
    );
  }
}

class NotificationPopupCard extends StatefulWidget {
  final List<dynamic> notifList;
  final Communication com;
  const NotificationPopupCard({Key key, List<dynamic> notifList, Communication communication})
      : this.notifList = notifList,
        this.com = communication,
        super(key: key);

  @override
  State<NotificationPopupCard> createState() => _NotificationPopupCardState();
}

class _NotificationPopupCardState extends State<NotificationPopupCard> {
  List<dynamic> _notifList;
  @override
  void initState() {
    _notifList = widget.notifList;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool _isTablet = Defines.checkisTablet(context);
    double _screenHeight = MediaQuery.of(context).size.height;
    double _screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.only(
        left: _isTablet ? _screenWidth * 0.02 : _screenWidth * 0.2,
        right: _isTablet ? _screenWidth * 0.65 : _screenWidth * 0.05,
        top: _isTablet ? _screenHeight * 0.03 : _screenHeight * 0.05,
        bottom: _notifList.length >= 8
            ? _screenHeight * 0.3
            : (_screenHeight * 0.3) + ((7 - _notifList.length) * _screenHeight * 0.08),
      ),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        child: Column(
          children: [
            Container(
              height: _screenHeight * 0.05,
              padding: EdgeInsets.symmetric(horizontal: _isTablet ? _screenWidth * 0.03 : _screenWidth * 0.05),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(topLeft: Radius.circular(20.0), topRight: Radius.circular(20.0)),
                color: Colors.white,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 2,
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notifications(${widget.notifList.length})',
                    style: TextStyle(
                      fontSize: _isTablet ? _screenHeight * 0.02 : _screenHeight * 0.018,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  InkWell(
                    onTap: () => widget.com.readAllNotifications().then((value) {
                      if (value && mounted) Navigator.of(context).pop();
                    }),
                    child: Text(
                      'Clear all',
                      style: TextStyle(
                        fontSize: _isTablet ? _screenHeight * 0.018 : _screenHeight * 0.016,
                        color: AppTheme.mainColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Scrollbar(
                radius: Radius.circular(10.0),
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(
                      horizontal: _isTablet ? _screenWidth * 0.03 : _screenWidth * 0.05, vertical: _screenHeight * 0.02),
                  itemCount: widget.notifList.length,
                  itemBuilder: (context, index) {
                    List _date = widget.notifList[index]['created_at'].split(' ');
                    return Container(
                      height: _screenHeight * 0.08,
                      child: (widget.notifList[index]['is_important'] == 'Permanent')
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        child: Marquee(
                                          child: Text(
                                            widget.notifList[index]['title'],
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: _isTablet ? _screenHeight * 0.02 : _screenHeight * 0.018,
                                            ),
                                          ),
                                          animationDuration: Duration(seconds: 3),
                                          pauseDuration: Duration(seconds: 1),
                                          directionMarguee: DirectionMarguee.oneDirection,
                                          autoRepeat: true,
                                          forwardAnimation: Curves.easeInOut,
                                        ),
                                      ),
                                    ),
                                    VerticalDivider(
                                      width: _screenWidth * 0.01,
                                    ),
                                    Text(
                                      _date[_date.length - 2] + ' ' + _date[_date.length - 1],
                                      style: TextStyle(
                                        fontSize: _isTablet ? _screenHeight * 0.016 : _screenHeight * 0.014,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      widget.notifList[index]['description'],
                                      style: TextStyle(
                                        fontSize: _isTablet ? _screenHeight * 0.018 : _screenHeight * 0.016,
                                      ),
                                    ),
                                    if (widget.notifList[index]['is_important'] == 'Permanent')
                                      Icon(
                                        Icons.warning_rounded,
                                        size: _screenHeight * 0.025,
                                        color: AppTheme.mainColor,
                                      )
                                  ],
                                ),
                                Divider(
                                  height: _screenHeight * 0.03,
                                ),
                              ],
                            )
                          : Dismissible(
                              direction: _isTablet ? DismissDirection.endToStart : DismissDirection.startToEnd,
                              key: Key(widget.notifList[index]['id']),
                              confirmDismiss: (dir) => widget.com.readNotification(_notifList[index]['id']),
                              onDismissed: (dir) {
                                if (mounted) {
                                  setState(() {
                                    _notifList.removeAt(index);
                                  });
                                }
                              },
                              background: Container(color: Colors.white),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Container(
                                          child: Marquee(
                                            child: Text(
                                              widget.notifList[index]['title'],
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: _isTablet ? _screenHeight * 0.02 : _screenHeight * 0.018,
                                              ),
                                            ),
                                            animationDuration: Duration(seconds: 3),
                                            pauseDuration: Duration(seconds: 1),
                                            directionMarguee: DirectionMarguee.oneDirection,
                                            autoRepeat: true,
                                            forwardAnimation: Curves.easeInOut,
                                          ),
                                        ),
                                      ),
                                      VerticalDivider(
                                        width: _screenWidth * 0.01,
                                      ),
                                      Text(
                                        _date[_date.length - 2] + ' ' + _date[_date.length - 1],
                                        style: TextStyle(
                                          fontSize: _isTablet ? _screenHeight * 0.016 : _screenHeight * 0.014,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        widget.notifList[index]['description'],
                                        style: TextStyle(
                                          fontSize: _isTablet ? _screenHeight * 0.018 : _screenHeight * 0.016,
                                        ),
                                      ),
                                      if (widget.notifList[index]['is_important'] == 'Permanent')
                                        Icon(
                                          Icons.warning_rounded,
                                          size: _screenHeight * 0.025,
                                          color: AppTheme.mainColor,
                                        )
                                    ],
                                  ),
                                  Divider(
                                    height: _screenHeight * 0.03,
                                  ),
                                ],
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
