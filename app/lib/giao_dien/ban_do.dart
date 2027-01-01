import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Bảng màu riêng của Nối Hình: bản đồ kênh rạch - nền giấy, dòng nước, tuyến ghe nhiều màu, bến ghé.
class MauTau {
  const MauTau._({required this.nen, required this.vach, required this.chu, required this.bien, required this.vienBien, required this.tuyenTat, required this.nuoc, required this.song});
  final Color nen, vach, chu;

  /// Dòng kênh ở nền và gợn sóng trên đó.
  final Color nuoc, song;

  /// Mặt và viền của biển ga; tuyến chưa mở.
  final Color bien, vienBien, tuyenTat;

  static const muc = Color(0xFF1A1D26);

  /// Nút chính: chữ trắng 5,3:1.
  static const doDam = Color(0xFFC9342A);
  static const xanhBien = Color(0xFF064A81);
  static const tuyen = [Color(0xFFE2483D), Color(0xFF1E7BE0), Color(0xFF1E9E62), Color(0xFFF0A818), Color(0xFF9257DB)];

  static const _sang = MauTau._(
    nen: Color(0xFFF3EFE6),
    vach: Color(0xFFE6DFD0),
    chu: muc,
    bien: Color(0xFFFFFDF8),
    vienBien: Color(0xFF1A1D26),
    tuyenTat: Color(0xFFBDB6A6),
    nuoc: Color(0xFFD3E7E4),
    song: Color(0xFFB4D5D1),
  );
  static const _toi = MauTau._(
    nen: Color(0xFF12151C),
    vach: Color(0xFF1C212C),
    chu: Color(0xFFF3EFE6),
    bien: Color(0xFF1E2430),
    vienBien: Color(0xFF8792A8),
    tuyenTat: Color(0xFF454D5E),
    nuoc: Color(0xFF142A33),
    song: Color(0xFF214250),
  );

  static MauTau cua(BuildContext context) => Theme.of(context).brightness == Brightness.light ? _sang : _toi;
}

/// Đường gấp khúc có góc bo, như tuyến trên bản đồ tàu điện.
Path duongTuyen(List<Offset> d, double bo) {
  final p = Path()..moveTo(d.first.dx, d.first.dy);
  for (var i = 1; i < d.length - 1; i++) {
    final a = d[i - 1], b = d[i], c = d[i + 1];
    final r = min(bo, min((b - a).distance, (c - b).distance) / 2);
    if (r <= 0) continue;
    final v = b + (a - b) / (a - b).distance * r, n = b + (c - b) / (c - b).distance * r;
    p
      ..lineTo(v.dx, v.dy)
      ..quadraticBezierTo(b.dx, b.dy, n.dx, n.dy);
  }
  return p..lineTo(d.last.dx, d.last.dy);
}

Paint butTuyen(Color mau, double day) => Paint()
  ..color = mau
  ..style = PaintingStyle.stroke
  ..strokeWidth = day
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Ga: vòng tròn trắng viền màu tuyến.
void veGa(Canvas c, Offset o, double r, Color vien, {Color ruot = Colors.white}) {
  c
    ..drawCircle(o, r, Paint()..color = vien)
    ..drawCircle(o, r * 0.58, Paint()..color = ruot);
}

/// Ghe nhìn từ trên xuống: thân gỗ nhọn hai đầu, mui màu tuyến. [dai] là chiều dài, [goc] là hướng mũi.
void veGhe(Canvas c, Offset o, double goc, double dai, Color mui, double mo) {
  final a = dai / 2, b = dai * 0.24;
  Path than(double k) => Path()
    ..moveTo(a * k, 0)
    ..cubicTo(a * 0.45 * k, -b * 1.15 * k, -a * 0.5 * k, -b * 1.15 * k, -a * k, 0)
    ..cubicTo(-a * 0.5 * k, b * 1.15 * k, a * 0.45 * k, b * 1.15 * k, a * k, 0)
    ..close();
  c
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(goc)
    ..drawPath(than(1.14), Paint()..color = Colors.white.withValues(alpha: mo))
    ..drawPath(than(1), Paint()..color = const Color(0xFF6B3F1D).withValues(alpha: mo))
    ..drawPath(than(0.78), Paint()..color = const Color(0xFFD9A465).withValues(alpha: mo))
    ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(-a * 0.12, 0), width: a * 0.8, height: b * 1.5), Radius.circular(b * 0.4)), Paint()..color = mui.withValues(alpha: mo))
    ..drawLine(Offset(-a * 0.45, 0), Offset(a * 0.2, 0), butTuyen(Colors.white.withValues(alpha: 0.6 * mo), max(1, b * 0.16)))
    ..restore();
}

class _VeNen extends CustomPainter {
  _VeNen(this.mau);
  final MauTau mau;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = mau.nen);
    final w = s.width, h = s.height;
    final kenh = [
      duongTuyen([Offset(-40, h * 0.18), Offset(w * 0.3, h * 0.18), Offset(w * 0.3, h * 0.52), Offset(w + 40, h * 0.52)], 90),
      duongTuyen([Offset(w * 0.78, -40), Offset(w * 0.78, h * 0.34), Offset(w * 0.12, h * 0.34), Offset(w * 0.12, h + 40)], 90),
      duongTuyen([Offset(-40, h * 0.78), Offset(w * 0.6, h * 0.78), Offset(w * 0.6, h + 40)], 90),
    ];
    // Bờ trước, nước sau: chỗ các kênh gặp nhau thành một mặt nước liền.
    for (final d in kenh) {
      canvas.drawPath(d, butTuyen(mau.vach, 62));
    }
    for (final d in kenh) {
      canvas.drawPath(d, butTuyen(mau.nuoc, 50));
    }
    final song = butTuyen(mau.song, 2);
    for (final d in kenh) {
      for (final m in d.computeMetrics()) {
        for (var x = 20.0, i = 0; x < m.length; x += 46, i++) {
          final t = m.getTangentForOffset(x);
          if (t == null) continue;
          final o = t.position + Offset(-t.vector.dy, t.vector.dx) * ((i % 3 - 1) * 13.0);
          canvas.drawPath(
            Path()
              ..moveTo(o.dx - 9, o.dy)
              ..quadraticBezierTo(o.dx - 4.5, o.dy - 4, o.dx, o.dy)
              ..quadraticBezierTo(o.dx + 4.5, o.dy + 4, o.dx + 9, o.dy),
            song,
          );
        }
      }
    }
    for (final (x, y, k) in const [(0.3, 0.42, 1.0), (0.78, 0.27, 1.2), (0.12, 0.66, 1.1), (0.42, 0.78, 0.9), (0.86, 0.52, 1.0)]) {
      _lucBinh(canvas, Offset(w * x, h * y), 11.0 * k);
    }
  }

  /// Cụm lục bình: lá tròn xếp quanh, bông tím ở giữa; hoà vào màu nước để không tranh chỗ với ô hình.
  void _lucBinh(Canvas canvas, Offset o, double r) {
    final la = Color.lerp(mau.nuoc, const Color(0xFF4E8F57), 0.5)!, gan = Color.lerp(mau.nuoc, const Color(0xFF2F6B3B), 0.55)!;
    for (var i = 0; i < 6; i++) {
      final g = i * pi / 3 + 0.3, c = o + Offset(cos(g), sin(g)) * r * 1.15;
      canvas
        ..drawOval(Rect.fromCenter(center: c, width: r * 1.5, height: r * 1.3), Paint()..color = la)
        ..drawLine(o, c + Offset(cos(g), sin(g)) * r * 0.4, butTuyen(gan, 1.4));
    }
    final bong = Paint()..color = Color.lerp(mau.nuoc, const Color(0xFF9257DB), 0.55)!;
    for (var i = 0; i < 5; i++) {
      final g = i * 2 * pi / 5;
      canvas.drawCircle(o + Offset(cos(g), sin(g)) * r * 0.36, r * 0.32, bong);
    }
    canvas.drawCircle(o, r * 0.2, Paint()..color = Color.lerp(mau.nuoc, const Color(0xFFF0A818), 0.8)!);
  }

  @override
  bool shouldRepaint(_VeNen cu) => cu.mau != mau;
}

class NenBanDo extends StatelessWidget {
  const NenBanDo({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: (Theme.of(context).brightness == Brightness.light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
            .copyWith(statusBarColor: Colors.transparent),
        child: Stack(
          fit: StackFit.expand,
          children: [RepaintBoundary(child: CustomPaint(painter: _VeNen(MauTau.cua(context)))), child],
        ),
      );
}

/// Thanh giờ: đoạn tuyến ngắn dần; hai ga ghi mốc 3 sao (còn 50%) và 2 sao (còn 25%).
class ThanhGio extends StatelessWidget {
  const ThanhGio({super.key, required this.con, required this.giay});

  /// Phần thời gian còn lại 0..1.
  final double con;
  final int giay;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Thời gian còn lại $giay giây',
        child: SizedBox(height: 30, width: double.infinity, child: CustomPaint(painter: _VeGio(con, MauTau.cua(context), DefaultTextStyle.of(context).style.fontFamily))),
      );
}

class _VeGio extends CustomPainter {
  _VeGio(this.con, this.mau, this.kieuChu);
  final double con;
  final String? kieuChu;
  final MauTau mau;

  @override
  void paint(Canvas canvas, Size s) {
    final y = s.height / 2, a = Offset(10, y), dai = s.width - 20;
    final m = con >= 0.5 ? MauTau.tuyen[2] : (con >= 0.25 ? MauTau.tuyen[3] : MauTau.tuyen[0]);
    canvas.drawLine(a, a + Offset(dai, 0), butTuyen(mau.tuyenTat, 10));
    if (con > 0) canvas.drawLine(a, a + Offset(dai * con, 0), butTuyen(m, 10));
    for (final (moc, sao) in const [(0.5, 3), (0.25, 2)]) {
      final o = a + Offset(dai * moc, 0);
      veGa(canvas, o, 13, con >= moc ? m : mau.tuyenTat, ruot: mau.bien);
      final tp = TextPainter(
        text: TextSpan(children: [
          TextSpan(text: '$sao', style: TextStyle(fontFamily: kieuChu, fontSize: 10, height: 1, fontWeight: FontWeight.w900, color: mau.chu)),
          TextSpan(text: String.fromCharCode(Icons.star_rounded.codePoint), style: TextStyle(fontFamily: 'MaterialIcons', fontSize: 9, height: 1, color: mau.chu)),
        ]),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, o - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_VeGio cu) => cu.con != con || cu.mau != mau;
}
