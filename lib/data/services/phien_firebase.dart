import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';

/// Đăng nhập thật bằng Firebase Authentication.
///
/// Firebase cần email, còn khách chỉ chọn tên đăng nhập, nên tên đăng nhập
/// được ghép thành email nội bộ (không nhận được thư). Firebase không cho hai
/// tài khoản trùng email, nhờ vậy tên đăng nhập cũng không trùng.
class PhienFirebase extends PhienDangNhap {
  PhienFirebase(this._auth, this._db) : _nguoiDung = _auth.currentUser {
    // Phát sự kiện khi đăng nhập, đăng xuất hoặc đổi tên
    _dangNghe = _auth.userChanges().listen(_capNhat);
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  late final StreamSubscription<User?> _dangNghe;
  User? _nguoiDung;
  bool _laNhanVien = false;
  DateTime? _ngaySinh;
  bool _daDong = false;

  @override
  String? get uid => _nguoiDung?.uid;
  @override
  String get tenDangNhap => (_nguoiDung?.email ?? '').split('@').first;
  @override
  DateTime? get ngaySinh => _ngaySinh;
  @override
  bool get laNhanVien => _laNhanVien;
  @override
  bool get laThuNghiem => false;

  static String _email(String tenDangNhap) =>
      '${chuanHoaTenDangNhap(tenDangNhap)}@khach.example.com';

  @override
  String get hoTen {
    final ten = _nguoiDung?.displayName ?? '';
    return ten.isNotEmpty ? ten : tenDangNhap;
  }

  Future<void> _capNhat(User? nguoiDung) async {
    if (nguoiDung?.uid != uid) {
      _laNhanVien = false;
      _ngaySinh = null;
    }
    _nguoiDung = nguoiDung;
    notifyListeners();
    if (nguoiDung == null) return;

    final DocumentSnapshot<Map<String, dynamic>> nhanVien, hoSo;
    try {
      // Là nhân viên nếu có tài liệu nhanVien/{uid} (tạo tay trong Console)
      nhanVien = await _db.collection('nhanVien').doc(nguoiDung.uid).get();
      hoSo = await _db.collection('nguoiDung').doc(nguoiDung.uid).get();
    } on FirebaseException {
      return; // mất mạng: giữ nguyên thông tin hiện có
    }
    // Trong lúc chờ, người dùng có thể đã đăng xuất hoặc đổi tài khoản
    if (_daDong || uid != nguoiDung.uid) return;
    _laNhanVien = nhanVien.exists;
    _ngaySinh = docNgay(hoSo.data()?['ngaySinh'] as String? ?? '');
    notifyListeners();
  }

  @override
  Future<void> dangNhap(String tenDangNhap, String matKhau) => _batLoi(
    () => _auth.signInWithEmailAndPassword(
      email: _email(tenDangNhap),
      password: matKhau,
    ),
  );

  @override
  Future<void> dangKy(ThongTinDangKy tt) => _batLoi(() async {
    final kq = await _auth.createUserWithEmailAndPassword(
      email: _email(tt.tenDangNhap),
      password: tt.matKhau,
    );
    final nguoiDung = kq.user!;
    try {
      // Security Rules chỉ cho tạo hồ sơ một lần, không cho sửa, để khách
      // không đổi ngày sinh nhận ưu đãi nhiều lần
      await _db.runTransaction((gd) async {
        gd.set(_db.collection('nguoiDung').doc(nguoiDung.uid), {
          'hoTen': tt.hoTen.trim(),
          'ngaySinh': dinhDangNgay(tt.ngaySinh),
        });
      }, timeout: const Duration(seconds: 10));
      await nguoiDung.updateDisplayName(tt.hoTen.trim());
    } catch (_) {
      await nguoiDung.delete(); // không để lại tài khoản thiếu hồ sơ
      rethrow;
    }
    await _capNhat(_auth.currentUser);
  });

  @override
  Future<void> dangXuat() => _auth.signOut();

  /// Đổi mã lỗi của Firebase thành thông báo tiếng Việt.
  Future<void> _batLoi(Future<void> Function() viec) async {
    try {
      await viec();
    } on FirebaseAuthException catch (e) {
      throw switch (e.code) {
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' => LoiXacThuc.saiThongTin,
        'email-already-in-use' => LoiXacThuc.daTonTai,
        'weak-password' => const LoiXacThuc(
          'Mật khẩu quá yếu, bạn chọn mật khẩu khác nhé',
        ),
        'network-request-failed' => const LoiXacThuc(
          'Không có mạng, bạn thử lại nhé',
        ),
        'too-many-requests' => const LoiXacThuc(
          'Thử quá nhiều lần, bạn chờ ít phút nhé',
        ),
        'operation-not-allowed' => const LoiXacThuc(
          'Dự án Firebase chưa bật đăng nhập bằng Email/Password',
        ),
        _ => LoiXacThuc('Có lỗi xảy ra (${e.code}), bạn thử lại nhé'),
      };
    } catch (_) {
      throw const LoiXacThuc('Không lưu được hồ sơ, bạn thử lại nhé');
    }
  }

  @override
  void dispose() {
    _daDong = true;
    _dangNghe.cancel();
    super.dispose();
  }
}
