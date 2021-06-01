import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

class RegisterOrEdit extends StatefulWidget {
  final Function _onRegisterTap;
  final Function _onNUIDEnter;
  final Map _user;

  RegisterOrEdit({Function onRegisterTap, Function onNUIDEnter, Map user})
      : _onRegisterTap = onRegisterTap,
        _onNUIDEnter = onNUIDEnter,
        _user = user;
  @override
  _RegisterOrEditState createState() => _RegisterOrEditState();
}

class _RegisterOrEditState extends State<RegisterOrEdit> {
  bool _getNUID = false;
  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.1),
      child: Container(
        height: _screenHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.2,
            ),
            if (!_getNUID)
              TextButton(
                onPressed: () async {
                  setState(() {
                    _getNUID = true;
                  });
                  Map res = await Communication(user: widget._user).getNetworkID();
                  if (res != null && res['status'] == 200) {
                    String nuid = res['data']['network']['nuid'];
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
                },
                child: Text(
                  'Register New Network.',
                  style: TextStyle(fontSize: _screenHeight * 0.033),
                ),
              ),
            if (_getNUID)
              Container(
                height: _screenHeight * 0.05,
                width: _screenHeight * 0.05,
                child: CircularProgressIndicator(),
              ),
            Text('Or', style: TextStyle(fontSize: _screenHeight * 0.028)),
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
                  child: Text(
                    'Continue with current network',
                    style: TextStyle(color: Colors.white, fontSize: _screenHeight * 0.023),
                  ),
                ),
              ),
              onTap: () {
                widget._onNUIDEnter();
              },
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.001,
            ),
          ],
        ),
      ),
    );
  }
}
