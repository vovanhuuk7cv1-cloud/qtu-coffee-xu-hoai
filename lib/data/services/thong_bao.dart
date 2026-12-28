import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';

/// Thông báo trên điện thoại khi đơn sẵn sàng (tính năng thiết bị).
/// Đây là thông báo cục bộ do ứng dụng tự tạo, nên chỉ hiện khi ứng dụng còn
/// đang chạy (kể cả chạy nền). Bản web bỏ qua phần này.
class ThongBao {
  final _plugin = FlutterLocalNotificationsPlugin();

  static bool get _hoTro =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> khoiTao() async {
    if (!_hoTro) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_thong_bao'),
      ),
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Máy đã cho phép thông báo chưa. Bản web không có thông báo nên coi như
  /// đã xong, không cần hỏi.
  Future<bool> daBat() async =>
      !_hoTro || (await _android?.areNotificationsEnabled() ?? true);

  /// Từ Android 13, ứng dụng phải hỏi người dùng trước khi gửi thông báo.
  /// Trả về true nếu được phép; lỗi khi hỏi thì coi như chưa được phép.
  Future<bool> xinQuyen() async {
    if (!_hoTro) return true;
    try {
      return await _android?.requestNotificationsPermission() ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> baoDonSanSang(DonHang don) async {
    if (!_hoTro) return;
    await _plugin.show(
      id: don.ma.hashCode & 0x7fffffff, // mỗi đơn một thông báo riêng
      title: 'Đồ uống đã sẵn sàng',
      body: switch (don.loai) {
        LoaiDon.giaoTanNoi =>
          'Đơn #${don.ma} đã xong và sắp được giao đến bạn.',
        LoaiDon.nhanTaiQuay => 'Đơn #${don.ma} đã xong, mời bạn đến quầy nhận.',
        LoaiDon.taiBan => 'Đơn #${don.ma} sắp được mang ra bàn ${don.soBan}.',
      },
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'don_hang',
          'Đơn hàng',
          channelDescription: 'Báo khi đơn hàng sẵn sàng',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
