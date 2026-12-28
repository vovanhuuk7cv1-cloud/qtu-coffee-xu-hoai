import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/data/repositories/don_hang_repository.dart';
import 'package:qtu_coffee/data/services/quay_gia_lap.dart';

/// Đơn hàng trong collection donHang, cập nhật theo thời gian thực.
///
/// Các thao tác ghi dùng transaction vì transaction chỉ chạy khi có mạng.
/// Lệnh ghi thường khi mất mạng sẽ nằm chờ rồi tự gửi sau, khách dễ tưởng
/// quầy đã nhận đơn.
class FirestoreDonHangRepository implements DonHangRepository, QuayRepository {
  FirestoreDonHangRepository(this._db);
  final FirebaseFirestore _db;

  static const _thoiHan = Duration(seconds: 10);
  CollectionReference<Map<String, dynamic>> get _donHang =>
      _db.collection('donHang');

  @override
  Stream<List<DonHang>> theoDoi(String uid) => _donHang
      .where('uid', isEqualTo: uid) // phải khớp với Security Rules
      .snapshots()
      .map(
        (kq) =>
            _doc(kq)..sort((a, b) => b.thoiGianDat.compareTo(a.thoiGianDat)),
      );

  @override
  Stream<List<DonHang>> theoDoiDonDangXuLy() => _donHang
      .where(
        'trangThai',
        whereIn: [
          for (final t in TrangThaiDon.values)
            if (!t.daKetThuc) t.name,
        ],
      )
      .snapshots()
      .map(
        (kq) =>
            _doc(kq)..sort((a, b) => a.thoiGianDat.compareTo(b.thoiGianDat)),
      );

  List<DonHang> _doc(QuerySnapshot<Map<String, dynamic>> kq) =>
      kq.docs.map((tl) {
        final gio = tl.data()['thoiGianDat'] as Timestamp?;
        return DonHang.fromJson({
          ...tl.data(),
          'ma': tl.id,
          // Đơn vừa gửi chưa có giờ máy chủ thì tạm dùng giờ hiện tại
          'thoiGianDat': (gio?.toDate() ?? DateTime.now()).toIso8601String(),
        });
      }).toList();

  @override
  Future<void> them(DonHang don) => _db.runTransaction((gd) async {
    gd.set(_donHang.doc(don.ma), {
      ...don.toJson(),
      'thoiGianDat': FieldValue.serverTimestamp(),
    });
  }, timeout: _thoiHan);

  @override
  Future<void> huy(String ma) =>
      _doiTrangThai(ma, TrangThaiDon.choXacNhan, TrangThaiDon.daHuy);

  @override
  Future<void> hoanThanh(String ma) =>
      _doiTrangThai(ma, TrangThaiDon.sanSang, TrangThaiDon.hoanTat);

  @override
  Future<void> chuyenTiep(DonHang don) =>
      _doiTrangThai(don.ma, don.trangThai, don.trangThai.tiepTheo!);

  /// Chỉ đổi nếu đơn vẫn đang ở trạng thái [tu]. Nhờ vậy khách hủy và quầy
  /// nhận đơn cùng lúc thì chỉ một bên thành công.
  Future<void> _doiTrangThai(String ma, TrangThaiDon tu, TrangThaiDon den) =>
      _db.runTransaction((gd) async {
        final tl = await gd.get(_donHang.doc(ma));
        if (tl.data()?['trangThai'] != tu.name) {
          throw StateError('Đơn đã đổi trạng thái');
        }
        gd.update(tl.reference, {'trangThai': den.name});
      }, timeout: _thoiHan);

  @override
  Future<void> xoa(String ma) => _db.runTransaction((gd) async {
    gd.delete(_donHang.doc(ma));
  }, timeout: _thoiHan);

  @override
  Future<void> datConHang(String idMon, bool conHang) =>
      _db.runTransaction((gd) async {
        gd.update(_db.collection('doUong').doc(idMon), {'conHang': conHang});
      }, timeout: _thoiHan);

  @override
  Future<void> napThucDonMau() => _db.runTransaction((gd) async {
    for (final mon in QuayGiaLap.thucDonMau) {
      gd.set(_db.collection('doUong').doc(mon.id), mon.toJson());
    }
  }, timeout: _thoiHan);
}
