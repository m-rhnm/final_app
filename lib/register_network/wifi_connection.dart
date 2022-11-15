import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';
import 'package:wifi_scan/wifi_scan.dart';

import '../theme.dart';
import 'stepProgress.dart';
import '../defines.dart';

class WifiConnectionScreen extends StatefulWidget {
  final Function _onNext, _onBack;
  final bool _isNew;
  final String _nuid;
  WifiConnectionScreen({Function next, Function back, bool isNew, String nuid})
      : _onNext = next,
        _onBack = back,
        _isNew = isNew,
        _nuid = nuid;
  @override
  _WifiConnectionScreenState createState() => _WifiConnectionScreenState();
}

class _WifiConnectionScreenState extends State<WifiConnectionScreen> {
  AutovalidateMode _validationMode = AutovalidateMode.disabled;
  bool _showPassword = false, _isNetworkSelected = true, _isTablet = false;
  final _wifiPassController = TextEditingController();
  List<WiFiAccessPoint> ssidList = <WiFiAccessPoint>[];
  final _formKey = GlobalKey<FormState>();

  int _selectedSSID = 0xFFFF;

  Map _selectedNetwork = {'SSID': '', 'Pass': ''};

  @override
  void initState() {
    startListeningToScanResults();
    scanWiFi();
    super.initState();
  }

  // @override
  // void didUpdateWidget(covariant WifiConnectionScreen oldWidget) {
  //   scanWiFi();
  //   super.didUpdateWidget(oldWidget);
  // }

  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    _isTablet = Defines.checkisTablet(context);
    bool _loading = false;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: _isTablet ? _screenWidth * 0.35 : _screenWidth * 0.05,
          vertical: _screenHeight * 0.03,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              'Wi-Fi Connection',
              style: TextStyle(fontSize: _screenHeight * 0.035),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.01,
            ),
            Container(
              width: _screenWidth * 0.9,
              height: _screenHeight * 0.07,
              child: LayoutBuilder(
                builder: (ctx, consts) {
                  return (widget._isNew)
                      ? StepProgress(
                          constraints: consts,
                          step: 1,
                        )
                      : Container();
                },
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.05,
            ),
            Container(
              width: _screenWidth * 0.7,
              child: Text(
                'Select your local Wi-Fi SSID and enter it\'s password.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: _screenHeight * 0.025,
                ),
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.05,
            ),
            Container(
              width: _screenWidth * 0.7,
              height: _screenHeight * 0.35,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: (_isNetworkSelected) ? AppTheme.mainColor : Colors.red,
                  width: 1,
                ),
                color: Colors.white,
              ),
              child: Stack(
                children: [
                  ListView(
                    padding: EdgeInsets.zero,
                    children: List.generate(ssidList.length, (index) {
                      return InkWell(
                        child: Container(
                          padding: EdgeInsets.all(_screenHeight * 0.015),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(width: 1.0, color: Colors.grey[300]),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.wifi,
                                color: (_selectedSSID == index) ? AppTheme.mainColor : Colors.black,
                              ),
                              // Text('${ssidList[index].level} '),
                              Text(
                                '   ${ssidList[index].ssid}',
                                style: TextStyle(
                                  color: (_selectedSSID == index) ? AppTheme.mainColor : Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            _selectedSSID = index;
                            _isNetworkSelected = true;
                          });
                        },
                      );
                    }),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(onPressed: scanWiFi, icon: Icon(Icons.refresh)),
                  ),
                ],
              ),
            ),
            if (!_isNetworkSelected)
              Text(
                'Select Wi-Fi SSID',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 11,
                ),
              ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.05,
            ),
            Container(
              width: _screenWidth * 0.7,
              child: Form(
                autovalidateMode: _validationMode,
                key: _formKey,
                child: TextFormField(
                  keyboardType: TextInputType.text,
                  validator: (value) => value.length < 8 ? 'WiFi password should contain more then 8 characters' : null,
                  controller: _wifiPassController,
                  obscureText: !_showPassword,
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
                    labelText: 'Wi-Fi Password',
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
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.06,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: widget._onBack,
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: _screenHeight * 0.02,
                      color: AppTheme.mainColor,
                    ),
                  ),
                ),
                VerticalDivider(color: AppTheme.mainBackgroud),
                InkWell(
                  splashColor: Colors.white.withOpacity(0.3),
                  child: Ink(
                    height: _screenHeight * 0.05,
                    width: _isTablet ? _screenWidth * 0.15 : _screenWidth * 0.25,
                    decoration: BoxDecoration(
                      color: AppTheme.mainColor,
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: _loading
                          ? Container(
                              height: _screenHeight * 0.03,
                              width: _screenHeight * 0.03,
                              child: CircularProgressIndicator(
                                strokeWidth: 3.0,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Next',
                              style: TextStyle(
                                fontSize: _screenHeight * 0.025,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  onTap: () {
                    if (!_loading) {
                      setState(() {
                        _validationMode = AutovalidateMode.onUserInteraction;
                      });
                      if (_selectedSSID != 0xFFFF) {
                        if (_formKey.currentState.validate()) {
                          setState(() {
                            _loading = true;
                          });
                          _selectedNetwork['SSID'] = ssidList[_selectedSSID].ssid;
                          _selectedNetwork['Pass'] = _wifiPassController.text;
                          Communication()
                              .sendSSID2Server(ssidList[_selectedSSID].ssid, _wifiPassController.text, widget._nuid)
                              .then((value) {
                            if (value) widget._onNext(_selectedNetwork);
                          });
                        }
                      } else {
                        setState(() {
                          _isNetworkSelected = false;
                        });
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void scanWiFi() async {
    if (await WiFiScan.instance.hasCapability()) {
      if (mounted) setState(() => ssidList = []);
      final error = await WiFiScan.instance.startScan(askPermissions: true);
      if (error != null) {
        print(error);
      }
    }
  }

  void startListeningToScanResults() {
    WiFiScan.instance.onScannedResultsAvailable.listen((result) {
      if (result.hasError) {
        print(result.error);
      } else {
        if (mounted) setState(() => ssidList = result.value);
      }
    });
  }
}
