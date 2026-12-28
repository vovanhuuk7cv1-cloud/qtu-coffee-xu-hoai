/// Mở rộng kiểu int: 25000.vnd -> "25.000 đ"
extension DinhDangTien on int {
  String get vnd {
    // Chèn dấu chấm vào những vị trí mà phía sau còn đúng 3, 6, 9... chữ số
    final coDauCham = toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return '$coDauCham đ';
  }
}

/// Định dạng thời gian dạng "07:05 05/09/2026".
String dinhDangThoiGian(DateTime t) {
  String hai(int so) => so.toString().padLeft(2, '0');
  return '${hai(t.hour)}:${hai(t.minute)} ${hai(t.day)}/${hai(t.month)}/${t.year}';
}

/// Định dạng ngày dạng "05/09/2026".
String dinhDangNgay(DateTime t) => dinhDangThoiGian(t).split(' ').last;

/// Đọc ngày dạng "05/09/2026"; trả về null nếu sai hoặc không có thật (31/02).
DateTime? docNgay(String s) {
  final khop = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(s.trim());
  if (khop == null) return null;
  final [ngay, thang, nam] = [1, 2, 3].map((i) => int.parse(khop[i]!)).toList();
  final t = DateTime(nam, thang, ngay);
  return t.day == ngay && t.month == thang ? t : null;
}

/// Bỏ dấu tiếng Việt và đổi sang chữ thường, để gõ "ca phe" vẫn tìm ra "Cà phê".
String boDau(String s) {
  const nhom = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };
  // Bỏ cả dấu viết rời (một số bàn phím gõ chữ và dấu thành hai ký tự)
  var ketQua = s.toLowerCase().replaceAll(RegExp('[\u0300-\u036f]'), '');
  nhom.forEach((khongDau, coDau) {
    ketQua = ketQua.replaceAll(RegExp('[$coDau]'), khongDau);
  });
  return ketQua;
}
