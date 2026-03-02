import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/foundation.dart';

class BatteryService {
  final _battery = Battery();

  Future<Map<String, dynamic>> collect() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      final isInBatterySaveMode = await _battery.isInBatterySaveMode;

      return {
        'level': level,
        'state': state.name,
        'isInBatterySaveMode': isInBatterySaveMode,
      };
    } catch (e) {
      debugPrint('[BatteryService] Error: $e');
      return {'error': e.toString()};
    }
  }
}
