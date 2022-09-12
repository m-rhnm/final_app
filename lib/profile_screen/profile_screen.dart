import 'package:final_app/register_network/register_network.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../theme.dart';
import '../log_in/signup.dart';
import '../log_in/signin.dart';
import '../register_network/register_users.dart';
import '../communication.dart';
import '../defines.dart';

class ProfileScreen extends StatefulWidget {
  final Communication com;
  ProfileScreen(this.com);
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isTablet = false;
  PackageInfo packageInfo;

  @override
  void initState() {
    PackageInfo.fromPlatform().then((value) {
      setState(() {
        packageInfo = value;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    _isTablet = Defines.checkisTablet(context);
    return Padding(
      padding: EdgeInsets.only(
        top: _notificationHeight,
        left: _isTablet ? _screenWidth * 0.18 : _screenWidth * 0.05,
        right: _isTablet ? _screenWidth * 0.18 : _screenWidth * 0.05,
      ),
      child: Container(
        height: _screenHeight - _notificationHeight,
        child: Column(
          crossAxisAlignment: _isTablet ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SignUp(
                      isNew: false,
                      communication: widget.com,
                    ),
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: _isTablet ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                children: [
                  Text(
                    widget.com.getUsername(),
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: _isTablet ? _screenWidth * 0.035 : _screenWidth * 0.15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    widget.com.getUserRole(),
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: _isTablet ? _screenWidth * 0.015 : _screenWidth * 0.05,
                      color: Colors.grey,
                      fontWeight: FontWeight.w100,
                    ),
                  ),
                ],
              ),
            ),
            // Divider(
            //   height: _screenHeight * 0.01,
            //   color: AppTheme.mainBackgroud,
            // ),
            // profileItem(
            //     height: _screenHeight,
            //     width: _screenWidth,
            //     title: 'Network ID',
            //     onPressed: null,
            //     icon: CupertinoIcons.antenna_radiowaves_left_right),
            Column(
              children: [
                profileItem(
                    height: _screenHeight,
                    width: _screenWidth,
                    title: 'Registered User',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RegisredUsers(
                            communication: widget.com,
                          ),
                        ),
                      );
                    },
                    icon: CupertinoIcons.person_alt),
                profileItem(
                    height: _screenHeight, width: _screenWidth, title: 'About us', onPressed: null, icon: CupertinoIcons.info),
                profileItem(
                    height: _screenHeight,
                    width: _screenWidth,
                    title: 'Contact us',
                    onPressed: null,
                    icon: CupertinoIcons.phone_fill),
                profileItem(
                    height: _screenHeight,
                    width: _screenWidth,
                    title: 'Change AP',
                    onPressed: () {
                      // if (widget.com.getConnectionType() == Connection.local) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RegisterNetwork(
                            step: 1,
                            isNew: false,
                            user: widget.com.getUser(),
                          ),
                        ),
                      );
                      // } else {
                      //   ScaffoldMessenger.of(context).showSnackBar(
                      //     SnackBar(
                      //       content: Container(
                      //         height: 18,
                      //         alignment: Alignment.center,
                      //         child: Text("Connection is not Local"),
                      //       ),
                      //     ),
                      //   );
                      // }
                    },
                    icon: Icons.wifi_rounded),
                profileItem(
                    height: _screenHeight, width: _screenWidth, title: 'Log out', onPressed: logoutConfirm, icon: Icons.logout),
                Divider(
                  height: _screenHeight * 0.05,
                  color: Colors.transparent,
                ),
                Column(
                  children: [
                    Text(
                      'iCare',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: _screenHeight * 0.025,
                      ),
                    ),
                    Text(
                      (packageInfo == null) ? '-.-.-' : packageInfo.version,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: _screenHeight * 0.015,
                      ),
                    ),
                  ],
                ),

                // if (widget.com.getUserRole() == 'setup')
                //   profileItem(
                //       height: _screenHeight,
                //       width: _screenWidth,
                //       title: 'Reset factory',
                //       onPressed: () {
                //         widget.com.resetFactory(true).then((value) => Navigator.pushReplacement(
                //               context,
                //               MaterialPageRoute(
                //                 builder: (context) => RegisterNetwork(
                //                   user: widget.com.getUser(),
                //                 ),
                //               ),
                //             ));
                //       },
                //       icon: Icons.settings_backup_restore),
                Divider(
                  height: _screenHeight * 0.05,
                  color: AppTheme.mainBackgroud,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget profileItem({double height, double width, String title, Function onPressed, IconData icon}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: _isTablet ? height * 0.02 : height * 0.01),
      child: InkWell(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: width * 0.03),
          height: _isTablet ? height * 0.06 : height * 0.06,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_isTablet ? 30.0 : 20.0),
            color: Colors.white,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: AppTheme.mainColor,
                size: _isTablet ? width * 0.025 : width * 0.08,
              ),
              VerticalDivider(
                color: Colors.white,
              ),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: _isTablet ? width * 0.015 : width * 0.045,
                  color: Colors.black,
                  fontWeight: FontWeight.w100,
                ),
              ),
              VerticalDivider(
                color: Colors.white,
              ),
              if (title == 'Network ID')
                Expanded(
                  child: Container(
                    alignment: Alignment.center,
                    height: height * 0.04,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.0),
                      color: Colors.grey[200],
                    ),
                    child: Text(
                      '123456789',
                      style: TextStyle(
                        fontFamily: 'WorkSans',
                        fontSize: width * 0.05,
                        color: Colors.grey,
                        fontWeight: FontWeight.w100,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        onTap: onPressed,
      ),
    );
  }

  void logoutConfirm() {
    showModalBottomSheet(
      backgroundColor: AppTheme.mainBackgroud,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      context: context,
      builder: (BuildContext context) {
        double _modalHeight = MediaQuery.of(context).size.height;
        double _modalWidth = MediaQuery.of(context).size.width;
        return Container(
          padding: EdgeInsets.only(
            top: _modalHeight * 0.03,
            left: _isTablet ? _modalWidth * 0.3 : 0,
            right: _isTablet ? _modalWidth * 0.3 : 0,
          ),
          alignment: Alignment.center,
          height: _modalHeight * 0.20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: _modalHeight * 0.025,
                    color: Colors.black,
                  ),
                  children: <TextSpan>[
                    TextSpan(text: 'Are you sure you want to '),
                    TextSpan(
                      text: 'log out',
                      style: TextStyle(color: AppTheme.mainColor),
                    ),
                    TextSpan(text: '?'),
                  ],
                ),
              ),
              Divider(
                color: AppTheme.mainBackgroud,
                height: _modalHeight * 0.03,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    splashColor: Colors.white.withOpacity(0.3),
                    child: Ink(
                      height: _modalHeight * 0.05,
                      width: _isTablet ? _modalWidth * 0.18 : _modalWidth * 0.35,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.mainColor, width: 1.5),
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'No',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: AppTheme.mainColor,
                          ),
                        ),
                      ),
                    ),
                    onTap: () => Navigator.pop(context),
                  ),
                  InkWell(
                    splashColor: Colors.white.withOpacity(0.3),
                    child: Ink(
                      height: _modalHeight * 0.05,
                      width: _isTablet ? _modalWidth * 0.18 : _modalWidth * 0.35,
                      decoration: BoxDecoration(
                        color: AppTheme.mainColor,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Yes',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    onTap: () {
                      LocalStorage storage = LocalStorage('userAuth.json');
                      storage.ready.then((value) {
                        storage.setItem('user', null).then((value) => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SignIn(),
                              ),
                            ));
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
