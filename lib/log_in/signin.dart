import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localstorage/localstorage.dart';
import 'dart:convert';
// import 'package:firebase_messaging/firebase_messaging.dart';

import '../log_in/signup.dart';
import '../register_network/register_network.dart';
import '../theme.dart';
import '../defines.dart';
import '../communication.dart';
import '../main_screen.dart';
import '../no_network.dart';

class SignIn extends StatefulWidget {
  @override
  _SignInState createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final _passwordController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode _validationMode = AutovalidateMode.disabled;

  bool _showPassword = false, _isLoadig = false, _isTablet = false;

  Communication com;
  @override
  void didUpdateWidget(covariant SignIn oldWidget) {
    setState(() {
      _isLoadig = false;
    });
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    _isTablet = Defines.checkisTablet(context);

    return LayoutBuilder(builder: buildLayout);
  }

  Widget buildLayout(BuildContext context, BoxConstraints constraints) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppTheme.mainBackgroud,
        body: Padding(
          padding: EdgeInsets.only(
            top: _notificationHeight,
            bottom: _screenHeight * 0.02,
          ),
          child: GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(new FocusNode());
            },
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: _screenHeight * 0.02,
                top: _screenHeight * 0.07,
                left: _isTablet ? _screenWidth * 0.3 : _screenWidth * 0.1,
                right: _isTablet ? _screenWidth * 0.3 : _screenWidth * 0.1,
              ),
              child: Form(
                autovalidateMode: _validationMode,
                key: _formKey,
                child: Container(
                  height: _screenHeight * 0.8,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        'assets/images/app-icon-white.png',
                        height: _screenHeight * 0.3,
                        color: AppTheme.mainColor,
                      ),
                      Divider(
                        color: AppTheme.mainBackgroud,
                        height: _screenHeight * 0.05,
                      ),
                      TextFormField(
                        keyboardType: TextInputType.phone,
                        validator: (value) => value.isEmpty ? 'Phone number can\'t be empty' : null,
                        controller: _phoneNumberController,
                        cursorColor: Colors.grey,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(50.0),
                            gapPadding: 3,
                          ),
                          labelText: 'Phone number',
                          contentPadding: EdgeInsets.only(
                            left: 25,
                          ),
                        ),
                      ),
                      TextFormField(
                        validator: (value) => (value.length < 6) ? 'Password should contain more than 6 characters' : null,
                        controller: _passwordController,
                        obscureText: !_showPassword,
                        cursorColor: Colors.grey,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(50.0),
                            gapPadding: 3,
                          ),
                          labelText: 'Password',
                          contentPadding: EdgeInsets.only(
                            left: 25,
                          ),
                          suffixIcon: IconButton(
                              icon: _showPassword ? Icon(Icons.visibility_off) : Icon(Icons.visibility),
                              onPressed: () {
                                setState(() {
                                  _showPassword = !_showPassword;
                                });
                              }),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Forget your password?',
                          style: TextStyle(
                            color: AppTheme.mainColor,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                      Divider(
                        color: AppTheme.mainBackgroud,
                        height: _screenHeight * 0.07,
                      ),
                      Column(
                        children: [
                          InkWell(
                            child: Container(
                              alignment: Alignment.center,
                              height: _screenHeight * 0.065,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppTheme.mainColor,
                                borderRadius: BorderRadius.circular(50.0),
                              ),
                              child: _isLoadig
                                  ? CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    )
                                  : Text(
                                      'Sign in',
                                      style: TextStyle(
                                        fontSize: _screenHeight * 0.03,
                                        color: Colors.white,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                            ),
                            onTap: () async {
                              if (!_isLoadig) {
                                setState(() {
                                  _validationMode = AutovalidateMode.onUserInteraction;
                                });
                                FocusScope.of(context).requestFocus(FocusNode());
                                if (_formKey.currentState.validate()) {
                                  String token = '1234';
                                  setState(() {
                                    _isLoadig = true;
                                  });
                                  // try {
                                  //   FirebaseMessaging messaging = FirebaseMessaging.instance;
                                  //   token = await messaging.getToken();
                                  // } catch (e) {
                                  //   ScaffoldMessenger.of(context).showSnackBar(
                                  //     SnackBar(
                                  //       backgroundColor: Colors.red[700],
                                  //       content: Text(
                                  //         'Push Notification service UNAVAILABLE',
                                  //         style: TextStyle(fontSize: _screenHeight * 0.02),
                                  //         textAlign: TextAlign.center,
                                  //       ),
                                  //     ),
                                  //   );
                                  // }
                                  try {
                                    Map response = await Communication()
                                        .sendSignIn(_phoneNumberController.text, _passwordController.text, token);

                                    if (response['status'] == 200) {
                                      if (response['data']['network']['nuid'] != '' || response['role'] == 'setup') {
                                        var storage = LocalStorage('userAuth.json');
                                        await storage.ready;
                                        await storage.setItem('user', {"data": "fuuuck"});
                                      }
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(builder: (context) {
                                          if (response['role'] == 'setup')
                                            return RegisterNetwork(
                                              user: response,
                                              isNew: true,
                                            );
                                          else {
                                            if (response['data']['network']['nuid'] != '')
                                              return MainScreen(response);
                                            else
                                              return NoNetwork();
                                          }
                                        }),
                                      );
                                    } else {
                                      setState(() {
                                        _isLoadig = false;
                                      });
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          backgroundColor: Colors.red[700],
                                          content: Text(
                                            response['state'],
                                            style: TextStyle(fontSize: _screenHeight * 0.02),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      setState(() {
                                        _isLoadig = false;
                                      });
                                    }
                                    print(e);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        backgroundColor: Colors.red[700],
                                        content: Text(
                                          e.toString(),
                                          style: TextStyle(fontSize: _screenHeight * 0.02),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    );
                                  }
                                }
                              }
                            },
                          ),
                          Divider(
                            color: AppTheme.mainBackgroud,
                            height: _screenHeight * 0.02,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Do not have an account yet?',
                                style: TextStyle(
                                  fontSize: _screenHeight * 0.019,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                              InkWell(
                                child: Text(
                                  ' Sign up.',
                                  style: TextStyle(
                                    fontSize: _screenHeight * 0.022,
                                    color: AppTheme.mainColor,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SignUp(
                                        isNew: true,
                                      ),
                                    ),
                                  );
                                },
                              )
                            ],
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTabletLayout(BuildContext context, BoxConstraints constraints) {
    return Container();
  }
}
