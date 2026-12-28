import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/data/services/cai_dat_may.dart';
import 'package:qtu_coffee/data/services/thong_bao.dart';

/// Nút "Báo cho tôi khi món xong". Chỉ hiện khi máy chưa cho phép thông báo.
/// Ứng dụng chỉ hỏi quyền khi khách bấm nút này, không tự bật hộp hỏi.
class NutBatThongBao extends StatefulWidget {
  const NutBatThongBao({super.key});

  @override
  State<NutBatThongBao> createState() => _NutBatThongBaoState();
}

class _NutBatThongBaoState extends State<NutBatThongBao> {
  bool _daBat = true; // ẩn nút cho đến khi biết chắc là chưa bật

  @override
  void initState() {
    super.initState();
    _kiemTra();
  }

  Future<void> _kiemTra() async {
    final daBat = await context.read<ThongBao>().daBat();
    if (mounted) setState(() => _daBat = daBat);
  }

  Future<void> _bat() async {
    final khung = ScaffoldMessenger.of(context); // lấy trước khi await
    final dongY = await context.read<ThongBao>().xinQuyen();
    if (!mounted) return;
    setState(() => _daBat = dongY);
    if (!dongY) {
      khung
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Chưa bật được. Bạn mở Cài đặt rồi bật Thông báo.'),
            action: SnackBarAction(
              label: 'Mở Cài đặt',
              onPressed: CaiDatMay.mo,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => _daBat
      ? const SizedBox.shrink()
      : TextButton.icon(
          onPressed: _bat,
          icon: const Icon(Icons.notifications_outlined),
          label: const Text('Báo cho tôi khi món xong'),
        );
}
