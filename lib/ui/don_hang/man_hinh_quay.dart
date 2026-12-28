import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/data/repositories/don_hang_repository.dart';
import 'package:qtu_coffee/ui/don_hang/nhan_trang_thai.dart';
import 'package:qtu_coffee/ui/thuc_don/thuc_don_view_model.dart';
import 'package:qtu_coffee/ui/widgets/thong_bao_trong.dart';
import 'package:qtu_coffee/ui/widgets/thu_lam.dart';

/// Màn hình dành cho nhân viên quầy: xử lý đơn và báo món còn / hết.
class ManHinhQuay extends StatelessWidget {
  const ManHinhQuay({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Quầy pha chế'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Đơn đang chờ'),
            Tab(text: 'Thực đơn'),
          ],
        ),
      ),
      body: const TabBarView(children: [_CacDon(), _QuanLyThucDon()]),
    ),
  );
}

class _CacDon extends StatefulWidget {
  const _CacDon();

  @override
  State<_CacDon> createState() => _CacDonState();
}

class _CacDonState extends State<_CacDon> {
  // Tạo Stream một lần; tạo trong build sẽ bị nghe lại mỗi lần vẽ
  late final _dong = context.read<QuayRepository?>()!.theoDoiDonDangXuLy();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<DonHang>>(
    stream: _dong,
    builder: (context, kq) {
      if (kq.hasError) {
        return const ThongBaoTrong(
          bieuTuong: Icons.error_outline,
          tieuDe: 'Không tải được danh sách đơn',
        );
      }
      if (!kq.hasData) return const Center(child: CircularProgressIndicator());
      final ds = kq.data!;
      if (ds.isEmpty) {
        return const ThongBaoTrong(
          bieuTuong: Icons.coffee_outlined,
          tieuDe: 'Chưa có đơn nào đang chờ',
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: ds.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _TheDon(don: ds[i]),
      );
    },
  );
}

class _TheDon extends StatelessWidget {
  const _TheDon({required this.don});
  final DonHang don;

  @override
  Widget build(BuildContext context) {
    final chu = Theme.of(context).textTheme;
    final tiepTheo = don.trangThai.tiepTheo;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('#${don.ma}', style: chu.titleMedium)),
                NhanTrangThai(trangThai: don.trangThai),
              ],
            ),
            Text(
              '${don.nguoiNhan} ${don.soDienThoai}\n'
              '${don.noiNhan}\n'
              '${don.thanhToan.nhan}: ${don.tongTien.vnd}\n'
              '${dinhDangThoiGian(don.thoiGianDat)}',
            ),
            const SizedBox(height: 8),
            for (final m in don.cacMuc)
              Text(
                '${m.soLuong} x ${m.doUong.ten} (cỡ ${m.kichCo.kyHieu})'
                '${m.ghiChu.isEmpty ? '' : ' - ${m.ghiChu}'}',
              ),
            if (tiepTheo != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => thuLam(
                  context,
                  () => context.read<QuayRepository?>()!.chuyenTiep(don),
                ),
                child: Text(
                  tiepTheo == TrangThaiDon.hoanTat
                      ? 'Đã thanh toán xong'
                      : 'Chuyển sang: ${tiepTheo.nhan}',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuanLyThucDon extends StatelessWidget {
  const _QuanLyThucDon();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ThucDonViewModel>();
    final quay = context.read<QuayRepository?>()!;

    /// Ghi thay đổi rồi tải lại thực đơn.
    Future<void> luu(Future<void> Function() viec) async {
      if (await thuLam(context, viec)) await vm.taiThucDon();
    }

    if (vm.trangThai == TrangThaiTai.dangTai && vm.tatCa.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.trangThai == TrangThaiTai.loi) {
      return ThongBaoTrong(
        bieuTuong: Icons.wifi_off,
        tieuDe: 'Không tải được thực đơn',
        nhanNut: 'Thử lại',
        khiBam: vm.taiThucDon,
      );
    }
    if (vm.tatCa.isEmpty) {
      return ThongBaoTrong(
        bieuTuong: Icons.menu_book_outlined,
        tieuDe: 'Thực đơn chưa có món nào',
        nhanNut: 'Nạp thực đơn mẫu',
        khiBam: () => luu(quay.napThucDonMau),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final mon in vm.tatCa)
          SwitchListTile(
            title: Text(mon.ten),
            subtitle: Text(mon.conHang ? 'Còn hàng' : 'Tạm hết'),
            value: mon.conHang,
            onChanged: (con) => luu(() => quay.datConHang(mon.id, con)),
          ),
      ],
    );
  }
}
