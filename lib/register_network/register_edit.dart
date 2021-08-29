import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';

import '../theme.dart';
import '../communication.dart';
import '../log_in/signin.dart';
import '../defines.dart';

class RegisterOrEdit extends StatefulWidget {
  final Function _onRegisterTap;
  final Map _user;

  RegisterOrEdit({Function onRegisterTap, Function onNUIDEnter, Map user})
      : _onRegisterTap = onRegisterTap,
        _user = user;
  @override
  _RegisterOrEditState createState() => _RegisterOrEditState();
}

class _RegisterOrEditState extends State<RegisterOrEdit> {
  bool _getNUID = false, _isTablet = false;
  Communication communication;

  final LocalStorage storage = LocalStorage('userAuth.json');
  Map user;
  @override
  void initState() {
    storage.ready.then((value) {
      user = storage.getItem('user');
    });
    communication = Communication();
    Future.delayed(Duration.zero).then((value) async {
      await communication.checkLocalConnection(false);
      if (mounted) {
        setState(() {
          communication.setReady();
        });
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    _isTablet = Defines.checkisTablet(context);
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: _isTablet ? _screenWidth * 0.35 : _screenWidth * 0.05),
      child: Container(
        height: _screenHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.2,
            ),
            InkWell(
              splashColor: Colors.white24,
              child: Ink(
                height: _screenHeight * 0.07,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.mainColor,
                  borderRadius: BorderRadius.circular(50.0),
                ),
                child: Align(
                  alignment: Alignment.center,
                  child: (_getNUID)
                      ? Container(
                          height: _screenHeight * 0.05,
                          width: _screenHeight * 0.05,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Register New Network',
                          style: TextStyle(color: Colors.white, fontSize: _screenHeight * 0.027),
                        ),
                ),
              ),
              onTap: () async {
                if (!_getNUID) {
                  setState(() {
                    _getNUID = true;
                  });
                  if (user['data']['network']['nuid'] == '' || user['data']['network']['nuid'] == null) {
                    Map res = await Communication(user: widget._user).getNetworkID();
                    if (res != null && res['status'] == 200) {
                      String nuid = res['data']['network']['nuid'];
                      user['data']['network']['nuid'] = nuid;
                      storage.setItem('user', user);
                      widget._onRegisterTap(nuid);
                    } else {
                      setState(() {
                        _getNUID = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.red,
                          content: Text(
                            res['state'],
                            style: TextStyle(fontSize: _screenHeight * 0.02),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                  } else {
                    String nuid = user['data']['network']['nuid'];
                    widget._onRegisterTap(nuid);
                  }
                }
              },
            ),
            Text('Or', style: TextStyle(fontSize: _screenHeight * 0.028)),
            TextButton(
              onPressed: communication.getConnectionType() == Connection.local ? () => resetFactoryConfirm() : null,
              child: Text(
                'Reset Factory',
                style: TextStyle(fontSize: _screenHeight * 0.03),
              ),
            ),
            // Divider(
            //   color: AppTheme.mainBackgroud,
            //   height: _screenHeight * 0.001,
            // ),
            TextButton(
              onPressed: () {
                storage.ready.then((value) {
                  storage.setItem('user', null).then((value) => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SignIn(),
                        ),
                      ));
                });
              },
              child: Icon(
                Icons.logout_rounded,
                size: _screenHeight * 0.05,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void resetFactoryConfirm() {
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
          padding: EdgeInsets.only(top: _modalHeight * 0.03),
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
                    TextSpan(text: 'Are you sure you want to \n'),
                    TextSpan(
                      text: 'reset factory',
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
                      width: _modalWidth * 0.35,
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
                      width: _modalWidth * 0.35,
                      decoration: BoxDecoration(
                        color: AppTheme.mainColor,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Reset',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);

                      communication.resetFactory(true).then((value) {
                        showDialog(
                            context: context,
                            builder: (ctx) {
                              Map res = value;
                              return AlertDialog(
                                content: SingleChildScrollView(
                                  padding: EdgeInsets.symmetric(
                                    // horizontal: _isTablet ? _modalWidth * 0.35 : _modalHeight * 0.05,
                                    vertical: _modalHeight * 0.03,
                                  ),
                                  child: Column(
                                    children: List.generate(res.length, (index) {
                                      Map dev = res[res.keys.elementAt(index)];
                                      return ExpansionTile(
                                        initiallyExpanded: true,
                                        title: Text(
                                          res.keys.elementAt(index),
                                        ),
                                        childrenPadding: EdgeInsets.only(left: _modalWidth * 0.1),
                                        children: List.generate(dev.length, (index1) {
                                          String key = res[res.keys.elementAt(index)].keys.elementAt(index1);
                                          String value = dev[key];
                                          return Padding(
                                            padding: EdgeInsets.symmetric(vertical: _modalHeight * 0.01),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  key,
                                                ),
                                                Container(
                                                  alignment: Alignment.center,
                                                  height: _modalHeight * 0.03,
                                                  width: _modalWidth * 0.2,
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(10),
                                                    color: Colors.grey[200],
                                                  ),
                                                  child: Text(
                                                    value,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                      );
                                    }),
                                  ),
                                ),
                              );
                            });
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
