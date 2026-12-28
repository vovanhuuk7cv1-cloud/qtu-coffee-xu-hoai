import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Thông tin dự án Firebase, lấy trong Firebase Console > Project settings.
/// Các giá trị này không phải mật khẩu: dữ liệu được bảo vệ bằng Security
/// Rules (tệp firestore.rules).
///
/// Khi projectId còn để trống, ứng dụng tự chạy bằng dữ liệu thử nghiệm.
abstract final class CauHinhFirebase {
  static const _projectId = '';
  static const _soDuAn = ''; // project_number, còn gọi là messagingSenderId
  static const _androidAppId = ''; // mobilesdk_app_id
  static const _androidApiKey = '';
  static const _webAppId = '';
  static const _webApiKey = '';

  static bool get daCauHinh => _projectId.isNotEmpty;

  static FirebaseOptions get hienTai => const FirebaseOptions(
    projectId: _projectId,
    messagingSenderId: _soDuAn,
    appId: kIsWeb ? _webAppId : _androidAppId,
    apiKey: kIsWeb ? _webApiKey : _androidApiKey,
    authDomain: kIsWeb ? '$_projectId.firebaseapp.com' : null,
  );
}
