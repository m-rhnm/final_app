import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:multi_image_picker/multi_image_picker.dart';

import '../main_screen.dart';
import '../theme.dart';

class SignUp extends StatefulWidget {
  final bool _isNew;
  SignUp({bool isNew}) : _isNew = isNew;
  @override
  _SignUpState createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  final _curPasswordController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _agreeTerms = false, _showPassword = false, _showRepeatPass = false;
  AutovalidateMode _validationMode = AutovalidateMode.disabled;

  List<Asset> _images = <Asset>[];
  String _error = 'No Error Dectected';
  @override
  void initState() {
    if (!widget._isNew) {
      _emailController.text = (!widget._isNew) ? 'sjdgfhksjdfj@gmail.com' : '';
      _phoneNumberController.text = '+98 938 919 3313';
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
                          CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: _screenWidth * 0.18,
                            child: (_images.length > 0)
                                ? ClipOval(
                                    child: AssetThumb(
                                        asset: _images[0],
                                        width: (_screenWidth * 0.4).toInt(),
                                        height: (_screenWidth * 0.4).toInt()),
                                  )
                                : Icon(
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
                            onTap: loadAssets,
                          ),
                        ],
                      ),
                      Divider(
                        color: AppTheme.mainBackgroud,
                        height: _screenHeight * 0.05,
                      ),
                      TextFormField(
                        enabled: widget._isNew,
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
                              fontSize: (_screenHeight / _screenWidth > 1.8)
                                  ? 10
                                  : 0),
                          labelText: 'Email',
                          contentPadding: EdgeInsets.only(
                            left: 25,
                          ),
                        ),
                      ),
                      if (!widget._isNew)
                        TextFormField(
                          validator: (value) => (value.length < 6)
                              ? 'Password should contain more than 6 characters'
                              : null,
                          controller: _curPasswordController,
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
                                fontSize: (_screenHeight / _screenWidth > 1.8)
                                    ? 10
                                    : 0),
                            labelText: 'Current password',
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
                        validator: (value) => (value.length < 6 &&
                                value.length > 1)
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
                              fontSize: (_screenHeight / _screenWidth > 1.8)
                                  ? 10
                                  : 0),
                          labelText: 'New password',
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
                        validator: (value) => (value.length < 6 &&
                                value.length > 1)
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
                              fontSize: (_screenHeight / _screenWidth > 1.8)
                                  ? 10
                                  : 0),
                          labelText: 'Repeat new password',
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
                        validator: (value) => value.isEmpty
                            ? 'Phone number can\'t be empty'
                            : null,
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
                              fontSize: (_screenHeight / _screenWidth > 1.8)
                                  ? 10
                                  : 0),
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
                      if (widget._isNew)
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
                            color: _agreeTerms || !widget._isNew
                                ? AppTheme.mainColor
                                : AppTheme.deactive,
                            borderRadius: BorderRadius.circular(50.0),
                          ),
                          child: Text(
                            widget._isNew ? 'Sign up' : 'Save Changes',
                            style: TextStyle(
                              fontSize: _screenHeight * 0.03,
                              color: Colors.white,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ),
                        onTap: () {
                          if (_agreeTerms || !widget._isNew) {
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
      ),
    );
  }

  Future<void> loadAssets() async {
    List<Asset> resultList = <Asset>[];
    String error = 'No Error Detected';
    _images.clear();

    try {
      resultList = await MultiImagePicker.pickImages(
        maxImages: 1,
        enableCamera: true,
        selectedAssets: _images,
        cupertinoOptions: CupertinoOptions(
          takePhotoIcon: "chat",
          autoCloseOnSelectionLimit: true,
        ),
        materialOptions: MaterialOptions(
          startInAllView: true,
          lightStatusBar: true,
          autoCloseOnSelectionLimit: true,
          statusBarColor: "#54D2C3",
          actionBarColor: "#54D2C3",
          actionBarTitle: "Choose image",
          allViewTitle: "All Photos",
          useDetailsView: false,
          selectCircleStrokeColor: "#FFFFFF",
        ),
      );
    } on Exception catch (e) {
      error = e.toString();
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;

    setState(() {
      _images = resultList;
      _error = error;
    });
  }
}
