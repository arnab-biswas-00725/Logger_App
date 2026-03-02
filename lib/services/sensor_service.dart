import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter/foundation.dart';

class SensorService {
  Future<AccelerometerEvent?>? _accelFuture;
  Future<GyroscopeEvent?>? _gyroFuture;
  Future<MagnetometerEvent?>? _magnetoFuture;

  /// Call this as early as possible to start listening before other slow
  /// services (GPS, Fingerprint API) run. Sensors need time to warm up.
  void warmUp() {
    _accelFuture = accelerometerEventStream(
      samplingPeriod: SensorInterval.fastestInterval,
    ).first.timeout(const Duration(seconds: 10)).then<AccelerometerEvent?>(
          (e) => e,
          onError: (_) => null,
        );

    _gyroFuture = gyroscopeEventStream(
      samplingPeriod: SensorInterval.fastestInterval,
    ).first.timeout(const Duration(seconds: 10)).then<GyroscopeEvent?>(
          (e) => e,
          onError: (_) => null,
        );

    _magnetoFuture = magnetometerEventStream(
      samplingPeriod: SensorInterval.fastestInterval,
    ).first.timeout(const Duration(seconds: 10)).then<MagnetometerEvent?>(
          (e) => e,
          onError: (_) => null,
        );
  }

  Future<Map<String, dynamic>> collect() async {
    if (_accelFuture == null) warmUp();

    final results = await Future.wait([
      _accelFuture!,
      _gyroFuture!,
      _magnetoFuture!,
    ]);

    final accel = results[0] as AccelerometerEvent?;
    final gyro = results[1] as GyroscopeEvent?;
    final magneto = results[2] as MagnetometerEvent?;

    debugPrint('[SensorService] accel=${accel?.x}, gyro=${gyro?.x}, magneto=${magneto?.x}');

    return {
      'accelerometer': accel != null
          ? {'x': accel.x, 'y': accel.y, 'z': accel.z}
          : {'error': 'unavailable'},
      'gyroscope': gyro != null
          ? {'x': gyro.x, 'y': gyro.y, 'z': gyro.z}
          : {'error': 'unavailable'},
      'magnetometer': magneto != null
          ? {'x': magneto.x, 'y': magneto.y, 'z': magneto.z}
          : {'error': 'unavailable'},
    };
  }
}
