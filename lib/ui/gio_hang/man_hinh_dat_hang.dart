import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qtu_coffee/core/utils/kiem_tra.dart';
import 'package:qtu_coffee/core/utils/sinh_nhat.dart';
import 'package:qtu_coffee/data/models/don_hang.dart';
import 'package:qtu_coffee/data/services/phien_dang_nhap.dart';
import 'package:qtu_coffee/ui/don_hang/don_hang_provider.dart';
import 'package:qtu_coffee/ui/gio_hang/dong_mon.dart';
import 'package:qtu_coffee/ui/gio_hang/gio_hang_provider.dart';
import 'package:qtu_coffee/ui/gio_hang/man_hinh_quet_ban.dart';
import 'package:qtu_coffee/ui/widgets/bang_tien.dart';
import 'package:qtu_coffee/ui/widgets/thong_bao_trong.dart';
import 'package:qtu_coffee/ui/widgets/thu_lam.dart';

/// Điền thông tin và hoàn thành đơn. Các ô nhập thay đổi theo [loai].
class ManHinhDatHang extends StatefulWidget {
  const ManHinhDatHang({super.key, required this.loai});
  final LoaiDon loai;

  @override
  State<ManHinhDatHang> createState() => _ManHinhDatHangState();
}

class _ManHinhDatHangState extends State<ManHinhDatHang> {
  final _formKey = GlobalKey<FormState>();
  final _diaChi = TextEditingController();
  final _dienThoai = TextEditingController();
  final _nguoiNhan = TextEditingController();
  final _soBan = TextEditingController();
  bool _dangGui = false; // khóa nút để không gửi hai lần

  @override
  void initState() {
    super.initState();
    _nguoiNhan.text = context.read<PhienDangNhap>().hoTen;
    // Điền sẵn theo đơn giao gần nhất
    final donCu = context
        .read<DonHangProvider>()
        .danhSach
        .where((d) => d.loai == LoaiDon.giaoTanNoi)
        .firstOrNull;
    if (donCu != null) {
      _diaChi.text = donCu.diaChi;
      _dienThoai.text = donCu.soDienThoai;
      _nguoiNhan.text = donCu.nguoiNhan;
    }
  }

  @override
  void dispose() {
    _diaChi.dispose();
    _dienThoai.dispose();
    _nguoiNhan.dispose();
    _soBan.dispose();
    super.dispose();
  }

  Future<void> _quetBan() async {
    final soBan = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ManHinhQuetBan()),
    );
    if (soBan != null && mounted) setState(() => _soBan.text = soBan);
  }

  Future<void> _hoanThanh() async {
    if (!_formKey.currentState!.validate()) return;
    final thanhToan = await showModalBottomSheet<HinhThucThanhToan>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _ChonThanhToan(),
    );
    if (thanhToan == null || !mounted) return; // khách đóng bảng chọn

    final gio = context.read<GioHangProvider>();
    final donHang = context.read<DonHangProvider>();
    final giao = widget.loai == LoaiDon.giaoTanNoi;
    setState(() => _dangGui = true);
    late DonHang don;
    final thanhCong = await thuLam(context, () async {
      don = await donHang.datMon(
        cacMuc: gio.cacMuc,
        loai: widget.loai,
        thanhToan: thanhToan,
        nguoiNhan: giao
            ? _nguoiNhan.text.trim()
            : context.read<PhienDangNhap>().hoTen,
        soDienThoai: giao ? _dienThoai.text.trim() : '',
        diaChi: giao ? _diaChi.text.trim() : '',
        soBan: widget.loai == LoaiDon.taiBan ? _soBan.text.trim() : '',
      );
    }, loi: 'Chưa gửi được đơn, bạn kiểm tra mạng rồi thử lại nhé');
    if (thanhCong) gio.lamTrong();
    if (!mounted) return;
    setState(() => _dangGui = false);
    if (!thanhCong) return;
    // Về thẻ Lịch sử rồi mở đơn vừa đặt, để nút quay lại không về form này
    context.go('/lich-su');
    context.push('/don/${don.ma}');
  }

  @override
  Widget build(BuildContext context) {
    final gio = context.watch<GioHangProvider>();
    if (gio.rong) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.loai.nhan)),
        body: ThongBaoTrong(
          bieuTuong: Icons.local_cafe_outlined,
          tieuDe: 'Bạn chưa chọn món nào',
          nhanNut: 'Xem thực đơn',
          khiBam: () => context.go('/thuc-don'),
        ),
      );
    }
    final sinhNhat = laSinhNhat(
      context.watch<PhienDangNhap>().ngaySinh,
      DateTime.now(),
    );
    final chu = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.loai.nhan)),
      body: Form(
        key: _formKey,
        // Không dùng ListView vì ListView hủy các ô nhập khi cuộn khuất,
        // khiến Form bỏ sót khi kiểm tra
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...switch (widget.loai) {
                LoaiDon.giaoTanNoi => _oGiaoHang(),
                LoaiDon.nhanTaiQuay => const <Widget>[],
                LoaiDon.taiBan => _oTaiBan(),
              },
              Text('Danh sách món', style: chu.titleMedium),
              const SizedBox(height: 12),
              for (final muc in gio.cacMuc)
                Padding(
                  key: ValueKey(muc.khoa), // giữ đúng ô ghi chú khi xóa món
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DongMon(muc: muc),
                ),
              const SizedBox(height: 8),
              BangTien(
                tamTinh: gio.tongTien,
                giamGia: tinhGiamGia(gio.tongTien, sinhNhat: sinhNhat),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _dangGui ? null : _hoanThanh,
                child: Text(_dangGui ? 'Đang gửi...' : 'Hoàn thành đơn'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _oGiaoHang() => [
    TextFormField(
      controller: _diaChi,
      validator: KiemTra.diaChi,
      decoration: const InputDecoration(
        labelText: 'Địa chỉ giao',
        prefixIcon: Icon(Icons.location_on_outlined),
      ),
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _dienThoai,
      validator: KiemTra.soDienThoai,
      keyboardType: TextInputType.phone,
      decoration: const InputDecoration(
        labelText: 'Số điện thoại nhận',
        prefixIcon: Icon(Icons.phone_outlined),
      ),
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _nguoiNhan,
      validator: KiemTra.hoTen,
      decoration: const InputDecoration(
        labelText: 'Tên người nhận',
        prefixIcon: Icon(Icons.person_outline),
      ),
    ),
    const SizedBox(height: 24),
  ];

  List<Widget> _oTaiBan() => [
    FilledButton.tonalIcon(
      onPressed: _quetBan,
      icon: const Icon(Icons.qr_code_scanner),
      label: const Text('Quét mã QR trên bàn'),
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _soBan,
      keyboardType: TextInputType.number,
      validator: (s) => (int.tryParse((s ?? '').trim()) ?? 0) > 0
          ? null
          : 'Bạn quét mã trên bàn hoặc nhập số bàn nhé',
      decoration: const InputDecoration(
        labelText: 'Số bàn',
        helperText: 'Tự điền khi quét. Không quét được thì bạn nhập tay.',
        prefixIcon: Icon(Icons.table_restaurant_outlined),
      ),
    ),
    const SizedBox(height: 24),
  ];
}

/// Bảng chọn hình thức thanh toán, hiện từ dưới lên.
class _ChonThanhToan extends StatelessWidget {
  const _ChonThanhToan();

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Chọn hình thức thanh toán',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final h in HinhThucThanhToan.values)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            leading: Icon(switch (h) {
              HinhThucThanhToan.qr => Icons.qr_code_2,
              HinhThucThanhToan.tienMat => Icons.payments_outlined,
            }),
            title: Text(h.nhan),
            onTap: () => Navigator.pop(context, h),
          ),
        const SizedBox(height: 12),
      ],
    ),
  );
}
