import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/data/services/luu_tru.dart';

/// Nhớ lựa chọn chế độ tối của người dùng.
class GiaoDienProvider extends ChangeNotifier {
  GiaoDienProvider(this._luuTru);
  static const _khoa = 'cheDoToi';
  final LuuTru _luuTru;

  bool get cheDoToi => _luuTru.docChuoi(_khoa) == 'co';
  ThemeMode get themeMode => cheDoToi ? ThemeMode.dark : ThemeMode.light;

  void datCheDoToi(bool bat) {
    _luuTru.ghiChuoi(_khoa, bat ? 'co' : 'khong');
    notifyListeners();
  }
}
