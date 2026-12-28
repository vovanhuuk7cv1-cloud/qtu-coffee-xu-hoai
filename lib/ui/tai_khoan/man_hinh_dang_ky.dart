import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/dinh_dang.dart';
import 'package:qtu_coffee/core/utils/kiem_tra.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/ui/tai_khoan/o_mat_khau.dart';
import 'package:qtu_coffee/ui/tai_khoan/o_ngay_sinh.dart';

class ManHinhDangKy extends StatefulWidget {
  const ManHinhDangKy({super.key});

  @override
  State<ManHinhDangKy> createState() => _ManHinhDangKyState();
}

class _ManHinhDangKyState extends State<ManHinhDangKy> {
  final _formKey = GlobalKey<FormState>();
  final _tenDangNhap = TextEditingController();
  final _hoTen = TextEditingController();
  final _ngaySinh = TextEditingController();
  final _matKhau = TextEditingController();
  bool _dangXuLy = false;
  String? _loi;

  @override
  void dispose() {
    _tenDangNhap.dispose();
    _hoTen.dispose();
    _ngaySinh.dispose();
    _matKhau.dispose();
    super.dispose();
  }

  Future<void> _dangKy() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _dangXuLy = true;
      _loi = null;
    });
    try {
      // Thành công thì go_router tự chuyển sang Thực đơn (xem app_router.dart)
      await context.read<PhienDangNhap>().dangKy(
        ThongTinDangKy(
          tenDangNhap: _tenDangNhap.text,
          hoTen: _hoTen.text,
          ngaySinh: docNgay(_ngaySinh.text)!,
          matKhau: _matKhau.text,
        ),
      );
    } on LoiXacThuc catch (e) {
      if (mounted) setState(() => _loi = e.thongBao);
    } finally {
      if (mounted) setState(() => _dangXuLy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Đăng ký')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextFormField(
            controller: _tenDangNhap,
            validator: KiemTra.tenDangNhap,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Tên đăng nhập',
              prefixIcon: Icon(Icons.alternate_email),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _hoTen,
            validator: KiemTra.hoTen,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Họ tên',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          ONgaySinh(controller: _ngaySinh),
          const SizedBox(height: 16),
          OMatKhau(controller: _matKhau),
          const SizedBox(height: 24),
          if (_loi != null) ...[
            Text(
              _loi!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _dangXuLy ? null : _dangKy,
            child: Text(_dangXuLy ? 'Đang xử lý...' : 'Tạo tài khoản'),
          ),
        ],
      ),
    ),
  );
}
