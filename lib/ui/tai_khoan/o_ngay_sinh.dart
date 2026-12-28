import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/core/utils/kiem_tra.dart';

/// Ô nhập ngày sinh; chỉ cần gõ số, dấu / tự thêm vào.
class ONgaySinh extends StatelessWidget {
  const ONgaySinh({super.key, required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    validator: KiemTra.ngaySinh,
    keyboardType: TextInputType.number,
    inputFormatters: [ThemDauNgay()],
    decoration: const InputDecoration(
      labelText: 'Ngày sinh',
      hintText: 'ngày/tháng/năm, ví dụ 05/09/2005',
      prefixIcon: Icon(Icons.cake_outlined),
    ),
  );
}

/// Đổi "05092005" thành "05/09/2005" trong lúc gõ.
class ThemDauNgay extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue cu, TextEditingValue moi) {
    var so = moi.text.replaceAll(RegExp(r'\D'), '');
    if (so.length > 8) so = so.substring(0, 8);
    final kq = [
      so.substring(0, so.length.clamp(0, 2)),
      if (so.length > 2) so.substring(2, so.length.clamp(2, 4)),
      if (so.length > 4) so.substring(4),
    ].join('/');
    return TextEditingValue(
      text: kq,
      selection: TextSelection.collapsed(offset: kq.length),
    );
  }
}
