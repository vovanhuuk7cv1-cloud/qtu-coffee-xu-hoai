import 'package:go_router/go_router.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/ui/don_hang/man_hinh_chi_tiet_don.dart';
import 'package:qtu_coffee/ui/don_hang/man_hinh_lich_su.dart';
import 'package:qtu_coffee/ui/don_hang/man_hinh_quay.dart';
import 'package:qtu_coffee/ui/gio_hang/man_hinh_dat_hang.dart';
import 'package:qtu_coffee/ui/gio_hang/man_hinh_dat_don.dart';
import 'package:qtu_coffee/ui/khung_chinh.dart';
import 'package:qtu_coffee/ui/tai_khoan/man_hinh_dang_ky.dart';
import 'package:qtu_coffee/ui/tai_khoan/man_hinh_dang_nhap.dart';
import 'package:qtu_coffee/ui/tai_khoan/man_hinh_tai_khoan.dart';
import 'package:qtu_coffee/ui/thuc_don/man_hinh_chi_tiet.dart';
import 'package:qtu_coffee/ui/thuc_don/man_hinh_thuc_don.dart';
import 'package:qtu_coffee/ui/thuc_don/man_hinh_yeu_thich.dart';

/// Cấu hình đường dẫn. Mọi màn hình đều cần đăng nhập, trừ hai màn hình
/// đăng nhập và đăng ký.
GoRouter taoRouter(PhienDangNhap phien) => GoRouter(
  initialLocation: '/thuc-don',
  refreshListenable: phien, // đăng nhập / đăng xuất thì kiểm tra lại redirect
  redirect: (context, state) {
    final oTrangDangNhap =
        state.matchedLocation == '/dang-nhap' ||
        state.matchedLocation == '/dang-ky';
    if (!phien.daDangNhap) return oTrangDangNhap ? null : '/dang-nhap';
    // Khách gõ thẳng đường dẫn của quầy thì đưa về thực đơn
    if (state.matchedLocation == '/quay' && !phien.laNhanVien) {
      return '/thuc-don';
    }
    return oTrangDangNhap ? '/thuc-don' : null;
  },
  routes: [
    GoRoute(path: '/', redirect: (_, _) => '/thuc-don'),
    GoRoute(path: '/dang-nhap', builder: (_, _) => const ManHinhDangNhap()),
    GoRoute(path: '/dang-ky', builder: (_, _) => const ManHinhDangKy()),

    // Bốn thẻ dưới thanh điều hướng, mỗi thẻ giữ nguyên trạng thái riêng
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => KhungChinh(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/thuc-don',
              builder: (_, _) => const ManHinhThucDon(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/dat-don', builder: (_, _) => const ManHinhDatDon()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/lich-su', builder: (_, _) => const ManHinhLichSu()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tai-khoan',
              builder: (_, _) => const ManHinhTaiKhoan(),
            ),
          ],
        ),
      ],
    ),

    // Các màn hình mở đè lên, không có thanh điều hướng
    GoRoute(
      path: '/mon/:id',
      builder: (_, state) => ManHinhChiTiet(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/dat-don/:loai',
      // Gõ sai loại đơn trên thanh địa chỉ thì quay về trang chọn
      redirect: (_, state) =>
          LoaiDon.values.asNameMap().containsKey(state.pathParameters['loai'])
          ? null
          : '/dat-don',
      builder: (_, state) => ManHinhDatHang(
        loai: LoaiDon.values.byName(state.pathParameters['loai']!),
      ),
    ),
    GoRoute(path: '/quay', builder: (_, _) => const ManHinhQuay()),
    GoRoute(path: '/yeu-thich', builder: (_, _) => const ManHinhYeuThich()),
    GoRoute(
      path: '/don/:ma',
      builder: (_, state) => ManHinhChiTietDon(ma: state.pathParameters['ma']!),
    ),
  ],
);
