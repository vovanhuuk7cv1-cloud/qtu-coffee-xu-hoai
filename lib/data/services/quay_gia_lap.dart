import 'package:qtu_coffee/data/models/do_uong.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';

/// Giả lập máy chủ của quầy: trả dữ liệu sau một khoảng trễ như gọi mạng thật.
class QuayGiaLap {
  // Dữ liệu dạng JSON, giống dữ liệu máy chủ sẽ trả về
  static const List<Map<String, dynamic>> _thucDon = [
    {
      'id': 'cf01',
      'hinhAnh': 'assets/images/mon/cf01.jpg',
      'ten': 'Cà phê sữa đá',
      'gia': 17000,
      'danhMuc': 'caPhe',
      'moTa': 'Cà phê phin pha cùng sữa đặc, thơm và đậm vị.',
    },
    {
      'id': 'cf02',
      'hinhAnh': 'assets/images/mon/cf02.jpg',
      'ten': 'Bạc xỉu',
      'gia': 22000,
      'danhMuc': 'caPhe',
      'moTa': 'Nhiều sữa, ít cà phê, vị béo ngọt dễ uống.',
    },
    {
      'id': 'cf03',
      'hinhAnh': 'assets/images/mon/cf03.jpg',
      'ten': 'Cà phê đen đá',
      'gia': 15000,
      'danhMuc': 'caPhe',
      'moTa': 'Cà phê phin nguyên chất, dành cho người thích vị đắng.',
    },
    {
      'id': 'tr01',
      'hinhAnh': 'assets/images/mon/tr01.jpg',
      'ten': 'Trà đào cam sả',
      'gia': 28000,
      'danhMuc': 'tra',
      'moTa': 'Trà đen, đào miếng, cam tươi và sả.',
    },
    {
      'id': 'tr02',
      'hinhAnh': 'assets/images/mon/tr02.jpg',
      'ten': 'Trà vải',
      'gia': 26000,
      'danhMuc': 'tra',
      'moTa': 'Trà lài thanh mát với trái vải ngâm.',
    },
    {
      'id': 'ts01',
      'hinhAnh': 'assets/images/mon/ts01.jpg',
      'ten': 'Trà sữa trân châu',
      'gia': 25000,
      'danhMuc': 'traSua',
      'moTa': 'Trà sữa truyền thống cùng trân châu đen.',
    },
    {
      'id': 'ts02',
      'hinhAnh': 'assets/images/mon/ts02.jpg',
      'ten': 'Trà sữa matcha',
      'gia': 29000,
      'danhMuc': 'traSua',
      'moTa': 'Bột trà xanh và sữa tươi, vị chát nhẹ.',
    },
    {
      'id': 'dx01',
      'hinhAnh': 'assets/images/mon/dx01.jpg',
      'ten': 'Cookie đá xay',
      'gia': 35000,
      'danhMuc': 'daXay',
      'moTa': 'Bánh quy sô cô la xay cùng đá và kem.',
      'conHang': false,
    },
  ];

  /// Thực đơn mẫu, cũng dùng để nạp vào Firestore lần đầu.
  static List<DoUong> get thucDonMau => _thucDon.map(DoUong.fromJson).toList();

  Future<List<DoUong>> layThucDon() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return thucDonMau;
  }

  /// Phát ra các trạng thái tiếp theo của đơn, mỗi trạng thái cách nhau [buoc].
  /// Dừng ở Sẵn sàng; khách bấm Đã thanh toán xong thì đơn mới Hoàn thành.
  Stream<TrangThaiDon> theoDoiDon(TrangThaiDon hienTai, Duration buoc) async* {
    var tiepTheo = hienTai.tiepTheo;
    while (tiepTheo != null && tiepTheo != TrangThaiDon.hoanTat) {
      await Future<void>.delayed(buoc);
      yield tiepTheo;
      tiepTheo = tiepTheo.tiepTheo;
    }
  }
}
