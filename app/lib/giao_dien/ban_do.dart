import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Bảng màu riêng của Nối Hình: bản đồ tàu điện - nền giấy, tuyến màu, biển ga.
class MauTau {
  const MauTau._({required this.nen, required this.vach, required this.chu, required this.bien, required this.vienBien, required this.tuyenTat});
  final Color nen, vach, chu;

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
  );
  static const _toi = MauTau._(
    nen: Color(0xFF12151C),
    vach: Color(0xFF1C212C),
    chu: Color(0xFFF3EFE6),
    bien: Color(0xFF1E2430),
    vienBien: Color(0xFF8792A8),
    tuyenTat: Color(0xFF454D5E),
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

class _VeNen extends CustomPainter {
  _VeNen(this.mau);
  final MauTau mau;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = mau.nen);
    final w = s.width, h = s.height;
    final but = butTuyen(mau.vach, 12);
    for (final d in [
      [Offset(-20, h * 0.18), Offset(w * 0.3, h * 0.18), Offset(w * 0.3, h * 0.52), Offset(w + 20, h * 0.52)],
      [Offset(w * 0.78, -20), Offset(w * 0.78, h * 0.34), Offset(w * 0.12, h * 0.34), Offset(w * 0.12, h + 20)],
      [Offset(-20, h * 0.78), Offset(w * 0.6, h * 0.78), Offset(w * 0.6, h + 20)],
    ]) {
      canvas.drawPath(duongTuyen(d, 48), but);
    }
    for (final o in [Offset(w * 0.3, h * 0.42), Offset(w * 0.78, h * 0.12), Offset(w * 0.12, h * 0.66), Offset(w * 0.42, h * 0.78)]) {
      veGa(canvas, o, 14, mau.vach, ruot: mau.nen);
    }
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
