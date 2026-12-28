import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';

/// Lỗi đăng nhập / đăng ký có thông báo tiếng Việt để hiện cho người dùng.
class LoiXacThuc implements Exception {
  const LoiXacThuc(this.thongBao);
  final String thongBao;

  static const saiThongTin = LoiXacThuc(
    'Tên đăng nhập hoặc mật khẩu không đúng',
  );
  static const daTonTai = LoiXacThuc(
    'Tên đăng nhập này đã có người dùng, bạn chọn tên khác nhé',
  );

  @override
  String toString() => thongBao;
}

/// Thông tin khách khai khi đăng ký.
class ThongTinDangKy {
  const ThongTinDangKy({
    required this.tenDangNhap,
    required this.hoTen,
    required this.ngaySinh,
    required this.matKhau,
  });

  final String tenDangNhap;
  final String hoTen;
  final DateTime ngaySinh;
  final String matKhau;
}

/// "An.Le" và "an.le" được coi là cùng một tên đăng nhập.
String chuanHoaTenDangNhap(String s) => s.trim().toLowerCase();

/// Phiên đăng nhập hiện tại. Màn hình và router chỉ biết đến lớp trừu tượng
/// này; có hai cài đặt: PhienThuNghiem và PhienFirebase.
abstract class PhienDangNhap extends ChangeNotifier {
  /// Mã người dùng, null nếu chưa đăng nhập.
  String? get uid;
  String get tenDangNhap;
  String get hoTen;
  DateTime? get ngaySinh;

  /// Nhân viên quầy được xem mọi đơn và đổi trạng thái.
  bool get laNhanVien;
  bool get laThuNghiem;
  bool get daDangNhap => uid != null;

  /// Hai hàm dưới ném LoiXacThuc khi không thành công.
  Future<void> dangNhap(String tenDangNhap, String matKhau);
  Future<void> dangKy(ThongTinDangKy tt);
  Future<void> dangXuat();
}

/// Bản thử nghiệm, dùng khi chưa cấu hình Firebase: tài khoản chỉ lưu trên
/// máy này. Không lưu mật khẩu, chỉ lưu giá trị băm kèm chuỗi ngẫu nhiên.
class PhienThuNghiem extends PhienDangNhap {
  PhienThuNghiem(this._luuTru) {
    final ma = _luuTru.docChuoi(_khoaPhien);
    if (ma != null && _docTaiKhoan(ma) != null) _ma = ma;
  }

  static const _khoaPhien = 'phien_ma';
  final LuuTru _luuTru;
  String? _ma;

  @override
  String? get uid => _ma;
  @override
  String get tenDangNhap => _ma ?? '';
  @override
  String get hoTen => _taiKhoan?['hoTen'] as String? ?? '';
  @override
  DateTime? get ngaySinh => docNgay(_taiKhoan?['ngaySinh'] as String? ?? '');
  Map<String, dynamic>? get _taiKhoan =>
      _ma == null ? null : _docTaiKhoan(_ma!);
  @override
  bool get laNhanVien => false;
  @override
  bool get laThuNghiem => true;

  Map<String, dynamic>? _docTaiKhoan(String ma) {
    final chuoi = _luuTru.docChuoi('taiKhoan_$ma');
    return chuoi == null ? null : jsonDecode(chuoi) as Map<String, dynamic>;
  }

  static String _bam(String muoi, String matKhau) =>
      sha256.convert(utf8.encode('$muoi:$matKhau')).toString();

  @override
  Future<void> dangNhap(String tenDangNhap, String matKhau) async {
    final ma = chuanHoaTenDangNhap(tenDangNhap);
    final tk = _docTaiKhoan(ma);
    if (tk == null || tk['bam'] != _bam(tk['muoi'] as String, matKhau)) {
      throw LoiXacThuc.saiThongTin;
    }
    await _moPhien(ma);
  }

  @override
  Future<void> dangKy(ThongTinDangKy tt) async {
    final ma = chuanHoaTenDangNhap(tt.tenDangNhap);
    if (_docTaiKhoan(ma) != null) throw LoiXacThuc.daTonTai;
    final rd = Random.secure();
    final muoi = base64Encode(List.generate(16, (_) => rd.nextInt(256)));
    await _luuTru.ghiChuoi(
      'taiKhoan_$ma',
      jsonEncode({
        'hoTen': tt.hoTen.trim(),
        'ngaySinh': dinhDangNgay(tt.ngaySinh),
        'muoi': muoi,
        'bam': _bam(muoi, tt.matKhau),
      }),
    );
    await _moPhien(ma);
  }

  Future<void> _moPhien(String ma) async {
    _ma = ma;
    await _luuTru.ghiChuoi(_khoaPhien, ma);
    notifyListeners();
  }

  @override
  Future<void> dangXuat() async {
    _ma = null;
    await _luuTru.xoa(_khoaPhien);
    notifyListeners();
  }
}
