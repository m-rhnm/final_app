import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
// import 'package:image_picker/image_picker.dart';

import '../main_screen.dart';
import '../theme.dart';

class SignUp extends StatefulWidget {
  @override
  _SignUpState createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _agreeTerms = false, _showPassword = false, _showRepeatPass = false;
  AutovalidateMode _validationMode = AutovalidateMode.disabled;

  // final ImagePicker _picker = ImagePicker();
  // PickedFile _userImage;
  @override
  Widget build(BuildContext context) {
    double _notificationHeight = MediaQuery.of(context).padding.top;
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppTheme.mainBackgroud,
      body: Padding(
        padding: EdgeInsets.only(
          top: _notificationHeight,
          bottom: _screenHeight * 0.02,
        ),
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(FocusNode());
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: _screenHeight * 0.02,
              top: _screenHeight * 0.07,
              left: _screenWidth * 0.1,
              right: _screenWidth * 0.1,
            ),
            child: Form(
              autovalidateMode: _validationMode,
              key: _formKey,
              child: Container(
                height: _screenHeight * 0.8,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: _screenWidth * 0.33,
                          height: _screenWidth * 0.33,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Icon(
                            CupertinoIcons.person_alt,
                            color: AppTheme.deactive,
                            size: _screenWidth * 0.25,
                          ),
                        ),
                        VerticalDivider(
                          color: AppTheme.mainBackgroud,
                        ),
                        InkWell(
                          child: Text(
                            'Choose image',
                            style: TextStyle(
                              fontSize: _screenHeight * 0.022,
                              color: AppTheme.mainColor,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          // onTap: () => pickImage(ImageSource.gallery),
                        ),
                      ],
                    ),
                    Divider(
                      color: AppTheme.mainBackgroud,
                      height: _screenHeight * 0.05,
                    ),
                    TextFormField(
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) =>
                          value.isEmpty ? 'Email can\'t be empty' : null,
                      controller: _emailController,
                      cursorColor: Colors.grey,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(50.0),
                          gapPadding: 3,
                        ),
                        errorStyle: TextStyle(
                            fontSize:
                                (_screenHeight / _screenWidth > 1.8) ? 10 : 0),
                        labelText: 'Email',
                        contentPadding: EdgeInsets.only(
                          left: 25,
                        ),
                      ),
                    ),
                    TextFormField(
                      validator: (value) => (value.length < 6)
                          ? 'Password should contain more than 6 characters'
                          : null,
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
                        errorStyle: TextStyle(
                            fontSize:
                                (_screenHeight / _screenWidth > 1.8) ? 10 : 0),
                        labelText: 'Password',
                        contentPadding: EdgeInsets.only(
                          left: 25,
                        ),
                        suffixIcon: IconButton(
                            icon: _showPassword
                                ? Icon(Icons.visibility_off)
                                : Icon(Icons.visibility),
                            onPressed: () {
                              setState(() {
                                _showPassword = !_showPassword;
                              });
                            }),
                      ),
                    ),
                    TextFormField(
                      validator: (value) => (value.length < 6)
                          ? 'Password should contain more than 6 characters'
                          : (value != _passwordController.text)
                              ? 'Password isn\'t match'
                              : null,
                      controller: _repeatPasswordController,
                      obscureText: !_showRepeatPass,
                      cursorColor: Colors.grey,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(50.0),
                          gapPadding: 3,
                        ),
                        errorStyle: TextStyle(
                            fontSize:
                                (_screenHeight / _screenWidth > 1.8) ? 10 : 0),
                        labelText: 'Repeat password',
                        contentPadding: EdgeInsets.only(
                          left: 25,
                        ),
                        suffixIcon: IconButton(
                            icon: _showRepeatPass
                                ? Icon(Icons.visibility_off)
                                : Icon(Icons.visibility),
                            onPressed: () {
                              setState(() {
                                _showRepeatPass = !_showRepeatPass;
                              });
                            }),
                      ),
                    ),
                    TextFormField(
                      validator: (value) =>
                          value.isEmpty ? 'Phone number can\'t be empty' : null,
                      controller: _phoneNumberController,
                      keyboardType: TextInputType.number,
                      cursorColor: Colors.grey,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(50.0),
                          gapPadding: 3,
                        ),
                        errorStyle: TextStyle(
                            fontSize:
                                (_screenHeight / _screenWidth > 1.8) ? 10 : 0),
                        labelText: 'Phone number',
                        contentPadding: EdgeInsets.only(
                          left: 25,
                        ),
                      ),
                    ),
                    if (_screenHeight / _screenWidth > 1.8)
                      Divider(
                        color: AppTheme.mainBackgroud,
                        height: _screenHeight * 0.05,
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _agreeTerms,
                          onChanged: (val) {
                            setState(() {
                              _agreeTerms = val;
                            });
                          },
                        ),
                        Text(' I accept the'),
                        Text(
                          ' Terms and Conditions.',
                          style: TextStyle(
                            color: AppTheme.mainColor,
                          ),
                        )
                      ],
                    ),
                    InkWell(
                      child: Container(
                        alignment: Alignment.center,
                        height: _screenHeight * 0.065,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _agreeTerms
                              ? AppTheme.mainColor
                              : AppTheme.deactive,
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        child: Text(
                          'Sign up',
                          style: TextStyle(
                            fontSize: _screenHeight * 0.03,
                            color: Colors.white,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                      onTap: () {
                        if (_agreeTerms) {
                          setState(() {
                            _validationMode =
                                AutovalidateMode.onUserInteraction;
                          });
                          if (_formKey.currentState.validate()) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => MainScreen()),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget showImage() {
    return null;
  }

  // void pickImage(ImageSource source) async {
  //   try {
  //     final pickedFile = await _picker.getImage(
  //       source: source,
  //     );
  //     setState(() {
  //       _userImage = pickedFile;
  //     });
  //   } catch (e) {
  //     throw (e);
  //   }
  // }
}
