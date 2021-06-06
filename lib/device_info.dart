class DeviceInfo {
  int uadd;
  String name;
  DeviceType type;
  DeviceInfo({this.uadd, this.name, this.type});
}

enum DeviceType {
  sensor,
  unit,
}

class Sensor {
  Sensor({
    String title = '',
    int id,
  })  : _id = id,
        _title = title,
        aqi = 0,
        temp = 0,
        hum = 0,
        co2 = 0,
        aq = 0,
        pm1 = 0,
        pm25 = 0,
        pm10 = 0,
        pmxLife = 0,
        vocLife = 0,
        co2Life = 0;

  void setSensorValues({
    temp = 0,
    hum = 0,
    co2 = 0,
    aq = 0,
    pm1 = 0,
    pm25 = 0,
    pm10 = 0,
    aqi = 0,
    mainPollutant = '',
    co2Life = 0,
    pmxLife = 0,
    vocLife = 0,
  }) {
    this.temp = temp;
    this.hum = hum;
    this.co2 = co2;
    this.aq = aq;
    this.pm1 = pm1;
    this.pm25 = pm25;
    this.pm10 = pm10;
    this.aqi = aqi;
    this.mainPollutant = mainPollutant;
    this.co2Life = co2Life;
    this.pmxLife = pmxLife;
    this.vocLife = vocLife;
  }

  int getSensorID() {
    return this._id;
  }

  String getSensorTitle() {
    return this._title;
  }

  String _title;
  int _id;
  String mainPollutant;
  int temp, hum, co2, aq, pm1, pm25, pm10, aqi, co2Life, pmxLife, vocLife;

  Map toMap() {
    Map map = {
      'title': _title,
      'id': _id,
      'temp': temp,
      'hum': hum,
      'co2': co2,
      'aq': aq,
      'pm1': pm1,
      'pm25': pm25,
      'pm10': pm10,
      'aqi': aqi,
      'co2Life': co2Life,
      'pmxLife': pmxLife,
      'vocLife': vocLife,
    };
    return map;
  }

  Sensor fromMap(Map state) {
    Sensor sen = Sensor(id: state['id'], title: state['title']);
    sen.setSensorValues(
      aq: state['aq'],
      aqi: state['aqi'],
      co2: state['co2'],
      hum: state['hum'],
      pm10: state['pm10'],
      pm1: state['pm1'],
      pm25: state['pm25'],
      temp: state['temp'],
      co2Life: state['co2Life'],
      pmxLife: state['pmxLife'],
      vocLife: state['vocLife'],
    );
    return sen;
  }
}

class Unit {
  Unit({String title = '', int id = 0})
      : _id = id,
        _title = title,
        fanSpeed = 0,
        filter1 = 0,
        filter2 = 0,
        filter3 = 0,
        uvLife = 0,
        mode = 0,
        sleep = Duration.zero,
        boost = Duration.zero,
        uv = Duration.zero;

  void setUnitStatus(
      {int fanSpeed = 0,
      int filter1 = 0,
      int filter2 = 0,
      int filter3 = 0,
      int uvLife = 0,
      int mode = 0,
      Duration sleep = Duration.zero,
      Duration boost = Duration.zero,
      Duration uv = Duration.zero}) {
    this.filter1 = filter1;
    this.filter2 = filter2;
    this.filter3 = filter3;
    this.uvLife = uvLife;
    this.fanSpeed = fanSpeed;
    this.mode = mode;
    this.sleep = sleep;
    this.boost = boost;
    this.uv = uv;
  }

  int getUnitID() {
    return this._id;
  }

  String getUnitTitle() {
    return this._title;
  }

  String _title;
  int _id;
  int fanSpeed, filter1, filter2, filter3, mode, uvLife;
  Duration sleep, boost, uv;

  Map toMap() {
    Map res = {
      'title': _title,
      'id': _id,
      'fanSpeed': fanSpeed,
      'filter1': filter1,
      'filter2': filter2,
      'filter3': filter3,
      'mode': mode,
      'uvLife': uvLife,
      'sleep': sleep.inSeconds,
      'boost': boost.inSeconds,
      'uv': uv.inSeconds,
    };
    return res;
  }

  Unit fromMap(Map state) {
    Unit unit = Unit(id: state['id'], title: state['title']);
    unit.setUnitStatus(
      fanSpeed: state['fanSpeed'],
      filter1: state['filter1'],
      filter2: state['filter2'],
      filter3: state['filter3'],
      mode: state['mode'],
      uvLife: state['uvLife'],
      sleep: Duration(seconds: state['sleep']),
      boost: Duration(seconds: state['boost']),
      uv: Duration(seconds: state['uv']),
    );
    return unit;
  }
}
