import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/ui/don_hang/don_hang_provider.dart';
import 'package:qtu_coffee/ui/don_hang/nhan_trang_thai.dart';
import 'package:qtu_coffee/ui/don_hang/nut_thanh_toan.dart';
import 'package:qtu_coffee/ui/widgets/thong_bao_trong.dart';

class ManHinhLichSu extends StatelessWidget {
  const ManHinhLichSu({super.key});

  @override
  Widget build(BuildContext context) {
    final donHang = context.watch<DonHangProvider>();
    final ds = donHang.danhSach;
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử đơn hàng')),
      body: ds.isEmpty
          ? ThongBaoTrong(
              bieuTuong: Icons.receipt_long_outlined,
              tieuDe: donHang.loi
                  ? 'Không tải được đơn hàng'
                  : 'Bạn chưa có đơn hàng nào',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: ds.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _TheDon(don: ds[i]),
            ),
    );
  }
}

class _TheDon extends StatelessWidget {
  const _TheDon({required this.don});
  final DonHang don;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.all(16),
          onTap: () => context.push('/don/${don.ma}'),
          title: Text('#${don.ma}'),
          subtitle: Text(
            '${don.loai.nhan}\n'
            '${dinhDangThoiGian(don.thoiGianDat)}\n'
            '${don.tongSoLuong} món  •  ${don.tongTien.vnd}',
          ),
          trailing: NhanTrangThai(trangThai: don.trangThai),
        ),
        if (!don.trangThai.daKetThuc)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: NutThanhToan(don: don),
          ),
      ],
    ),
  );
}
