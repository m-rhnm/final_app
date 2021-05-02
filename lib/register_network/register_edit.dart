import 'package:flutter/material.dart';

import '../theme.dart';

class RegisterOrEdit extends StatefulWidget {
  final Function _onRegisterTap;
  final Function _onNUIDEnter;

  RegisterOrEdit({Function onRegisterTap, Function onNUIDEnter})
      : _onRegisterTap = onRegisterTap,
        _onNUIDEnter = onNUIDEnter;
  @override
  _RegisterOrEditState createState() => _RegisterOrEditState();
}

class _RegisterOrEditState extends State<RegisterOrEdit> {
  AutovalidateMode _validationMode = AutovalidateMode.disabled;
  final _nuidController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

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
              height: _screenHeight * 0.1,
            ),
            TextButton(
              onPressed: widget._onRegisterTap,
              child: Text(
                'Register New Network.',
                style: TextStyle(fontSize: _screenHeight * 0.033),
              ),
            ),
            Text('Or Enter', style: TextStyle(fontSize: _screenHeight * 0.028)),
            Form(
              key: _formKey,
              autovalidateMode: _validationMode,
              child: TextFormField(
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    value.isEmpty ? 'Network ID can\'t be empty' : null,
                controller: _nuidController,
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
                  errorStyle: TextStyle(
                      fontSize: (_screenHeight / _screenWidth > 1.8) ? 10 : 0),
                  labelText: 'Network ID',
                  contentPadding: EdgeInsets.only(
                    left: 25,
                  ),
                ),
              ),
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
                  child: Text(
                    'Enter',
                    style: TextStyle(
                        color: Colors.white, fontSize: _screenHeight * 0.025),
                  ),
                ),
              ),
              onTap: () {
                setState(() {
                  _validationMode = AutovalidateMode.onUserInteraction;
                });
                if (_formKey.currentState.validate()) {
                  widget._onNUIDEnter();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
