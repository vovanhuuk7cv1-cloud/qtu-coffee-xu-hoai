import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/data/services/thong_bao.dart';
import 'package:qtu_coffee/dich_vu.dart';
import 'package:qtu_coffee/main.dart';
import 'package:qtu_coffee/ui/don_hang/the_qr.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thay thông báo thật bằng bản ghi lại các đơn đã báo.
class ThongBaoGia extends ThongBao {
  final daBao = <String>[];

  bool choPhep = false;
  int soLanHoi = 0;

  @override
  Future<bool> daBat() async => choPhep;
  @override
  Future<bool> xinQuyen() async {
    soLanHoi++;
    return choPhep;
  }

  @override
  Future<void> baoDonSanSang(DonHang don) async => daBao.add(don.ma);
}

Future<ThongBaoGia> moUngDung(
  WidgetTester tester,
  Map<String, Object> duLieu,
) async {
  // Kích thước gần giống màn hình điện thoại
  tester.view.physicalSize = const Size(400, 880);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Tắt hình động, nếu không pumpAndSettle sẽ chờ mãi
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final thongBao = ThongBaoGia();
  SharedPreferences.setMockInitialValues(duLieu);
  await tester.pumpWidget(
    QtuCoffeeApp(
      dichVu: DichVu.thuNghiem(await LuuTru.mo(), thongBao: thongBao),
    ),
  );
  await tester.pump(const Duration(seconds: 1)); // chờ thực đơn giả lập
  await tester.pumpAndSettle();
  return thongBao;
}

void main() {
  const daDangNhap = {
    'phien_ma': 'lan.le',
    'taiKhoan_lan.le':
        '{"hoTen":"Lê Lan","ngaySinh":"31/01/2005","muoi":"","bam":""}',
  };

  testWidgets('đăng nhập để trống thì hiện hai lỗi', (tester) async {
    await moUngDung(tester, {});
    await tester.tap(find.text('Đăng nhập'));
    await tester.pump();
    expect(find.text('Vui lòng nhập tên đăng nhập'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
  });

  testWidgets('tìm kiếm không dấu và lọc theo danh mục', (tester) async {
    await moUngDung(tester, daDangNhap);
    expect(find.text('Chào, Lê Lan'), findsOneWidget);
    expect(find.text('8 món'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'bac xiu');
    await tester.pumpAndSettle();
    expect(find.text('Bạc xỉu'), findsOneWidget);
    expect(find.text('1 món'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Trà'));
    await tester.pumpAndSettle();
    expect(find.text('Không có món phù hợp'), findsOneWidget);
  });

  testWidgets('đăng ký xong vào thẳng thực đơn', (tester) async {
    await moUngDung(tester, {});
    await tester.tap(find.textContaining('Chưa có tài khoản'));
    await tester.pumpAndSettle();
    final o = find.byType(TextFormField);
    await tester.enterText(o.at(0), 'an.le');
    await tester.enterText(o.at(1), 'Lê An');
    await tester.enterText(o.at(2), '05092005');
    expect(find.text('05/09/2005'), findsOneWidget); // dấu / tự thêm
    await tester.enterText(o.at(3), '123456');
    await tester.tap(find.text('Tạo tài khoản'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Chào, Lê An'), findsOneWidget);
  });

  Future<void> chonMon(WidgetTester tester, String loaiDon) async {
    await tester.tap(find.byTooltip('Thêm Cà phê sữa đá vào đơn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đặt đơn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loaiDon));
    await tester.pumpAndSettle();
  }

  Future<void> bamHoanThanh(WidgetTester tester) async {
    final nut = find.text('Hoàn thành đơn');
    await tester.ensureVisible(nut);
    await tester.tap(nut);
    await tester.pumpAndSettle();
  }

  testWidgets('đơn giao tận nơi, trả bằng QR, đến Hoàn thành', (tester) async {
    final thongBao = await moUngDung(tester, daDangNhap);
    await chonMon(tester, 'Đơn giao tận nơi');
    await bamHoanThanh(tester); // chưa nhập địa chỉ và số điện thoại
    expect(find.text('Vui lòng nhập địa chỉ giao'), findsOneWidget);
    expect(find.textContaining('Số điện thoại gồm 10'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), '1 Trần Phú');
    await tester.enterText(find.byType(TextFormField).at(1), '0901234567');
    await tester.enterText(find.byType(TextFormField).at(3), 'ít đá');
    await bamHoanThanh(tester);
    await tester.tap(find.text('Quét mã QR'));
    await tester.pumpAndSettle();
    expect(find.text('Giao đến: 1 Trần Phú'), findsOneWidget);
    expect(find.textContaining('Ghi chú: ít đá'), findsOneWidget);
    expect(find.byType(TheQr), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('Sẵn sàng'), findsWidgets);
    expect(thongBao.daBao.length, 1);

    final nut = find.text('Đã thanh toán xong');
    await tester.ensureVisible(nut);
    await tester.tap(nut);
    await tester.pumpAndSettle();
    expect(find.text('Hoàn thành'), findsWidgets);
    expect(find.byType(TheQr), findsNothing);
  });

  testWidgets('đơn tại bàn cần số bàn, tiền mặt thì không hiện QR', (
    tester,
  ) async {
    await moUngDung(tester, daDangNhap);
    await chonMon(tester, 'Đơn tại bàn');
    expect(find.text('Quét mã QR trên bàn'), findsOneWidget);
    await bamHoanThanh(tester);
    expect(find.textContaining('hoặc nhập số bàn'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '5');
    await bamHoanThanh(tester);
    await tester.tap(find.text('Tiền mặt'));
    await tester.pumpAndSettle();
    expect(find.text('Bàn số 5'), findsOneWidget);
    expect(find.byType(TheQr), findsNothing);
    await tester.ensureVisible(find.text('Hủy đơn'));
    await tester.tap(find.text('Hủy đơn'));
    await tester.pumpAndSettle();
    expect(find.text('Đã hủy'), findsWidgets);
    await tester.pump(const Duration(seconds: 8)); // hết giờ chờ của quầy
    expect(find.text('Đã hủy'), findsWidgets);
  });

  testWidgets('chỉ hỏi quyền thông báo khi khách bấm nút', (tester) async {
    final thongBao = await moUngDung(tester, daDangNhap);
    await chonMon(tester, 'Đơn nhận tại quầy');
    await bamHoanThanh(tester);
    await tester.tap(find.text('Tiền mặt'));
    await tester.pumpAndSettle();
    expect(thongBao.soLanHoi, 0); // đặt đơn xong không tự hỏi

    final nut = find.text('Báo cho tôi khi món xong');
    await tester.tap(nut); // khách từ chối
    await tester.pumpAndSettle();
    expect(find.textContaining('Chưa bật được'), findsOneWidget);
    thongBao.choPhep = true;
    await tester.tap(nut); // khách đồng ý
    await tester.pumpAndSettle();
    expect(thongBao.soLanHoi, 2);
    expect(nut, findsNothing);
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
  });
}
