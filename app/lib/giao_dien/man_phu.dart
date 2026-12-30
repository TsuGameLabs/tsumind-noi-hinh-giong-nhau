import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/cap_do.dart';
import 'ban_do.dart';
import 'man_choi.dart';
import 'mat_o.dart';
import 'tuy_chon.dart';

/// Màn chính: bản đồ tàu điện nhỏ tự vẽ các tuyến nối hai ga cùng hình - chính là luật chơi.
class ManChinh extends StatefulWidget {
  const ManChinh({super.key});

  @override
  State<ManChinh> createState() => _ManChinhState();
}

class _ManChinhState extends State<ManChinh> with SingleTickerProviderStateMixin {
  late final _mo = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  bool _daChay = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_daChay) return;
    _daChay = true;
    final giam = DichVuGame.cua(context).caiDat.giamChuyenDong || MediaQuery.of(context).disableAnimations;
    giam ? _mo.value = 1 : _mo.forward();
  }

  @override
  void dispose() {
    _mo.dispose();
    super.dispose();
  }

  Future<void> _sang(Widget man) async {
    DichVuGame.cua(context).phanHoi.cham();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => man));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final kl = dv.kyLuc;
    var cap = TuyChon.cua(dv.noi).capCuoi.clamp(0, dsCapDo.length - 1);
    if (!kl.daMo(cap)) cap = 0;
    final sao = kl.tongSao(dsCapDo.length);
    final mau = MauTau.cua(context);
    final tt = Theme.of(context).textTheme;

    final dau = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: DecoratedBox(
                  // Biển tên ga: chữ trắng trên xanh đậm 9:1.
                  decoration: BoxDecoration(color: MauTau.xanhBien, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 3)),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    child: Text(
                      'Nối Hình',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(fontSize: 34, height: 1.1, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        for (final (nhan, bt, ham) in <(String, IconData, VoidCallback)>[
          ('Cách chơi', Icons.help_rounded, () => moHuongDan(context)),
          ('Cài đặt', Icons.settings_rounded, () => _sang(const ManCaiDat())),
          ('Giới thiệu', Icons.info_rounded, () => _sang(const ManGioiThieu())),
        ])
          IconButton(tooltip: nhan, onPressed: ham, icon: Icon(bt), color: mau.chu, constraints: const BoxConstraints(minWidth: 48, minHeight: 48)),
      ],
    );
    final tranh = FittedBox(child: _TranhTuyen(tienDo: _mo));
    final nut = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Builder(
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sao > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('Đã có $sao/${dsCapDo.length * 3} sao', style: tt.titleMedium?.copyWith(color: mau.chu, fontWeight: FontWeight.w800)),
              ),
            FilledButton.icon(
              onPressed: () => _sang(ManChoi(chiSoCap: cap)),
              style: FilledButton.styleFrom(
                backgroundColor: MauTau.doDam,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(64),
                shape: const StadiumBorder(side: BorderSide(color: Colors.white, width: 3)),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 32),
              label: Text(sao > 0 ? 'Chơi tiếp · Cấp ${cap + 1}' : 'Chơi ngay', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 14),
            // Ba ga trên một tuyến.
            CustomPaint(
              painter: _VeTuyenMenu(mau),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, (nhan, bt, man)) in <(String, IconData, Widget)>[
                    ('Chọn cấp', Icons.map_rounded, const ManChonCap()),
                    ('Chủ đề hình', Icons.category_rounded, const ManChuDe()),
                    ('Kỷ lục', Icons.emoji_events_rounded, const ManKyLuc()),
                  ].indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        child: InkResponse(
                          onTap: () => _sang(man),
                          radius: 56,
                          child: Column(children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(color: mau.bien, shape: BoxShape.circle, border: Border.all(color: MauTau.tuyen[const [1, 2, 4][i]], width: 6)),
                              child: Icon(bt, color: mau.chu, size: 28),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(fit: BoxFit.scaleDown, child: Text(nhan, maxLines: 1, style: TextStyle(color: mau.chu, fontWeight: FontWeight.w800, fontSize: 14))),
                          ]),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return NenBanDo(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(builder: (context, k) {
            if (k.maxWidth > k.maxHeight) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Row(children: [
                  Expanded(child: Padding(padding: const EdgeInsets.all(16), child: tranh)),
                  const SizedBox(width: 32),
                  Expanded(child: Center(child: SingleChildScrollView(child: Column(children: [dau, const SizedBox(height: 32), nut])))),
                ]),
              );
            }
            return CustomScrollView(slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: Column(children: [
                        dau,
                        Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: SizedBox(width: double.infinity, child: tranh))),
                        nut,
                      ]),
                    ),
                  ),
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }
}

class _VeTuyenMenu extends CustomPainter {
  _VeTuyenMenu(this.mau);
  final MauTau mau;

  @override
  void paint(Canvas canvas, Size s) {
    final a = Offset(s.width / 6, 30), b = Offset(s.width / 2, 30), c = Offset(s.width * 5 / 6, 30);
    canvas
      ..drawLine(a, b, butTuyen(MauTau.tuyen[1], 10))
      ..drawLine(b, c, butTuyen(MauTau.tuyen[2], 10));
  }

  @override
  bool shouldRepaint(_VeTuyenMenu cu) => cu.mau != mau;
}

/// Bản đồ mẫu 5x5: năm cặp ga cùng hình, mỗi tuyến tối đa hai lần rẽ, vẽ dần theo [tienDo].
class _TranhTuyen extends StatelessWidget {
  const _TranhTuyen({required this.tienDo});
  final Animation<double> tienDo;

  static const _o = 50.0;

  /// (chủ đề, chỉ số hình, các điểm của tuyến).
  static const _tuyen = [
    ('dong-vat', 0, [Offset(0, 0), Offset(3, 0), Offset(3, 2)]),
    ('trai-cay', 0, [Offset(0, 2), Offset(0, 4), Offset(2, 4)]),
    ('hinh-khoi', 6, [Offset(1, 1), Offset(1, 3), Offset(4, 3)]),
    ('dong-vat', 13, [Offset(4, 0), Offset(4, 2)]),
    ('trai-cay', 7, [Offset(3, 4), Offset(4, 4)]),
  ];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox.square(
          dimension: _o * 5,
          child: AnimatedBuilder(
            animation: tienDo,
            builder: (context, _) => CustomPaint(
              painter: _VeTranh(_tuyen, _o, tienDo.value),
              child: Stack(children: [
                for (final (i, (cd, hinh, d)) in _tuyen.indexed)
                  for (final (k, g) in [d.first, d.last].indexed)
                    Positioned(
                      left: g.dx * _o + 4,
                      top: g.dy * _o + 4,
                      width: _o - 8,
                      height: _o - 8,
                      child: Transform.scale(
                        scale: Interval(k == 0 ? i * 0.1 : i * 0.1 + 0.3, k == 0 ? i * 0.1 + 0.2 : i * 0.1 + 0.5, curve: Curves.easeOutBack).transform(tienDo.value),
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: MauTau.tuyen[i], width: 4)),
                          child: Padding(padding: const EdgeInsets.all(3), child: VeMatO(chuDe: chuDeTheoId(cd), chiSo: hinh)),
                        ),
                      ),
                    ),
              ]),
            ),
          ),
        ),
      );
}

class _VeTranh extends CustomPainter {
  _VeTranh(this.tuyen, this.o, this.t);
  final List<(String, int, List<Offset>)> tuyen;
  final double o, t;

  @override
  void paint(Canvas canvas, Size s) {
    for (final (i, (_, _, d)) in tuyen.indexed) {
      final p = duongTuyen([for (final x in d) (x + const Offset(0.5, 0.5)) * o], 16);
      final m = p.computeMetrics().first;
      canvas.drawPath(m.extractPath(0, m.length * Interval(i * 0.1 + 0.1, i * 0.1 + 0.42).transform(t)), butTuyen(MauTau.tuyen[i], 10));
    }
  }

  @override
  bool shouldRepaint(_VeTranh cu) => cu.t != t;
}

class ManChonCap extends StatefulWidget {
  const ManChonCap({super.key});

  @override
  State<ManChonCap> createState() => _ManChonCapState();
}

/// Tám cấp là tám ga trên một tuyến uốn khúc; đoạn đã đi có màu, đoạn chưa mở màu xám.
class _ManChonCapState extends State<ManChonCap> {
  @override
  Widget build(BuildContext context) {
    final kl = DichVuGame.cua(context).kyLuc;
    final mau = MauTau.cua(context);
    final phong = MediaQuery.textScalerOf(context).scale(16) / 16;
    var mo = 0;
    while (mo + 1 < dsCapDo.length && kl.daMo(mo + 1)) {
      mo++;
    }
    return NenBanDo(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text('Chọn cấp · ${kl.tongSao(dsCapDo.length)}/${dsCapDo.length * 3} sao')),
        body: SafeArea(
          child: Column(children: [
            _chonNhip(mau),
            Expanded(child: LayoutBuilder(builder: (context, k) {
            final soCot = k.maxWidth >= 700 ? 4 : 2;
            final soHang = dsCapDo.length ~/ soCot;
            final rongO = (k.maxWidth - 24) / soCot;
            final caoO = max(100 + 62 * phong, min(230.0, (k.maxHeight - 24) / soHang));
            // Chỉ số cấp -> cột, hàng theo tuyến uốn khúc.
            (int, int) cho(int i) => (i ~/ soCot).isEven ? (i % soCot, i ~/ soCot) : (soCot - 1 - i % soCot, i ~/ soCot);
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: SizedBox(
                height: caoO * soHang,
                child: CustomPaint(
                  painter: _VeTuyenCap([
                    for (var i = 0; i < dsCapDo.length; i++) Offset((cho(i).$1 + 0.5) * rongO, cho(i).$2 * caoO + 44),
                  ], mo, mau),
                  child: Stack(children: [
                    for (var i = 0; i < dsCapDo.length; i++)
                      Positioned(left: cho(i).$1 * rongO, top: cho(i).$2 * caoO, width: rongO, height: caoO, child: _ga(i, kl, mau)),
                  ]),
                ),
              ),
            );
            })),
          ]),
        ),
      ),
    );
  }

  /// Hai nhịp chơi: tính giờ (tối đa 3 sao) hoặc thư giãn (không giới hạn giờ, 1 sao).
  Widget _chonNhip(MauTau mau) {
    final dv = DichVuGame.cua(context);
    final tc = TuyChon.cua(dv.noi);
    return Container(
      constraints: const BoxConstraints(maxWidth: 520),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.4,
        child: Row(children: [
          for (final (nhan, phu, bt, giaTri) in const [
            ('Tính giờ', 'tối đa 3 sao', Icons.timer_rounded, false),
            ('Thư giãn', 'không giới hạn giờ', Icons.spa_rounded, true),
          ])
            Expanded(
              child: Semantics(
                button: true,
                selected: tc.thuGian == giaTri,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Material(
                    color: tc.thuGian == giaTri ? MauTau.xanhBien : mau.bien,
                    shape: StadiumBorder(side: BorderSide(color: tc.thuGian == giaTri ? Colors.white : mau.tuyenTat, width: 2)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        dv.phanHoi.cham();
                        setState(() => tc.thuGian = giaTri);
                      },
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 52),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        alignment: Alignment.center,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Builder(builder: (context) {
                            final chu = tc.thuGian == giaTri ? Colors.white : mau.chu;
                            return Row(children: [
                              Icon(bt, color: chu),
                              const SizedBox(width: 8),
                              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(nhan, style: TextStyle(color: chu, fontSize: 15, height: 1.2, fontWeight: FontWeight.w800)),
                                Text(phu, style: TextStyle(color: chu, fontSize: 12, height: 1.2, fontWeight: FontWeight.w600)),
                              ]),
                            ]);
                          }),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _ga(int i, SoKyLuc kl, MauTau mau) {
    final c = dsCapDo[i];
    final mo = kl.daMo(i);
    final tot = kl.tot(i);
    final tuyen = mo ? MauTau.tuyen[i % MauTau.tuyen.length] : mau.tuyenTat;
    TextStyle chu(double co, FontWeight d) => TextStyle(fontSize: co, color: mau.chu, fontWeight: d, height: 1.2);
    return Semantics(
      button: mo,
      label: 'Cấp ${i + 1}, ${c.ten}, ${c.hang} nhân ${c.cot}${mo ? ', ${kl.sao(i)} sao' : ', đang khoá'}',
      excludeSemantics: true,
      onTap: () => _cham(i, mo),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _cham(i, mo),
        child: Column(children: [
          const SizedBox(height: 14),
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: mau.bien, shape: BoxShape.circle, border: Border.all(color: tuyen, width: 7)),
            child: mo ? Text('${i + 1}', textScaler: TextScaler.noScaling, style: chu(24, FontWeight.w900)) : Icon(Icons.lock_rounded, color: mau.chu, size: 22),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
              child: Align(
                alignment: Alignment.topCenter,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: mau.bien, borderRadius: BorderRadius.circular(8), border: Border.all(color: mo ? mau.vienBien : mau.tuyenTat, width: 1.5)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(mo ? c.ten : '${i + 1} · ${c.ten}', style: chu(15, FontWeight.w800)),
                        Text('${c.hang} x ${c.cot}${tot == null ? '' : ' · ${tot.diem} điểm'}', style: chu(12, FontWeight.w600)),
                        if (mo) HangSao(sao: kl.sao(i), co: 18),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _cham(int i, bool mo) async {
    if (!mo) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Hoàn thành cấp $i để mở cấp ${i + 1}')));
      return;
    }
    DichVuGame.cua(context).phanHoi.cham();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ManChoi(chiSoCap: i)));
    if (mounted) setState(() {});
  }
}

class _VeTuyenCap extends CustomPainter {
  _VeTuyenCap(this.ga, this.mo, this.mau);
  final List<Offset> ga;
  final int mo;
  final MauTau mau;

  @override
  void paint(Canvas canvas, Size s) {
    for (var i = ga.length - 2; i >= 0; i--) {
      canvas.drawLine(ga[i], ga[i + 1], butTuyen(i < mo ? MauTau.tuyen[i % MauTau.tuyen.length] : mau.tuyenTat, 12));
    }
  }

  @override
  bool shouldRepaint(_VeTuyenCap cu) => cu.mo != mo || cu.mau != mau || cu.ga.first != ga.first || cu.ga.last != ga.last;
}

class ManChuDe extends StatefulWidget {
  const ManChuDe({super.key});

  @override
  State<ManChuDe> createState() => _ManChuDeState();
}

class _ManChuDeState extends State<ManChuDe> {
  @override
  Widget build(BuildContext context) {
    final tc = TuyChon.cua(DichVuGame.cua(context).noi);
    final ds = [(TuyChon.theoCap, 'Theo cấp (đổi dần khi lên cấp)', null), for (final c in dsChuDe) (c.id, c.ten, c)];
    return NenBanDo(
      child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Chủ đề hình')),
      body: RadioGroup<String>(
        groupValue: tc.chuDe,
        onChanged: (v) => setState(() => tc.chuDe = v ?? TuyChon.theoCap),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            for (final (id, ten, cd) in ds)
              RadioListTile<String>(
                value: id,
                title: Text(ten),
                subtitle: cd == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(spacing: 6, runSpacing: 6, children: [
                          for (var k = 0; k < 5; k++) SizedBox(width: 40, height: 40, child: VeMatO(chuDe: cd, chiSo: k)),
                        ]),
                      ),
              ),
          ],
        ),
      ),
      ),
    );
  }
}

class ManKyLuc extends StatefulWidget {
  const ManKyLuc({super.key});

  @override
  State<ManKyLuc> createState() => _ManKyLucState();
}

class _ManKyLucState extends State<ManKyLuc> {
  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final kl = dv.kyLuc;
    final tt = Theme.of(context).textTheme;
    return NenBanDo(
      child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Kỷ lục'),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ManCaiDat(khiXoaTienDo: kl.xoaHet)));
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: dsCapDo.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final c = dsCapDo[i];
          final top = kl.top(i);
          return Card(
            child: ExpansionTile(
              shape: const Border(),
              title: Text('Cấp ${i + 1} · ${c.ten}', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: top.isEmpty ? const Text('Chưa chơi') : Text('Tốt nhất ${top.first.diem} điểm · ${dinhDangGiay(top.first.giay)}'),
              trailing: HangSao(sao: kl.sao(i), co: 20),
              children: [
                for (final (k, r) in top.indexed)
                  ListTile(
                    dense: true,
                    leading: CircleAvatar(radius: 14, child: Text('${k + 1}')),
                    title: Text('${r.diem} điểm · ${dinhDangGiay(r.giay)} · chuỗi ${r.luot}'),
                    subtitle: Text('${r.ngay.day.toString().padLeft(2, '0')}/${r.ngay.month.toString().padLeft(2, '0')}/${r.ngay.year}'),
                    trailing: HangSao(sao: r.sao, co: 16),
                  ),
              ],
            ),
          );
        },
      ),
      ),
    );
  }
}
