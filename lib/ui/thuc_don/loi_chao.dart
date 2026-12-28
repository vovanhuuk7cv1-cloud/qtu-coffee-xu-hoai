import 'package:qtu_coffee/core/utils/sinh_nhat.dart';

/// Cảnh động vẽ sau lời chào (xem canh_dong.dart).
enum Canh {
  sang,
  trua,
  chieu,
  toi,
  sinhNhat,
  phaoHoa,
  hoaMai,
  trungThu,
  traiTim,
  giangSinh,
}

class LoiChao {
  const LoiChao(this.tieuDe, this.phu, this.canh);
  final String tieuDe;
  final String phu;
  final Canh canh;
}

/// Ngày lễ theo dương lịch, khóa là (tháng, ngày).
const _leDuongLich = {
  (1, 1): LoiChao('Chúc mừng năm mới!', 'Khởi đầu thật thơm nhé', Canh.phaoHoa),
  (2, 14): LoiChao('Valentine ngọt ngào', 'Hai ly cho hai người', Canh.traiTim),
  (3, 8): LoiChao('Mừng ngày 8 tháng 3', 'Tặng nàng một ly nhé', Canh.traiTim),
  (4, 30): LoiChao(
    'Mừng ngày Thống nhất',
    'Nghỉ lễ thảnh thơi cùng ly cà phê',
    Canh.phaoHoa,
  ),
  (5, 1): LoiChao('Mừng ngày Lao động', 'Hôm nay nghỉ ngơi thôi', Canh.phaoHoa),
  (6, 1): LoiChao('Vui Tết thiếu nhi', 'Trà sữa cho các bé nào', Canh.sinhNhat),
  (9, 2): LoiChao(
    'Mừng Quốc khánh 2/9',
    'Nghỉ lễ vui cùng bạn bè',
    Canh.phaoHoa,
  ),
  (10, 20): LoiChao(
    'Mừng ngày Phụ nữ Việt Nam',
    'Gửi nàng chút ngọt ngào',
    Canh.traiTim,
  ),
  (11, 20): LoiChao(
    'Mừng ngày Nhà giáo',
    'Mời thầy cô một ly thật thơm',
    Canh.traiTim,
  ),
  (12, 24): LoiChao(
    'Giáng sinh an lành',
    'Đêm nay ấm hơn với ly cà phê',
    Canh.giangSinh,
  ),
  (12, 25): LoiChao(
    'Giáng sinh an lành',
    'Ấm áp cùng ly cà phê',
    Canh.giangSinh,
  ),
  (12, 31): LoiChao(
    'Tạm biệt năm cũ',
    'Nhâm nhi chờ đón năm mới',
    Canh.phaoHoa,
  ),
};

// Ngày lễ âm lịch đổi sẵn sang dương lịch, từ 2027 đến 2031.
const _mungMotTet = [
  (2027, 2, 6),
  (2028, 1, 26),
  (2029, 2, 13),
  (2030, 2, 2),
  (2031, 1, 23),
];
const _trungThu = [
  (2027, 9, 15),
  (2028, 10, 3),
  (2029, 9, 22),
  (2030, 9, 12),
  (2031, 10, 1),
];

/// Chọn lời chào: ưu tiên sinh nhật, rồi ngày lễ, rồi buổi trong ngày.
LoiChao layLoiChao(DateTime luc, {required String hoTen, DateTime? ngaySinh}) {
  // Tên gọi trong tiếng Việt là từ cuối của họ tên
  final ten = hoTen.trim().split(RegExp(r'\s+')).last;

  if (laSinhNhat(ngaySinh, luc)) {
    return LoiChao(
      'Chúc mừng sinh nhật $ten!',
      'Tặng bạn ưu đãi $phanTramSinhNhat% cho mọi đơn hôm nay',
      Canh.sinhNhat,
    );
  }

  for (final (nam, thang, ngay) in _mungMotTet) {
    // UTC để hiệu hai ngày luôn chẵn 24 giờ
    final cach = DateTime.utc(
      luc.year,
      luc.month,
      luc.day,
    ).difference(DateTime.utc(nam, thang, ngay)).inDays;
    if (cach == -1) {
      return const LoiChao(
        'Đêm giao thừa ấm áp',
        'Chúc bạn và gia đình đón Tết vui',
        Canh.phaoHoa,
      );
    }
    if (cach >= 0 && cach <= 2) {
      return const LoiChao(
        'Chúc mừng năm mới!',
        'An khang thịnh vượng, vạn sự như ý',
        Canh.hoaMai,
      );
    }
  }
  if (_trungThu.contains((luc.year, luc.month, luc.day))) {
    return const LoiChao(
      'Trung thu đoàn viên',
      'Ngắm trăng cùng ly trà thơm',
      Canh.trungThu,
    );
  }
  final le = _leDuongLich[(luc.month, luc.day)];
  if (le != null) return le;

  return switch (luc.hour) {
    >= 5 && < 11 => LoiChao(
      'Chào buổi sáng, $ten',
      'Một ly cà phê cho ngày mới nhé',
      Canh.sang,
    ),
    >= 11 && < 13 => LoiChao(
      'Chào buổi trưa, $ten',
      'Nghỉ tay với món gì mát lạnh nào',
      Canh.trua,
    ),
    >= 13 && < 18 => LoiChao(
      'Chào buổi chiều, $ten',
      'Thêm chút năng lượng cho chiều nay',
      Canh.chieu,
    ),
    _ => LoiChao(
      'Chào buổi tối, $ten',
      'Thư giãn với một ly thật êm',
      Canh.toi,
    ),
  };
}
