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
