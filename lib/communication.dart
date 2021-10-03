import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter_mdns_plugin/flutter_mdns_plugin.dart';
import 'package:downloads_path_provider/downloads_path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wifi_iot/wifi_iot.dart';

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
  // FlutterMdnsPlugin _mdnsPlugin;

  static const server_url = 'icare.raiwan.ir';
  static const server_uri = '/api/v1';

  Communication({String nuid, String url, Map user}) {
    _nuid = nuid;
    connection = Connection.internet;
    _ready = false;
    _localUrl = '192.168.1.170';
    _user = user;
    _cnt = 0;
    localCheckTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      checkLocalConnection(true);
    });
  }

  void dispose() {
    localCheckTimer.cancel();
    localCheckTimer = null;
    // _mdnsPlugin.stopDiscovery();
    // _mdnsPlugin = null;
  }

  Future<void> checkLocalConnection(bool checkNUID) async {
    if (connection != Connection.local) {
      String ip = await WiFiForIoTPlugin.getIP();
      final splitIp = ip.split('.');
      _localUrl = splitIp[0] + '.' + splitIp[1] + '.' + splitIp[2] + '.' + '170';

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
          );
          if (response.statusCode == 200) {
            if (checkNUID) {
              Map decode = jsonDecode(response.body);
              if (decode['status'] == 'true') {
                connection = Connection.local;
              }
            } else {
              connection = Connection.local;
            }
          }
        }
      } on Exception catch (e) {
        print(e);
      }
    }

    // DiscoveryCallbacks discoveryCallbacks;

    // discoveryCallbacks = DiscoveryCallbacks(
    //   onResolved: (info) async {
    //     if (info.name.contains('Raiwan-Nojan')) {
    //       _localUrl = info.address;
    //       connection = Connection.local;
    //       if (checkNUID) {
    //         getData('check-nuid', {'nuid': _nuid}).then((value) {
    //           print(value);
    //           if (value['status'] != 'true' || value == null) {
    //             connection = Connection.internet;
    //           }
    //         });
    //       }
    //     }
    //   },
    //   onDiscovered: (info) {},
    //   onLost: (info) {},
    //   onDiscoveryStarted: () {},
    //   onDiscoveryStopped: () {},
    // );

    // _mdnsPlugin = FlutterMdnsPlugin(discoveryCallbacks: discoveryCallbacks);
    // _mdnsPlugin.startDiscovery('_http._tcp');
    // await Future.delayed(Duration(seconds: 5));
    // _mdnsPlugin.stopDiscovery();
    // if (connection == Connection.internet) {
    //   await getHomePageState();
    //   print(connection);
    //   if (connection == Connection.internet) {
    //     _url = server_url;
    //   }
    // }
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

  Future<Map> getData(String uri, Map requestBody) async {
    String _bodyString = jsonEncode(requestBody);
    print(_bodyString);
    try {
      Uri url = Uri.http((connection == Connection.local) ? '$_localUrl' : server_url,
          (connection == Connection.local) ? '/$uri' : server_uri + '/$uri');
      print(url);
      var response = await http.post(url, body: _bodyString, headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (connection != Connection.local) 'Authorization': 'Bearer ' + _user['token'],
      });
      if (response.statusCode == 200) {
        if (connection == Connection.noConnection) connection = Connection.internet;
        Map decode = jsonDecode(response.body);
        return decode;
      }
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

  Future<Map> getDataFromServer(String uri, Map requestBody) async {
    String _bodyString = jsonEncode(requestBody);
    print(_bodyString);
    try {
      Uri url = Uri.http(server_url, server_uri + '/$uri');
      print(url);
      var response = await http.post(url, body: _bodyString, headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ' + _user['token'],
      });
      if (response.statusCode == 200) {
        if (connection == Connection.noConnection) connection = Connection.internet;
        Map decode = jsonDecode(response.body);
        return decode;
      }
    } catch (error) {
      print(error);
    }
    return null;
  }

  Future<List<Unit>> getUnitsState() async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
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
              id: (connection == Connection.local) ? int.parse(responseBody[key]['UAdd']) : responseBody[key]['UAdd'],
              title: key);
          unit.setUnitStatus(
            mode: (connection == Connection.local) ? int.parse(responseBody[key]['Md']) : responseBody[key]['Md'],
            fanSpeed: (connection == Connection.local) ? int.parse(responseBody[key]['FS']) : responseBody[key]['FS'],
            filter1: (connection == Connection.local)
                ? int.parse(responseBody[key]['dustLSR'])
                : responseBody[key]['dustLSR'],
            filter2:
                (connection == Connection.local) ? int.parse(responseBody[key]['gasLSR']) : responseBody[key]['gasLSR'],
            filter3: (connection == Connection.local)
                ? int.parse(responseBody[key]['hepaLSR'])
                : responseBody[key]['hepaLSR'],
            uvLife:
                (connection == Connection.local) ? int.parse(responseBody[key]['uvLSR']) : responseBody[key]['uvLSR'],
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
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map _requestBody = {
      'ts': now,
      'nuid': _nuid,
      'UAdd': unit.getUnitID(),
      'Md': unit.mode,
      if (unit.sleep == Duration.zero && unit.boost == Duration.zero && unit.mode == 2) 'FS': unit.fanSpeed,
      if (tags.contains('sleep') || tags.contains('boost')) 'SLT': unit.sleep.inSeconds.toString(),
      if (tags.contains('sleep') || tags.contains('boost')) 'BST': unit.boost.inSeconds.toString(),
      if (tags.contains('uv')) 'UVT': unit.uv.inSeconds.toString(),
    };
    try {
      Map responseBody = await getData('set-unit-data', _requestBody);
      if (responseBody != null) {
        print(responseBody);
        return int.parse(responseBody['FS']);
      }
    } catch (e) {
      print(e);
    }
    return -1;
  }

  Future<List<Sensor>> getSensorsState() async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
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
      print(responseBody);
      for (int i = 0; i < responseBody.length; i++) {
        String key = responseBody.keys.elementAt(i);
        if (key != 'nuid' && key != 'network') {
          Sensor sensor = Sensor(
              id: (connection == Connection.local) ? int.parse(responseBody[key]['UAdd']) : responseBody[key]['UAdd'],
              title: key);
          sensor.setSensorValues(
            aq: (connection == Connection.local) ? int.parse(responseBody[key]['VOC']) : responseBody[key]['VOC'],
            aqi: (connection == Connection.local) ? int.parse(responseBody[key]['AQI']) : responseBody[key]['AQI'],
            co2: (connection == Connection.local) ? int.parse(responseBody[key]['Co2']) : responseBody[key]['Co2'],
            hum: (connection == Connection.local) ? int.parse(responseBody[key]['Hum']) : responseBody[key]['Hum'],
            pm10: (connection == Connection.local) ? int.parse(responseBody[key]['Pm10']) : responseBody[key]['Pm10'],
            pm1: (connection == Connection.local) ? int.parse(responseBody[key]['Pm1']) : responseBody[key]['Pm1'],
            pm25: (connection == Connection.local) ? int.parse(responseBody[key]['Pm2.5']) : responseBody[key]['Pm2.5'],
            temp: (connection == Connection.local) ? int.parse(responseBody[key]['Temp']) : responseBody[key]['Temp'],
            co2Life:
                (connection == Connection.local) ? int.parse(responseBody[key]['Co2LSR']) : responseBody[key]['Co2LSR'],
            pmxLife:
                (connection == Connection.local) ? int.parse(responseBody[key]['PmxLSR']) : responseBody[key]['PmxLSR'],
            vocLife:
                (connection == Connection.local) ? int.parse(responseBody[key]['vocLSR']) : responseBody[key]['vocLSR'],
          );
          sensors.add(sensor);
        }
      }
      return sensors;
    } catch (e) {
      print(e);
    }
    return sensors;
  }

  Future<HomeScreenData> getHomePageState() async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };
    try {
      Map responseBody = await getData('get-home-page-data', requestBody);
      // print(responseBody);
      if (connection == Connection.internet && responseBody['status'] == 200)
        responseBody = responseBody['data']['home'];
      else if (connection == Connection.internet) responseBody = null;
      print(responseBody);
      HomeScreenData home = HomeScreenData(
        aqi: int.parse(responseBody['AQI']),
        hum: int.parse(responseBody['Hum']),
        temp: int.parse(responseBody['Temp']),
        co2: int.parse(responseBody['Co2']),
        onOff: int.parse(responseBody['Md']) != 0,
        sleepDuration: Duration(seconds: int.parse(responseBody['SLT'])),
        boostDuration: Duration(seconds: int.parse(responseBody['BST'])),
        uvDuration: Duration(seconds: int.parse(responseBody['UVT'])),
        sleepCalender: int.parse(responseBody['SLC']) == 1,
        uvCalender: int.parse(responseBody['UVC']) == 1,
        sleepStart: Duration(seconds: int.parse(responseBody['SStart'])),
        sleepStop: Duration(seconds: int.parse(responseBody['SStop'])),
        uvStart: Duration(seconds: int.parse(responseBody['UStart'])),
        uvStop: Duration(seconds: int.parse(responseBody['UStop'])),
        lastUpdate: (connection == Connection.internet) ? DateTime.parse(responseBody['date']) : DateTime.now(),
      );
      return home;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<void> setHomePageState(HomeScreenData data, String tag) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
      if (connection == Connection.local) 'UAdd': 0,
      if (tag.contains('onOff') && connection == Connection.local) 'Md': data.systemOn ? 1 : 0,
      if (tag.contains('onOff') && connection == Connection.internet) 'state': data.systemOn ? 1 : 0,
      if (tag.contains('sleep') || tag.contains('boost') && connection == Connection.local)
        'SLT': data.sleepDuration.inSeconds.toString(),
      if (tag.contains('sleep') || tag.contains('boost') && connection == Connection.local)
        'BST': data.boostDuration.inSeconds.toString(),
      if (tag.contains('uv') && connection == Connection.local) 'UVT': data.uvDuration.inSeconds.toString(),
    };
    try {
      Map responseBody =
          await getData((connection == Connection.local) ? 'set-unit-data' : 'network/state', requestBody);
      // print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
  }

  Future<void> setCalender(Duration start, Duration stop, String type) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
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
      Map responseBody = await getData('set-calendar', requestBody);
      print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled don't continue
      // accessing the position and request users of the
      // App to enable the location services.
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied, next time you could try
        // requesting permissions again (this is also where
        // Android's shouldShowRequestPermissionRationale
        // returned true. According to Android guidelines
        // your App should show an explanatory UI now.
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return Future.error('Location permissions are permanently denied, we cannot request permissions.');
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low);
  }

  Future<Map> getCityCondition() async {
    try {
      Position pos = await _determinePosition();
      Uri url = Uri.http('api.openweathermap.org', '/geo/1.0/reverse', {
        'lat': '${pos.latitude}',
        'lon': '${pos.longitude}',
        'appid': 'dc877081a208bbcfb1eafa7e1908f92c',
      });
      var response = await http.get(url);
      String cityName;
      if (response.statusCode == 200) {
        List<dynamic> decode = jsonDecode(response.body);
        cityName = decode[0]['name'];
      }

      url = Uri.http('api.airvisual.com', '/v2/nearest_city', {
        'lat': '${pos.latitude}',
        'lon': '${pos.longitude}',
        'key': 'd7ab4a93-5462-4978-a41c-76f23f96056f',
      });
      response = await http.get(url);
      if (response.statusCode == 200) {
        Map decode = jsonDecode(response.body);
        decode['data']['city'] = cityName;
        // print(decode);
        return decode;
      }
    } catch (error) {
      print(error);
      return null;
    }
    return null;
  }

  Future<bool> registerSetSSID(String ssid, String pass, String nuid) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    try {
      Uri url = Uri.http('192.168.4.1', '/registration-process');
      var response = await http.post(url,
          body: jsonEncode(
              {'ts': now, 'ssid': ssid, 'pass': pass, 'nuid': nuid, 'url': 'http://' + server_url + server_uri}));
      if (response.statusCode == 200) {
        return true;
      }
    } catch (e) {
      throw (e);
    }
    return false;
  }

  Future<Map> sendSignUp(String username, String password, String phoneNumber) async {
    try {
      Uri url = Uri.http(server_url, server_uri + '/signup',
          {'username': username, 'phone': phoneNumber, 'password': password, 'password_confirmation': password});
      print(url);
      var response = await http.post(url, headers: {'Accept': 'application/json'});
      if (response.statusCode == 200) {
        Map res = jsonDecode(response.body);

        print(res);
        return res;
      }
    } catch (error) {
      print(error);
    }
    return null;
  }

  Future<Map> sendSignIn(String phoneNumber, String password, String fcmToken) async {
    try {
      Uri url = Uri.http(server_url, server_uri + '/login');
      print(url);
      var response = await http.post(url,
          headers: {'Accept': 'application/json'},
          body: {'phone': phoneNumber, 'password': password, 'fcm_token': fcmToken});
      if (response.statusCode == 200) {
        Map res = jsonDecode(response.body);
        print(res);
        return res;
      }
    } catch (error) {
      throw (error);
    }
    return null;
  }

  Future<Map> getNetworkID() async {
    try {
      Uri url = Uri.http(server_url, server_uri + '/network/create');
      print(url);
      var response = await http.post(url, headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ' + _user['token'],
      });
      if (response.statusCode == 200) {
        Map res = jsonDecode(response.body);
        print(res);
        return res;
      }
    } catch (error) {
      // throw (error);
      return null;
    }
    return null;
  }

  Future<bool> sendAdminUser(String phone) async {
    try {
      Uri url = Uri.http(server_url, server_uri + '/network/register');
      print(url);
      var response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ' + _user['token'],
        },
        body: {'phone': phone},
      );
      if (response.statusCode == 200) {
        Map res = jsonDecode(response.body);
        print(res);
        if (res['status'] == 200)
          return true;
        else
          return false;
      }
    } catch (error) {
      throw (error);
    }
    return null;
  }

  Future<Map> addDevice() async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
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
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map requestBody = {'ts': now, 'pass': 'Raiwan@2021', 'LS': checkLifeSpan ? 1 : 0};
    try {
      Map responseBody = await getData('reset-factory', requestBody);
      print(responseBody);
      return responseBody;
    } catch (e) {
      throw (e);
    }
  }

  Future<void> setDevicesName(List<DeviceInfo> devices) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };
    for (int i = 0; i < devices.length; i++) {
      requestBody['UAdd${devices[i].uadd}'] = devices[i].name;
    }
    try {
      Map responseBody = await getData('set-device-name', requestBody);
      print(responseBody);
      return;
    } catch (e) {
      throw (e);
    }
  }

  Future<void> sensorMapping(Map<int, int> mapping) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };
    for (int i = 0; i < mapping.length; i++) {
      int key = mapping.keys.elementAt(i);
      requestBody['Unit$key'] = 'Sensor${mapping[key]}';
    }
    try {
      Map responseBody = await getData('sensor-mapping', requestBody);
      print(responseBody);
      return;
    } catch (e) {
      throw (e);
    }
  }

  Future<Map> getRegisteredUser() async {
    try {
      Uri url = Uri.http(server_url, server_uri + '/network/get');
      print(url);
      var response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ' + _user['token'],
        },
      );
      if (response.statusCode == 200) {
        Map res = jsonDecode(response.body);
        print(res);
        return res;
      }
    } catch (e) {
      print(e);
      return null;
    }
    return null;
  }

  Future<bool> manageRegisteredUser(String phone, String type) async {
    try {
      Uri url = Uri.http(server_url, server_uri + '/network/manage-users');
      print(url);
      var response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ' + _user['token'],
        },
        body: {
          'phone': phone,
          'type': type,
        },
      );
      if (response.statusCode == 200) {
        Map res = jsonDecode(response.body);
        print(res);
        return true;
      }
    } catch (e) {
      print(e);
      return false;
    }
    return false;
  }

  Future<void> resetUnitfilter(Unit unit, String tag) async {
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
        'UAdd': unit.getUnitID(),
        if (tag == 'Filter1') 'fil1LSR': 100,
        if (tag == 'Filter2') 'fil2LSR': 100,
        if (tag == 'Filter3') 'fil3LSR': 100,
        if (tag == 'UV') 'uvLSR': 100,
      };
      Map responseBody = await getData('set-life-span', requestBody);
      print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
    return;
  }

  Future<void> resetSensorLife(Sensor sensor, String tag) async {
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
        'UAdd': sensor.getSensorID(),
        if (tag == 'PMx') 'PmxLSR': 100,
        if (tag == 'VOC') 'vocLSR': 100,
        if (tag == 'CO2') 'Co2LSR': 100,
      };
      Map responseBody = await getData('set-life-span', requestBody);
      print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
    return;
  }

  Future<List<ChartData>> getChartData(Sensor sensor, ChartScale scale, String sensorName) async {
    Connection lastConnection = connection;
    try {
      List<ChartData> data = [];
      if (scale != ChartScale.hourly) connection = Connection.internet;
      int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
        if (connection == Connection.local) 'UAdd': sensor.getSensorID(),
        if (connection == Connection.internet) 'name': sensor.getSensorTitle(),
        'Log': 0,
        if (connection == Connection.local) 'Type': sensorName,
        if (connection == Connection.internet) 'type': sensorName,
        if (scale != ChartScale.hourly || connection == Connection.internet)
          'scale': scale == ChartScale.daily
              ? 'daily'
              : scale == ChartScale.hourly
                  ? 'hourly'
                  : 'weekly',
      };
      Map responseBody = await getData((connection == Connection.internet) ? 'chart' : 'sensor', requestBody);
      print(responseBody);
      if (connection == Connection.internet && responseBody['status'] == 200)
        responseBody = responseBody['data'];
      else if (connection == Connection.internet) responseBody = {};
      connection = lastConnection;
      // print(responseBody);
      for (int i = 0; i < responseBody.length; i++) {
        String key = responseBody.keys.elementAt(i);
        if (int.parse(key) > 1600000000) {
          // print(key);
          data.add(
            ChartData(
              DateTime.fromMillisecondsSinceEpoch(
                  (int.parse(key) * 1000) - DateTime.now().timeZoneOffset.inMilliseconds),
              responseBody[key],
            ),
          );
        }
      }
      return data;
    } catch (e) {
      print(e);
      connection = lastConnection;
    }
    return [];
  }

  Future<List<List<ChartData>>> getUnitsChart() async {
    List<List<ChartData>> unitsChartData = [];
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
      };
      Map responseBody = await getDataFromServer('home-unit-chart', requestBody);
      if (responseBody['status'] == 200)
        responseBody = responseBody['data']['units'];
      else
        responseBody = {};
      // print(responseBody['Unit2']);
      for (int i = 0; i < responseBody.length; i++) {
        String key = responseBody.keys.elementAt(i);
        Map data = responseBody[key].length == 0 ? {} : responseBody[key];
        List<ChartData> unitChartData = [];
        for (int j = 0; j < data.length; j++) {
          key = data.keys.elementAt(j);
          unitChartData.add(ChartData(DateTime.parse(key), data[key]));
        }
        unitsChartData.add(unitChartData);
      }
      return unitsChartData;
    } catch (e) {
      print(e);
      unitsChartData = [];
    }
    return unitsChartData;
  }

  Future<List<ChartData>> getHomeChart() async {
    List<ChartData> homeChartData = [];
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
      };
      Map responseBody = await getDataFromServer('home-data-chart', requestBody);
      // print(responseBody);
      List<dynamic> data;
      if (responseBody['status'] == 200)
        data = responseBody['data']['home'];
      else
        data = [];
      for (int i = 0; i < data.length; i++) {
        // String key = data.keys.elementAt(i);
        homeChartData.add(ChartData(DateTime.parse(data[i]['date']), int.parse(data[i]['AQI'])));
      }
    } catch (e) {
      print(e);
      homeChartData = [];
    }
    return homeChartData;
  }

  Future<void> downloadLog(Sensor sensor) async {
    try {
      int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
      Map requestBody = {
        'ts': now,
        'nuid': _nuid,
        'UAdd': sensor.getSensorID(),
        'Log': 1,
      };
      Map responseBody = await getData('sensor', requestBody);
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        await Permission.storage.request();
      }
      Directory tempDir = await DownloadsPathProvider.downloadsDirectory;
      var filePath = tempDir.path + '/Sensor${sensor.getSensorID()}';
      await File(filePath).writeAsString(responseBody.toString());
      return;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<List<dynamic>> getNotifications() async {
    try {
      Map responseBody = await getDataFromServer('notification/list', {});
      List<dynamic> data;
      if (responseBody['status'] == 200)
        data = responseBody['data']['notifications'];
      else
        data = [];
      // print(data);
      return data;
    } catch (e) {
      print(e);
    }
    return [];
  }

  Future<void> readNotification(String id) async {
    try {
      await getDataFromServer('notification/read/$id', {});

      // print(responseBody);
    } catch (e) {
      print(e);
    }
    return;
  }

  Future<void> readAllNotifications() async {
    try {
      await getData('notification/read-all', {});

      // print(responseBody);
    } catch (e) {
      print(e);
    }
    return;
  }

  Future<void> setSystemParameters(Map params, int uadd, String uri) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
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
      Map responseBody = await getData(uri, requestBody);
      print(requestBody);
      return;
    } catch (e) {
      throw (e);
    }
  }

  Future<void> setAqiTable(Map params, String value) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map requestBody = {
      'ts': now,
      'nuid': _nuid,
    };

    try {
      for (int i = 0; i < params.length; i++) {
        String key = params.keys.elementAt(i);
        requestBody['${key}_$value'] = params[key].text;
      }
      Map responseBody = await getData('set-AQI-table', requestBody);
      print(requestBody);
      return;
    } catch (e) {
      throw (e);
    }
  }
}

enum Connection {
  local,
  internet,
  noConnection,
}
