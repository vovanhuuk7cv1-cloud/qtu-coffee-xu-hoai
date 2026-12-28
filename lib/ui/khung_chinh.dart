import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/ui/gio_hang/gio_hang_provider.dart';

/// Khung chung của bốn thẻ, có thanh điều hướng ở dưới.
class KhungChinh extends StatelessWidget {
  const KhungChinh({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final soMon = context.watch<GioHangProvider>().tongSoLuong;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Bấm lại thẻ đang mở thì quay về đầu thẻ đó
        onDestinationSelected: (i) {
          // Ẩn thông báo cũ để không che nút ở thẻ vừa mở
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.coffee_outlined),
            selectedIcon: Icon(Icons.coffee),
            label: 'Thực đơn',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: soMon > 0,
              label: Text('$soMon'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: soMon > 0,
              label: Text('$soMon'),
              child: const Icon(Icons.shopping_bag),
            ),
            label: 'Đặt đơn',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Lịch sử',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Tài khoản',
          ),
        ],
      ),
    );
  }
}
