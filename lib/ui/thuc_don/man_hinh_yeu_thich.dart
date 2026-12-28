import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/ui/thuc_don/thuc_don_view_model.dart';
import 'package:qtu_coffee/ui/thuc_don/yeu_thich_provider.dart';
import 'package:qtu_coffee/ui/widgets/the_do_uong.dart';
import 'package:qtu_coffee/ui/widgets/thong_bao_trong.dart';

class ManHinhYeuThich extends StatelessWidget {
  const ManHinhYeuThich({super.key});

  @override
  Widget build(BuildContext context) {
    final yeuThich = context.watch<YeuThichProvider>();
    final ds = context
        .watch<ThucDonViewModel>()
        .tatCa
        .where((m) => yeuThich.daThich(m.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Món yêu thích')),
      body: ds.isEmpty
          ? const ThongBaoTrong(
              bieuTuong: Icons.favorite_border,
              tieuDe: 'Chưa có món yêu thích',
              moTa: 'Mở một món rồi bấm hình trái tim để lưu lại.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: ds.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => TheDoUong(mon: ds[i]),
            ),
    );
  }
}
