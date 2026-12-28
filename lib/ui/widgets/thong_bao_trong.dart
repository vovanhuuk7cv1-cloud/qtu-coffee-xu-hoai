import 'package:material_ui/material_ui.dart';

/// Dùng chung cho danh sách rỗng, lỗi tải dữ liệu và không tìm thấy.
class ThongBaoTrong extends StatelessWidget {
  const ThongBaoTrong({
    super.key,
    required this.bieuTuong,
    required this.tieuDe,
    this.moTa,
    this.nhanNut,
    this.khiBam,
  });

  final IconData bieuTuong;
  final String tieuDe;
  final String? moTa;
  final String? nhanNut;
  final VoidCallback? khiBam;

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme;
    final chu = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(bieuTuong, size: 64, color: mau.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(tieuDe, style: chu.titleMedium, textAlign: TextAlign.center),
            if (moTa != null) ...[
              const SizedBox(height: 8),
              Text(moTa!, textAlign: TextAlign.center),
            ],
            if (nhanNut != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: khiBam, child: Text(nhanNut!)),
            ],
          ],
        ),
      ),
    );
  }
}
