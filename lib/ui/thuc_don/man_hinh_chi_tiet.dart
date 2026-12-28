import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/models/gio_hang.dart';
import 'package:qtu_coffee/ui/thuc_don/thuc_don_view_model.dart';
import 'package:qtu_coffee/ui/thuc_don/yeu_thich_provider.dart';
import 'package:qtu_coffee/ui/widgets/anh_do_uong.dart';
import 'package:qtu_coffee/ui/widgets/bo_dem.dart';
import 'package:qtu_coffee/ui/widgets/them_vao_gio.dart';
import 'package:qtu_coffee/ui/widgets/thong_bao_trong.dart';

/// Chi tiết một món: chọn cỡ, số lượng, thêm vào giỏ, đánh dấu yêu thích.
class ManHinhChiTiet extends StatefulWidget {
  const ManHinhChiTiet({super.key, required this.id});
  final String id;

  @override
  State<ManHinhChiTiet> createState() => _ManHinhChiTietState();
}

class _ManHinhChiTietState extends State<ManHinhChiTiet> {
  // Cỡ và số lượng chỉ dùng trong màn hình này nên để ở State, không cần Provider
  KichCo _kichCo = KichCo.nho;
  int _soLuong = 1;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ThucDonViewModel>();
    final mon = vm.layTheoId(widget.id);
    if (mon == null) {
      return Scaffold(
        appBar: AppBar(),
        body: vm.trangThai == TrangThaiTai.dangTai
            ? const Center(child: CircularProgressIndicator())
            : const ThongBaoTrong(
                bieuTuong: Icons.search_off,
                tieuDe: 'Không tìm thấy món này',
              ),
      );
    }

    final chu = Theme.of(context).textTheme;
    final mau = Theme.of(context).colorScheme;
    final yeuThich = context.watch<YeuThichProvider>();
    final daThich = yeuThich.daThich(mon.id);
    final tongTien = (mon.gia + _kichCo.phuThu) * _soLuong;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết món'),
        actions: [
          IconButton(
            tooltip: daThich ? 'Bỏ yêu thích' : 'Yêu thích',
            onPressed: () => yeuThich.doiTrangThai(mon.id),
            icon: Icon(daThich ? Icons.favorite : Icons.favorite_border),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: AnhDoUong(mon: mon, kichThuoc: 220)),
          const SizedBox(height: 24),
          Text(
            mon.danhMuc.tenHienThi,
            style: TextStyle(color: mau.onSurfaceVariant),
          ),
          Text(
            mon.ten,
            style: chu.headlineSmall?.copyWith(
              color: mau.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(mon.moTa, style: chu.bodyLarge),
          const SizedBox(height: 24),
          Text('Chọn cỡ', style: chu.titleMedium),
          const SizedBox(height: 10),
          SegmentedButton<KichCo>(
            segments: [
              for (final co in KichCo.values)
                ButtonSegment(
                  value: co,
                  label: Text('${co.kyHieu}  ${(mon.gia + co.phuThu).vnd}'),
                ),
            ],
            showSelectedIcon: false,
            selected: {_kichCo},
            onSelectionChanged: (chon) => setState(() => _kichCo = chon.first),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text('Số lượng', style: chu.titleMedium)),
              BoDem(
                soLuong: _soLuong,
                khiGiam: _soLuong > 1 ? () => setState(() => _soLuong--) : null,
                khiTang: () => setState(() => _soLuong++),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(20),
        child: FilledButton(
          onPressed: !mon.conHang
              ? null
              : () {
                  themVaoGio(context, mon, kichCo: _kichCo, soLuong: _soLuong);
                  context.pop();
                },
          child: Text(
            mon.conHang ? 'Thêm vào đơn  •  ${tongTien.vnd}' : 'Tạm hết',
          ),
        ),
      ),
    );
  }
}
