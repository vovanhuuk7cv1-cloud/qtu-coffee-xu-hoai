import 'package:flutter_test/flutter_test.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/core/utils/kiem_tra.dart';
import 'package:qtu_coffee/core/utils/sinh_nhat.dart';
import 'package:qtu_coffee/data/models/do_uong.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/data/models/gio_hang.dart';
import 'package:qtu_coffee/data/repositories/don_hang_gia_lap.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/data/services/quay_gia_lap.dart';
import 'package:qtu_coffee/ui/don_hang/don_hang_provider.dart';
import 'package:qtu_coffee/ui/gio_hang/gio_hang_provider.dart';
import 'package:qtu_coffee/ui/gio_hang/ma_ban.dart';
import 'package:qtu_coffee/ui/thuc_don/loi_chao.dart';
import 'package:shared_preferences/shared_preferences.dart';

const caPhe = DoUong(
  id: 'cf01',
  ten: 'Cà phê sữa đá',
  gia: 17000,
  danhMuc: DanhMuc.caPhe,
);
const hetHang = DoUong(
  id: 'dx01',
  ten: 'Cookie',
  gia: 35000,
  danhMuc: DanhMuc.daXay,
  conHang: false,
);

void main() {
  group('Tiện ích', () {
    test('định dạng tiền Việt Nam', () {
      expect(0.vnd, '0 đ');
      expect(17000.vnd, '17.000 đ');
      expect(1250000.vnd, '1.250.000 đ');
    });

    test('bỏ dấu để tìm kiếm', () {
      expect(boDau('Trà ĐÀO cam sả'), 'tra dao cam sa');
    });

    test('kiểm tra dữ liệu nhập', () {
      expect(KiemTra.tenDangNhap('an.le_05'), isNull);
      expect(KiemTra.tenDangNhap('lê an'), isNotNull);
      expect(KiemTra.tenDangNhap('abc'), isNotNull);
      expect(KiemTra.ngaySinh('29/02/2004'), isNull);
      expect(KiemTra.ngaySinh('31/02/2005'), isNotNull);
      expect(KiemTra.ngaySinh('01/01/2999'), isNotNull);
      expect(KiemTra.matKhau('123'), isNotNull);
      expect(KiemTra.soDienThoai('0901234567'), isNull);
      expect(KiemTra.soDienThoai('12345'), isNotNull);
    });
  });

  group('Sinh nhật và lời chào', () {
    test('so ngày sinh nhật, kể cả 29/2', () {
      expect(laSinhNhat(DateTime(2005, 9, 5), DateTime(2026, 9, 5)), isTrue);
      expect(laSinhNhat(DateTime(2005, 9, 5), DateTime(2026, 9, 6)), isFalse);
      expect(laSinhNhat(DateTime(2004, 2, 29), DateTime(2027, 2, 28)), isTrue);
      expect(laSinhNhat(DateTime(2004, 2, 29), DateTime(2028, 2, 28)), isFalse);
      expect(laSinhNhat(null, DateTime(2026)), isFalse);
    });

    test('chọn lời chào theo sinh nhật, ngày lễ, rồi buổi', () {
      Canh canh(DateTime t, [DateTime? sinh]) =>
          layLoiChao(t, hoTen: 'Lê Lan', ngaySinh: sinh).canh;
      expect(canh(DateTime(2026, 12, 28, 8)), Canh.sang);
      expect(canh(DateTime(2026, 12, 28, 12)), Canh.trua);
      expect(canh(DateTime(2026, 12, 28, 15)), Canh.chieu);
      expect(canh(DateTime(2026, 12, 28, 22)), Canh.toi);
      expect(canh(DateTime(2026, 12, 28, 2)), Canh.toi);
      expect(canh(DateTime(2027, 2, 5, 9)), Canh.phaoHoa); // giao thừa
      expect(canh(DateTime(2027, 2, 8, 9)), Canh.hoaMai); // mùng 3
      expect(canh(DateTime(2027, 2, 9, 9)), Canh.sang);
      expect(canh(DateTime(2027, 1, 1), DateTime(2005)), Canh.sinhNhat);
      expect(
        layLoiChao(DateTime(2026, 12, 28, 8), hoTen: 'Lê Thị Lan').tieuDe,
        'Chào buổi sáng, Lan',
      );
    });
  });

  test('đọc mã QR trên bàn', () {
    expect(docMaBan('QTU-BAN-05'), '5');
    expect(docMaBan('https://example.com'), isNull);
    expect(docMaBan('QTU-BAN-00'), isNull);
  });

  group('Giỏ hàng', () {
    test('cùng món cùng cỡ thì gộp dòng, khác cỡ thì tách dòng', () {
      final gio = GioHang()
        ..them(caPhe)
        ..them(caPhe, soLuong: 2)
        ..them(caPhe, kichCo: KichCo.lon);
      expect(gio.cacMuc.length, 2);
      expect(gio.tongSoLuong, 4);
      expect(gio.tongTien, 17000 * 3 + 27000);
    });

    test('giảm về 0 thì xóa dòng', () {
      final gio = GioHang()..them(caPhe);
      gio.giam(gio.cacMuc.first.khoa);
      expect(gio.rong, isTrue);
    });

    test('không thêm được món hết hàng', () {
      expect(() => GioHang().them(hetHang), throwsA(isA<HetHangException>()));
    });
  });

  test('DonHang chuyển sang JSON và ngược lại giữ nguyên dữ liệu', () {
    final don = DonHang(
      ma: 'QTU-1',
      uid: 'u1',
      cacMuc: const [MucGioHang(doUong: caPhe, soLuong: 2, ghiChu: 'Ít đá')],
      tongTien: 34000,
      thoiGianDat: DateTime(2026, 12, 27, 20),
      nguoiNhan: 'Lan',
      soDienThoai: '0901234567',
      loai: LoaiDon.giaoTanNoi,
      thanhToan: HinhThucThanhToan.qr,
      diaChi: '1 Trần Phú',
      giamGia: 1000,
      trangThai: TrangThaiDon.dangPha,
    );
    expect(DonHang.fromJson(don.toJson()).toJson(), don.toJson());
  });

  group('Provider', () {
    late LuuTru luuTru;
    late PhienDangNhap phien;

    Future<void> dangKy(String ten, {DateTime? ngaySinh}) => phien.dangKy(
      ThongTinDangKy(
        tenDangNhap: ten,
        hoTen: 'Lê Lan',
        // Ngày sinh khác hôm nay để không dính ưu đãi sinh nhật
        ngaySinh:
            ngaySinh ?? DateTime.now().subtract(const Duration(days: 7400)),
        matKhau: '123456',
      ),
    );

    DonHangProvider taoDonHang({void Function(DonHang)? khiSanSang}) =>
        DonHangProvider(
          GiaLapDonHangRepository(
            luuTru,
            QuayGiaLap(),
            buoc: const Duration(milliseconds: 20),
          ),
          phien,
          khiSanSang: khiSanSang,
        );
    Future<DonHang> dat(DonHangProvider p) => p.datMon(
      cacMuc: const [MucGioHang(doUong: caPhe)],
      loai: LoaiDon.nhanTaiQuay,
      thanhToan: HinhThucThanhToan.tienMat,
      nguoiNhan: 'Lan',
    );
    Future<void> cho(int ms) => Future.delayed(Duration(milliseconds: ms));

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      luuTru = await LuuTru.mo();
      phien = PhienThuNghiem(luuTru);
      await dangKy('khach_b');
      await dangKy('khach_a');
    });

    test('tên đăng nhập không được trùng, sai mật khẩu thì báo lỗi', () async {
      await expectLater(dangKy('KHACH_A'), throwsA(LoiXacThuc.daTonTai));
      await expectLater(
        phien.dangNhap('khach_a', 'sai mật khẩu'),
        throwsA(LoiXacThuc.saiThongTin),
      );
      await phien.dangNhap('Khach_A', '123456');
      expect(phien.hoTen, 'Lê Lan');
      expect(phien.ngaySinh, isNotNull);
    });

    test('giỏ được lưu cùng ghi chú và tách riêng theo tài khoản', () async {
      final gio = GioHangProvider(luuTru, phien)..them(caPhe);
      gio.datGhiChu(gio.cacMuc.first.khoa, 'ít đá');
      gio.them(caPhe); // cộng dồn vẫn giữ ghi chú
      final moLai = GioHangProvider(luuTru, phien); // như mở lại ứng dụng
      expect(moLai.tongSoLuong, 2);
      expect(moLai.cacMuc.first.ghiChu, 'ít đá');
      await phien.dangNhap('khach_b', '123456');
      expect(gio.rong, isTrue);
      await phien.dangNhap('khach_a', '123456');
      expect(gio.tongSoLuong, 2);
    });

    test('đơn dừng ở Sẵn sàng, bấm đã thanh toán mới Hoàn thành', () async {
      final daBao = <String>[];
      final p = taoDonHang(khiSanSang: (d) => daBao.add(d.ma));
      final don = await dat(p);
      final ma = don.ma;
      expect(don.giamGia, 0);
      await p.xacNhanThanhToan(ma); // chưa sẵn sàng thì chưa có tác dụng
      await p.xoaDon(ma);
      await cho(400);
      expect(p.layTheoMa(ma)!.trangThai, TrangThaiDon.sanSang);
      expect(daBao, [ma]); // báo đúng một lần
      await p.xacNhanThanhToan(ma);
      await cho(10);
      expect(p.layTheoMa(ma)!.trangThai, TrangThaiDon.hoanTat);
      await p.xoaDon(ma);
      await cho(10);
      expect(p.danhSach, isEmpty);
      p.dispose();
    });

    test('đúng sinh nhật thì đơn giảm 5%', () async {
      final nay = DateTime.now();
      await dangKy('sinh_nhat', ngaySinh: DateTime(2004, nay.month, nay.day));
      final p = taoDonHang();
      final don = await dat(p);
      expect((don.tamTinh, don.giamGia, don.tongTien), (17000, 850, 16150));
      p.dispose();
    });

    test('đơn đã hủy không đổi trạng thái nữa', () async {
      final p = taoDonHang();
      final ma = (await dat(p)).ma;
      await p.huyDon(ma);
      await cho(200);
      expect(p.layTheoMa(ma)!.trangThai, TrangThaiDon.daHuy);
      p.dispose();
    });

    test('đổi tài khoản thì không thấy đơn của người khác', () async {
      final p = taoDonHang();
      final ma = (await dat(p)).ma;
      await phien.dangNhap('khach_b', '123456');
      await cho(100);
      expect(p.danhSach, isEmpty);
      await phien.dangNhap('khach_a', '123456');
      await cho(10);
      expect(p.layTheoMa(ma), isNotNull);
      p.dispose();
    });
  });
}
