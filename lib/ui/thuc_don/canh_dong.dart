import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:qtu_coffee/ui/thuc_don/loi_chao.dart';

/// Cảnh động vẽ bằng CustomPainter nên nhẹ và nét ở mọi kích thước.
/// Nếu điện thoại bật chế độ giảm chuyển động thì cảnh đứng yên.
class CanhDong extends StatefulWidget {
  const CanhDong({super.key, required this.canh});
  final Canh canh;

  @override
  State<CanhDong> createState() => _CanhDongState();
}

class _CanhDongState extends State<CanhDong>
    with SingleTickerProviderStateMixin {
  // Một vòng 12 giây, chạy từ 0 đến 1 rồi lặp lại
  late final _dong = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
    value: 0.3,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _dong.stop();
    } else if (!_dong.isAnimating) {
      _dong.repeat();
    }
  }

  @override
  void dispose() {
    _dong.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _VeCanh(widget.canh, _dong),
      size: Size.infinite,
    ),
  );
}

class _VeCanh extends CustomPainter {
  _VeCanh(this.canh, this.dong) : super(repaint: dong);
  final Canh canh;
  final Animation<double> dong;

  double get t => dong.value;

  /// Số "ngẫu nhiên" từ 0 đến 1 nhưng cố định theo [i], để hình không nhảy.
  static double _rd(int i, [int loai = 0]) {
    final x = sin(i * 12.9898 + loai * 78.233) * 43758.5453;
    return x - x.floorToDouble();
  }

  /// Dao động từ 0 đến 1, [lan] lần mỗi vòng.
  double _nhip(int lan, [double lech = 0]) =>
      0.5 + 0.5 * sin(2 * pi * (t * lan + lech));

  static const _nen = {
    Canh.sang: [Color(0xFF8C4A2F), Color(0xFFE29A4F)],
    Canh.trua: [Color(0xFF1F6F8B), Color(0xFF5DB1C4)],
    Canh.chieu: [Color(0xFF6B2D4A), Color(0xFFE0703F)],
    Canh.toi: [Color(0xFF141B3C), Color(0xFF3B3266)],
    Canh.sinhNhat: [Color(0xFF7B2D5B), Color(0xFFD9577A)],
    Canh.phaoHoa: [Color(0xFF141433), Color(0xFF4A1F47)],
    Canh.hoaMai: [Color(0xFF9B1C1C), Color(0xFFD0432F)],
    Canh.trungThu: [Color(0xFF1A2148), Color(0xFF5A3A5E)],
    Canh.traiTim: [Color(0xFF8A2846), Color(0xFFD9667F)],
    Canh.giangSinh: [Color(0xFF123A35), Color(0xFF2C6B5B)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _nen[canh]!,
        ).createShader(Offset.zero & size),
    );
    switch (canh) {
      case Canh.sang:
        _matTroi(canvas, Offset(size.width * .82, size.height * .42), 24);
        _may(canvas, size);
      case Canh.trua:
        _matTroi(canvas, Offset(size.width * .84, size.height * .3), 28);
        _may(canvas, size);
      case Canh.chieu:
        _matTroi(canvas, Offset(size.width * .8, size.height * .62), 30);
        _doi(canvas, size);
      case Canh.toi:
        _sao(canvas, size);
        _trangKhuyet(canvas, Offset(size.width * .82, size.height * .36));
      case Canh.sinhNhat:
        _roi(canvas, size, 26, _giayMau);
        _bongBay(canvas, size);
      case Canh.phaoHoa:
        _sao(canvas, size);
        _phaoHoa(canvas, size);
      case Canh.hoaMai:
        _roi(canvas, size, 16, _hoaMai);
      case Canh.trungThu:
        _sao(canvas, size);
        _trangTron(canvas, Offset(size.width * .82, size.height * .36));
        _denLong(canvas, size);
      case Canh.traiTim:
        _traiTimBay(canvas, size);
      case Canh.giangSinh:
        _cayThong(canvas, size);
        _roi(canvas, size, 30, _tuyet);
    }
    if (canh != Canh.giangSinh) _lyCaPhe(canvas, size);
  }

  // ---- Bầu trời ----

  void _matTroi(Canvas canvas, Offset tam, double r) {
    final son = Paint()..color = const Color(0xFFFFE08A);
    canvas.drawCircle(
      tam,
      r * (1.7 + .25 * _nhip(3)),
      Paint()..color = const Color(0x40FFE08A),
    );
    canvas.save();
    canvas.translate(tam.dx, tam.dy);
    canvas.rotate(2 * pi * t / 12); // 12 tia nên quay 1/12 vòng là khớp lại
    for (var i = 0; i < 12; i++) {
      canvas.rotate(pi / 6);
      canvas.drawRRect(
        RRect.fromLTRBR(-1.5, -r * 1.65, 1.5, -r * 1.25, const .circular(2)),
        son,
      );
    }
    canvas.restore();
    canvas.drawCircle(tam, r, son);
  }

  void _may(Canvas canvas, Size size) {
    final son = Paint()..color = const Color(0x8CFFFFFF);
    for (var i = 0; i < 3; i++) {
      final x = ((_rd(i) + t) % 1) * (size.width + 90) - 45;
      final y = size.height * (.12 + .2 * i);
      final k = .6 + .3 * _rd(i, 1);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 60 * k, height: 16 * k),
        son,
      );
      canvas.drawCircle(Offset(x - 8 * k, y - 7 * k), 11 * k, son);
      canvas.drawCircle(Offset(x + 9 * k, y - 5 * k), 8 * k, son);
    }
  }

  void _doi(Canvas canvas, Size size) {
    for (var i = 0; i < 2; i++) {
      final y = size.height * (.72 + .12 * i);
      final duong = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 8) {
        duong.lineTo(x, y + 9 * sin(x / (46 + 14 * i) + i * 2));
      }
      duong.lineTo(size.width, size.height);
      canvas.drawPath(
        duong,
        Paint()..color = Color(i == 0 ? 0xFF7A3546 : 0xFF542338),
      );
    }
    // Đàn chim bay ngang
    final net = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var i = 0; i < 3; i++) {
      final x = t * (size.width + 80) - 60 + i * 16;
      final y = size.height * .16 + (i % 2) * 9;
      final canh = 4 * _nhip(16, i / 3) - 1;
      canvas.drawPath(
        Path()
          ..moveTo(x - 6, y - canh)
          ..quadraticBezierTo(x - 2, y - 3, x, y)
          ..quadraticBezierTo(x + 2, y - 3, x + 6, y - canh),
        net,
      );
    }
  }

  void _sao(Canvas canvas, Size size) {
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset(_rd(i) * size.width, _rd(i, 1) * size.height),
        .8 + _rd(i, 2),
        Paint()
          ..color = Colors.white.withValues(
            alpha: .25 + .7 * _nhip(2 + i % 4, _rd(i, 3)),
          ),
      );
    }
  }

  void _trangKhuyet(Canvas canvas, Offset tam) {
    canvas.drawCircle(
      tam,
      32 + 4 * _nhip(2),
      Paint()..color = const Color(0x22FFF3C4),
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: tam, radius: 22)),
        Path()..addOval(
          Rect.fromCircle(center: tam + const Offset(11, -7), radius: 19),
        ),
      ),
      Paint()..color = const Color(0xFFFFF3C4),
    );
  }

  void _trangTron(Canvas canvas, Offset tam) {
    canvas.drawCircle(
      tam,
      40 + 6 * _nhip(2),
      Paint()..color = const Color(0x33FFE9A8),
    );
    canvas.drawCircle(tam, 29, Paint()..color = const Color(0xFFFFE9A8));
    final vet = Paint()..color = const Color(0x33C79A3B);
    canvas.drawCircle(tam + const Offset(-9, -6), 6, vet);
    canvas.drawCircle(tam + const Offset(8, 8), 4, vet);
  }

  // ---- Vật rơi và bay ----

  /// Vẽ [n] vật rơi từ trên xuống, lắc nhẹ sang hai bên.
  void _roi(
    Canvas canvas,
    Size size,
    int n,
    void Function(Canvas canvas, int i) ve,
  ) {
    for (var i = 0; i < n; i++) {
      final vong = 1 + i % 3; // số lần rơi hết màn trong một vòng 12 giây
      final y = ((_rd(i) + t * vong) % 1) * (size.height + 24) - 12;
      final x = _rd(i, 1) * size.width + 8 * sin(2 * pi * (t * 2 + _rd(i, 2)));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(2 * pi * (t * vong + _rd(i, 3)));
      ve(canvas, i);
      canvas.restore();
    }
  }

  static const _mauVui = [
    Color(0xFFFFD166),
    Color(0xFF7BDFF2),
    Color(0xFFB2F7A8),
    Color(0xFFFFFFFF),
    Color(0xFFFFA9C6),
  ];

  void _giayMau(Canvas canvas, int i) => canvas.drawRect(
    const Rect.fromLTWH(-3, -1.5, 6, 3.5),
    Paint()..color = _mauVui[i % _mauVui.length],
  );

  void _tuyet(Canvas canvas, int i) => canvas.drawCircle(
    Offset.zero,
    1.2 + 1.6 * _rd(i, 4),
    Paint()..color = const Color(0xE6FFFFFF),
  );

  void _hoaMai(Canvas canvas, int i) {
    final canhHoa = Paint()..color = const Color(0xFFFFD54A);
    final r = 3.0 + 2 * _rd(i, 4);
    for (var k = 0; k < 5; k++) {
      canvas.drawCircle(
        Offset.fromDirection(2 * pi * k / 5, r),
        r * .8,
        canhHoa,
      );
    }
    canvas.drawCircle(
      Offset.zero,
      r * .5,
      Paint()..color = const Color(0xFFB5541C),
    );
  }

  void _bongBay(Canvas canvas, Size size) {
    for (var i = 0; i < 3; i++) {
      final tam = Offset(
        size.width * (.7 + .11 * i),
        size.height * (.3 + .08 * (i % 2)) + 7 * _nhip(2, i / 3),
      );
      canvas.drawLine(
        tam + const Offset(0, 17),
        Offset(size.width * .81, size.height),
        Paint()
          ..color = const Color(0x99FFFFFF)
          ..strokeWidth = 1,
      );
      canvas.drawOval(
        Rect.fromCenter(center: tam, width: 27, height: 34),
        Paint()..color = _mauVui[i],
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: tam + const Offset(-6, -8),
          width: 5,
          height: 9,
        ),
        Paint()..color = const Color(0x80FFFFFF),
      );
    }
  }

  void _phaoHoa(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final k = (t * 4 + i / 5) % 1; // tuổi của quả pháo, từ 0 đến 1
      final tam = Offset(
        size.width * (.5 + .45 * _rd(i, 5)),
        size.height * (.15 + .4 * _rd(i, 6)),
      );
      final son = Paint()
        ..color = _mauVui[i].withValues(alpha: 1 - k)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      final r = 38 * Curves.easeOut.transform(k);
      for (var j = 0; j < 14; j++) {
        final huong = 2 * pi * j / 14;
        final roi = Offset(0, 10 * k * k); // tàn pháo rơi xuống dần
        canvas.drawLine(
          tam + Offset.fromDirection(huong, r * .7) + roi,
          tam + Offset.fromDirection(huong, r) + roi,
          son,
        );
      }
    }
  }

  void _traiTimBay(Canvas canvas, Size size) {
    for (var i = 0; i < 14; i++) {
      final len = (_rd(i) + t * (1 + i % 2)) % 1;
      final x =
          size.width * (.35 + .65 * _rd(i, 1)) +
          7 * sin(2 * pi * (t * 3 + _rd(i, 2)));
      final y = size.height * (1.1 - 1.2 * len);
      final r = 4 + 6 * _rd(i, 3);
      canvas.drawPath(
        Path()
          ..moveTo(x, y + r)
          ..cubicTo(
            x - 2 * r,
            y - r * .4,
            x - r * .8,
            y - r * 1.5,
            x,
            y - r * .4,
          )
          ..cubicTo(x + r * .8, y - r * 1.5, x + 2 * r, y - r * .4, x, y + r),
        Paint()..color = Color.fromRGBO(255, 205, 215, .85 * (1 - len) + .1),
      );
    }
  }

  void _denLong(Canvas canvas, Size size) {
    for (var i = 0; i < 4; i++) {
      final len = (_rd(i, 7) + t) % 1;
      final tam = Offset(
        size.width * (.42 + .16 * i) + 5 * sin(2 * pi * (t * 2 + i / 4)),
        size.height * (1.15 - 1.3 * len),
      );
      canvas.drawCircle(tam, 15, Paint()..color = const Color(0x33FFB347));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: tam, width: 13, height: 17),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFFFF7A3D),
      );
      canvas.drawCircle(
        tam + const Offset(0, 2),
        3 + _nhip(20, i / 4),
        Paint()..color = const Color(0xFFFFE9A8),
      );
    }
  }

  void _cayThong(Canvas canvas, Size size) {
    final x = size.width * .82;
    final day = size.height * .9;
    canvas.drawRect(
      Rect.fromLTWH(x - 4, day - 8, 8, 10),
      Paint()..color = const Color(0xFF7A4A32),
    );
    for (var i = 0; i < 3; i++) {
      final y = day - 8 - i * 20;
      final r = 32.0 - i * 7;
      canvas.drawPath(
        Path()
          ..moveTo(x - r, y)
          ..lineTo(x, y - 34)
          ..lineTo(x + r, y)
          ..close(),
        Paint()
          ..color = Color.lerp(
            const Color(0xFF2E8B57),
            const Color(0xFF7CC68D),
            i / 3,
          )!,
      );
    }
    for (var i = 0; i < 9; i++) {
      final hang = i ~/ 3;
      canvas.drawCircle(
        Offset(x + (i % 3 - 1) * (15.0 - hang * 4), day - 15 - hang * 20),
        2.6,
        Paint()
          ..color = _mauVui[i % 5].withValues(
            alpha: .3 + .7 * _nhip(12, i / 9),
          ),
      );
    }
    canvas.drawCircle(
      Offset(x, day - 82),
      5 + _nhip(6),
      Paint()..color = const Color(0xFFFFD166),
    );
  }

  // ---- Ly cà phê bốc khói, có trong hầu hết các cảnh ----

  void _lyCaPhe(Canvas canvas, Size size) {
    final x = size.width * .82;
    final y = size.height * .9;
    final su = Paint()..color = const Color(0xFFFFF6E9);
    canvas.drawCircle(
      Offset(x + 19, y - 15),
      6,
      Paint()
        ..color = su.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        x - 19,
        y - 26,
        x + 19,
        y - 2,
        bottomLeft: const Radius.circular(14),
        bottomRight: const Radius.circular(14),
      ),
      su,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(x - 26, y, x + 26, y + 4, const Radius.circular(2)),
      su,
    );
    for (var i = 0; i < 3; i++) {
      final len = (t * 5 + i / 3) % 1;
      final khoi = Path();
      for (var k = 0; k <= 10; k++) {
        final dy = y - 30 - 16 * len - k * 1.6;
        final dx = x - 10 + i * 10 + 2.5 * sin(k * .6 + len * 6);
        k == 0 ? khoi.moveTo(dx, dy) : khoi.lineTo(dx, dy);
      }
      canvas.drawPath(
        khoi,
        Paint()
          ..color = Colors.white.withValues(alpha: .7 * sin(pi * len))
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.4,
      );
    }
  }

  @override
  bool shouldRepaint(_VeCanh cu) => cu.canh != canh;
}
