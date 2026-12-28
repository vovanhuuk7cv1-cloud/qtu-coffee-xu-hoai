import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/data/models/do_uong.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/ui/thuc_don/bieu_ngu.dart';
import 'package:qtu_coffee/ui/thuc_don/thuc_don_view_model.dart';
import 'package:qtu_coffee/ui/widgets/logo.dart';
import 'package:qtu_coffee/ui/widgets/the_do_uong.dart';
import 'package:qtu_coffee/ui/widgets/thong_bao_trong.dart';

/// Màn hình Thực đơn: biểu ngữ chào, ô tìm kiếm, bộ lọc và danh sách món.
class ManHinhThucDon extends StatelessWidget {
  const ManHinhThucDon({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ThucDonViewModel>();
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: vm.taiThucDon, // kéo xuống để tải lại
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const _DauTrang(),
              const SizedBox(height: 24),
              const BieuNgu(),
              const SizedBox(height: 20),
              TextField(
                onChanged: vm.timKiem,
                decoration: const InputDecoration(
                  hintText: 'Tìm thức uống...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 20),
              _TieuDe(soMon: vm.danhSach.length),
              const SizedBox(height: 12),
              _BoLoc(dangChon: vm.danhMucChon, khiChon: vm.chonDanhMuc),
              const SizedBox(height: 16),
              ..._noiDung(vm),
            ],
          ),
        ),
      ),
    );
  }

  /// Phần danh sách thay đổi theo trạng thái tải dữ liệu.
  List<Widget> _noiDung(ThucDonViewModel vm) => switch (vm.trangThai) {
    TrangThaiTai.dangTai => const [
      Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      ),
    ],
    TrangThaiTai.loi => [
      ThongBaoTrong(
        bieuTuong: Icons.wifi_off,
        tieuDe: 'Không tải được thực đơn',
        nhanNut: 'Thử lại',
        khiBam: vm.taiThucDon,
      ),
    ],
    TrangThaiTai.thanhCong when vm.tatCa.isEmpty => const [
      ThongBaoTrong(
        bieuTuong: Icons.menu_book_outlined,
        tieuDe: 'Quầy chưa đăng thực đơn',
      ),
    ],
    TrangThaiTai.thanhCong when vm.danhSach.isEmpty => const [
      ThongBaoTrong(
        bieuTuong: Icons.search_off,
        tieuDe: 'Không có món phù hợp',
        moTa: 'Bạn thử từ khóa khác hoặc chọn Tất cả nhé.',
      ),
    ],
    TrangThaiTai.thanhCong => [
      for (final mon in vm.danhSach)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TheDoUong(mon: mon),
        ),
    ],
  };
}

class _DauTrang extends StatelessWidget {
  const _DauTrang();

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme;
    final chu = Theme.of(context).textTheme;
    final hoTen = context.watch<PhienDangNhap>().hoTen;
    return Row(
      children: [
        const Logo(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'QTU COFFEE XỨ HOÀI',
                style: chu.labelLarge?.copyWith(
                  color: mau.primary,
                  letterSpacing: .8,
                ),
              ),
              Text(
                'Chào, $hoTen',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: chu.titleMedium?.copyWith(
                  color: mau.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        IconButton.filled(
          tooltip: 'Đặt đơn',
          style: IconButton.styleFrom(
            backgroundColor: mau.primaryContainer,
            foregroundColor: mau.onPrimaryContainer,
            fixedSize: const Size(48, 48),
          ),
          onPressed: () => context.go('/dat-don'),
          icon: const Icon(Icons.shopping_bag_outlined),
        ),
      ],
    );
  }
}

class _TieuDe extends StatelessWidget {
  const _TieuDe({required this.soMon});
  final int soMon;

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            'Thực đơn',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: mau.primary, fontWeight: FontWeight.bold),
          ),
        ),
        Text('$soMon món', style: TextStyle(color: mau.onSurfaceVariant)),
      ],
    );
  }
}

class _BoLoc extends StatelessWidget {
  const _BoLoc({required this.dangChon, required this.khiChon});
  final DanhMuc? dangChon;
  final ValueChanged<DanhMuc?> khiChon;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final dm in [null, ...DanhMuc.values]) // null là "Tất cả"
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: FilterChip(
              label: Text(dm?.tenHienThi ?? 'Tất cả'),
              selected: dm == dangChon,
              onSelected: (_) => khiChon(dm),
            ),
          ),
      ],
    ),
  );
}
