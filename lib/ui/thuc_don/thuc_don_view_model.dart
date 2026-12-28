import 'package:flutter/foundation.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/models/do_uong.dart';
import 'package:qtu_coffee/data/repositories/do_uong_repository.dart';

enum TrangThaiTai { dangTai, thanhCong, loi }

/// Trạng thái và logic của màn hình Thực đơn.
class ThucDonViewModel extends ChangeNotifier {
  ThucDonViewModel(this._repo) {
    taiThucDon();
  }

  final DoUongRepository _repo;
  List<DoUong> _tatCa = [];
  TrangThaiTai _trangThai = TrangThaiTai.dangTai;
  DanhMuc? _danhMucChon; // null = tất cả
  String _tuKhoa = '';
  bool _daHuy = false;

  TrangThaiTai get trangThai => _trangThai;
  DanhMuc? get danhMucChon => _danhMucChon;
  List<DoUong> get tatCa => List.unmodifiable(_tatCa);

  /// Danh sách sau khi lọc theo danh mục và từ khóa.
  List<DoUong> get danhSach {
    final tu = boDau(_tuKhoa.trim());
    return _tatCa.where((m) {
      final dungDanhMuc = _danhMucChon == null || m.danhMuc == _danhMucChon;
      return dungDanhMuc && boDau(m.ten).contains(tu);
    }).toList();
  }

  DoUong? layTheoId(String id) {
    for (final m in _tatCa) {
      if (m.id == id) return m;
    }
    return null;
  }

  Future<void> taiThucDon() async {
    _trangThai = TrangThaiTai.dangTai;
    _baoThayDoi();
    try {
      _tatCa = await _repo.layThucDon();
      _trangThai = TrangThaiTai.thanhCong;
    } catch (_) {
      _trangThai = TrangThaiTai.loi;
    }
    _baoThayDoi();
  }

  void chonDanhMuc(DanhMuc? danhMuc) {
    _danhMucChon = danhMuc;
    _baoThayDoi();
  }

  void timKiem(String tuKhoa) {
    _tuKhoa = tuKhoa;
    _baoThayDoi();
  }

  // Dữ liệu có thể tải xong SAU khi ViewModel đã bị hủy, nên phải kiểm tra.
  void _baoThayDoi() {
    if (!_daHuy) notifyListeners();
  }

  @override
  void dispose() {
    _daHuy = true;
    super.dispose();
  }
}
