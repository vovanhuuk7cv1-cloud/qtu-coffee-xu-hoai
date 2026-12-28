import 'package:qtu_coffee/core/utils/dinh_dang.dart';

/// Các hàm kiểm tra dữ liệu nhập trong Form.
/// Quy ước của Flutter: trả về null là hợp lệ, trả về chuỗi là thông báo lỗi.
abstract final class KiemTra {
  static String? tenDangNhap(String? s) {
    final giaTri = (s ?? '').trim();
    if (giaTri.isEmpty) return 'Vui lòng nhập tên đăng nhập';
    final dungMau = RegExp(r'^[a-zA-Z0-9]+([._][a-zA-Z0-9]+)*$');
    return giaTri.length >= 4 && giaTri.length <= 30 && dungMau.hasMatch(giaTri)
        ? null
        : 'Dùng 4 đến 30 chữ không dấu hoặc số, không có khoảng trắng';
  }

  static String? hoTen(String? s) {
    final giaTri = (s ?? '').trim();
    return giaTri.length < 2 ? 'Vui lòng nhập họ tên' : null;
  }

  static String? ngaySinh(String? s) {
    if ((s ?? '').trim().isEmpty) return 'Vui lòng nhập ngày sinh';
    final ngay = docNgay(s!);
    final hopLe =
        ngay != null && ngay.year >= 1900 && ngay.isBefore(DateTime.now());
    return hopLe ? null : 'Ngày sinh không hợp lệ, ví dụ đúng: 05/09/2005';
  }

  static String? diaChi(String? s) =>
      (s ?? '').trim().length < 5 ? 'Vui lòng nhập địa chỉ giao' : null;

  static String? matKhau(String? s) {
    if ((s ?? '').isEmpty) return 'Vui lòng nhập mật khẩu';
    return s!.length < 6 ? 'Mật khẩu cần ít nhất 6 ký tự' : null;
  }

  static String? soDienThoai(String? s) {
    final dung = RegExp(r'^0\d{9}$').hasMatch((s ?? '').trim());
    return dung ? null : 'Số điện thoại gồm 10 chữ số, bắt đầu bằng 0';
  }
}
