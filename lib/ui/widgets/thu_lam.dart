import 'package:material_ui/material_ui.dart';

/// Chạy một việc cần mạng; nếu lỗi thì báo bằng SnackBar. Trả về true nếu
/// thành công.
Future<bool> thuLam(
  BuildContext context,
  Future<void> Function() viec, {
  String loi = 'Không thực hiện được, bạn kiểm tra mạng rồi thử lại nhé',
}) async {
  final thongBao = ScaffoldMessenger.of(context); // lấy trước khi await
  try {
    await viec();
    return true;
  } catch (_) {
    thongBao
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(loi)));
    return false;
  }
}
