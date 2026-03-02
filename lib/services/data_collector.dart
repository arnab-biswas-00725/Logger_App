import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';

import '../models/device_signal.dart';
import 'device_info_service.dart';
import 'location_service.dart';
import 'network_service.dart';
import 'battery_service.dart';
import 'sensor_service.dart';

class DataCollector {
  final _deviceInfoService = DeviceInfoService();
  final _locationService = LocationService();
  final _networkService = NetworkService();
  final _batteryService = BatteryService();
  final _sensorService = SensorService();

  Future<DeviceSignal> collect(BuildContext context) async {
    // Start sensor subscriptions immediately — hardware needs warm-up time.
    // GPS call below gives it several seconds before we read.
    _sensorService.warmUp();

    // Capture display info synchronously before async gap
    final display = _getDisplayInfo(context);
    final system = _getSystemInfo();

    final results = await Future.wait([
      _deviceInfoService.collectDevice(),
      _deviceInfoService.collectApp(),
      _locationService.collect(),
      _networkService.collect(),
      _batteryService.collect(),
      _sensorService.collect(),
    ]);

    final signal = DeviceSignal(
      deviceInfo: results[0],
      appInfo: results[1],
      location: results[2],
      network: results[3],
      battery: results[4],
      sensors: results[5],
      display: display,
      system: system,
      collectedAt: DateTime.now().toUtc(),
    );

    debugPrint('=== DEVICE SIGNAL ===');
    debugPrint(const JsonEncoder.withIndent('  ').convert(signal.toJson()));
    debugPrint('=====================');

    return signal;
  }

  Map<String, dynamic> _getDisplayInfo(BuildContext context) {
    try {
      final view = View.of(context);
      final size = view.physicalSize;
      final pixelRatio = view.devicePixelRatio;
      final brightness = view.platformDispatcher.platformBrightness;
      final textScaleFactor = view.platformDispatcher.textScaleFactor;

      return {
        'physicalWidth': size.width,
        'physicalHeight': size.height,
        'logicalWidth': size.width / pixelRatio,
        'logicalHeight': size.height / pixelRatio,
        'devicePixelRatio': pixelRatio,
        'textScaleFactor': textScaleFactor,
        'platformBrightness': brightness.name,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  Map<String, dynamic> _getSystemInfo() {
    return {
      'platform': Platform.operatingSystem,
      'operatingSystemVersion': Platform.operatingSystemVersion,
      'localeName': Platform.localeName,
      'timezone': DateTime.now().timeZoneName,
      'timezoneOffset': DateTime.now().timeZoneOffset.inMinutes,
      'numberOfProcessors': Platform.numberOfProcessors,
      'dartVersion': Platform.version,
    };
  }
}
