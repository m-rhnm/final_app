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
        pm10 = 0;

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
  int temp, hum, co2, aq, pm1, pm25, pm10, aqi;
}

class Unit {
  Unit({String title = '', int id = 0})
      : _id = id,
        _title = title,
        fanSpeed = 0,
        filter1 = 0,
        filter2 = 0,
        filter3 = 0;

  void setUnitStatus(
      {int fanSpeed = 0,
      int filter1 = 0,
      int filter2 = 0,
      int filter3 = 0,
      int mode = 0,
      Duration sleep = Duration.zero,
      Duration boost = Duration.zero,
      Duration uv = Duration.zero}) {
    this.filter1 = filter1;
    this.filter2 = filter2;
    this.filter3 = filter3;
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
  int fanSpeed, filter1, filter2, filter3, mode;
  Duration sleep, boost, uv;
}
