import 'package:qtu_coffee/data/models/do_uong.dart';

/// Kích cỡ ly và phụ thu tương ứng.
enum KichCo {
  nho('S', 0),
  vua('M', 5000),
  lon('L', 10000);

  const KichCo(this.kyHieu, this.phuThu);
  final String kyHieu;
  final int phuThu;
}

/// Ngoại lệ khi thêm món đã hết hàng vào giỏ.
class HetHangException implements Exception {
  HetHangException(this.tenMon);
  final String tenMon;

  @override
  String toString() => 'Món "$tenMon" tạm hết, bạn chọn món khác nhé';
}

/// Một dòng trong giỏ hàng: món + kích cỡ + số lượng. Lớp bất biến.
class MucGioHang {
  const MucGioHang({
    required this.doUong,
    this.kichCo = KichCo.nho,
    this.soLuong = 1,
    this.ghiChu = '',
  });

  final DoUong doUong;
  final KichCo kichCo;
  final int soLuong;
  final String ghiChu; // ví dụ: ít đá, ít đường

  /// Cùng món và cùng cỡ thì có cùng khóa, nên được gộp vào một dòng.
  String get khoa => '${doUong.id}-${kichCo.name}';
  int get donGia => doUong.gia + kichCo.phuThu;
  int get thanhTien => donGia * soLuong;

  /// Tạo bản sao có thay đổi số lượng hoặc ghi chú.
  MucGioHang doi({int? soLuong, String? ghiChu}) => MucGioHang(
    doUong: doUong,
    kichCo: kichCo,
    soLuong: soLuong ?? this.soLuong,
    ghiChu: ghiChu ?? this.ghiChu,
  );

  factory MucGioHang.fromJson(Map<String, dynamic> json) => MucGioHang(
    doUong: DoUong.fromJson(json['doUong'] as Map<String, dynamic>),
    kichCo: KichCo.values.byName(json['kichCo'] as String),
    soLuong: json['soLuong'] as int,
    ghiChu: json['ghiChu'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'doUong': doUong.toJson(),
    'kichCo': kichCo.name,
    'soLuong': soLuong,
    'ghiChu': ghiChu,
  };
}

/// Giỏ hàng viết bằng Dart thuần (không dính Flutter) nên dễ kiểm thử.
class GioHang {
  GioHang([List<MucGioHang> banDau = const []]) {
    for (final muc in banDau) {
      _cacMuc[muc.khoa] = muc;
    }
  }

  final Map<String, MucGioHang> _cacMuc = {};

  List<MucGioHang> get cacMuc => List.unmodifiable(_cacMuc.values);
  bool get rong => _cacMuc.isEmpty;
  int get tongSoLuong => _cacMuc.values.fold(0, (tong, m) => tong + m.soLuong);
  int get tongTien => _cacMuc.values.fold(0, (tong, m) => tong + m.thanhTien);

  void them(DoUong doUong, {KichCo kichCo = KichCo.nho, int soLuong = 1}) {
    if (!doUong.conHang) throw HetHangException(doUong.ten);
    final moi = MucGioHang(doUong: doUong, kichCo: kichCo, soLuong: soLuong);
    _cacMuc.update(
      moi.khoa,
      (cu) => cu.doi(soLuong: cu.soLuong + soLuong), // đã có: cộng dồn
      ifAbsent: () => moi,
    );
  }

  /// Giảm 1; nếu về 0 thì xóa dòng khỏi giỏ.
  void giam(String khoa) {
    final muc = _cacMuc[khoa];
    if (muc == null) return;
    if (muc.soLuong > 1) {
      _cacMuc[khoa] = muc.doi(soLuong: muc.soLuong - 1);
    } else {
      _cacMuc.remove(khoa);
    }
  }

  void datGhiChu(String khoa, String ghiChu) {
    final muc = _cacMuc[khoa];
    if (muc != null) _cacMuc[khoa] = muc.doi(ghiChu: ghiChu.trim());
  }

  void xoa(String khoa) => _cacMuc.remove(khoa);
  void lamTrong() => _cacMuc.clear();
}
