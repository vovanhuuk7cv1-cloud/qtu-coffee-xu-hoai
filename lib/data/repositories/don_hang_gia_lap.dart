import 'dart:async';

import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/data/repositories/don_hang_repository.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';
import 'package:qtu_coffee/data/services/quay_gia_lap.dart';

/// Bản thử nghiệm: đơn lưu trên máy, quầy giả lập tự đổi trạng thái.
class GiaLapDonHangRepository implements DonHangRepository {
  GiaLapDonHangRepository(
    this._luuTru,
    this._quay, {
    this.buoc = const Duration(seconds: 8),
  });

  final LuuTru _luuTru;
  final QuayGiaLap _quay;

  /// Thời gian giữa hai trạng thái của đơn.
  final Duration buoc;

  String _uid = '';
  List<DonHang> _ds = [];
  StreamController<List<DonHang>>? _kenh;
  // Các đơn quầy đang pha, theo mã đơn, để dừng khi đơn bị hủy
  final Map<String, StreamSubscription<TrangThaiDon>> _dangPha = {};

  String get _khoa => 'donHang_$_uid';

  @override
  Stream<List<DonHang>> theoDoi(String uid) {
    _dungTatCa();
    _uid = uid;
    _ds = _luuTru.docDanhSach(_khoa, DonHang.fromJson);
    final kenh = _kenh = StreamController(
      onCancel: () {
        // Chỉ dừng khi chưa có ai nghe kênh mới
        if (_kenh == null || !_kenh!.hasListener) _dungTatCa();
      },
    );
    kenh.add(List.of(_ds));
    // Đơn chưa xong từ lần mở trước thì pha tiếp
    _ds.where((d) => !d.trangThai.daKetThuc).forEach(_phaMon);
    return kenh.stream;
  }

  @override
  Future<void> them(DonHang don) async {
    _ds.insert(0, don);
    await _luuVaBao();
    _phaMon(don);
  }

  @override
  Future<void> huy(String ma) async {
    _dangPha.remove(ma)?.cancel();
    await _doiTrangThai(ma, TrangThaiDon.daHuy);
  }

  @override
  Future<void> hoanThanh(String ma) => _doiTrangThai(ma, TrangThaiDon.hoanTat);

  @override
  Future<void> xoa(String ma) async {
    _ds.removeWhere((d) => d.ma == ma);
    await _luuVaBao();
  }

  void _phaMon(DonHang don) {
    _dangPha[don.ma] = _quay
        .theoDoiDon(don.trangThai, buoc)
        .listen(
          (moi) => _doiTrangThai(don.ma, moi),
          onDone: () => _dangPha.remove(don.ma),
        );
  }

  Future<void> _doiTrangThai(String ma, TrangThaiDon moi) async {
    final viTri = _ds.indexWhere((d) => d.ma == ma);
    if (viTri == -1) return;
    _ds[viTri] = _ds[viTri].doiTrangThai(moi);
    await _luuVaBao();
  }

  Future<void> _luuVaBao() async {
    _kenh?.add(List.of(_ds));
    await _luuTru.ghiDanhSach(_khoa, _ds.map((d) => d.toJson()).toList());
  }

  void _dungTatCa() {
    for (final dk in _dangPha.values) {
      dk.cancel();
    }
    _dangPha.clear();
  }
}
