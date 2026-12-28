import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/ui/don_hang/don_hang_provider.dart';
import 'package:qtu_coffee/ui/widgets/thu_lam.dart';

/// Nút "Đã thanh toán xong": bấm vào thì đơn mới thành Hoàn thành.
/// Nút mở khi quầy đã làm xong món (Sẵn sàng); đơn đã kết thúc thì ẩn.
class NutThanhToan extends StatelessWidget {
  const NutThanhToan({super.key, required this.don});
  final DonHang don;

  @override
  Widget build(BuildContext context) {
    if (don.trangThai.daKetThuc) return const SizedBox.shrink();
    final sanSang = don.trangThai == TrangThaiDon.sanSang;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: sanSang
              ? () => thuLam(
                  context,
                  () =>
                      context.read<DonHangProvider>().xacNhanThanhToan(don.ma),
                )
              : null,
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Đã thanh toán xong'),
        ),
        if (!sanSang)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Nút sẽ mở khi món đã sẵn sàng.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
