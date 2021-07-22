import 'package:final_app/register_network/register_network.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';

import '../theme.dart';
import '../log_in/signup.dart';
import '../log_in/signin.dart';
import '../register_network/register_users.dart';
import '../communication.dart';

class ProfileScreen extends StatefulWidget {
  final Communication com;
  ProfileScreen(this.com);
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.only(
        top: _notificationHeight,
        left: _screenWidth * 0.05,
        right: _screenWidth * 0.05,
      ),
      child: Container(
        height: _screenHeight - _notificationHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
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
                children: [
                  Text(
                    widget.com.getUsername(),
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: _screenWidth * 0.15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    widget.com.getUserRole(),
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: _screenWidth * 0.05,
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
                    height: _screenHeight,
                    width: _screenWidth,
                    title: 'About us',
                    onPressed: null,
                    icon: CupertinoIcons.info),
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
                    },
                    icon: Icons.wifi_rounded),
                profileItem(
                    height: _screenHeight,
                    width: _screenWidth,
                    title: 'Log out',
                    onPressed: () {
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
                    icon: Icons.logout),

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
                  height: _screenHeight * 0.1,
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
      padding: EdgeInsets.symmetric(vertical: height * 0.01),
      child: InkWell(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: width * 0.03),
          height: height * 0.06,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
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
                size: width * 0.08,
              ),
              VerticalDivider(
                color: Colors.white,
              ),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: width * 0.045,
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
}
