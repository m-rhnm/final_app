import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter_mdns_plugin/flutter_mdns_plugin.dart';

import 'device_info.dart';

class Communication {
  int _nuid;
  String _url;
  bool _isLocal;
  Communication({int nuid}) {
    _nuid = nuid;
    _isLocal = false;
  }

  Future<bool> checkLocalConnection() async {
    FlutterMdnsPlugin _mdnsPlugin;
    DiscoveryCallbacks discoveryCallbacks;

    discoveryCallbacks = DiscoveryCallbacks(
      onResolved: (info) {
        if (info.name.contains('Raiwan-Nojan')) {
          _url = info.address;
          _isLocal = true;
        }
      },
    );

    _mdnsPlugin = FlutterMdnsPlugin(discoveryCallbacks: discoveryCallbacks);
    _mdnsPlugin.startDiscovery('_http._tcp');
    await Future.delayed(Duration(seconds: 10));
    _mdnsPlugin.stopDiscovery();
    return _isLocal;
  }

  bool isLocal() {
    return _isLocal;
  }

  Future<Map> getData(String uri, Map requestBody) async {
    String _bodyString = jsonEncode(requestBody);
    print(_bodyString);
    try {
      Uri url = Uri.http((_isLocal) ? '$_url' : '192.168.1.14', '/$uri');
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

  Future<List<Unit>> getUnitsState(Map devices) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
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
        Unit unit = Unit(
            id: int.parse(responseBody[key]['UAdd']),
            title: devices[responseBody[key]['UAdd']]);
        unit.setUnitStatus(
          mode: int.parse(responseBody[key]['Md']),
          fanSpeed: int.parse(responseBody[key]['FS']),
          filter1: int.parse(responseBody[key]['Fil1']),
          filter2: int.parse(responseBody[key]['Fil2']),
          filter3: int.parse(responseBody[key]['Fil3']),
          sleep: Duration(seconds: int.parse(responseBody[key]['SLT'])),
          boost: Duration(seconds: int.parse(responseBody[key]['BST'])),
          uv: Duration(seconds: int.parse(responseBody[key]['UVT'])),
        );
        units.add(unit);
      }
      return units;
    } catch (e) {
      throw (e);
    }
  }

  Future<void> setUnitState(Unit unit) async {
    int now = ((DateTime.now().millisecondsSinceEpoch +
                DateTime.now().timeZoneOffset.inMilliseconds) /
            1000)
        .round();
    Map _requestBody = {
      'ts': now,
      'UAdd': unit.getUnitID(),
      'Md': (unit.fanSpeed == 0) ? 1 : unit.mode,
      'FS': unit.fanSpeed,
      'SLT': unit.sleep.inSeconds.toString(),
      'BST': unit.boost.inSeconds.toString(),
      'UVT': unit.uv.inSeconds.toString(),
    };
    try {
      Map responseBody = await getData('setUnitData', _requestBody);
      if (responseBody != null) {
        print(responseBody);
        return;
      }
    } catch (error) {
      throw (error);
    }
  }

  Future<Map> getCityCondition() async {
    try {
      Uri url = Uri.http('api.airvisual.com', '/v2/nearest_city',
          {'key': 'd7ab4a93-5462-4978-a41c-76f23f96056f'});
      var response = await http.get(url);
      if (response.statusCode == 200) {
        Map decode = jsonDecode(response.body);

        print(decode);
        return decode;
      }
    } catch (error) {
      throw (error);
    }
    return null;
  }
}
