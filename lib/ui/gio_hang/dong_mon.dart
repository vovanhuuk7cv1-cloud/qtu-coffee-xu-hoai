import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/models/gio_hang.dart';
import 'package:qtu_coffee/ui/gio_hang/gio_hang_provider.dart';
import 'package:qtu_coffee/ui/widgets/anh_do_uong.dart';
import 'package:qtu_coffee/ui/widgets/bo_dem.dart';

/// Một món trong đơn: đơn giá, số lượng, thành tiền và ghi chú riêng.
class DongMon extends StatelessWidget {
  const DongMon({super.key, required this.muc});
  final MucGioHang muc;

  @override
  Widget build(BuildContext context) {
    // read: chỉ gọi hành động, không cần nghe thay đổi
    final gio = context.read<GioHangProvider>();
    final chu = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                AnhDoUong(mon: muc.doUong, kichThuoc: 64),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${muc.doUong.ten} (cỡ ${muc.kichCo.kyHieu})',
                        style: chu.titleSmall,
                      ),
                      Text('Đơn giá: ${muc.donGia.vnd}', style: chu.bodySmall),
                      Text(
                        'Thành tiền: ${muc.thanhTien.vnd}',
                        style: chu.titleSmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Xóa khỏi đơn',
                  onPressed: () => gio.xoa(muc.khoa),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: muc.ghiChu,
                    onChanged: (s) => gio.datGhiChu(muc.khoa, s),
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: 'Ghi chú: ít đá, ít đường...',
                    ),
                  ),
                ),
                BoDem(
                  soLuong: muc.soLuong,
                  khiGiam: () => gio.giam(muc.khoa), // về 0 thì tự xóa dòng
                  khiTang: () => gio.them(muc.doUong, kichCo: muc.kichCo),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
