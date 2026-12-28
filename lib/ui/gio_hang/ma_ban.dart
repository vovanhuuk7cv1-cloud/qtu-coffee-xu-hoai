/// Mã QR in trên mặt bàn chứa chuỗi "QTU-BAN-05". Trả về số bàn ("5"), hoặc
/// null nếu không phải mã bàn của quán.
String? docMaBan(String? noiDung) {
  final khop = RegExp(r'^QTU-BAN-(\d{1,3})$')
      .firstMatch((noiDung ?? '').trim());
  final so = int.tryParse(khop?[1] ?? '');
  return so == null || so == 0 ? null : '$so';
}
