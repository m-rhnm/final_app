import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:wifi/wifi.dart';
import 'package:ping_discover_network/ping_discover_network.dart';

import 'device_info.dart';

class Communication {
  Communication({String ip, int nuid})
      : _ip = ip,
        _nuid = nuid;

  String _ip;
  int _nuid;

  Future<bool> findHub() async {
    final String ip = await Wifi.ip;
    final String subnet = ip.substring(0, ip.lastIndexOf('.'));
    final int port = 1716;

    final stream = NetworkAnalyzer.discover2(subnet, port);
    stream.listen((NetworkAddress addr) {
      if (addr.exists) {
        print('Found device: ${addr.ip}');
      }
    });
    return true;
  }

  Future<Map> getDataFromLocal(String uri, Map requestBody) async {
    String _bodyString = jsonEncode(requestBody);
    print(_bodyString);
    try {
      Uri url = Uri.http('$_ip', '/$uri');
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
      Map responseBody = await getDataFromLocal('unitsStatus', requestBody);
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
      Map responseBody = await getDataFromLocal('setUnitData', _requestBody);
      if (responseBody != null) {
        print(responseBody);
        return;
      }
    } catch (error) {
      throw (error);
    }
  }
}
