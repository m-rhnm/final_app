import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../communication.dart';
import '../defines.dart';

class RegisredUsers extends StatefulWidget {
  final Communication com;
  RegisredUsers({Communication communication}) : com = communication;
  @override
  _RegisredUsersState createState() => _RegisredUsersState();
}

class _RegisredUsersState extends State<RegisredUsers> {
  AutovalidateMode _validationMode = AutovalidateMode.disabled;
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _waitForAddUser = true, _isTablet = false;

  List<dynamic> _users = [];

  @override
  void initState() {
    getRegisteredUser();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    _isTablet = Defines.checkisTablet(context);
    return Scaffold(
      backgroundColor: AppTheme.mainBackgroud,
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(FocusNode());
        },
        child: Padding(
          padding: EdgeInsets.only(
            top: _notificationHeight,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: _isTablet ? _screenWidth * 0.35 : _screenWidth * 0.05,
              vertical: _screenHeight * 0.03,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  'Registered Users',
                  style: TextStyle(fontSize: _screenHeight * 0.035),
                ),
                Divider(
                  color: AppTheme.mainBackgroud,
                  height: _screenHeight * 0.15,
                ),
                Container(
                  width: _screenWidth * 0.7,
                  child: Form(
                    autovalidateMode: _validationMode,
                    key: _formKey,
                    child: TextFormField(
                      keyboardType: TextInputType.phone,
                      validator: (value) => value.isEmpty ? 'Phone number can\'t be empty' : null,
                      controller: _phoneController,
                      cursorColor: Colors.grey,
                      decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                          borderSide: BorderSide(
                            color: AppTheme.mainColor,
                            width: 1.0,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(50.0),
                          gapPadding: 3,
                        ),
                        errorStyle: TextStyle(fontSize: (_screenHeight / _screenWidth > 1.8) ? 10 : 0),
                        labelText: 'Phone number',
                        contentPadding: EdgeInsets.only(
                          left: 25,
                        ),
                      ),
                    ),
                  ),
                ),
                Divider(
                  color: AppTheme.mainBackgroud,
                  height: _screenHeight * 0.02,
                ),
                InkWell(
                  splashColor: Colors.white30,
                  onTap: () {
                    if (!_waitForAddUser) {
                      setState(() {
                        _validationMode = AutovalidateMode.onUserInteraction;
                      });
                      if (_formKey.currentState.validate()) {
                        FocusScope.of(context).requestFocus(FocusNode());
                        setState(() {
                          _waitForAddUser = true;
                        });
                        widget.com.manageRegisteredUser(_phoneController.text, 'attach').then((value) {
                          if (value) {
                            getRegisteredUser();
                          } else {
                            setState(() {
                              _waitForAddUser = false;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red[700],
                                content: Text(
                                  'Add user failed!',
                                  style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.02),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }
                        });
                      }
                    }
                  },
                  child: Ink(
                    height: _screenHeight * 0.05,
                    width: _isTablet ? _screenHeight * 0.25 : _screenWidth * 0.4,
                    decoration: BoxDecoration(
                      color: AppTheme.mainColor,
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: (_waitForAddUser)
                          ? Container(
                              height: _screenHeight * 0.03,
                              width: _screenHeight * 0.03,
                              child: CircularProgressIndicator(
                                strokeWidth: 3.0,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Add User',
                              style: TextStyle(
                                fontSize: _screenHeight * 0.025,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
                Divider(
                  color: AppTheme.mainBackgroud,
                  height: _screenHeight * 0.05,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: _isTablet ? _screenWidth * 0.01 : _screenWidth * 0.15),
                    child: Text(
                      'Users List',
                      style: TextStyle(
                        fontSize: _screenHeight * 0.02,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: _screenWidth * 0.7,
                  height: _screenHeight * 0.35,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(
                      color: AppTheme.mainColor,
                      width: 1,
                    ),
                    color: Colors.white,
                  ),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: List.generate(
                      _users.length,
                      (index) {
                        return Container(
                          padding: EdgeInsets.all(_screenHeight * 0.015),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(width: 1.0, color: Colors.grey[300]),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(CupertinoIcons.person),
                              // Text('${ssidList[index].level} '),
                              Text(
                                '   ${_users[index]['username']}',
                              ),
                              Text(
                                '  ${_users[index]['phone']}',
                                style: TextStyle(color: Colors.grey),
                              ),
                              Expanded(
                                child: VerticalDivider(
                                  color: Colors.white,
                                ),
                              ),
                              if (_users[index]['is_locked'] == 0)
                                InkWell(
                                  child: Ink(child: Icon(Icons.remove)),
                                  onTap: () => removeUser(index),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Divider(
                  color: AppTheme.mainBackgroud,
                  height: _screenHeight * 0.045,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // TextButton(
                    //   onPressed: () => Navigator.pop(context),
                    //   child: Text(
                    //     'Cancel',
                    //     style: TextStyle(
                    //       fontSize: _screenHeight * 0.02,
                    //       color: AppTheme.mainColor,
                    //     ),
                    //   ),
                    // ),
                    // VerticalDivider(color: AppTheme.mainBackgroud),
                    InkWell(
                      splashColor: Colors.white.withOpacity(0.3),
                      child: Ink(
                        height: _screenHeight * 0.05,
                        width: _isTablet ? _screenWidth * 0.15 : _screenWidth * 0.35,
                        decoration: BoxDecoration(
                          color: AppTheme.mainColor,
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            'OK',
                            style: TextStyle(
                              fontSize: _screenHeight * 0.025,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void removeUser(int index) {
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
                    TextSpan(text: 'Are you sure you want to delete\n'),
                    TextSpan(
                      text: _users[index]['username'],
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
                          'Yes',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    onTap: () {
                      widget.com.manageRegisteredUser(_users[index]['phone'], 'detach').then((value) {
                        if (value) {
                          getRegisteredUser();
                          Navigator.pop(context);
                        } else {
                          setState(() {
                            _waitForAddUser = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.red[700],
                              content: Text(
                                'Remove user failed!',
                                style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.02),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }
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

  void getRegisteredUser() {
    widget.com.getRegisteredUser().then((value) {
      if (value == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red[700],
            content: Text(
              'network problem!',
              style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.02),
              textAlign: TextAlign.center,
            ),
          ),
        );
      } else if (value['status'] != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red[700],
            content: Text(
              value['state'],
              style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.02),
              textAlign: TextAlign.center,
            ),
          ),
        );
      } else {
        setState(() {
          _users = value['data']['network']['users'];
          _waitForAddUser = false;
          _phoneController.text = '';
          _validationMode = AutovalidateMode.disabled;
        });
      }
    });
  }
}
