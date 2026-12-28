import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qtu_coffee/data/services/cai_dat_may.dart';
import 'package:qtu_coffee/ui/gio_hang/ma_ban.dart';

/// Mở camera quét mã QR trên bàn; đóng lại và trả về số bàn khi quét được.
class ManHinhQuetBan extends StatefulWidget {
  const ManHinhQuetBan({super.key});

  @override
  State<ManHinhQuetBan> createState() => _ManHinhQuetBanState();
}

class _ManHinhQuetBanState extends State<ManHinhQuetBan> {
  bool _daXong = false; // camera báo nhiều lần cho cùng một mã
  bool _saiMa = false;

  void _nhanMa(BarcodeCapture kq) {
    if (_daXong) return;
    for (final ma in kq.barcodes) {
      final soBan = docMaBan(ma.rawValue);
      if (soBan != null) {
        _daXong = true;
        Navigator.pop(context, soBan);
        return;
      }
    }
    if (kq.barcodes.isNotEmpty && !_saiMa) setState(() => _saiMa = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Quét mã QR trên bàn')),
    body: Column(
      children: [
        Expanded(
          child: MobileScanner(
            onDetect: _nhanMa,
            errorBuilder: (_, loi) => _LoiCamera(
              thieuQuyen:
                  loi.errorCode == MobileScannerErrorCode.permissionDenied,
            ),
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.all(20),
          child: Text(
            _saiMa
                ? 'Đây không phải mã bàn của quán, bạn thử mã khác nhé.'
                : 'Đưa mã QR trên bàn vào giữa khung hình.',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}

/// Hiện khi không mở được camera; luôn có lối quay lại để nhập số bàn.
class _LoiCamera extends StatelessWidget {
  const _LoiCamera({required this.thieuQuyen});
  final bool thieuQuyen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          thieuQuyen
              ? 'Ứng dụng chưa được dùng camera. Bạn mở Cài đặt, bật quyền '
                    'Máy ảnh, rồi quay lại quét lần nữa.'
              : 'Không mở được camera.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        if (thieuQuyen && CaiDatMay.hoTro)
          const FilledButton(
            onPressed: CaiDatMay.mo,
            child: Text('Mở Cài đặt'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Nhập số bàn'),
        ),
      ],
    ),
  );
}
