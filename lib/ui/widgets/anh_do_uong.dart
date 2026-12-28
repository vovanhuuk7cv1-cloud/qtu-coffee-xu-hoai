import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/data/models/do_uong.dart';

/// Ảnh vuông bo góc của món.
class AnhDoUong extends StatelessWidget {
  const AnhDoUong({super.key, required this.mon, this.kichThuoc = 100});
  final DoUong mon;
  final double kichThuoc;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(kichThuoc * 0.18),
    child: Image.asset(
      mon.hinhAnh,
      width: kichThuoc,
      height: kichThuoc,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      // Món chưa có ảnh thì hiện biểu tượng thay thế
      errorBuilder: (_, _, _) => Container(
        width: kichThuoc,
        height: kichThuoc,
        color: Theme.of(context).colorScheme.secondaryContainer,
        child: Icon(Icons.coffee_outlined, size: kichThuoc * 0.45),
      ),
    ),
  );
}
