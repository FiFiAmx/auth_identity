import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// 设备唯一标识提供者。
///
/// 实现与 network_foundation 的 deviceId 策略保持一致：
/// - Android: 优先 ANDROID_ID，兜底硬件信息
/// - iOS: 优先 SecureStorage 缓存，次选 identifierForVendor
/// - 其他平台: UUIDv4
/// - 最终统一做 SHA256，持久化到 SharedPreferences
class DeviceIdProvider {
  DeviceIdProvider._();

  static const String _deviceIdKey = 'nf_device_id';
  static const String _iosSecureKey = 'nf_device_uuid';

  static String? _deviceId;

  static Future<String> getDeviceId() async {
    if (_deviceId != null) return _deviceId!;

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_deviceIdKey);
    if (stored != null && stored.isNotEmpty) {
      _deviceId = stored;
      return stored;
    }

    final deviceInfo = DeviceInfoPlugin();
    String rawIdentifier;

    try {
      if (Platform.isAndroid) {
        rawIdentifier = await _getAndroidIdentifier(deviceInfo);
      } else if (Platform.isIOS) {
        rawIdentifier = await _getIosIdentifier(deviceInfo);
      } else {
        rawIdentifier = const Uuid().v4();
      }
    } catch (_) {
      rawIdentifier = const Uuid().v4();
    }

    final bytes = utf8.encode(rawIdentifier);
    final digest = sha256.convert(bytes);
    final deviceId = digest.toString();

    await prefs.setString(_deviceIdKey, deviceId);
    _deviceId = deviceId;
    return deviceId;
  }

  static Future<String> _getAndroidIdentifier(DeviceInfoPlugin plugin) async {
    final info = await plugin.androidInfo;
    final androidId = info.id;

    if (androidId.isNotEmpty && androidId != 'unknown') {
      return androidId;
    }

    return [
      info.board,
      info.brand,
      info.device,
      info.hardware,
      info.manufacturer,
      info.model,
      info.product,
    ].whereType<String>().where((e) => e.isNotEmpty).join('-');
  }

  static Future<String> _getIosIdentifier(DeviceInfoPlugin plugin) async {
    final storage = FlutterSecureStorage();

    final cached = await storage.read(key: _iosSecureKey);
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    final info = await plugin.iosInfo;
    final vendorId = info.identifierForVendor;

    if (vendorId != null && vendorId.isNotEmpty) {
      await storage.write(key: _iosSecureKey, value: vendorId);
      return vendorId;
    }

    return [
      info.name,
      info.systemName,
      info.systemVersion,
      info.model,
      info.localizedModel,
    ].whereType<String>().where((e) => e.isNotEmpty).join('-');
  }
}
