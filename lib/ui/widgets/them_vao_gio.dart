import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/data/models/do_uong.dart';
import 'package:qtu_coffee/data/models/gio_hang.dart';
import 'package:qtu_coffee/ui/gio_hang/gio_hang_provider.dart';

/// Thêm món vào đơn đang chọn rồi báo kết quả bằng SnackBar. Trả về true nếu thêm được.
bool themVaoGio(
  BuildContext context,
  DoUong mon, {
  KichCo kichCo = KichCo.nho,
  int soLuong = 1,
}) {
  String thongBao;
  var thanhCong = true;
  try {
    context.read<GioHangProvider>().them(mon, kichCo: kichCo, soLuong: soLuong);
    thongBao = 'Đã thêm $soLuong ${mon.ten} (cỡ ${kichCo.kyHieu}) vào đơn';
  } on HetHangException catch (loi) {
    thongBao = '$loi';
    thanhCong = false;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(thongBao),
        duration: const Duration(milliseconds: 1500),
      ),
    );
  return thanhCong;
}
