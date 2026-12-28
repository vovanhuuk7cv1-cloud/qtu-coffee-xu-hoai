import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/cau_hinh_firebase.dart';
import 'package:qtu_coffee/core/router/app_router.dart';
import 'package:qtu_coffee/core/theme/app_theme.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/dich_vu.dart';
import 'package:qtu_coffee/ui/don_hang/don_hang_provider.dart';
import 'package:qtu_coffee/ui/gio_hang/gio_hang_provider.dart';
import 'package:qtu_coffee/ui/tai_khoan/giao_dien_provider.dart';
import 'package:qtu_coffee/ui/thuc_don/thuc_don_view_model.dart';
import 'package:qtu_coffee/ui/thuc_don/yeu_thich_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final luuTru = await LuuTru.mo(); // mở bộ nhớ máy trước khi vẽ giao diện
  final DichVu dichVu;
  if (CauHinhFirebase.daCauHinh) {
    await Firebase.initializeApp(options: CauHinhFirebase.hienTai);
    dichVu = DichVu.firebase(
      luuTru,
      auth: FirebaseAuth.instance,
      db: FirebaseFirestore.instance,
    );
  } else {
    dichVu = DichVu.thuNghiem(luuTru);
  }
  await dichVu.thongBao.khoiTao();
  runApp(QtuCoffeeApp(dichVu: dichVu));
}

class QtuCoffeeApp extends StatefulWidget {
  const QtuCoffeeApp({super.key, required this.dichVu});
  final DichVu dichVu;

  @override
  State<QtuCoffeeApp> createState() => _QtuCoffeeAppState();
}

class _QtuCoffeeAppState extends State<QtuCoffeeApp> {
  // Tạo một lần duy nhất, không tạo lại mỗi lần build
  late final GoRouter _router = taoRouter(widget.dichVu.phien);

  @override
  void dispose() {
    _router.dispose();
    widget.dichVu.phien.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dv = widget.dichVu;
    return MultiProvider(
      providers: [
        Provider.value(value: dv.thongBao),
        Provider.value(value: dv.quay),
        ChangeNotifierProvider<PhienDangNhap>.value(value: dv.phien),
        ChangeNotifierProvider(create: (_) => GiaoDienProvider(dv.luuTru)),
        ChangeNotifierProvider(create: (_) => ThucDonViewModel(dv.doUong)),
        ChangeNotifierProvider(
          create: (_) => YeuThichProvider(dv.luuTru, dv.phien),
        ),
        ChangeNotifierProvider(
          create: (_) => GioHangProvider(dv.luuTru, dv.phien),
        ),
        ChangeNotifierProvider(
          // Tạo ngay khi mở ứng dụng để kịp báo khi đơn sẵn sàng
          lazy: false,
          create: (_) => DonHangProvider(
            dv.donHang,
            dv.phien,
            khiSanSang: dv.thongBao.baoDonSanSang,
          ),
        ),
      ],
      child: Builder(
        builder: (context) => MaterialApp.router(
          title: 'QTU Coffee xứ Hoài',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.sang,
          darkTheme: AppTheme.toi,
          themeMode: context.watch<GiaoDienProvider>().themeMode,
          routerConfig: _router,
        ),
      ),
    );
  }
}
