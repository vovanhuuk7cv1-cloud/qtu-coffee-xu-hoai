import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/core/utils/sinh_nhat.dart';

/// Tạm tính, giảm giá sinh nhật (nếu có) và tổng cộng.
class BangTien extends StatelessWidget {
  const BangTien({super.key, required this.tamTinh, required this.giamGia});
  final int tamTinh;
  final int giamGia;

  @override
  Widget build(BuildContext context) {
    final chu = Theme.of(context).textTheme;
    final mau = Theme.of(context).colorScheme;
    Widget dong(String nhan, String so, [TextStyle? kieu]) => Row(
      children: [
        Expanded(child: Text(nhan, style: kieu)),
        Text(so, style: kieu),
      ],
    );
    return Column(
      children: [
        if (giamGia > 0) ...[
          dong('Tạm tính', tamTinh.vnd),
          const SizedBox(height: 4),
          dong(
            'Mừng sinh nhật, giảm $phanTramSinhNhat%',
            '-${giamGia.vnd}',
            TextStyle(color: mau.primary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
        ],
        dong(
          'Tổng cộng',
          (tamTinh - giamGia).vnd,
          chu.titleLarge?.copyWith(
            color: mau.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
