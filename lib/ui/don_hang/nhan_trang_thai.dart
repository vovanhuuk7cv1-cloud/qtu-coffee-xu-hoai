import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';

/// Nhãn trạng thái: chưa hoàn thành màu vàng, hoàn thành màu xanh.
class NhanTrangThai extends StatelessWidget {
  const NhanTrangThai({super.key, required this.trangThai});
  final TrangThaiDon trangThai;

  @override
  Widget build(BuildContext context) {
    final (nen, chu) = switch (trangThai) {
      TrangThaiDon.hoanTat => (const Color(0xFF2E7D32), Colors.white),
      TrangThaiDon.daHuy => (Colors.grey.shade400, Colors.black87),
      _ => (const Color(0xFFFFD54F), const Color(0xFF3E2A00)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: nen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        trangThai.nhan,
        style: TextStyle(color: chu, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
