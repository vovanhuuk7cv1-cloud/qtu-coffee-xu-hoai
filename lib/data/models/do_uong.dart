/// Danh mục đồ uống. Mỗi giá trị có tên hiển thị tiếng Việt.
enum DanhMuc {
  caPhe('Cà phê'),
  tra('Trà'),
  traSua('Trà sữa'),
  daXay('Đá xay');

  const DanhMuc(this.tenHienThi);
  final String tenHienThi;

  /// Chuyển chuỗi (từ JSON) thành enum; chuỗi lạ thì mặc định caPhe.
  static DanhMuc tuChuoi(String? s) => DanhMuc.values.firstWhere(
    (d) => d.name == s,
    orElse: () => DanhMuc.caPhe,
  );
}

/// Một món trong thực đơn. Lớp bất biến: mọi thuộc tính là final.
class DoUong {
  const DoUong({
    required this.id,
    required this.ten,
    required this.gia,
    required this.danhMuc,
    this.moTa = '',
    this.hinhAnh = '',
    this.conHang = true,
  });

  final String id;
  final String ten;
  final int gia; // giá cỡ S, đơn vị đồng
  final DanhMuc danhMuc;
  final String moTa;
  final String hinhAnh; // đường dẫn trong assets/
  final bool conHang;

  factory DoUong.fromJson(Map<String, dynamic> json) => DoUong(
    id: json['id'].toString(),
    ten: json['ten'] as String? ?? 'Chưa đặt tên',
    gia: (json['gia'] as num?)?.toInt() ?? 0,
    danhMuc: DanhMuc.tuChuoi(json['danhMuc'] as String?),
    moTa: json['moTa'] as String? ?? '',
    hinhAnh: json['hinhAnh'] as String? ?? '',
    conHang: json['conHang'] as bool? ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ten': ten,
    'gia': gia,
    'danhMuc': danhMuc.name,
    'moTa': moTa,
    'hinhAnh': hinhAnh,
    'conHang': conHang,
  };
}
