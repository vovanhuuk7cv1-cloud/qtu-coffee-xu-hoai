import 'package:qtu_coffee/data/models/don_hang.dart';

/// Hợp đồng lưu và đọc đơn hàng của khách.
abstract interface class DonHangRepository {
  /// Phát danh sách đơn của [uid], mới nhất ở đầu, mỗi khi có thay đổi.
  Stream<List<DonHang>> theoDoi(String uid);
  Future<void> them(DonHang don);
  Future<void> huy(String ma);

  /// Khách xác nhận đã thanh toán: đơn Sẵn sàng chuyển thành Hoàn thành.
  Future<void> hoanThanh(String ma);
  Future<void> xoa(String ma);
}

/// Hợp đồng cho nhân viên quầy; chỉ có ở bản dùng Firebase.
abstract interface class QuayRepository {
  /// Các đơn chưa kết thúc của mọi khách, đơn cũ nhất ở đầu.
  Stream<List<DonHang>> theoDoiDonDangXuLy();
  Future<void> chuyenTiep(DonHang don);
  Future<void> datConHang(String idMon, bool conHang);
  Future<void> napThucDonMau();
}
