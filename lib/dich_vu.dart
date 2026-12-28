import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qtu_coffee/data/repositories/do_uong_repository.dart';
import 'package:qtu_coffee/data/repositories/don_hang_firestore.dart';
import 'package:qtu_coffee/data/repositories/don_hang_gia_lap.dart';
import 'package:qtu_coffee/data/repositories/don_hang_repository.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/data/services/phien_firebase.dart';
import 'package:qtu_coffee/data/services/quay_gia_lap.dart';
import 'package:qtu_coffee/data/services/thong_bao.dart';

/// Gom các đối tượng tầng dữ liệu. Đây là nơi duy nhất chọn giữa bản thử
/// nghiệm và Firebase; giao diện dùng chung cho cả hai.
class DichVu {
  DichVu({
    required this.luuTru,
    required this.phien,
    required this.doUong,
    required this.donHang,
    this.quay,
    ThongBao? thongBao,
  }) : thongBao = thongBao ?? ThongBao();

  final LuuTru luuTru;
  final PhienDangNhap phien;
  final DoUongRepository doUong;
  final DonHangRepository donHang;
  final QuayRepository? quay; // null ở bản thử nghiệm
  final ThongBao thongBao;

  factory DichVu.thuNghiem(LuuTru luuTru, {ThongBao? thongBao}) {
    final quay = QuayGiaLap();
    return DichVu(
      luuTru: luuTru,
      phien: PhienThuNghiem(luuTru),
      doUong: GiaLapDoUongRepository(quay),
      donHang: GiaLapDonHangRepository(luuTru, quay),
      thongBao: thongBao,
    );
  }

  factory DichVu.firebase(
    LuuTru luuTru, {
    required FirebaseAuth auth,
    required FirebaseFirestore db,
  }) {
    final donHang = FirestoreDonHangRepository(db);
    return DichVu(
      luuTru: luuTru,
      phien: PhienFirebase(auth, db),
      doUong: FirestoreDoUongRepository(db),
      donHang: donHang,
      quay: donHang,
    );
  }
}
