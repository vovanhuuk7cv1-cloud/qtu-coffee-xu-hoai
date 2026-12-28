import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/ui/tai_khoan/giao_dien_provider.dart';

class ManHinhTaiKhoan extends StatelessWidget {
  const ManHinhTaiKhoan({super.key});

  @override
  Widget build(BuildContext context) {
    final phien = context.watch<PhienDangNhap>();
    final ngaySinh = phien.ngaySinh;
    final giaoDien = context.watch<GiaoDienProvider>();
    final mau = Theme.of(context).colorScheme;
    final chuCai = phien.hoTen.isEmpty ? '?' : phien.hoTen[0].toUpperCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: mau.primaryContainer,
                foregroundColor: mau.onPrimaryContainer,
                child: Text(chuCai),
              ),
              title: Text(phien.hoTen),
              subtitle: Text(
                'Tên đăng nhập: ${phien.tenDangNhap}${ngaySinh == null ? '' : '\nNgày sinh: ${dinhDangNgay(ngaySinh)}'}',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                if (phien.laNhanVien)
                  ListTile(
                    leading: const Icon(Icons.storefront_outlined),
                    title: const Text('Quầy pha chế'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/quay'),
                  ),
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: const Text('Món yêu thích'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/yeu-thich'),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Chế độ tối'),
                  value: giaoDien.cheDoToi,
                  onChanged: giaoDien.datCheDoToi,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: phien.dangXuat,
            icon: const Icon(Icons.logout),
            label: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}
