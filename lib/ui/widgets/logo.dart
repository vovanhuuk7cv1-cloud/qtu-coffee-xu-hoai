import 'package:material_ui/material_ui.dart';

/// Logo của quán (hình bầu dục, rộng gấp rưỡi chiều cao).
class Logo extends StatelessWidget {
  const Logo({super.key, this.rong = 72});
  final double rong;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/logo.png',
    width: rong,
    filterQuality: FilterQuality.medium,
    semanticLabel: 'Logo quán',
  );
}
