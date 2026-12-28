import 'package:flutter/foundation.dart';
import 'package:qtu_coffee/data/models/do_uong.dart';
import 'package:qtu_coffee/data/models/gio_hang.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';

/// Bọc lớp GioHang để giao diện tự cập nhật, và lưu giỏ xuống máy sau mỗi
/// thay đổi. Mỗi tài khoản có một giỏ riêng.
class GioHangProvider extends ChangeNotifier {
  GioHangProvider(this._luuTru, this._phien) {
    _phien.addListener(_taiLai); // đổi tài khoản thì đọc giỏ của người đó
    _taiLai();
  }

  final LuuTru _luuTru;
  final PhienDangNhap _phien;
  GioHang _gio = GioHang();

  String get _khoa => 'gioHang_${_phien.uid}';
  List<MucGioHang> get cacMuc => _gio.cacMuc;
  int get tongSoLuong => _gio.tongSoLuong;
  int get tongTien => _gio.tongTien;
  bool get rong => _gio.rong;

  /// Có thể ném HetHangException; giao diện bắt lỗi và thông báo.
  void them(DoUong doUong, {KichCo kichCo = KichCo.nho, int soLuong = 1}) {
    _gio.them(doUong, kichCo: kichCo, soLuong: soLuong);
    _luuVaBao();
  }

  void giam(String khoa) {
    _gio.giam(khoa);
    _luuVaBao();
  }

  void datGhiChu(String khoa, String ghiChu) {
    _gio.datGhiChu(khoa, ghiChu);
    _luuVaBao();
  }

  void xoa(String khoa) {
    _gio.xoa(khoa);
    _luuVaBao();
  }

  void lamTrong() {
    _gio.lamTrong();
    _luuVaBao();
  }

  void _luuVaBao() {
    _luuTru.ghiDanhSach(_khoa, _gio.cacMuc.map((m) => m.toJson()).toList());
    notifyListeners();
  }

  void _taiLai() {
    _gio = GioHang(_luuTru.docDanhSach(_khoa, MucGioHang.fromJson));
    notifyListeners();
  }

  @override
  void dispose() {
    _phien.removeListener(_taiLai);
    super.dispose();
  }
}
