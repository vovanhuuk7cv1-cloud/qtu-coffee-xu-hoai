import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/ui/don_hang/don_hang_provider.dart';
import 'package:qtu_coffee/ui/don_hang/nhan_trang_thai.dart';
import 'package:qtu_coffee/ui/don_hang/nut_bat_thong_bao.dart';
import 'package:qtu_coffee/ui/don_hang/nut_thanh_toan.dart';
import 'package:qtu_coffee/ui/don_hang/the_qr.dart';
import 'package:qtu_coffee/ui/widgets/bang_tien.dart';
import 'package:qtu_coffee/ui/widgets/thong_bao_trong.dart';
import 'package:qtu_coffee/ui/widgets/thu_lam.dart';

/// Theo dõi một đơn: trạng thái tự cập nhật, hủy đơn hoặc xóa khỏi lịch sử.
class ManHinhChiTietDon extends StatelessWidget {
  const ManHinhChiTietDon({super.key, required this.ma});
  final String ma;

  @override
  Widget build(BuildContext context) {
    final donHang = context.watch<DonHangProvider>();
    final don = donHang.layTheoMa(ma);
    if (don == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const ThongBaoTrong(
          bieuTuong: Icons.search_off,
          tieuDe: 'Không tìm thấy đơn này',
        ),
      );
    }

    final chu = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Đơn #${don.ma}')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(child: Text('Trạng thái', style: chu.titleMedium)),
              NhanTrangThai(trangThai: don.trangThai),
            ],
          ),
          if (!don.trangThai.daKetThuc && don.trangThai != TrangThaiDon.sanSang)
            const NutBatThongBao(),
          const SizedBox(height: 16),
          Text('Đặt lúc ${dinhDangThoiGian(don.thoiGianDat)}'),
          Text(don.loai.nhan),
          Text(don.noiNhan),
          Text(
            don.soDienThoai.isEmpty
                ? 'Người đặt: ${don.nguoiNhan}'
                : 'Người nhận: ${don.nguoiNhan} (${don.soDienThoai})',
          ),
          Text('Thanh toán: ${don.thanhToan.nhan}'),
          const Divider(height: 32),
          for (final muc in don.cacMuc)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${muc.doUong.ten} (cỡ ${muc.kichCo.kyHieu})'),
              subtitle: Text(
                '${muc.donGia.vnd} x ${muc.soLuong}'
                '${muc.ghiChu.isEmpty ? '' : '\nGhi chú: ${muc.ghiChu}'}',
              ),
              trailing: Text(muc.thanhTien.vnd, style: chu.titleSmall),
            ),
          const Divider(height: 32),
          BangTien(tamTinh: don.tamTinh, giamGia: don.giamGia),
          const SizedBox(height: 20),
          if (don.thanhToan == HinhThucThanhToan.qr &&
              !don.trangThai.daKetThuc) ...[
            TheQr(don: don),
            const SizedBox(height: 16),
          ],
          NutThanhToan(don: don),
          const SizedBox(height: 12),
          if (don.coTheHuy)
            OutlinedButton(
              onPressed: () => thuLam(
                context,
                () => donHang.huyDon(ma),
                loi: 'Không hủy được. Có thể quầy đã nhận đơn hoặc mất mạng.',
              ),
              child: const Text('Hủy đơn'),
            ),
          if (don.trangThai.daKetThuc)
            OutlinedButton.icon(
              onPressed: () async {
                final daXoa = await thuLam(context, () => donHang.xoaDon(ma));
                if (daXoa && context.mounted) context.go('/lich-su');
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Xóa khỏi lịch sử'),
            ),
        ],
      ),
    );
  }
}
