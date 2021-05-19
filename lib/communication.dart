import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter_mdns_plugin/flutter_mdns_plugin.dart';

import 'device_info.dart';
import 'home_screen/home_screen.dart';

class Communication {
  int _nuid;
  String _url;
  bool _isLocal;
  bool _ready;
  Communication({int nuid}) {
    _nuid = nuid;
    _isLocal = false;
    _ready = false;
  }

  Future<bool> checkLocalConnection() async {
    FlutterMdnsPlugin _mdnsPlugin;
    DiscoveryCallbacks discoveryCallbacks;

    discoveryCallbacks = DiscoveryCallbacks(
      onResolved: (info) {
        if (info.name.contains('Raiwan-Nojan')) {
          //Raiwan-Nojan
          _url = info.address;
          _isLocal = true;
        }
      },
    );

    _mdnsPlugin = FlutterMdnsPlugin(discoveryCallbacks: discoveryCallbacks);
    _mdnsPlugin.startDiscovery('_http._tcp');
    await Future.delayed(Duration(seconds: 5));
    _mdnsPlugin.stopDiscovery();
    return _isLocal;
  }

  bool isLocal() {
    return _isLocal;
  }

  void setReady() {
    _ready = true;
  }

  bool isReady() {
    return _ready;
  }

  Future<Map> getData(String uri, Map requestBody) async {
    String _bodyString = jsonEncode(requestBody);
    print(_bodyString);
    try {
      Uri url = Uri.http((_isLocal) ? '$_url' : '192.168.1.17', '/$uri');

      print(url);
      var response = await http.post(url, body: _bodyString);
      if (response.statusCode == 200) {
        Map decode = jsonDecode(response.body);
        return decode;
      }
    } catch (error) {
      throw (error);
    }
    return null;
  }

  Future<List<Unit>> getUnitsState(Map names) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map requestBody = {
      'ts': now,
      'NUID': _nuid,
    };
    List<Unit> units = [];
    try {
      Map responseBody = await getData('unitsStatus', requestBody);
      print(responseBody);
      for (int i = 0; i < responseBody.length; i++) {
        String key = responseBody.keys.elementAt(i);
        Unit unit = Unit(id: int.parse(responseBody[key]['UAdd']), title: names[responseBody[key]['UAdd']]);
        unit.setUnitStatus(
          mode: int.parse(responseBody[key]['Md']),
          fanSpeed: int.parse(responseBody[key]['FS']),
          filter1: int.parse(responseBody[key]['Fil1']),
          filter2: int.parse(responseBody[key]['Fil2']),
          sleep: Duration(seconds: int.parse(responseBody[key]['SLT'])),
          boost: Duration(seconds: int.parse(responseBody[key]['BST'])),
          uv: Duration(seconds: int.parse(responseBody[key]['UVT'])),
        );
        units.add(unit);
      }
      return units;
    } catch (e) {
      print(e);
    }
    return units;
  }

  Future<int> setUnitState(Unit unit) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map _requestBody = {
      'ts': now,
      'UAdd': unit.getUnitID(),
      'Md': unit.mode,
      if (unit.sleep == Duration.zero && unit.boost == Duration.zero && unit.mode == 2) 'FS': unit.fanSpeed,
      'SLT': unit.sleep.inSeconds.toString(),
      'BST': unit.boost.inSeconds.toString(),
      'UVT': unit.uv.inSeconds.toString(),
    };
    try {
      Map responseBody = await getData('setUnitData', _requestBody);
      if (responseBody != null) {
        print(responseBody);
        return int.parse(responseBody['FS']);
      }
    } catch (e) {
      print(e);
    }
    return -1;
  }

  Future<List<Sensor>> getSensorsState(Map names) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map requestBody = {
      'ts': now,
      'NUID': _nuid,
    };
    List<Sensor> sensors = [];
    try {
      Map responseBody = await getData('sensorsStatus', requestBody);
      print(responseBody);
      for (int i = 0; i < responseBody.length; i++) {
        String key = responseBody.keys.elementAt(i);
        Sensor sensor = Sensor(id: int.parse(responseBody[key]['UAdd']), title: names[responseBody[key]['UAdd']]);
        sensor.setSensorValues(
          aq: int.parse(responseBody[key]['VOC']),
          aqi: int.parse(responseBody[key]['AQI']),
          co2: int.parse(responseBody[key]['Co2']),
          hum: int.parse(responseBody[key]['Hum']),
          pm10: int.parse(responseBody[key]['Pm10']),
          pm1: int.parse(responseBody[key]['Pm1']),
          pm25: int.parse(responseBody[key]['Pm2.5']),
          temp: int.parse(responseBody[key]['Temp']),
          mainPollutant: responseBody[key]['AQIRef'],
        );
        sensors.add(sensor);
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
      'NUID': _nuid,
    };
    try {
      Map responseBody = await getData('getHomePageData', requestBody);
      print(responseBody);
      HomeScreenData home = HomeScreenData(
        aqi: int.parse(responseBody['AQI']),
        hum: int.parse(responseBody['Hum']),
        temp: int.parse(responseBody['Temp']),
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
      'NUID': _nuid,
      'UAdd': 0,
      if (tag == 'onOff') 'Md': data.systemOn ? 1 : 0,
      if (tag == 'sleep' || tag == 'boost') 'SLT': data.sleepDuration.inSeconds.toString(),
      if (tag == 'sleep' || tag == 'boost') 'BST': data.boostDuration.inSeconds.toString(),
      if (tag == 'uv') 'UVT': data.uvDuration.inSeconds.toString(),
    };
    try {
      Map responseBody = await getData('setUnitData', requestBody);
      print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
  }

  Future<void> setCalender(Duration start, Duration stop, String type) async {
    int now = ((DateTime.now().millisecondsSinceEpoch + DateTime.now().timeZoneOffset.inMilliseconds) / 1000).round();
    Map requestBody = {
      'ts': now,
      'NUID': _nuid,
      type: (start == Duration.zero && stop == Duration.zero) ? 0 : 1,
      if (type == 'SLC') 'SStart': start.inSeconds,
      if (type == 'SLC') 'SStop': stop.inSeconds,
      if (type == 'UVC') 'UStart': start.inSeconds,
      if (type == 'UVC') 'UStop': stop.inSeconds,
    };
    try {
      Map responseBody = await getData('setCalendar', requestBody);
      print(responseBody);
      return;
    } catch (e) {
      print(e);
    }
  }

  Future<Map> getCityCondition() async {
    try {
      Uri url = Uri.http('api.airvisual.com', '/v2/nearest_city', {'key': 'd7ab4a93-5462-4978-a41c-76f23f96056f'});
      var response = await http.get(url);
      if (response.statusCode == 200) {
        Map decode = jsonDecode(response.body);

        // print(decode);
        return decode;
      }
    } catch (error) {
      throw (error);
    }
    return null;
  }
}
