import 'package:flutter/foundation.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';

/// Các món yêu thích (chỉ lưu id), riêng cho từng tài khoản.
class YeuThichProvider extends ChangeNotifier {
  YeuThichProvider(this._luuTru, this._phien) {
    _phien.addListener(_taiLai);
    _taiLai();
  }

  final LuuTru _luuTru;
  final PhienDangNhap _phien;
  Set<String> _cacId = {};

  String get _khoa => 'yeuThich_${_phien.uid}';
  bool daThich(String id) => _cacId.contains(id);

  void doiTrangThai(String id) {
    if (!_cacId.remove(id)) _cacId.add(id); // có thì bỏ, chưa có thì thêm
    _luuTru.ghiCacChuoi(_khoa, _cacId.toList());
    notifyListeners();
  }

  void _taiLai() {
    _cacId = _luuTru.docCacChuoi(_khoa).toSet();
    notifyListeners();
  }

  @override
  void dispose() {
    _phien.removeListener(_taiLai);
    super.dispose();
  }
}
