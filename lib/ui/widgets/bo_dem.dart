import 'package:material_ui/material_ui.dart';

/// Nút trừ, số lượng, nút cộng. khiGiam = null thì nút trừ bị khóa.
class BoDem extends StatelessWidget {
  const BoDem({
    super.key,
    required this.soLuong,
    required this.khiGiam,
    required this.khiTang,
  });

  final int soLuong;
  final VoidCallback? khiGiam;
  final VoidCallback? khiTang;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Giảm',
        onPressed: khiGiam,
        icon: const Icon(Icons.remove_circle_outline),
      ),
      SizedBox(
        width: 28,
        child: Text(
          '$soLuong',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      IconButton(
        tooltip: 'Tăng',
        onPressed: khiTang,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ],
  );
}
