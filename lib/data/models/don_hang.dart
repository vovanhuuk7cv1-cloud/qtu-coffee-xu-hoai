import 'package:qtu_coffee/data/models/gio_hang.dart';

/// Ba cách đặt đơn.
enum LoaiDon {
  giaoTanNoi('Đơn giao tận nơi'),
  nhanTaiQuay('Đơn nhận tại quầy'),
  taiBan('Đơn tại bàn');

  const LoaiDon(this.nhan);
  final String nhan;
}

enum HinhThucThanhToan {
  qr('Quét mã QR'),
  tienMat('Tiền mặt');

  const HinhThucThanhToan(this.nhan);
  final String nhan;
}

/// Các trạng thái của đơn hàng theo thứ tự xử lý.
enum TrangThaiDon {
  choXacNhan('Chờ xác nhận'),
  dangPha('Đang pha'),
  sanSang('Sẵn sàng'),
  hoanTat('Hoàn thành'),
  daHuy('Đã hủy');

  const TrangThaiDon(this.nhan);
  final String nhan;

  bool get daKetThuc => this == hoanTat || this == daHuy;

  /// Bước xử lý kế tiếp; null nếu đơn đã kết thúc.
  TrangThaiDon? get tiepTheo => switch (this) {
    choXacNhan => dangPha,
    dangPha => sanSang,
    sanSang => hoanTat,
    hoanTat || daHuy => null,
  };
}

/// Một đơn hàng. Lớp bất biến; đổi trạng thái thì tạo bản sao.
class DonHang {
  const DonHang({
    required this.ma,
    required this.uid,
    required this.cacMuc,
    required this.tongTien,
    required this.thoiGianDat,
    required this.nguoiNhan,
    this.loai = LoaiDon.nhanTaiQuay,
    this.thanhToan = HinhThucThanhToan.tienMat,
    this.giamGia = 0,
    this.soDienThoai = '',
    this.diaChi = '',
    this.soBan = '',
    this.trangThai = TrangThaiDon.choXacNhan,
  });

  final String ma;
  final String uid; // mã người đặt
  final List<MucGioHang> cacMuc;
  final int giamGia;
  final int tongTien; // số tiền phải trả, đã trừ giamGia
  final DateTime thoiGianDat;
  final String nguoiNhan;
  final LoaiDon loai;
  final HinhThucThanhToan thanhToan;
  final String soDienThoai; // chỉ dùng cho đơn giao
  final String diaChi; // chỉ dùng cho đơn giao
  final String soBan; // chỉ dùng cho đơn tại bàn
  final TrangThaiDon trangThai;

  int get tongSoLuong => cacMuc.fold(0, (tong, m) => tong + m.soLuong);
  int get tamTinh => tongTien + giamGia;

  /// Chỉ hủy được khi quầy chưa bắt đầu pha.
  bool get coTheHuy => trangThai == TrangThaiDon.choXacNhan;

  /// Nơi nhận món, tùy theo loại đơn.
  String get noiNhan => switch (loai) {
    LoaiDon.giaoTanNoi => 'Giao đến: $diaChi',
    LoaiDon.nhanTaiQuay => 'Nhận tại quầy',
    LoaiDon.taiBan => 'Bàn số $soBan',
  };

  DonHang doiTrangThai(TrangThaiDon moi) =>
      DonHang.fromJson({...toJson(), 'trangThai': moi.name});

  factory DonHang.fromJson(Map<String, dynamic> json) => DonHang(
    ma: json['ma'] as String,
    uid: json['uid'] as String? ?? '',
    cacMuc: (json['cacMuc'] as List)
        .map((e) => MucGioHang.fromJson(e as Map<String, dynamic>))
        .toList(),
    giamGia: json['giamGia'] as int? ?? 0,
    tongTien: json['tongTien'] as int,
    thoiGianDat: DateTime.parse(json['thoiGianDat'] as String),
    nguoiNhan: json['nguoiNhan'] as String? ?? '',
    loai: LoaiDon.values.byName(json['loai'] as String? ?? 'nhanTaiQuay'),
    thanhToan: HinhThucThanhToan.values.byName(
      json['thanhToan'] as String? ?? 'tienMat',
    ),
    soDienThoai: json['soDienThoai'] as String? ?? '',
    diaChi: json['diaChi'] as String? ?? '',
    soBan: json['soBan'] as String? ?? '',
    trangThai: TrangThaiDon.values.byName(json['trangThai'] as String),
  );

  Map<String, dynamic> toJson() => {
    'ma': ma,
    'uid': uid,
    'cacMuc': cacMuc.map((m) => m.toJson()).toList(),
    'giamGia': giamGia,
    'tongTien': tongTien,
    'thoiGianDat': thoiGianDat.toIso8601String(),
    'nguoiNhan': nguoiNhan,
    'loai': loai.name,
    'thanhToan': thanhToan.name,
    'soDienThoai': soDienThoai,
    'diaChi': diaChi,
    'soBan': soBan,
    'trangThai': trangThai.name,
  };
}
