import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/data/models/do_uong.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/data/models/gio_hang.dart';
import 'package:qtu_coffee/data/repositories/do_uong_repository.dart';
import 'package:qtu_coffee/data/repositories/don_hang_firestore.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/data/services/phien_firebase.dart';
import 'package:qtu_coffee/dich_vu.dart';
import 'package:qtu_coffee/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

DonHang taoDon(String ma, String uid) => DonHang(
  ma: ma,
  uid: uid,
  cacMuc: const [
    MucGioHang(
      doUong: DoUong(
        id: 'cf01',
        ten: 'Cà phê sữa đá',
        gia: 17000,
        danhMuc: DanhMuc.caPhe,
      ),
    ),
  ],
  tongTien: 17000,
  thoiGianDat: DateTime(2026),
  nguoiNhan: 'Lan',
  soDienThoai: '0901234567',
);

void main() {
  late FakeFirebaseFirestore db;
  setUp(() => db = FakeFirebaseFirestore()); // Firestore giả trong bộ nhớ

  test(
    'đơn ghi vào Firestore có giờ máy chủ và chỉ hiện cho chủ đơn',
    () async {
      final kho = FirestoreDonHangRepository(db);
      await kho.them(taoDon('A', 'u1'));
      await kho.them(taoDon('B', 'u2'));
      final ds = await kho.theoDoi('u1').first;
      expect(ds.map((d) => d.ma), ['A']);
      expect(ds.first.tongTien, 17000);
      final tl = await db.collection('donHang').doc('A').get();
      expect(tl.data()!['thoiGianDat'], isA<Timestamp>());
    },
  );

  test('khách không hủy được đơn quầy đã nhận', () async {
    final kho = FirestoreDonHangRepository(db);
    final don = taoDon('A', 'u1');
    await kho.them(don);
    await kho.chuyenTiep(don);
    await expectLater(kho.huy('A'), throwsA(anything));
    final ds = await kho.theoDoi('u1').first;
    expect(ds.first.trangThai, TrangThaiDon.dangPha);
  });

  test('nạp thực đơn mẫu và báo hết món', () async {
    final kho = FirestoreDonHangRepository(db);
    await kho.napThucDonMau();
    await kho.datConHang('cf01', false);
    final ds = await FirestoreDoUongRepository(db).layThucDon();
    expect(ds.length, 8);
    expect(ds.firstWhere((m) => m.id == 'cf01').conHang, isFalse);
  });

  test('đăng ký lưu ngày sinh vào hồ sơ', () async {
    final phien = PhienFirebase(MockFirebaseAuth(), db);
    await phien.dangKy(
      ThongTinDangKy(
        tenDangNhap: 'An.Le',
        hoTen: 'Lê An',
        ngaySinh: DateTime(2005, 9, 5),
        matKhau: '123456',
      ),
    );
    expect(phien.tenDangNhap, 'an.le');
    expect(phien.ngaySinh, DateTime(2005, 9, 5));
    final hoSo = await db.collection('nguoiDung').doc(phien.uid).get();
    expect(hoSo.data(), {'hoTen': 'Lê An', 'ngaySinh': '05/09/2005'});
    phien.dispose();
  });

  testWidgets('nhân viên nhận đơn ở màn hình quầy', (tester) async {
    tester.view.physicalSize = const Size(400, 880);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({});
    await db.collection('nhanVien').doc('nv1').set({'ten': 'Quầy'});
    final kho = FirestoreDonHangRepository(db);
    await kho.napThucDonMau();
    await kho.them(taoDon('A', 'khach'));

    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(
        uid: 'nv1',
        email: 'nv@qtu.edu.vn',
        displayName: 'Nam',
      ),
    );
    await tester.pumpWidget(
      QtuCoffeeApp(
        dichVu: DichVu.firebase(await LuuTru.mo(), auth: auth, db: db),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chào, Nam'), findsOneWidget);

    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quầy pha chế'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển sang: Đang pha'));
    await tester.pumpAndSettle();
    expect(find.text('Chuyển sang: Sẵn sàng'), findsOneWidget);
  });
}
