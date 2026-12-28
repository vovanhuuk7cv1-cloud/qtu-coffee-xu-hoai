import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';

/// Mã QR chuyển khoản của quán, kèm số tiền và nội dung cần nhập.
class TheQr extends StatelessWidget {
  const TheQr({super.key, required this.don});
  final DonHang don;

  @override
  Widget build(BuildContext context) {
    final chu = Theme.of(context).textTheme;
    return Card(
      color: Colors.white, // nền trắng để máy quét đọc được ở chế độ tối
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.black87),
          textAlign: TextAlign.center,
          child: Column(
            children: [
              Image.asset(
                'assets/images/qr_thanh_toan.png',
                width: 240,
                filterQuality: FilterQuality.medium,
                semanticLabel: 'Mã QR thanh toán của quán',
              ),
              const SizedBox(height: 12),
              Text(
                don.tongTien.vnd,
                style: chu.headlineSmall?.copyWith(
                  color: Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('Nội dung: ${don.ma}'),
              const SizedBox(height: 4),
              const Text(
                'Mã QR không kèm số tiền, bạn nhập đúng số tiền khi chuyển.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
