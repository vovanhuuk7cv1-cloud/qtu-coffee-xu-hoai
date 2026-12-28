import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/ui/gio_hang/gio_hang_provider.dart';

/// Thẻ Đặt đơn: chọn một trong ba cách nhận món.
class ManHinhDatDon extends StatelessWidget {
  const ManHinhDatDon({super.key});

  @override
  Widget build(BuildContext context) {
    final gio = context.watch<GioHangProvider>();
    final chu = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Đặt đơn')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            gio.rong
                ? 'Bạn chưa chọn món nào. Hãy thêm món từ Thực đơn trước nhé.'
                : 'Bạn đang có ${gio.tongSoLuong} món, '
                      'tạm tính ${gio.tongTien.vnd}.',
            style: chu.bodyLarge,
          ),
          const SizedBox(height: 20),
          Text('Bạn muốn nhận món thế nào?', style: chu.titleMedium),
          const SizedBox(height: 12),
          for (final loai in LoaiDon.values) ...[
            _LuaChon(loai: loai),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _LuaChon extends StatelessWidget {
  const _LuaChon({required this.loai});
  final LoaiDon loai;

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme;
    final (bieuTuong, moTa) = switch (loai) {
      LoaiDon.giaoTanNoi => (
        Icons.delivery_dining,
        'Quán giao đến địa chỉ của bạn',
      ),
      LoaiDon.nhanTaiQuay => (
        Icons.storefront_outlined,
        'Đặt trước, đến quầy lấy không phải chờ',
      ),
      LoaiDon.taiBan => (
        Icons.qr_code_scanner,
        'Quét mã trên bàn, quán mang ra tận nơi',
      ),
    };
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: mau.primaryContainer,
          foregroundColor: mau.onPrimaryContainer,
          child: Icon(bieuTuong),
        ),
        title: Text(loai.nhan),
        subtitle: Text(moTa),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/dat-don/${loai.name}'),
      ),
    );
  }
}
