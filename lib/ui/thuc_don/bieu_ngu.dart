import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/ui/thuc_don/canh_dong.dart';
import 'package:qtu_coffee/ui/thuc_don/loi_chao.dart';

/// Biểu ngữ đầu trang: lời chào theo buổi, ngày lễ, sinh nhật và cảnh động.
class BieuNgu extends StatefulWidget {
  const BieuNgu({super.key});

  @override
  State<BieuNgu> createState() => _BieuNguState();
}

class _BieuNguState extends State<BieuNgu> {
  // Mỗi phút xem lại giờ, để lời chào tự đổi khi sang buổi khác
  late final _hen = Timer.periodic(
    const Duration(minutes: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _hen; // biến late chỉ được tạo khi dùng tới lần đầu
  }

  @override
  void dispose() {
    _hen.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phien = context.watch<PhienDangNhap>();
    final chao = layLoiChao(
      DateTime.now(),
      hoTen: phien.hoTen,
      ngaySinh: phien.ngaySinh,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          Positioned.fill(child: CanhDong(canh: chao.canh)),
          Container(
            constraints: const BoxConstraints(minHeight: 150),
            alignment: Alignment.centerLeft,
            // Chừa phần bên phải cho hình
            padding: const EdgeInsets.fromLTRB(22, 20, 118, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chao.tieuDe,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.25,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: Color(0x80000000), blurRadius: 6)],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  chao.phu,
                  style: const TextStyle(
                    color: Colors.white,
                    shadows: [Shadow(color: Color(0x99000000), blurRadius: 5)],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
