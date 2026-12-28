import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/core/utils/kiem_tra.dart';

/// Ô nhập mật khẩu có nút hiện / ẩn.
class OMatKhau extends StatefulWidget {
  const OMatKhau({super.key, required this.controller});
  final TextEditingController controller;

  @override
  State<OMatKhau> createState() => _OMatKhauState();
}

class _OMatKhauState extends State<OMatKhau> {
  bool _an = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    validator: KiemTra.matKhau,
    obscureText: _an,
    decoration: InputDecoration(
      labelText: 'Mật khẩu',
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        tooltip: _an ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
        onPressed: () => setState(() => _an = !_an),
        icon: Icon(_an ? Icons.visibility : Icons.visibility_off),
      ),
    ),
  );
}
