import 'package:final_app/communication.dart';
import 'package:flutter/material.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:open_settings/open_settings.dart';
import 'package:localstorage/localstorage.dart';

import '../theme.dart';
import 'stepProgress.dart';
import '../defines.dart';

class HubConnectScreen extends StatefulWidget {
  final Function _onNext, _onBack;
  final Map _selectedNetwork;
  final String _nuid;
  final bool _isNew;
  HubConnectScreen(
      {Function next,
      Function back,
      Map selectedNetwork,
      String nuid,
      bool isNew})
      : _onNext = next,
        _onBack = back,
        _selectedNetwork = selectedNetwork,
        _nuid = nuid,
        _isNew = isNew;
  @override
  _HubConnectScreenState createState() => _HubConnectScreenState();
}

class _HubConnectScreenState extends State<HubConnectScreen> {
  bool _loading = false, _isTablet = false;

  String _selectedLocalIp;
  List<String> _localIpList = List.generate(
      31, (i) => '192.168.1.${170 + i}'); // 192.168.1.170 to 192.168.1.200

  @override
  void initState() {
    var storage = LocalStorage('localConfigs.json');
    storage.ready.then((_) {
      setState(() {
        _selectedLocalIp = storage.getItem('localIp') ?? _localIpList[0];
      });
    });
    super.initState();
  }

  @override
  void didUpdateWidget(covariant HubConnectScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    double _screenWidth = MediaQuery.of(context).size.width;
    double _screenHeight = MediaQuery.of(context).size.height;
    _isTablet = Defines.checkisTablet(context);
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
              'Connect to Hub device',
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
                          step: 2,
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
                'Put your preferred unit in \nWi-Fi access point and connect to it.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: _screenHeight * 0.025,
                ),
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.1,
            ),
            Container(
              width: _screenWidth * 0.8,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: "Select Local IP",
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: AppTheme.mainColor, width: 1),
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20.0),
                    borderSide: BorderSide(color: AppTheme.mainColor, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20.0),
                    borderSide: BorderSide(color: AppTheme.mainColor, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.only(left: 25, right: 10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedLocalIp,
                    isExpanded: true,
                    isDense: true,
                    items: _localIpList
                        .map((ip) => DropdownMenuItem(
                              value: ip,
                              child: Text(ip),
                            ))
                        .toList(),
                    onChanged: (value) async {
                      setState(() {
                        _selectedLocalIp = value;
                      });
                      var storage = LocalStorage('localConfigs.json');
                      await storage.ready;
                      await storage.setItem('localIp', value);
                    },
                  ),
                ),
              ),
            ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.1,
            ),
            InkWell(
              splashColor: Colors.white.withOpacity(0.3),
              child: Ink(
                height: _screenHeight * 0.07,
                width: _screenWidth * 0.8,
                decoration: BoxDecoration(
                  color: AppTheme.mainColor,
                  borderRadius: BorderRadius.circular(50.0),
                ),
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Connect to Hub AP',
                    style: TextStyle(
                      fontSize: _screenHeight * 0.025,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              onTap: () {
                if (!_loading) {
                  OpenSettings.openWIFISetting();
                }
              },
            ),
            // Container(
            //   width: _screenWidth * 0.7,
            //   height: _screenHeight * 0.47,
            //   decoration: BoxDecoration(
            //     borderRadius: BorderRadius.circular(20.0),
            //     border: Border.all(
            //       color: (_isNetworkSelected) ? AppTheme.mainColor : Colors.red,
            //       width: 1,
            //     ),
            //     color: Colors.white,
            //   ),
            //   child: Stack(
            //     children: [
            //       ListView(
            //         padding: EdgeInsets.zero,
            //         children: List.generate(ssidList.length, (index) {
            //           return InkWell(
            //             child: Container(
            //               padding: EdgeInsets.all(_screenHeight * 0.015),
            //               decoration: BoxDecoration(
            //                 border: Border(
            //                   bottom: BorderSide(width: 1.0, color: Colors.grey[300]),
            //                 ),
            //               ),
            //               child: Row(
            //                 children: [
            //                   Icon(
            //                     Icons.wifi,
            //                     color: (_selectedSSID == index) ? AppTheme.mainColor : Colors.black,
            //                   ),
            //                   // Text('${ssidList[index].level} '),
            //                   Text(
            //                     '   ${ssidList[index].ssid}',
            //                     style: TextStyle(
            //                       color: (_selectedSSID == index) ? AppTheme.mainColor : Colors.black,
            //                     ),
            //                   ),
            //                 ],
            //               ),
            //             ),
            //             onTap: () {
            //               setState(() {
            //                 _selectedSSID = index;
            //                 _isNetworkSelected = true;
            //               });
            //             },
            //           );
            //         }),
            //       ),
            //       Align(
            //         alignment: Alignment.topRight,
            //         child: IconButton(onPressed: scanWiFi, icon: Icon(Icons.refresh)),
            //       ),
            //     ],
            //   ),
            // ),
            // if (!_isNetworkSelected)
            //   Text(
            //     'Select Wi-Fi SSID',
            //     style: TextStyle(
            //       color: Colors.red,
            //       fontSize: 11,
            //     ),
            //   ),
            Divider(
              color: AppTheme.mainBackgroud,
              height: _screenHeight * 0.2,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: widget._onBack,
                  child: Text(
                    'Back',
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
                    width:
                        _isTablet ? _screenWidth * 0.15 : _screenWidth * 0.25,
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
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              widget._isNew ? 'Next' : 'Finish',
                              style: TextStyle(
                                fontSize: _screenHeight * 0.025,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  onTap: () async {
                    if (!_loading) {
                      // widget._onNext();
                      setState(() {
                        _loading = true;
                      });
                      WiFiForIoTPlugin.getSSID().then((value) {
                        if (value.contains('iCare_AccessPoint')) {
                          try {
                            Communication()
                                .registerSetSSID(
                                    widget._selectedNetwork['SSID'],
                                    widget._selectedNetwork['Pass'],
                                    widget._nuid)
                                .then((value) async {
                              if (value) {
                                await Future.delayed(Duration(seconds: 5));
                                widget._onNext();
                              } else
                                setState(() {
                                  _loading = false;
                                });
                            });
                          } catch (e) {
                            setState(() {
                              _loading = false;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red[700],
                                content: Text(
                                  'Failed to send packet. Try agian!',
                                  style:
                                      TextStyle(fontSize: _screenHeight * 0.02),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }
                        } else {
                          setState(() {
                            _loading = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.red[700],
                              content: Text(
                                'Connected to the Wrong AP',
                                style:
                                    TextStyle(fontSize: _screenHeight * 0.02),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }
                      });
                      // await WiFiForIoTPlugin.connect(ssid);
                      // widget._onNext(_selectedNetwork);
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

  // void scanWiFi() {
  //   WiFiForIoTPlugin.loadWifiList().then((list) {
  //     for (int i = 0; i < list.length; i++) {
  //       if (list[i].ssid.contains('iCare_AccessPoint')) {
  //         ssidList.add(list[i]);
  //       }
  //     }
  //     setState(() {});
  //   });
  // }
}
