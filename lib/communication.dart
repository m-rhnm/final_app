import 'dart:io';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:localstorage/localstorage.dart';

import 'device_info.dart';
import 'home_screen/home_screen.dart';
import 'sensor_screen/chart.dart';

class Communication {
  String _nuid;
  String _localUrl;
  Map _user;
  Connection connection;
  bool _ready;
  int _cnt;
  Timer localCheckTimer;

  static const server_url = 'app.icare-iaq.com'; //'icare.raiwan.ir';
  static const server_uri = '/api';

  Communication({String nuid, String url, Map user}) {
    _nuid = nuid;
    connection = Connection.internet;
    _ready = false;
    _user = user;
    _cnt = 0;
    localCheckTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      checkLocalConnection(nuid != null);
    });
  }

  void dispose() {
    localCheckTimer.cancel();
    localCheckTimer = null;
  }

  Future<void> checkLocalConnection(bool checkNUID) async {
    if (connection != Connection.local) {
      String ip = await WiFiForIoTPlugin.getIP();
      final splitIp = ip.split('.');
      var storage = LocalStorage('localConfigs.json');
      await storage.ready;
      final localIp = storage.getItem('localIp') ?? '192.168.1.170';

      _localUrl = splitIp[0] +
          '.' +
          splitIp[1] +
          '.' +
          splitIp[2] +
          '.' +
          localIp.split('.').last;

      try {
        if (splitIp[0] != '0') {
          Uri url = Uri.http('$_localUrl', 'check-nuid');
          print(url);
          var response = await http.post(
            url,
            body: jsonEncode({'nuid': _nuid}),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ).timeout(Duration(seconds: 5),
              onTimeout: () => http.Response('Failed', 404));
          if (response.statusCode == 200) {
            _ready = true;
            if (checkNUID) {
              Map decode = jsonDecode(response.body);
              if (decode['status'] == 'true') {
                connection = Connection.local;
              }
            } else {
              connection = Connection.local;
            }
          } else {
            _ready = true;
          }
        } else {
          _ready = true;
        }
      } catch (e) {
        _ready = true;
        print(e);
      }
    }
    return;
  }

  String getUserRole() {
    return _user['role'];
  }

  String getUsername() {
    return _user['data']['user']['username'];
  }

  String getUserPhone() {
    return _user['data']['user']['phone'];
  }

  Map getUser() {
    return _user;
  }

  Connection getConnectionType() {
    return connection;
  }

  void setReady() {
    _ready = true;
  }

  bool isReady() {
    return _ready;
  }

  void update() {
    _cnt++;
  }

  Future<Map> getData(String uri, Map requestBody,
      {String version = 'v1'}) async {
    String _bodyString = jsonEncode(requestBody);
    // print(_bodyString);
    try {
      Uri url = Uri.http(
          (connection == Connection.local) ? '$_localUrl' : server_url,
          (connection == Connection.local)
              ? '/$uri'
              : server_uri + '/$version' + '/$uri');
      print(url);
      var response = await http.post(url, body: _bodyString, headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (connection != Connection.local)
          'Authorization': 'Bearer ' + _user['token'],
      });
      // print(response.statusCode);
      if (response.statusCode == 200) {
        if (connection == Connection.noConnection)
          connection = Connection.internet;
      } else if (connection == Connection.local) return null;

      Map decode = jsonDecode(response.body);
      return decode;
    } catch (error) {
      if (error is SocketException) {
        if (connection == Connection.local)
          connection = Connection.internet;
        else
          connection = Connection.noConnection;
      }
    }
    return null;
  }

  Future<Map> getDataFromServer(String uri, Map requestBody,
      {bool register = false, String version = 'v1'}) async {
    String _bodyString = jsonEncode(requestBody);
    // print(_bodyString);
    try {
      Uri url = Uri.http(server_url, server_uri + '/$version' + '/$uri');
      print(url);
      // print(_bodyString);
      var response = await http.post(url, body: _bodyString, headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (!register) 'Authorization': 'Bearer ' + _user['token'],
      });
      // print(response.statusCode);
      // print(response.body);
      if (response.statusCode == 200) {
        if (connection == Connection.noConnection)
          connection = Connection.internet;
      }

      Map decode = jsonDecode(response.body);
      return decode;
    } catch (error) {
      print(error);
    }
    return null;
  }

  Future<List<Unit>> getUnitsState() async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };
    List<Unit> units = [];
    try {
      Map responseBody = await getData('units-status', requestBody);
      if (connection == Connection.internet && responseBody['status'] == 200)
        responseBody = responseBody['data']['units'];
      else if (connection == Connection.internet) responseBody = null;
      // print(responseBody);
      for (int i = 0; i < responseBody.length; i++) {
        String key = responseBody.keys.elementAt(i);
        if (key != 'nuid') {
          Unit unit = Unit(
              id: (connection == Connection.local)
                  ? int.parse(responseBody[key]['UAdd'])
                  : responseBody[key]['UAdd'],
              title: key);
          unit.setUnitStatus(
            mode: (connection == Connection.local)
                ? int.parse(responseBody[key]['Md'])
                : responseBody[key]['Md'],
            fanSpeed: (connection == Connection.local)
                ? int.parse(responseBody[key]['FS'])
                : responseBody[key]['FS'],
            filter1: (connection == Connection.local)
                ? int.parse(responseBody[key]['dustLSR'])
                : responseBody[key]['dustLSR'],
            filter2: (connection == Connection.local)
                ? int.parse(responseBody[key]['gasLSR'])
                : responseBody[key]['gasLSR'],
            filter3: (connection == Connection.local)
                ? int.parse(responseBody[key]['hepaLSR'])
                : responseBody[key]['hepaLSR'],
            uvLife: (connection == Connection.local)
                ? int.parse(responseBody[key]['uvLSR'])
                : responseBody[key]['uvLSR'],
            sleep: Duration(seconds: int.parse(responseBody[key]['SLT'])),
            boost: Duration(seconds: int.parse(responseBody[key]['BST'])),
            uv: Duration(seconds: int.parse(responseBody[key]['UVT'])),
          );
          units.add(unit);
        }
      }
      return units;
    } catch (e) {
      print(e);
    }
    return units;
  }

  Future<int> setUnitState(Unit unit, String tags) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map _requestBody = {
      'ts': now,
      'nuid': _nuid,
      'UAdd': unit.getUnitID(),
      'Md': unit.mode,
      if (unit.sleep == Duration.zero &&
          unit.boost == Duration.zero &&
          unit.mode == 2)
        'FS': unit.fanSpeed,
      if (tags.contains('sleep') || tags.contains('boost'))
        'SLT': unit.sleep.inSeconds.toString(),
      if (tags.contains('sleep') || tags.contains('boost'))
        'BST': unit.boost.inSeconds.toString(),
      if (tags.contains('uv')) 'UVT': unit.uv.inSeconds.toString(),
    };
    try {
      Map responseBody = await getData('set-unit-data', _requestBody);
      if (responseBody != null) {
        // print(responseBody);
        return int.parse(responseBody['FS']);
      }
    } catch (e) {
      print(e);
    }
    return -1;
  }

  Future<List<Sensor>> getSensorsState() async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };
    List<Sensor> sensors = [];
    try {
      Map responseBody = await getData('sensors-status', requestBody);
      if (connection == Connection.internet && responseBody['status'] == 200)
        responseBody = responseBody['data']['sensors'];
      else if (connection == Connection.internet) responseBody = null;
      // print(responseBody);
      for (int i = 0; i < responseBody.length; i++) {
        String key = responseBody.keys.elementAt(i);
        if (key != 'nuid' && key != 'network') {
          Sensor sensor = Sensor(
              id: (connection == Connection.local)
                  ? int.parse(responseBody[key]['UAdd'])
                  : responseBody[key]['UAdd'],
              title: key);
          sensor.setSensorValues(
            aq: (connection == Connection.local)
                ? int.parse(responseBody[key]['VOC'])
                : responseBody[key]['VOC'],
            aqi: (connection == Connection.local)
                ? int.parse(responseBody[key]['AQI'])
                : responseBody[key]['AQI'],
            co2: (connection == Connection.local)
                ? int.parse(responseBody[key]['Co2'])
                : responseBody[key]['Co2'],
            hum: (connection == Connection.local)
                ? int.parse(responseBody[key]['Hum'])
                : responseBody[key]['Hum'],
            pm10: (connection == Connection.local)
                ? int.parse(responseBody[key]['Pm10'])
                : responseBody[key]['Pm10'],
            pm1: (connection == Connection.local)
                ? int.parse(responseBody[key]['Pm1'])
                : responseBody[key]['Pm1'],
            pm25: (connection == Connection.local)
                ? int.parse(responseBody[key]['Pm2.5'])
                : responseBody[key]['Pm2.5'],
            temp: (connection == Connection.local)
                ? int.parse(responseBody[key]['Temp'])
                : responseBody[key]['Temp'],
            co2Life: (connection == Connection.local)
                ? int.parse(responseBody[key]['Co2LSR'])
                : responseBody[key]['Co2LSR'],
            pmxLife: (connection == Connection.local)
                ? int.parse(responseBody[key]['PmxLSR'])
                : responseBody[key]['PmxLSR'],
            vocLife: (connection == Connection.local)
                ? int.parse(responseBody[key]['vocLSR'])
                : responseBody[key]['vocLSR'],
          );
          sensors.add(sensor);
        }
      }
      return sensors;
    } catch (e) {
      sensors = [];
      print(e);
    }
    return sensors;
  }

  Future<HomeScreenData> getHomePageState() async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };
    Map responseBody;
    try {
      responseBody = await getData('get-home-page-data', requestBody);
      if (connection == Connection.internet && responseBody['status'] == 200)
        responseBody = responseBody['data']['home'];
      else if (connection == Connection.internet) responseBody = null;
      // print(responseBody);
      HomeScreenData home = HomeScreenData(
        aqi: int.parse(responseBody['AQI']),
        hum: int.parse(responseBody['Hum']),
        temp: int.parse(responseBody['Temp']),
        co2: int.parse(responseBody['Co2']),
        onOff: responseBody['Md'].runtimeType == int
            ? (responseBody['Md'] != 0)
            : (int.parse(responseBody['Md']) != 0),
        sleepDuration: Duration(seconds: int.parse(responseBody['SLT'])),
        boostDuration: Duration(seconds: int.parse(responseBody['BST'])),
        uvDuration: Duration(seconds: int.parse(responseBody['UVT'])),
        sleepCalender: int.parse(responseBody['SLC']) == 1,
        uvCalender: int.parse(responseBody['UVC']) == 1,
        sleepStart: Duration(seconds: int.parse(responseBody['SStart'])),
        sleepStop: Duration(seconds: int.parse(responseBody['SStop'])),
        uvStart: Duration(seconds: int.parse(responseBody['UStart'])),
        uvStop: Duration(seconds: int.parse(responseBody['UStop'])),
        lastUpdate: (connection == Connection.internet)
            ? DateTime.parse(responseBody['date'])
            : DateTime.now(),
      );
      return home;
    } catch (e) {
      print(e);
      responseBody = null;
    }
    return null;
  }

  Future<void> setHomePageState(HomeScreenData data, String tag) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
      if (connection == Connection.local) 'UAdd': 0,
      if (tag.contains('onOff') && connection == Connection.local)
        'Md': data.systemOn ? 1 : 0,
      if (tag.contains('onOff') && connection == Connection.internet)
        'state': data.systemOn ? 1 : 0,
      if (tag.contains('sleep') ||
          tag.contains('boost') && connection == Connection.local)
        'SLT': data.sleepDuration.inSeconds.toString(),
      if (tag.contains('sleep') ||
          tag.contains('boost') && connection == Connection.local)
        'BST': data.boostDuration.inSeconds.toString(),
      if (tag.contains('uv') && connection == Connection.local)
        'UVT': data.uvDuration.inSeconds.toString(),
    };
    try {
      await getData(
          (connection == Connection.local) ? 'set-unit-data' : 'network/state',
          requestBody);
      // print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
  }

  Future<void> setCalender(Duration start, Duration stop, String type) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
      type: (start == Duration.zero && stop == Duration.zero) ? 0 : 1,
      if (type == 'SLC') 'SStart': start.inSeconds,
      if (type == 'SLC') 'SStop': stop.inSeconds,
      if (type == 'UVC') 'UStart': start.inSeconds,
      if (type == 'UVC') 'UStop': stop.inSeconds,
    };
    try {
      await getData('set-calendar', requestBody);
      // Map responseBody = await getData('set-calendar', requestBody);
      // print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
  }

  Future<Map> getCityCondition() async {
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch +
                  DateTime.now().timeZoneOffset.inMilliseconds) /
              1000)
          .round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
      };
      Map responseBody = await getDataFromServer('weather-data', requestBody);

      Map city = {'aqi': 0};
      // print(responseBody['data']['weather']);
      city['aqi'] = responseBody['data']['weather']['aqi'];
      return (responseBody['data']['weather']);
    } catch (error) {
      print(error);
    }
    return null;
  }

  Future<bool> registerSetSSID(String ssid, String pass, String nuid) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    try {
      Uri url = Uri.http('192.168.4.1', '/registration-process');
      var response = await http.post(url,
          body: jsonEncode({
            'ts': now,
            'ssid': ssid,
            'pass': pass,
            'nuid': nuid,
            'url': 'http://' + server_url + server_uri + '/v1'
          }));
      if (response.statusCode == 200) return true;
    } catch (e) {
      return false;
      // throw (e);
    }
    return false;
  }

  Future<bool> sendSSID2Server(String ssid, String pass, String nuid) async {
    try {
      Map res = await getDataFromServer(
        'network/setup',
        {
          'type': 'connection',
          'ssid': ssid,
          'pass': pass,
          'nuid': nuid,
          'url': 'http://' + server_url + server_uri + '/v1'
        },
        register: true,
        version: 'v2',
      );
      if (res['status'] == 200) return true;
    } catch (e) {
      print(e);
      return false;
    }
    return false;
  }

  Future<Map> sendSignUp(
      String username, String password, String phoneNumber) async {
    try {
      Map res = await getDataFromServer(
        'signup',
        {
          'username': username,
          'phone': phoneNumber,
          'password': password,
          'password_confirmation': password
        },
        register: true,
      );
      return res;
    } catch (error) {
      print(error);
    }
    return null;
  }

  Future<Map> sendSignIn(
      String phoneNumber, String password, String fcmToken) async {
    try {
      Map res = await getDataFromServer(
        'login',
        {'phone': phoneNumber, 'password': password, 'fcm_token': fcmToken},
        register: true,
      );
      return res;
    } catch (error) {
      print(error);
    }
    return null;
  }

  Future<Map> getNetworkID() async {
    try {
      Map res = await getDataFromServer('network/create', {});
      return res;
    } catch (error) {
      // throw (error);
      return null;
    }
  }

  Future<bool> sendAdminUser(String phone, String city, String cityEn) async {
    try {
      Map res = await getDataFromServer('network/register',
          {'phone': phone, 'city': city, 'city_en': cityEn});
      if (res['status'] == 200)
        return true;
      else
        return false;
    } catch (error) {
      print(error);
      return null;
    }
  }

  Future<Map> addDevice() async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };
    try {
      Map responseBody = await getData('add-device', requestBody);
      if (responseBody['addDeviceStatus'] == 'Device Not Found!') return null;
      return responseBody;
    } catch (e) {
      return null;
    }
  }

  Future<Map> resetFactory(bool checkLifeSpan) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'pass': 'Raiwan@2021',
      'LS': checkLifeSpan ? 1 : 0
    };
    // Map serverRequest = {'nuid': _nuid, 'password': 'Raiwan@2021'};
    try {
      // Map res;
      // res = await getDataFromServer('reset-factory', serverRequest, register: true);
      // print(res);
      // if ( checkLifeSpan) {
      Map responseBody = await getData('reset-factory', requestBody);
      // print(responseBody);
      return responseBody;
      // }
    } catch (e) {
      return null;
    }
  }

  Future<void> setDevicesName(List<DeviceInfo> devices) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };
    try {
      for (int i = 0; i < devices.length; i++) {
        requestBody['UAdd${devices[i].uadd}'] = devices[i].name;
      }
      await getData('set-device-name', requestBody);

      requestBody = {
        'nuid': _nuid,
        'type': 'name',
      };
      for (int i = 0; i < devices.length; i++) {
        if (devices[i].type == DeviceType.unit)
          requestBody['Unit${devices[i].uadd}'] = devices[i].name;
        else
          requestBody['Sensor${devices[i].uadd}'] = devices[i].name;
      }
      Map res = await getDataFromServer(
        'network/setup',
        requestBody,
        register: true,
        version: 'v2',
      );
      if (res['status'] != 200) throw Exception('server error!');
      // Map responseBody = await getData('set-device-name', requestBody);
      // print(responseBody);
      return;
    } catch (e) {
      throw (e);
    }
  }

  Future<void> sensorMapping(Map<int, int> mapping) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };
    for (int i = 0; i < mapping.length; i++) {
      int key = mapping.keys.elementAt(i);
      requestBody['Unit$key'] = 'Sensor${mapping[key]}';
    }
    try {
      await getData('sensor-mapping', requestBody);
      requestBody['type'] = 'map';
      Map res = await getDataFromServer(
        'network/setup',
        requestBody,
        register: true,
        version: 'v2',
      );
      if (res['status'] != 200) throw Exception('server error!');
      // Map responseBody = await getData('sensor-mapping', requestBody);
      // print(responseBody);
      return;
    } catch (e) {
      throw (e);
    }
  }

  Future<Map> getRegisteredUser() async {
    try {
      Map res = await getDataFromServer('network/get', {});
      return res;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<bool> manageRegisteredUser(String phone, String type) async {
    try {
      Map res = await getDataFromServer('network/manage-users', {
        'phone': phone,
        'type': type,
      });
      if (res['status'] == 200)
        return true;
      else
        return false;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<void> resetUnitfilter(Unit unit, String tag) async {
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch +
                  DateTime.now().timeZoneOffset.inMilliseconds) /
              1000)
          .round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
        'UAdd': unit.getUnitID(),
        if (tag == 'Filter1') 'fil1LSR': 100,
        if (tag == 'Filter2') 'fil2LSR': 100,
        if (tag == 'Filter3') 'fil3LSR': 100,
        if (tag == 'UV') 'uvLSR': 100,
      };
      await getData('set-life-span', requestBody);
      // Map responseBody = await getData('set-life-span', requestBody);
      // print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
    return;
  }

  Future<void> resetSensorLife(Sensor sensor, String tag) async {
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch +
                  DateTime.now().timeZoneOffset.inMilliseconds) /
              1000)
          .round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
        'UAdd': sensor.getSensorID(),
        if (tag == 'PMx') 'PmxLSR': 100,
        if (tag == 'VOC') 'vocLSR': 100,
        if (tag == 'CO2') 'Co2LSR': 100,
      };
      await getData('set-life-span', requestBody);
      // Map responseBody = await getData('set-life-span', requestBody);
      // print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
    return;
  }

  Future<List<ChartData>> getChartData(
      Sensor sensor, ChartScale scale, String sensorName) async {
    try {
      List<ChartData> data = [];
      int now = ((DateTime.now().millisecondsSinceEpoch +
                  DateTime.now().timeZoneOffset.inMilliseconds) /
              1000)
          .round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
        'name': sensor.getSensorTitle(),
        'type': sensorName,
        'scale': scale == ChartScale.daily
            ? 'daily'
            : scale == ChartScale.hourly
                ? 'hourly'
                : 'weekly',
      };
      Map responseBody = await getDataFromServer('chart', requestBody);
      // print(responseBody);
      if (responseBody['status'] == 200)
        responseBody = responseBody['data'];
      else
        responseBody = {};
      // print(responseBody);
      for (int i = 0; i < responseBody.length; i++) {
        String key = responseBody.keys.elementAt(i);
        if (int.parse(key) > 1600000000) {
          // print(key);
          data.add(
            ChartData(
              DateTime.fromMillisecondsSinceEpoch((int.parse(key) * 1000) -
                  DateTime.now().timeZoneOffset.inMilliseconds),
              responseBody[key],
            ),
          );
        }
      }
      return data;
    } catch (e) {
      print(e);
    }
    return [];
  }

  Future<Map<String, List<ChartData>>> getUnitsChart() async {
    Map<String, List<ChartData>> unitsChartData = {};
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch +
                  DateTime.now().timeZoneOffset.inMilliseconds) /
              1000)
          .round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
      };
      Map responseBody =
          await getDataFromServer('home-unit-chart', requestBody);
      if (responseBody['status'] == 200)
        responseBody = responseBody['data']['units'];
      else
        responseBody = {};
      for (int i = 0; i < responseBody.length; i++) {
        String name = responseBody.keys.elementAt(i);
        Map data = responseBody[name].length == 0 ? {} : responseBody[name];
        List<ChartData> unitChartData = [];
        for (int j = 0; j < data.length; j++) {
          String key = data.keys.elementAt(j);
          unitChartData.add(ChartData(DateTime.parse(key), data[key]));
        }
        unitsChartData.addAll({name: unitChartData});
      }
      return unitsChartData;
    } catch (e) {
      print(e);
      unitsChartData = {};
    }
    return unitsChartData;
  }

  Future<List<ChartData>> getHomeChart() async {
    List<ChartData> homeChartData = [];
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch +
                  DateTime.now().timeZoneOffset.inMilliseconds) /
              1000)
          .round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
      };
      Map responseBody =
          await getDataFromServer('home-data-chart', requestBody);
      // print(responseBody);
      List<dynamic> data;
      if (responseBody['status'] == 200)
        data = responseBody['data']['home'];
      else
        data = [];
      String lastDate;
      for (int i = 0; i < data.length; i++) {
        // String key = data.keys.elementAt(i);
        if (lastDate != data[i]['date']) {
          homeChartData.add(ChartData(
            DateTime.parse(data[i]['date']),
            data[i]['AQI'] != null ? int.parse(data[i]['AQI']) : -1,
            secondValue: data[i]['AQI_out'] != null ? data[i]['AQI_out'] : -1,
          ));
        }
        lastDate = data[i]['date'];
      }
    } catch (e) {
      print(e);
      homeChartData = [];
    }
    return homeChartData;
  }

  Future<String> downloadLog(Sensor sensor) async {
    try {
      if (!await Permission.storage.status.isGranted)
        await Permission.storage.request();
      if (!await Permission.manageExternalStorage.status.isGranted)
        await Permission.manageExternalStorage.request();

      Directory tempDir = Directory('/storage/emulated/0/Download');
      var filePath = tempDir.path + '/Sensor${sensor.getSensorID()}.xlsx';

      Uri url = Uri.http(server_url, server_uri + '/v1' + '/sensors-excel', {
        'uadd': sensor.getSensorID().toString(),
      });
      // print(url);
      var response = await http.get(url, headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ' + _user['token'],
      });
      // print(sensor.getSensorID().toString());
      await File(filePath).writeAsBytes(response.bodyBytes);

      // OpenFile.open(filePath);
      // print(_user['token']);
      return filePath;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<List<dynamic>> getNotifications() async {
    try {
      Map responseBody = await getDataFromServer('notification/list', {});
      List<dynamic> data;
      if (responseBody['status'] == 200 &&
          responseBody['data']['notifications'] != null)
        data = responseBody['data']['notifications'];
      else
        data = [];
      return data;
    } catch (e) {
      print(e);
    }
    return [];
  }

  Future<bool> readNotification(String id) async {
    try {
      Map responseBody = await getDataFromServer('notification/read/$id', {});
      if (responseBody['status'] == 200) return true;
    } catch (e) {
      print(e);
    }
    return false;
  }

  Future<bool> readAllNotifications() async {
    try {
      Map responseBody = await getDataFromServer('notification/read-all', {});

      if (responseBody['status'] == 200) return true;
    } catch (e) {
      print(e);
    }
    return false;
  }

  Future<void> setSystemParameters(Map params, int uadd, String uri) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
      'UAdd': uadd,
    };

    try {
      for (int i = 0; i < params.length; i++) {
        String key = params.keys.elementAt(i);
        requestBody[key] = params[key].text;
      }
      await getData(uri, requestBody);
      // print(requestBody);
      return;
    } catch (e) {
      throw (e);
    }
  }

  Future<void> setAqiTable(Map params, String value) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };

    try {
      for (int i = 0; i < params.length; i++) {
        String key = params.keys.elementAt(i);
        requestBody['${key}_$value'] = params[key].text;
      }
      await getData('set-AQI-table', requestBody);
      // print(requestBody);
      return;
    } catch (e) {
      throw (e);
    }
  }

  Future<bool> sendSystemParams(Map params, String nuid) async {
    try {
      Map requestBody = {
        'type': 'param',
        'nuid': nuid,
        'units': {},
        'sensors': {},
        'general': {},
      };

      Map units = params['units'];
      for (int i = 0; i < units.length; i++) {
        String name = units.keys.elementAt(i);
        Map unit = units[name];
        requestBody['units'].addAll({name: {}});

        for (int j = 0; j < unit.length; j++) {
          String param = unit.keys.elementAt(j);
          Map data = unit[param];
          requestBody['units'][name].addAll({param: {}});

          for (int k = 0; k < data.length; k++) {
            String tag = data.keys.elementAt(k);
            requestBody['units'][name][param].addAll({
              tag: data[tag].text,
            });
          }
        }
      }

      Map sensors = params['sensors'];
      for (int i = 0; i < sensors.length; i++) {
        String name = sensors.keys.elementAt(i);
        Map sensor = sensors[name];

        if (name != 'pm2.5' && name != 'pm10' && name != 'aqi') {
          requestBody['sensors'].addAll({
            name: {'sensorlife': {}}
          });
          for (int j = 0; j < sensor.length; j++) {
            String param = sensor.keys.elementAt(j);
            requestBody['sensors'][name]['sensorlife'].addAll({
              param: sensor[param].text,
            });
          }
        } else {
          requestBody['general'].addAll({name: {}});
          for (int j = 0; j < sensor.length; j++) {
            String param = sensor.keys.elementAt(j);
            requestBody['general'][name].addAll({
              '${param}_$name': sensor[param].text,
            });
          }
        }
      }
      Map responseBody = await getDataFromServer(
        'network/setup',
        requestBody,
        register: true,
        version: 'v2',
      );
      // print(responseBody);
      if (responseBody['status'] == 200) return true;
    } catch (e) {
      print(e);
    }
    return false;
  }

  Future<Map> getCities() async {
    Map stateCity = {};
    Jalali now = Jalali.now();
    int nbRetry = 0;
    var response;
    Uri url = Uri.https('aqms.doe.ir', '/Home/GetAQIDataByRegion/', {
      'Date': '${now.year}/${now.month}/${now.day} ${now.hour}:00',
      'type': '1',
    });
    print(url);
    while (stateCity.isEmpty && nbRetry < 5) {
      nbRetry++;
      try {
        response = await http.post(url);
        if (response.statusCode == 200) {
          Map decode = jsonDecode(response.body);
          List data = decode['Data'];
          List.generate(data.length, (index) {
            stateCity.update(
              data[index]['StateName_En'],
              (value) {
                value.add({
                  'En': data[index]['Region_En'],
                  'Fa': data[index]['Region_Fa']
                });
                return value;
              },
              ifAbsent: () {
                List _cities = List.empty(growable: true);
                _cities.add({
                  'En': data[index]['Region_En'],
                  'Fa': data[index]['Region_Fa']
                });
                return _cities;
              },
            );
          });
        }
      } on Exception catch (e) {
        print('Get City Error: $e');
      }
    }
    if (stateCity.isEmpty) {
      try {
        String str = await rootBundle.loadString('assets/savedStateCity.json');
        Map decode = jsonDecode(str);
        List data = decode['Data'];
        List.generate(data.length, (index) {
          stateCity.update(
            data[index]['StateName_En'],
            (value) {
              value.add({
                'En': data[index]['Region_En'],
                'Fa': data[index]['Region_Fa']
              });
              return value;
            },
            ifAbsent: () {
              List _cities = List.empty(growable: true);
              _cities.add({
                'En': data[index]['Region_En'],
                'Fa': data[index]['Region_Fa']
              });
              return _cities;
            },
          );
        });
      } catch (e) {
        print(e);
      }
    }
    // print(stateCity);
    return stateCity;
  }
}

enum Connection {
  local,
  internet,
  noConnection,
}
