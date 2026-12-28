import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Lưu dữ liệu trên máy bằng shared_preferences (dạng khóa - giá trị).
/// Danh sách đối tượng được đổi sang chuỗi JSON trước khi lưu.
class LuuTru {
  LuuTru(this._prefs);
  final SharedPreferences _prefs;

  static Future<LuuTru> mo() async =>
      LuuTru(await SharedPreferences.getInstance());

  String? docChuoi(String khoa) => _prefs.getString(khoa);
  Future<void> ghiChuoi(String khoa, String giaTri) =>
      _prefs.setString(khoa, giaTri);
  Future<void> xoa(String khoa) => _prefs.remove(khoa);

  List<String> docCacChuoi(String khoa) => _prefs.getStringList(khoa) ?? [];
  Future<void> ghiCacChuoi(String khoa, List<String> ds) =>
      _prefs.setStringList(khoa, ds);

  List<T> docDanhSach<T>(String khoa, T Function(Map<String, dynamic>) tuJson) {
    final chuoi = _prefs.getString(khoa);
    if (chuoi == null) return [];
    try {
      return (jsonDecode(chuoi) as List)
          .map((e) => tuJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Dữ liệu cũ sai định dạng (vd. sau khi sửa model): coi như chưa có.
      return [];
    }
  }

  Future<void> ghiDanhSach(String khoa, List<Map<String, dynamic>> ds) =>
      _prefs.setString(khoa, jsonEncode(ds));
}
