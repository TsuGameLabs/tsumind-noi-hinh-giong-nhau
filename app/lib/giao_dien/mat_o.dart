import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Chủ đề mặt ô, mỗi chủ đề đủ 18 mặt khác nhau (cấp lớn nhất có 18 loại). Chủ đề đầu là bộ hình chợ nổi
/// tự vẽ đặt trong khay gỗ (nguồn SVG: `brand/nguon/cho-noi/`); con số và hình khối vẽ bằng Flutter lên cùng khay đó.
class ChuDeO {
  const ChuDeO({required this.id, required this.ten, required this.mat, required this.mauNen});

  final String id;
  final String ten;

  /// (nhãn đọc màn hình, cách vẽ).
  final List<(String, MatO)> mat;

  /// Màu mặt khay (không dùng khi mặt đã là ảnh trọn ô).
  final List<Color> mauNen;
}

sealed class MatO {
  const MatO();
}

ImageProvider _anh(String tep) => AssetImage('assets/cho-noi/$tep.webp');

/// Ảnh trọn ô, đã có khay gỗ.
class MatAnh extends MatO {
  const MatAnh(this.tep);
  final String tep;
}

class MatSo extends MatO {
  const MatSo(this.so);
  final int so;
}

class MatHinh extends MatO {
  const MatHinh(this.hinh, this.mau, [this.kieu = KieuHinh.dac]);
  final HinhKhoi hinh;
  final Color mau;
  final KieuHinh kieu;
}

/// Cùng một hình thì khác kiểu tô, để người mù màu vẫn phân biệt được.
enum KieuHinh { dac, rong, cham }

const _tenKieu = {KieuHinh.dac: '', KieuHinh.rong: ' rỗng', KieuHinh.cham: ' có chấm'};

enum HinhKhoi { tron, vuong, tamGiac, ngoiSao, thoi, lucGiac, tim, chuThap }

const _mauSac = [
  Color(0xFFE53935), Color(0xFF1E88E5), Color(0xFF43A047), Color(0xFFFB8C00), Color(0xFF8E24AA), Color(0xFF00ACC1), //
  Color(0xFFD81B60), Color(0xFF6D4C41), Color(0xFF3949AB), Color(0xFF7CB342), Color(0xFFF4511E), Color(0xFF00897B),
  Color(0xFF5E35B1), Color(0xFFC0CA33), Color(0xFF039BE5), Color(0xFF546E7A), Color(0xFFFFB300), Color(0xFF26A69A),
];

const _choNoi = [
  ('Dưa hấu', 'dua-hau'),
  ('Nón lá', 'non-la'),
  ('Nải chuối', 'chuoi'),
  ('Tôm', 'tom'),
  ('Ghe', 'ghe'),
  ('Thanh long', 'thanh-long'),
  ('Đèn bão', 'den-bao'),
  ('Bắp', 'bap'),
  ('Sầu riêng', 'sau-rieng'),
  ('Ấm trà', 'am-tra'),
  ('Ớt', 'ot'),
  ('Khăn rằn', 'khan-ran'),
  ('Dừa', 'dua'),
  ('Hủ tiếu', 'hu-tieu'),
  ('Măng cụt', 'mang-cut'),
  ('Xoài', 'xoai'),
  ('Bánh tét', 'banh-tet'),
  ('Khóm', 'khom'),
];

const _tenMau = [
  'đỏ', 'xanh dương', 'xanh lá', 'cam', 'tím', 'xanh ngọc', 'hồng', 'nâu', 'chàm', //
  'xanh nõn chuối', 'đỏ cam', 'xanh rêu', 'tím đậm', 'vàng chanh', 'xanh trời', 'xám xanh', 'vàng', 'lục lam',
];

const _tenHinh = {
  HinhKhoi.tron: 'Hình tròn', HinhKhoi.vuong: 'Hình vuông', HinhKhoi.tamGiac: 'Tam giác', HinhKhoi.ngoiSao: 'Ngôi sao', //
  HinhKhoi.thoi: 'Hình thoi', HinhKhoi.lucGiac: 'Lục giác', HinhKhoi.tim: 'Trái tim', HinhKhoi.chuThap: 'Chữ thập',
};

final dsChuDe = <ChuDeO>[
  ChuDeO(
    id: 'cho-noi',
    ten: 'Chợ nổi miền Tây',
    mat: [for (final (ten, tep) in _choNoi) (ten, MatAnh(tep))],
    mauNen: const [Color(0xFFF6E7C6)],
  ),
  ChuDeO(
    id: 'con-so',
    ten: 'Con số',
    mat: [for (var i = 1; i <= 18; i++) ('Số $i', MatSo(i))],
    mauNen: [for (final m in _mauSac) Color.lerp(m, Colors.black, 0.3)!],
  ),
  ChuDeO(
    id: 'hinh-khoi',
    ten: 'Hình khối',
    mat: [
      // 8 hình x màu, chọn 18 tổ hợp dễ phân biệt (không lặp màu trong cùng hình).
      for (var i = 0; i < 18; i++)
        (
          '${_tenHinh[HinhKhoi.values[i % 8]]} ${_tenMau[(i * 5) % 18]}${_tenKieu[KieuHinh.values[i ~/ 8]]}',
          MatHinh(HinhKhoi.values[i % 8], _mauSac[(i * 5) % 18], KieuHinh.values[i ~/ 8]),
        ),
    ],
    mauNen: const [Color(0xFFF8ECD2)],
  ),
];

ChuDeO chuDeTheoId(String id) => dsChuDe.firstWhere((c) => c.id == id, orElse: () => dsChuDe.first);

/// Nạp trước ảnh của chủ đề để bàn hiện ra là đủ hình.
void napAnh(BuildContext context, ChuDeO chuDe) {
  precacheImage(_anh('khay'), context);
  for (final (_, mat) in chuDe.mat) {
    if (mat is MatAnh) precacheImage(_anh(mat.tep), context);
  }
}

/// Vẽ mặt ô hình: khay gỗ tỉ lệ 200:224, nằm giữa vùng được cấp.
class VeMatO extends StatelessWidget {
  const VeMatO({super.key, required this.chuDe, required this.chiSo});
  final ChuDeO chuDe;
  final int chiSo;

  static const tiLe = 200 / 224;

  @override
  Widget build(BuildContext context) {
    final (_, mat) = chuDe.mat[chiSo % chuDe.mat.length];
    final nen = chuDe.mauNen[chiSo % chuDe.mauNen.length];
    Widget anh(String tep) => Image(image: _anh(tep), fit: BoxFit.fill, filterQuality: FilterQuality.medium, gaplessPlayback: true, excludeFromSemantics: true);
    return Center(
      child: AspectRatio(
        aspectRatio: tiLe,
        child: switch (mat) {
          MatAnh(:final tep) => anh(tep),
          _ => LayoutBuilder(builder: (context, c) {
              final w = c.maxWidth, d = w / 200;
              return Stack(fit: StackFit.expand, children: [
                anh('khay'),
                // Lòng khay trong ảnh: x 17-183, y 21-193 trên khung 200x224.
                Positioned(
                  left: 17 * d,
                  top: 21 * d,
                  width: 166 * d,
                  height: 172 * d,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25 * d),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color.lerp(nen, Colors.white, 0.1)!, Color.lerp(nen, Colors.black, 0.08)!],
                      ),
                    ),
                    child: Center(
                      child: switch (mat) {
                        MatSo(:final so) => Text(
                            '$so',
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              fontSize: 104 * d,
                              height: 1,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              fontFeatures: const [FontFeature.tabularFigures()],
                              shadows: [Shadow(color: const Color(0x66000000), offset: Offset(0, 4 * d), blurRadius: 3 * d)],
                            ),
                          ),
                        MatHinh(:final hinh, :final mau, :final kieu) => CustomPaint(size: Size.square(118 * d), painter: _VeHinh(hinh, mau, kieu)),
                        MatAnh() => const SizedBox(),
                      },
                    ),
                  ),
                ),
              ]);
            }),
        },
      ),
    );
  }
}

/// Ô trên bàn: khay gỗ kèm viền trạng thái. Viền có lót trắng để thấy rõ trên mọi nền và mọi hình.
class OGo extends StatelessWidget {
  const OGo({super.key, required this.chuDe, required this.loai, this.vien, this.noi = false});
  final ChuDeO chuDe;
  final int loai;

  /// Màu viền trạng thái (chọn, gợi ý, sai); `null` là không viền.
  final Color? vien;

  /// Đang nhấc lên: bóng đổ xa hơn.
  final bool noi;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(1),
        child: CustomPaint(
          painter: _VeBong(noi),
          foregroundPainter: vien == null ? null : _VeVien(vien!),
          child: VeMatO(chuDe: chuDe, chiSo: loai),
        ),
      );
}

/// Khung ngoài của khay bên trong vùng [s].
RRect _khay(Size s) {
  final w = min(s.width, s.height * VeMatO.tiLe), d = w / 200;
  final goc = Offset((s.width - w) / 2, (s.height - 224 * d) / 2);
  return RRect.fromRectAndRadius(goc + Offset(4 * d, 6 * d) & Size(192 * d, 214 * d), Radius.circular(34 * d));
}

class _VeBong extends CustomPainter {
  const _VeBong(this.noi);
  final bool noi;

  @override
  void paint(Canvas canvas, Size s) => canvas.drawRRect(
        _khay(s).shift(Offset(0, noi ? 6 : 2)),
        Paint()
          ..color = Color.fromRGBO(40, 24, 10, noi ? 0.42 : 0.24)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, noi ? 6 : 2),
      );

  @override
  bool shouldRepaint(_VeBong cu) => cu.noi != noi;
}

class _VeVien extends CustomPainter {
  const _VeVien(this.mau);
  final Color mau;

  @override
  void paint(Canvas canvas, Size s) {
    final r = _khay(s), day = max(3.5, r.width * 0.085);
    Paint net(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    canvas
      ..drawRRect(r.deflate(day * 0.4), net(Colors.white, day + 3))
      ..drawRRect(r.deflate(day * 0.4), net(mau, day));
  }

  @override
  bool shouldRepaint(_VeVien cu) => cu.mau != mau;
}

class _VeHinh extends CustomPainter {
  _VeHinh(this.hinh, this.mau, this.kieu);
  final HinhKhoi hinh;
  final Color mau;
  final KieuHinh kieu;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = mau..isAntiAlias = true;
    final w = s.width, h = s.height, c = Offset(w / 2, h / 2), r = w / 2;
    final net = Paint()
      ..color = const Color(0xFF3A2414)
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = max(1, w * 0.045);
    Path da(int n, double r0, {double xoay = -pi / 2, double? rTrong}) {
      final path = Path();
      final k = rTrong == null ? n : n * 2;
      for (var i = 0; i < k; i++) {
        final rr = rTrong == null ? r0 : (i.isEven ? r0 : rTrong);
        final g = xoay + i * 2 * pi / k;
        final o = c + Offset(cos(g) * rr, sin(g) * rr);
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      return path..close();
    }

    void ve(Path d) {
      if (kieu != KieuHinh.rong) {
        canvas
          ..drawPath(d, p)
          ..drawPath(d, net);
        if (kieu == KieuHinh.cham) canvas.drawCircle(c + Offset(0, hinh == HinhKhoi.tamGiac ? r * 0.16 : 0), r * 0.2, Paint()..color = Colors.white);
        return;
      }
      // Rỗng: nét nằm trong hình để không to hơn bản đặc.
      canvas
        ..save()
        ..clipPath(d)
        ..drawPath(
          d,
          Paint()
            ..color = mau
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * (hinh == HinhKhoi.chuThap || hinh == HinhKhoi.ngoiSao ? 0.3 : 0.5),
        )
        ..restore()
        ..drawPath(d, net);
    }

    switch (hinh) {
      case HinhKhoi.tron:
        ve(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
      case HinhKhoi.vuong:
        ve(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCircle(center: c, radius: r * 0.88), Radius.circular(r * 0.18))));
      case HinhKhoi.tamGiac:
        ve(da(3, r).shift(Offset(0, r * 0.12)));
      case HinhKhoi.ngoiSao:
        ve(da(5, r, rTrong: r * 0.45));
      case HinhKhoi.thoi:
        ve(da(4, r));
      case HinhKhoi.lucGiac:
        ve(da(6, r, xoay: 0));
      case HinhKhoi.tim:
        final path = Path()
          ..moveTo(w / 2, h * 0.92)
          ..cubicTo(-w * 0.15, h * 0.45, w * 0.2, -h * 0.1, w / 2, h * 0.25)
          ..cubicTo(w * 0.8, -h * 0.1, w * 1.15, h * 0.45, w / 2, h * 0.92)
          ..close();
        ve(path);
      case HinhKhoi.chuThap:
        final t = w * 0.32;
        Path thanh(double rong, double cao) =>
            Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: rong, height: cao), Radius.circular(t * 0.25)));
        ve(Path.combine(PathOperation.union, thanh(w, t), thanh(t, h)));
    }
  }

  @override
  bool shouldRepaint(_VeHinh old) => old.hinh != hinh || old.mau != mau || old.kieu != kieu;
}
