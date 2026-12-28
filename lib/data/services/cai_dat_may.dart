import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Mở trang cài đặt của ứng dụng trong Cài đặt Android, để khách tự bật quyền.
/// Phần Android nằm trong MainActivity.kt.
class CaiDatMay {
  static const _kenh = MethodChannel('qtu_coffee/cai_dat');

  static bool get hoTro =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> mo() => _kenh.invokeMethod<void>('mo');
}
