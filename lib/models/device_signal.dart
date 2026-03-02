class DeviceSignal {
  final Map<String, dynamic> deviceInfo;
  final Map<String, dynamic> appInfo;
  final Map<String, dynamic> location;
  final Map<String, dynamic> network;
  final Map<String, dynamic> battery;
  final Map<String, dynamic> sensors;
  final Map<String, dynamic> display;
  final Map<String, dynamic> system;
  final DateTime collectedAt;

  const DeviceSignal({
    required this.deviceInfo,
    required this.appInfo,
    required this.location,
    required this.network,
    required this.battery,
    required this.sensors,
    required this.display,
    required this.system,
    required this.collectedAt,
  });

  Map<String, dynamic> toJson() => {
    'collectedAt': collectedAt.toIso8601String(),
    'deviceInfo': deviceInfo,
    'appInfo': appInfo,
    'location': location,
    'network': network,
    'battery': battery,
    'sensors': sensors,
    'display': display,
    'system': system,
  };
}
