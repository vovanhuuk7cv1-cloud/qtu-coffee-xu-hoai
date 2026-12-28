import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Thông tin dự án Firebase, lấy trong Firebase Console > Project settings.
/// Các giá trị này không phải mật khẩu: dữ liệu được bảo vệ bằng Security
/// Rules (tệp firestore.rules).
///
/// Khi App ID của nền tảng đang chạy (Android hoặc Web) còn để trống, ứng dụng
/// tự chạy bằng dữ liệu thử nghiệm.
abstract final class CauHinhFirebase {
  static const _projectId = 'qtu-coffee';
  static const _soDuAn =
      '806288834076'; // project_number, còn gọi là messagingSenderId
  static const _androidAppId =
      '1:806288834076:android:534fa5e9a0796903d329d9'; // mobilesdk_app_id
  static const _androidApiKey = 'AIzaSyCHPFeMWBk8tOG49W4ZIfEHSBaq83WHOUA';
  static const _webAppId = '1:806288834076:web:913d76ec81e22c1cd329d9';
  static const _webApiKey = 'AIzaSyAxHWnA7N5gj_R4i9BF7bem4YJ14OJRxbQ';

  static bool get daCauHinh => hienTai.appId.isNotEmpty;

  static FirebaseOptions get hienTai => const FirebaseOptions(
    projectId: _projectId,
    messagingSenderId: _soDuAn,
    appId: kIsWeb ? _webAppId : _androidAppId,
    apiKey: kIsWeb ? _webApiKey : _androidApiKey,
    authDomain: kIsWeb ? '$_projectId.firebaseapp.com' : null,
  );
}
