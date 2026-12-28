import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:qtu_coffee/core/utils/sinh_nhat.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/data/models/gio_hang.dart';
import 'package:qtu_coffee/data/repositories/don_hang_repository.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';

/// Danh sách đơn hàng của tài khoản đang đăng nhập, đơn mới nhất ở đầu.
/// Có đủ thêm, xem, sửa (hủy đơn) và xóa.
class DonHangProvider extends ChangeNotifier {
  DonHangProvider(this._repo, this._phien, {this.khiSanSang}) {
    _phien.addListener(_doiTaiKhoan);
    _doiTaiKhoan();
  }

  final DonHangRepository _repo;
  final PhienDangNhap _phien;

  /// Được gọi khi một đơn vừa chuyển sang Sẵn sàng (để gửi thông báo).
  final void Function(DonHang don)? khiSanSang;

  String? _uid;
  List<DonHang> _ds = [];
  bool _loi = false;
  StreamSubscription<List<DonHang>>? _dangNghe;

  List<DonHang> get danhSach => List.unmodifiable(_ds);
  bool get loi => _loi;

  DonHang? layTheoMa(String ma) {
    for (final d in _ds) {
      if (d.ma == ma) return d;
    }
    return null;
  }

  /// Gửi đơn; ném ngoại lệ nếu không gửi được (ví dụ mất mạng).
  Future<DonHang> datMon({
    required List<MucGioHang> cacMuc,
    required LoaiDon loai,
    required HinhThucThanhToan thanhToan,
    required String nguoiNhan,
    String soDienThoai = '',
    String diaChi = '',
    String soBan = '',
  }) async {
    if (cacMuc.isEmpty) throw StateError('Giỏ hàng đang trống');
    final bayGio = DateTime.now();
    final maSo = bayGio.millisecondsSinceEpoch.toRadixString(36).toUpperCase();
    final tamTinh = cacMuc.fold(0, (tong, m) => tong + m.thanhTien);
    final giamGia = tinhGiamGia(
      tamTinh,
      sinhNhat: laSinhNhat(_phien.ngaySinh, bayGio),
    );
    final don = DonHang(
      ma: 'QTU-$maSo',
      uid: _phien.uid!,
      cacMuc: List.of(cacMuc),
      giamGia: giamGia,
      tongTien: tamTinh - giamGia,
      thoiGianDat: bayGio,
      nguoiNhan: nguoiNhan,
      soDienThoai: soDienThoai,
      loai: loai,
      thanhToan: thanhToan,
      diaChi: diaChi,
      soBan: soBan,
    );
    await _repo.them(don);
    if (layTheoMa(don.ma) == null) {
      _ds = [don, ..._ds]; // hiện ngay, không chờ Stream báo về
      notifyListeners();
    }
    return don;
  }

  Future<void> huyDon(String ma) async {
    if (layTheoMa(ma)?.coTheHuy ?? false) await _repo.huy(ma);
  }

  /// Khách bấm "Đã thanh toán xong"; chỉ có tác dụng khi đơn đã sẵn sàng.
  Future<void> xacNhanThanhToan(String ma) async {
    if (layTheoMa(ma)?.trangThai == TrangThaiDon.sanSang) {
      await _repo.hoanThanh(ma);
    }
  }

  /// Xóa đơn khỏi lịch sử; chỉ xóa đơn đã kết thúc.
  Future<void> xoaDon(String ma) async {
    if (layTheoMa(ma)?.trangThai.daKetThuc ?? false) await _repo.xoa(ma);
  }

  void _doiTaiKhoan() {
    if (_phien.uid == _uid) return; // chỉ đổi tên, không cần nghe lại
    _uid = _phien.uid;
    _dangNghe?.cancel();
    _dangNghe = null;
    _ds = [];
    _loi = false;
    if (_uid != null) {
      _dangNghe = _repo.theoDoi(_uid!).listen(_nhanDanhSach, onError: _nhanLoi);
    }
    notifyListeners();
  }

  void _nhanDanhSach(List<DonHang> moi) {
    // So với danh sách cũ để tìm đơn vừa chuyển sang Sẵn sàng
    for (final don in moi) {
      final cu = layTheoMa(don.ma)?.trangThai;
      if (cu != null &&
          cu != TrangThaiDon.sanSang &&
          don.trangThai == TrangThaiDon.sanSang) {
        khiSanSang?.call(don);
      }
    }
    _ds = moi;
    _loi = false;
    notifyListeners();
  }

  void _nhanLoi(Object _) {
    _loi = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _phien.removeListener(_doiTaiKhoan);
    _dangNghe?.cancel();
    super.dispose();
  }
}
