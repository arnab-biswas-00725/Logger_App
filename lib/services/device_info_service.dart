import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceInfoService {
  final _plugin = DeviceInfoPlugin();

  Future<Map<String, dynamic>> collectDevice() async {
    try {
      if (Platform.isAndroid) {
        final info = await _plugin.androidInfo;
        return {
          'platform': 'android',
          'manufacturer': info.manufacturer,
          'model': info.model,
          'brand': info.brand,
          'device': info.device,
          'product': info.product,
          'hardware': info.hardware,
          'androidId': info.id,
          'isPhysicalDevice': info.isPhysicalDevice,
          'osVersion': info.version.release,
          'sdkInt': info.version.sdkInt,
          'codename': info.version.codename,
          'board': info.board,
          'bootloader': info.bootloader,
          'display': info.display,
          'fingerprint': info.fingerprint,
          'host': info.host,
          'id': info.id,
          'tags': info.tags,
          'type': info.type,
        };
      } else if (Platform.isIOS) {
        final info = await _plugin.iosInfo;
        return {
          'platform': 'ios',
          'name': info.name,
          'systemName': info.systemName,
          'systemVersion': info.systemVersion,
          'model': info.model,
          'localizedModel': info.localizedModel,
          'identifierForVendor': info.identifierForVendor,
          'isPhysicalDevice': info.isPhysicalDevice,
          'machine': info.utsname.machine,
          'nodename': info.utsname.nodename,
          'release': info.utsname.release,
          'sysname': info.utsname.sysname,
          'version': info.utsname.version,
        };
      }
      return {'platform': 'unknown'};
    } catch (e) {
      debugPrint('[DeviceInfoService] Error: $e');
      return {'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> collectApp() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return {
        'appName': info.appName,
        'packageName': info.packageName,
        'version': info.version,
        'buildNumber': info.buildNumber,
        'buildSignature': info.buildSignature,
      };
    } catch (e) {
      debugPrint('[DeviceInfoService] App info error: $e');
      return {'error': e.toString()};
    }
  }
}
