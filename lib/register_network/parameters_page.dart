import 'package:flutter/material.dart';

import '../defines.dart';
import '../theme.dart';
import '../device_info.dart';
import '../communication.dart';

class ParametersPage extends StatefulWidget {
  final List<DeviceInfo> _units;
  final List<DeviceInfo> _sensors;
  final Communication _com;
  final String _nuid;
  ParametersPage({List<DeviceInfo> units, List<DeviceInfo> sensors, Communication communication, String nuid})
      : _units = units,
        _sensors = sensors,
        _com = communication,
        _nuid = nuid;

  @override
  _ParametersPageState createState() => _ParametersPageState();
}

class _ParametersPageState extends State<ParametersPage> {
  bool _isTablet = false, _isSending = false;
  double _screenWidth, _screenHeight;

  Map controllers = {'units': {}, 'sensors': {}};

  @override
  void initState() {
    List.generate(widget._units.length, (index) {
      Map param = {
        'aqi': {
          'ART_R0': TextEditingController(text: 0.27.toString()),
          'ART_A0': TextEditingController(text: 1.toString()),
          'ART_R1': TextEditingController(text: 0.58.toString()),
          'ART_A1': TextEditingController(text: 1.3.toString()),
          'ART_R2': TextEditingController(text: 1.toString()),
          'ART_A2': TextEditingController(text: 1.4.toString()),
          'ART_R3': TextEditingController(text: 1.73.toString()),
          'ART_A3': TextEditingController(text: 1.5.toString()),
          'ART_R4': TextEditingController(text: 3.73.toString()),
          'ART_A4': TextEditingController(text: 1.9.toString()),
          'ART_R5': TextEditingController(text: 1000.toString()),
          'ART_A5': TextEditingController(text: 2.toString()),
        },
        'fanspeed': {
          'FST_R0': TextEditingController(text: 25.toString()),
          'FST_A0': TextEditingController(text: 1.toString()),
          'FST_R1': TextEditingController(text: 50.toString()),
          'FST_A1': TextEditingController(text: 2.toString()),
          'FST_R2': TextEditingController(text: 75.toString()),
          'FST_A2': TextEditingController(text: 3.toString()),
          'FST_R3': TextEditingController(text: 100.toString()),
          'FST_A3': TextEditingController(text: 4.toString()),
          'FST_R4': TextEditingController(text: 150.toString()),
          'FST_A4': TextEditingController(text: 5.toString()),
          'FST_R5': TextEditingController(text: 170.toString()),
          'FST_A5': TextEditingController(text: 6.toString()),
          'FST_R6': TextEditingController(text: 200.toString()),
          'FST_A6': TextEditingController(text: 7.toString()),
          'FST_R7': TextEditingController(text: 300.toString()),
          'FST_A7': TextEditingController(text: 8.toString()),
          'FST_R8': TextEditingController(text: 500.toString()),
          'FST_A8': TextEditingController(text: 9.toString()),
        },
        'filter': {
          "dustPm2.5": TextEditingController(text: 40.toString()),
          "hepaPm2.5": TextEditingController(text: 60.toString()),
          "dustPm10": TextEditingController(text: 100.toString()),
          "hepaPm10": TextEditingController(text: 0.toString()),
          "FLow_Q": TextEditingController(text: 170.toString()),
          "F1_Q": TextEditingController(text: 180.toString()),
          "F2_Q": TextEditingController(text: 190.toString()),
          "F3_Q": TextEditingController(text: 200.toString()),
          "F4_Q": TextEditingController(text: 220.toString()),
          "F5_Q": TextEditingController(text: 240.toString()),
          "F6_Q": TextEditingController(text: 250.toString()),
          "F7_Q": TextEditingController(text: 280.toString()),
          "F8_Q": TextEditingController(text: 290.toString()),
          "F9_Q": TextEditingController(text: 300.toString()),
          "FHigh_Q": TextEditingController(text: 500.toString()),
        },
        'filterSpan': {
          'dustLSR': TextEditingController(text: 100.toString()),
          'hepaLSR': TextEditingController(text: 100.toString()),
          'gasLSR': TextEditingController(text: 100.toString()),
          'uvLSR': TextEditingController(text: 100.toString()),
          'dustLS': TextEditingController(text: 150.toString()),
          'hepaLS': TextEditingController(text: 150.toString()),
          'gasLS': TextEditingController(text: 93312000.toString()),
          'uvLS': TextEditingController(text: (1000 * 3600).toString()),
        },
      };
      controllers['units'][widget._units[index].name] = param;
    });
    List.generate(widget._sensors.length, (index) {
      Map param = {
        'Co2LS': TextEditingController(text: 155520000.toString()),
        'PmxLS': TextEditingController(text: 93312000.toString()),
        'vocLS': TextEditingController(text: 15552000.toString()),
        'Co2LSR': TextEditingController(text: 100.toString()),
        'PmxLSR': TextEditingController(text: 100.toString()),
        'vocLSR': TextEditingController(text: 100.toString()),
      };
      controllers['sensors'][widget._sensors[index].name] = param;
    });
    controllers['sensors']['pm2.5'] = {
      'AG': TextEditingController(text: 12.toString()),
      'AM': TextEditingController(text: 35.toString()),
      'AUF': TextEditingController(text: 55.toString()),
      'AU': TextEditingController(text: 150.toString()),
      'AVU': TextEditingController(text: 250.toString()),
      'AH': TextEditingController(text: 500.toString()),
    };
    controllers['sensors']['pm10'] = {
      'AG': TextEditingController(text: 54.toString()),
      'AM': TextEditingController(text: 154.toString()),
      'AUF': TextEditingController(text: 254.toString()),
      'AU': TextEditingController(text: 354.toString()),
      'AVU': TextEditingController(text: 424.toString()),
      'AH': TextEditingController(text: 604.toString()),
    };
    controllers['sensors']['aqi'] = {
      'AG': TextEditingController(text: 50.toString()),
      'AM': TextEditingController(text: 100.toString()),
      'AUF': TextEditingController(text: 150.toString()),
      'AU': TextEditingController(text: 200.toString()),
      'AVU': TextEditingController(text: 300.toString()),
      'AH': TextEditingController(text: 500.toString()),
    };
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _screenWidth = MediaQuery.of(context).size.width;
    _screenHeight = MediaQuery.of(context).size.height;
    _isTablet = Defines.checkisTablet(context);
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        backgroundColor: AppTheme.mainBackgroud,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(FocusNode());
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _isTablet ? _screenWidth * 0.35 : _screenWidth * 0.05,
              vertical: _screenHeight * 0.03,
            ),
            child: Column(
              children: [
                SizedBox(
                  height: _screenHeight * 0.03,
                ),
                Text(
                  'System Parameters',
                  style: TextStyle(fontSize: _screenHeight * 0.035),
                ),
                SizedBox(
                  height: _screenHeight * 0.05,
                ),
                Container(
                  height: _screenHeight * 0.73,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        ExpansionTile(
                          initiallyExpanded: true,
                          childrenPadding: EdgeInsets.only(left: _screenHeight * 0.03),
                          title: Text(
                            'Unit\'s Parameters',
                            style: TextStyle(fontSize: _screenHeight * 0.022),
                          ),
                          children: List.generate(
                            widget._units.length,
                            (index) {
                              return ExpansionTile(
                                title: Text(
                                  '${widget._units[index].name}',
                                  style: TextStyle(fontSize: _screenHeight * 0.02),
                                ),
                                childrenPadding: EdgeInsets.only(left: _screenHeight * 0.03),
                                children: [
                                  aqiTable(controllers['units'][widget._units[index].name]['aqi'], widget._units[index].uadd),
                                  fanSpeedTable(
                                      controllers['units'][widget._units[index].name]['fanspeed'], widget._units[index].uadd),
                                  filterTable(controllers['units'][widget._units[index].name], widget._units[index].uadd),
                                  filterLife(controllers['units'][widget._units[index].name], widget._units[index].uadd),
                                ],
                              );
                            },
                          ),
                        ),
                        ExpansionTile(
                          initiallyExpanded: true,
                          childrenPadding: EdgeInsets.only(left: _screenHeight * 0.03),
                          title: Text(
                            'ُSensor\'s Parameters',
                            style: TextStyle(fontSize: _screenHeight * 0.022),
                          ),
                          children: [
                            for (DeviceInfo sensor in widget._sensors)
                              ExpansionTile(
                                title: Text(
                                  '${sensor.name}',
                                  style: TextStyle(fontSize: _screenHeight * 0.02),
                                ),
                                childrenPadding: EdgeInsets.only(left: _screenHeight * 0.03),
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                          child: textInput(
                                              title: 'PMx Sensor Life',
                                              controller: controllers['sensors'][sensor.name]['PmxLS'])),
                                      Expanded(
                                          child: textInput(
                                              title: 'PMx Sensor Remain',
                                              controller: controllers['sensors'][sensor.name]['PmxLSR'])),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                          child: textInput(
                                              title: 'CO2 Sensor Life',
                                              controller: controllers['sensors'][sensor.name]['Co2LS'])),
                                      Expanded(
                                          child: textInput(
                                              title: 'CO2 Sensor Remain',
                                              controller: controllers['sensors'][sensor.name]['Co2LSR'])),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                          child: textInput(
                                              title: 'VOC Sensor Life',
                                              controller: controllers['sensors'][sensor.name]['vocLS'])),
                                      Expanded(
                                          child: textInput(
                                              title: 'VOC Sensor Remain',
                                              controller: controllers['sensors'][sensor.name]['vocLSR'])),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      ElevatedButton(
                                        onPressed: () {
                                          widget._com
                                              .setSystemParameters(
                                                  controllers['sensors'][sensor.name], sensor.uadd, 'set-life-span')
                                              .then((value) => showConfirm());
                                        },
                                        child: Text(
                                          'Apply',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                          ],
                        ),
                        ExpansionTile(
                          initiallyExpanded: true,
                          title: Text(
                            'AQI Table',
                            style: TextStyle(fontSize: _screenHeight * 0.022),
                          ),
                          childrenPadding: EdgeInsets.only(left: _screenHeight * 0.03),
                          children: [
                            rangeSelector('PM2.5 Ranges', controllers['sensors']['pm2.5'], 'PM2.5'),
                            rangeSelector('PM10 Ranges', controllers['sensors']['pm10'], 'PM10'),
                            rangeSelector('AQI Ranges', controllers['sensors']['aqi'], 'AQI'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: _screenHeight * 0.02,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // TextButton(
                    //   onPressed: () {
                    //     Navigator.pop(context);
                    //   },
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
                        width: _isTablet ? _screenWidth * 0.15 : _screenWidth * 0.25,
                        decoration: BoxDecoration(
                          color: AppTheme.mainColor,
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            'Done',
                            style: TextStyle(
                              fontSize: _screenHeight * 0.025,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      onTap: ask2BeSure,
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget filterLife(Map values, int uadd) {
    return ExpansionTile(
      title: Text(
        'Filter Life',
        style: TextStyle(fontSize: _screenHeight * 0.015),
      ),
      children: [
        Row(
          children: [
            Container(
                child: Checkbox(
                    value: values['filterSpan']['dustLSR'].text != (-1).toString(),
                    onChanged: (val) {
                      setState(() {
                        val
                            ? values['filterSpan']['dustLSR'] = TextEditingController(text: (100).toString())
                            : values['filterSpan']['dustLSR'] = TextEditingController(text: (-1).toString());
                      });
                    }),
                width: _screenWidth * 0.1),
            Expanded(
                child: textInput(
              title: 'Dust Filter Life',
              controller: values['filterSpan']['dustLS'],
              enable: values['filterSpan']['dustLSR'].text != (-1).toString(),
            )),
            Expanded(
                child: textInput(
              title: 'Dust Filter Remain',
              controller: values['filterSpan']['dustLSR'],
              enable: values['filterSpan']['dustLSR'].text != (-1).toString(),
            )),
          ],
        ),
        Row(
          children: [
            Container(
                child: Checkbox(
                    value: values['filterSpan']['gasLSR'].text != (-1).toString(),
                    onChanged: (val) {
                      setState(() {
                        val
                            ? values['filterSpan']['gasLSR'] = TextEditingController(text: (100).toString())
                            : values['filterSpan']['gasLSR'] = TextEditingController(text: (-1).toString());
                      });
                    }),
                width: _screenWidth * 0.1),
            Expanded(
                child: textInput(
              title: 'Gas Filter Life',
              controller: values['filterSpan']['gasLS'],
              enable: values['filterSpan']['gasLSR'].text != (-1).toString(),
            )),
            Expanded(
                child: textInput(
              title: 'Gas Filter Remain',
              controller: values['filterSpan']['gasLSR'],
              enable: values['filterSpan']['gasLSR'].text != (-1).toString(),
            )),
          ],
        ),
        Row(
          children: [
            Container(
                child: Checkbox(
                    value: values['filterSpan']['hepaLSR'].text != (-1).toString(),
                    onChanged: (val) {
                      setState(() {
                        val
                            ? values['filterSpan']['hepaLSR'] = TextEditingController(text: (100).toString())
                            : values['filterSpan']['hepaLSR'] = TextEditingController(text: (-1).toString());
                      });
                    }),
                width: _screenWidth * 0.1),
            Expanded(
                child: textInput(
              title: 'HEPA Filter Life',
              controller: values['filterSpan']['hepaLS'],
              enable: values['filterSpan']['hepaLSR'].text != (-1).toString(),
            )),
            Expanded(
                child: textInput(
              title: 'HEPA Filter Remain',
              controller: values['filterSpan']['hepaLSR'],
              enable: values['filterSpan']['hepaLSR'].text != (-1).toString(),
            )),
          ],
        ),
        Row(
          children: [
            Container(
              child: Checkbox(
                  value: values['filterSpan']['uvLSR'].text != (-1).toString(),
                  onChanged: (val) {
                    setState(() {
                      val
                          ? values['filterSpan']['uvLSR'] = TextEditingController(text: (100).toString())
                          : values['filterSpan']['uvLSR'] = TextEditingController(text: (-1).toString());
                    });
                  }),
              width: _screenWidth * 0.1,
            ),
            Expanded(
                child: textInput(
              title: 'UV Life',
              controller: values['filterSpan']['uvLS'],
              enable: values['filterSpan']['uvLSR'].text != (-1).toString(),
            )),
            Expanded(
                child: textInput(
              title: 'UV Remain',
              controller: values['filterSpan']['uvLSR'],
              enable: values['filterSpan']['uvLSR'].text != (-1).toString(),
            )),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              onPressed: () {
                Map temp = {};
                temp.addAll(values['filterSpan']);
                // temp.addAll(values['filter']);
                widget._com.setSystemParameters(temp, uadd, 'set-life-span').then((value) => showConfirm());
              },
              child: Text(
                'Apply',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget aqiTable(Map values, int uadd) {
    return ExpansionTile(
      title: Text(
        'Fan Adjust AQI Table',
        style: TextStyle(fontSize: _screenHeight * 0.015),
      ),
      childrenPadding: EdgeInsets.only(left: _screenHeight * 0.03),
      children: [
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 0', controller: values['ART_R0'])),
            Expanded(child: textInput(title: 'Rate 0', controller: values['ART_A0'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 1', controller: values['ART_R1'])),
            Expanded(child: textInput(title: 'Rate 1', controller: values['ART_A1'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 2', controller: values['ART_R2'])),
            Expanded(child: textInput(title: 'Rate 2', controller: values['ART_A2'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 3', controller: values['ART_R3'])),
            Expanded(child: textInput(title: 'Rate 3', controller: values['ART_A3'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 4', controller: values['ART_R4'])),
            Expanded(child: textInput(title: 'Rate 4', controller: values['ART_A4'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 5', controller: values['ART_R5'])),
            Expanded(child: textInput(title: 'Rate 5', controller: values['ART_A5'])),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              onPressed: () {
                widget._com.setSystemParameters(values, uadd, 'set-FS-adjust-param').then((value) => showConfirm());
              },
              child: Text(
                'Apply',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget filterTable(Map values, int uadd) {
    return ExpansionTile(
      title: Text(
        'Filter Table',
        style: TextStyle(fontSize: _screenHeight * 0.015),
      ),
      childrenPadding: EdgeInsets.only(left: _screenHeight * 0.03),
      children: [
        Row(
          children: [
            Expanded(child: textInput(title: 'Dust Pm25', controller: values['filter']['dustPm2.5'])),
            Expanded(child: textInput(title: 'Dust Pm10', controller: values['filter']['dustPm10'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'HEPA Pm25', controller: values['filter']['hepaPm2.5'])),
            Expanded(child: textInput(title: 'HEPA Pm10', controller: values['filter']['hepaPm10'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Speed Low', controller: values['filter']['FLow_Q'])),
            Expanded(child: textInput(title: 'Speed 1', controller: values['filter']['F1_Q'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Speed 2', controller: values['filter']['F2_Q'])),
            Expanded(child: textInput(title: 'Speed 3', controller: values['filter']['F3_Q'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Speed 4', controller: values['filter']['F4_Q'])),
            Expanded(child: textInput(title: 'Speed 5', controller: values['filter']['F5_Q'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Speed 6', controller: values['filter']['F6_Q'])),
            Expanded(child: textInput(title: 'Speed 7', controller: values['filter']['F7_Q'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Speed 8', controller: values['filter']['F8_Q'])),
            Expanded(child: textInput(title: 'Speed 9', controller: values['filter']['F9_Q'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Speed High', controller: values['filter']['FHigh_Q'])),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              onPressed: () {
                Map temp = {};
                // temp.addAll(values['filterSpan']);
                temp.addAll(values['filter']);
                widget._com.setSystemParameters(temp, uadd, 'set-filter-param').then((value) => showConfirm());
              },
              child: Text(
                'Apply',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget fanSpeedTable(Map values, int uadd) {
    return ExpansionTile(
      title: Text(
        'Fan Speed Table',
        style: TextStyle(fontSize: _screenHeight * 0.015),
      ),
      childrenPadding: EdgeInsets.only(left: _screenHeight * 0.03),
      children: [
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 0', controller: values['FST_R0'])),
            Expanded(child: textInput(title: 'Fan Speed 0', controller: values['FST_A0'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 1', controller: values['FST_R1'])),
            Expanded(child: textInput(title: 'Fan Speed 1', controller: values['FST_A1'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 2', controller: values['FST_R2'])),
            Expanded(child: textInput(title: 'Fan Speed 2', controller: values['FST_A2'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 3', controller: values['FST_R3'])),
            Expanded(child: textInput(title: 'Fan Speed 3', controller: values['FST_A3'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 4', controller: values['FST_R4'])),
            Expanded(child: textInput(title: 'Fan Speed 4', controller: values['FST_A4'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 5', controller: values['FST_R5'])),
            Expanded(child: textInput(title: 'Fan Speed 5', controller: values['FST_A5'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 6', controller: values['FST_R6'])),
            Expanded(child: textInput(title: 'Fan Speed 6', controller: values['FST_A6'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 7', controller: values['FST_R7'])),
            Expanded(child: textInput(title: 'Fan Speed 7', controller: values['FST_A7'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'Range 8', controller: values['FST_R8'])),
            Expanded(child: textInput(title: 'Fan Speed 8', controller: values['FST_A8'])),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              onPressed: () {
                widget._com.setSystemParameters(values, uadd, 'set-FS-adjust-param').then((value) => showConfirm());
              },
              child: Text(
                'Apply',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget rangeSelector(String title, Map values, String type) {
    return ExpansionTile(
      title: Text(
        title,
        style: TextStyle(fontSize: _screenHeight * 0.02),
      ),
      childrenPadding: EdgeInsets.only(left: _screenHeight * 0.03),
      children: [
        Row(
          children: [
            Expanded(child: textInput(title: 'Good', controller: values['AG'])),
            Expanded(child: textInput(title: 'Moderate', controller: values['AM'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'UnhealthyFSG', controller: values['AUF'])),
            Expanded(child: textInput(title: 'Unhealthy', controller: values['AU'])),
          ],
        ),
        Row(
          children: [
            Expanded(child: textInput(title: 'VeryUnhealthy', controller: values['AVU'])),
            Expanded(child: textInput(title: 'Hazardous', controller: values['AH'])),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              onPressed: () {
                widget._com.setAqiTable(values, type).then((value) => showConfirm());
              },
              child: Text(
                'Apply',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget textInput({String title, TextEditingController controller, enable = true}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: _screenHeight * 0.01, horizontal: _screenWidth * 0.005),
      child: TextField(
        enabled: enable,
        keyboardType: TextInputType.number,
        controller: enable ? controller : TextEditingController(text: '-'),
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
          labelText: title,
          contentPadding: EdgeInsets.only(
            left: 15,
          ),
        ),
      ),
    );
  }

  void showConfirm() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Parameters changed successfully',
          style: TextStyle(fontSize: MediaQuery.of(context).size.height * 0.02),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  void ask2BeSure() {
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
                    TextSpan(text: 'Are you sure about the changes?\n'),
                    TextSpan(
                      text: 'You can change the parameters only once!!!',
                      style: TextStyle(
                        color: Colors.amber,
                        fontSize: 16,
                      ),
                    ),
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
                        child: (_isSending)
                            ? Container(
                                height: _screenHeight * 0.03,
                                width: _screenHeight * 0.03,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3.0,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Text(
                                'Yes',
                                style: TextStyle(
                                  fontSize: _modalHeight * 0.025,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    onTap: () {
                      if (!_isSending) {
                        setState(() {
                          _isSending = true;
                        });
                      }
                      widget._com.sendSystemParams(controllers, widget._nuid).then((value) {
                        if (mounted) {
                          setState(() {
                            _isSending = false;
                          });
                          if (value) {
                            Navigator.pop(context);
                            Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red[700],
                                content: Text(
                                  'Failed to send data to the server!',
                                  style: TextStyle(fontSize: MediaQuery.of(context).size.height * 0.02),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }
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
}
