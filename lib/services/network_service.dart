import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:flutter/foundation.dart';

class NetworkService {
  Future<Map<String, dynamic>> collect() async {
    final result = <String, dynamic>{};

    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      result['connectivityTypes'] = connectivityResult.map((r) => r.name).toList();
    } catch (e) {
      debugPrint('[NetworkService] Connectivity error: $e');
      result['connectivityError'] = e.toString();
    }

    final networkInfo = NetworkInfo();

    await _tryGet(() async => result['wifiName'] = await networkInfo.getWifiName(), 'wifiName');
    await _tryGet(() async => result['wifiBSSID'] = await networkInfo.getWifiBSSID(), 'wifiBSSID');
    await _tryGet(() async => result['wifiIP'] = await networkInfo.getWifiIP(), 'wifiIP');
    await _tryGet(() async => result['wifiIPv6'] = await networkInfo.getWifiIPv6(), 'wifiIPv6');
    await _tryGet(() async => result['wifiGatewayIP'] = await networkInfo.getWifiGatewayIP(), 'wifiGatewayIP');
    await _tryGet(() async => result['wifiSubmask'] = await networkInfo.getWifiSubmask(), 'wifiSubmask');

    return result;
  }

  Future<void> _tryGet(Future<void> Function() fn, String field) async {
    try {
      await fn();
    } catch (e) {
      debugPrint('[NetworkService] $field error: $e');
    }
  }
}
