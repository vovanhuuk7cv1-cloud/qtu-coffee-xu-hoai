import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/models/do_uong.dart';
import 'package:qtu_coffee/ui/widgets/anh_do_uong.dart';
import 'package:qtu_coffee/ui/widgets/them_vao_gio.dart';

/// Thẻ một món trong danh sách. Bấm vào thẻ để xem chi tiết, bấm dấu cộng để
/// thêm nhanh một ly cỡ S.
class TheDoUong extends StatelessWidget {
  const TheDoUong({super.key, required this.mon});
  final DoUong mon;

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme;
    final chu = Theme.of(context).textTheme;
    final dam = TextStyle(color: mau.primary, fontWeight: FontWeight.bold);
    return Card(
      child: InkWell(
        onTap: () => context.push('/mon/${mon.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Opacity(
                opacity: mon.conHang ? 1 : 0.45,
                child: AnhDoUong(mon: mon, kichThuoc: 88),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mon.danhMuc.tenHienThi,
                      style: chu.bodySmall?.copyWith(
                        color: mau.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(mon.ten, style: chu.titleMedium?.merge(dam)),
                    const SizedBox(height: 6),
                    Text(
                      mon.conHang ? 'Từ ${mon.gia.vnd}' : 'Tạm hết',
                      style: chu.titleSmall?.merge(dam),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Thêm ${mon.ten} vào đơn',
                iconSize: 32,
                color: mau.primary,
                onPressed: mon.conHang ? () => themVaoGio(context, mon) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
