import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/kiem_tra.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/ui/tai_khoan/o_mat_khau.dart';
import 'package:qtu_coffee/ui/widgets/logo.dart';

class ManHinhDangNhap extends StatefulWidget {
  const ManHinhDangNhap({super.key});

  @override
  State<ManHinhDangNhap> createState() => _ManHinhDangNhapState();
}

class _ManHinhDangNhapState extends State<ManHinhDangNhap> {
  final _formKey = GlobalKey<FormState>();
  final _tenDangNhap = TextEditingController();
  final _matKhau = TextEditingController();
  bool _dangXuLy = false;
  String? _loi;

  @override
  void dispose() {
    _tenDangNhap.dispose();
    _matKhau.dispose();
    super.dispose();
  }

  Future<void> _dangNhap() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _dangXuLy = true;
      _loi = null;
    });
    try {
      // Thành công thì go_router tự chuyển sang Thực đơn (xem app_router.dart)
      await context.read<PhienDangNhap>().dangNhap(
        _tenDangNhap.text,
        _matKhau.text,
      );
    } on LoiXacThuc catch (e) {
      if (mounted) setState(() => _loi = e.thongBao);
    } finally {
      if (mounted) setState(() => _dangXuLy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chu = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 40),
              const Center(child: Logo(rong: 190)),
              const SizedBox(height: 16),
              Text(
                'QTU Coffee xứ Hoài',
                textAlign: TextAlign.center,
                style: chu.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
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
                onPressed: _dangXuLy ? null : _dangNhap,
                child: Text(_dangXuLy ? 'Đang xử lý...' : 'Đăng nhập'),
              ),
              TextButton(
                onPressed: () => context.push('/dang-ky'),
                child: const Text('Chưa có tài khoản? Đăng ký'),
              ),
              if (context.read<PhienDangNhap>().laThuNghiem)
                Text(
                  'Bản thử nghiệm: tài khoản chỉ lưu trên máy này.',
                  textAlign: TextAlign.center,
                  style: chu.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
