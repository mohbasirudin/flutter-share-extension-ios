import 'package:flutter/services.dart';

class AppGroup {
  static const _channel = MethodChannel("app_group");

  static Future<void> set(String key, String value) {
    return _channel.invokeMethod("set", {"key": key, "value": value});
  }

  static Future<String?> get(String key) {
    return _channel.invokeMethod("get", {"key": key});
  }

  static Future<List<String>?> getList(String key) async {
    final result = await _channel.invokeMethod<List<dynamic>>("getList", {
      "key": key,
    });

    return result?.map((e) => e.toString()).toList();
  }
}
