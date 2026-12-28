/// Ưu đãi cho khách đặt đơn đúng ngày sinh nhật.
const phanTramSinhNhat = 5;

/// Hôm nay có phải sinh nhật không (chỉ so ngày và tháng). Người sinh 29/2
/// được mừng vào 28/2 ở năm không nhuận.
bool laSinhNhat(DateTime? ngaySinh, DateTime homNay) {
  if (ngaySinh == null) return false;
  // DateTime tự đổi 29/2 của năm không nhuận thành 1/3
  final sinh29Thang2 = ngaySinh.month == 2 && ngaySinh.day == 29;
  final namNhuan = DateTime(homNay.year, 2, 29).month == 2;
  final ngay = sinh29Thang2 && !namNhuan ? 28 : ngaySinh.day;
  return homNay.month == ngaySinh.month && homNay.day == ngay;
}

/// Số tiền được giảm, làm tròn xuống đồng.
int tinhGiamGia(int tamTinh, {required bool sinhNhat}) =>
    sinhNhat ? tamTinh * phanTramSinhNhat ~/ 100 : 0;
