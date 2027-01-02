import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/ban_co.dart';
import '../loi/cap_do.dart';
import '../loi/van_choi.dart';
import 'ban_do.dart';
import 'mat_o.dart';
import 'tuy_chon.dart';

const _tenDon = {
  KieuDon.giuNguyen: 'Giữ nguyên',
  KieuDon.xuong: 'Rơi xuống',
  KieuDon.trai: 'Dồn trái',
  KieuDon.phai: 'Dồn phải',
};

String tenKieuDon(KieuDon k) => _tenDon[k]!;

class ManChoi extends StatefulWidget {
  const ManChoi({super.key, required this.chiSoCap, this.hatGiong});
  final int chiSoCap;

  /// Cho test: cố định bàn.
  final int? hatGiong;

  @override
  State<ManChoi> createState() => _ManChoiState();
}

class _ManChoiState extends State<ManChoi> {
  static const _nhipTic = Duration(milliseconds: 100);

  /// Ghe chạy hết tuyến rồi tuyến tan (không chặn lượt chạm kế tiếp).
  static const _msNoi = 640;

  late int _cap = widget.chiSoCap;
  late VanChoi _van;
  late ChuDeO _chuDe;
  Timer? _dongHo;
  bool _tamDung = false;
  bool _dangMoHop = false;

  /// Lượt ghi kỷ lục của ván này; `null` là chưa ghi.
  Future<bool>? _luotGhi;
  bool _daKhoiTao = false;

  /// Danh tính ô (để ô trượt có hoạt ảnh khi dồn): vị trí -> id.
  final Map<Diem, int> _id = {};
  int _idKe = 0;
  List<Diem>? _duong;
  int _maDuong = 0;
  (Diem, Diem)? _goiY;
  Diem? _vuaSai;

  /// Loại hình của cặp vừa nối (vẽ hai ô tan dần ở hai đầu tuyến).
  int _loaiVuaNoi = 0;
  ({int diem, int chuoi, int ma})? _noiNoi;

  CapDo get _c => dsCapDo[_cap];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_daKhoiTao) return;
    _daKhoiTao = true;
    _batDau();
    if (!DichVuGame.cua(context).caiDat.daXemHuongDan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) moHuongDan(context);
      });
    }
  }

  /// Ô dựng gần nhất: (khoá, widget). Khoá không đổi thì trả lại đúng widget cũ để Flutter bỏ qua, mỗi lượt chạm chỉ dựng lại chỗ thay đổi.
  final _daDung = <int, (Object, Widget)>{};

  Widget _nho(int id, Object khoa, Widget Function() tao) {
    if (_daDung[id] case (final k, final w) when k == khoa) return w;
    final w = tao();
    _daDung[id] = (khoa, w);
    return w;
  }

  /// Báo riêng cho bảng số và bàn; đồng hồ chỉ báo bảng số. Khung màn (thanh tiêu đề, nền, hàng nút) không dựng lại theo lượt chạm.
  final _nhip = ValueNotifier(0), _nhipGio = ValueNotifier(0);

  /// Đổi trạng thái trong ván: chỉ dựng lại khung màn khi ván vừa bắt đầu, vừa xong hoặc số lượt trên nút đổi.
  void _doi(VoidCallback f) {
    (bool, bool, int, int) khung() => (_van.daBatDau, _van.xong, _van.goiYCon, _van.tronCon);
    final truoc = khung();
    f();
    _nhip.value++;
    if (truoc != khung()) setState(() {});
  }

  void _batDau() {
    _daDung.clear();
    _nhip.value++;
    final tc = TuyChon.cua(DichVuGame.cua(context).noi);
    tc.capCuoi = _cap;
    _chuDe = chuDeTheoId(tc.chuDe == TuyChon.theoCap ? _c.chuDe : tc.chuDe);
    napAnh(context, _chuDe);
    _van = VanChoi(_c, hatGiong: widget.hatGiong, thuGian: tc.thuGian);
    _luotGhi = null;
    _tamDung = false;
    _duong = null;
    _goiY = null;
    _vuaSai = null;
    _noiNoi = null;
    _danhSoLai();
    _dongHo?.cancel();
    _dongHo = Timer.periodic(_nhipTic, (_) => _tic());
  }

  void _danhSoLai() {
    _id
      ..clear()
      ..addEntries(_van.ban.cacOCoHinh.map((d) => MapEntry(d, _idKe++)));
  }

  void _tic() {
    if (!mounted || _tamDung || _dangMoHop || !_van.daBatDau || _van.xong) return;
    final giayTruoc = _van.msDaChoi ~/ 1000;
    final sk = _van.troiThoiGian(_nhipTic.inMilliseconds);
    if (sk.loai == LoaiSuKien.thua) {
      DichVuGame.cua(context).phanHoi.sai();
      setState(() {});
      unawaited(_ketThuc());
    } else if (_van.msDaChoi ~/ 1000 != giayTruoc) {
      _nhipGio.value++;
    }
  }

  @override
  void dispose() {
    _dongHo?.cancel();
    _nhip.dispose();
    _nhipGio.dispose();
    super.dispose();
  }

  Duration _tl(int ms) =>
      DichVuGame.cua(context).caiDat.thoiLuong(Duration(milliseconds: ms), heThongGiam: MediaQuery.of(context).disableAnimations);

  void _cham(Diem d) {
    if (_tamDung || _dangMoHop) return;
    final dv = DichVuGame.cua(context);
    final loai = _van.ban.loai(d) - 1;
    late final SuKien sk;
    _doi(() => _doiTheo(sk = _van.cham(d), d, loai));
    switch (sk.loai) {
      case LoaiSuKien.boQua:
      case LoaiSuKien.thua:
        break;
      case LoaiSuKien.chon:
      case LoaiSuKien.boChon:
      case LoaiSuKien.doiChon:
        dv.phanHoi.cham();
      case LoaiSuKien.khongNoiDuoc:
        dv.phanHoi.sai();
      case LoaiSuKien.noi:
      case LoaiSuKien.thang:
        final ma = _maDuong;
        Timer(_tl(_msNoi), () {
          if (mounted && _maDuong == ma) _doi(() => _duong = null);
        });
        if (sk.loai == LoaiSuKien.thang) {
          dv.phanHoi.thang();
          unawaited(_ketThuc());
        } else {
          dv.phanHoi.dung(_van.chuoi);
          if (sk.tuTron) _bao('Hết nước đi - đã tự xáo lại bàn');
        }
    }
  }

  /// Cập nhật phần hình theo kết quả của lượt chạm ô [d]; [loai] là hình của ô đó trước lượt chạm.
  void _doiTheo(SuKien sk, Diem d, int loai) {
    switch (sk.loai) {
      case LoaiSuKien.boQua:
      case LoaiSuKien.thua:
        break;
      case LoaiSuKien.chon:
      case LoaiSuKien.boChon:
      case LoaiSuKien.doiChon:
        _vuaSai = null;
      case LoaiSuKien.khongNoiDuoc:
        _vuaSai = d;
      case LoaiSuKien.noi:
      case LoaiSuKien.thang:
        _id
          ..remove(sk.duong!.first)
          ..remove(sk.duong!.last);
        if (sk.tuTron) {
          _danhSoLai();
        } else {
          final moi = {for (final MapEntry(key: cu, value: id) in _id.entries) sk.don[cu] ?? cu: id};
          _id
            ..clear()
            ..addAll(moi);
        }
        _maDuong++;
        _duong = sk.duong;
        _loaiVuaNoi = loai;
        _vuaSai = null;
        if (_goiY != null && !_conGoiY) _goiY = null;
        _noiNoi = (diem: sk.diemCong, chuoi: _van.chuoi, ma: _maDuong);
    }
  }

  bool get _conGoiY {
    final g = _goiY;
    return g != null && !_van.ban.trong(g.$1) && !_van.ban.trong(g.$2) && _van.ban.timDuong(g.$1, g.$2) != null;
  }

  void _bao(String s) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(s), duration: const Duration(seconds: 2)));

  void _xinGoiY() {
    (Diem, Diem)? g;
    _doi(() {
      g = _van.goiY();
      if (g != null) _goiY = g;
    });
    if (g != null) DichVuGame.cua(context).phanHoi.cham();
  }

  void _tron() {
    if (!_van.tronLai()) return;
    DichVuGame.cua(context).phanHoi.cham();
    setState(() {
      _goiY = null;
      _vuaSai = null;
      _danhSoLai();
    });
  }

  KetQuaLuot get _ketQua => KetQuaLuot(
    diem: _van.diem,
    sao: _van.sao,
    giay: (_van.msDaChoi / 1000).round(),
    luot: _van.chuoiDaiNhat,
    ngay: DateTime.now(),
  );

  /// Ghi kỷ lục của ván vừa thắng, mỗi ván đúng một lần.
  Future<bool> _ghiKyLuc() => _luotGhi ??= DichVuGame.cua(context).kyLuc.ghi(_cap, _ketQua);

  /// Màn khoá cập nhật sắp hiện: ván đã thắng mà chưa ghi thì ghi ngay. Ván dở không có kết quả để ghi.
  Future<void> _ghiTruocKhoa() async {
    if (_van.thang) await _ghiKyLuc();
  }

  Future<void> _ketThuc() async {
    _dangMoHop = true;
    await Future<void>.delayed(_tl(500));
    if (!mounted) return;
    final thang = _van.thang;
    final kq = _ketQua;
    final moi = thang && await _ghiKyLuc();
    if (!mounted) return;
    final chon = await moKetQua(
      context,
      tieuDe: thang ? 'Hoàn thành cấp ${_cap + 1}' : 'Hết giờ!',
      sao: kq.sao,
      kyLucMoi: moi,
      coCapTiep: thang && _cap + 1 < dsCapDo.length,
      soLieu: [
        ('Điểm', '${kq.diem}'),
        ('Cặp đã nối', '${_van.soCapDaNoi}/${_c.soCap}'),
        if (_van.thuGian)
          ('Thời gian', '${dinhDangGiay(kq.giay)}  (tính giờ để được 3 sao)')
        else if (thang)
          ('Thời gian còn', '${dinhDangGiay(_van.giayConLai)}  (3 sao: ≥ ${dinhDangGiay((_c.giay / 2).ceil())})'),
        ('Chuỗi dài nhất', '${_van.chuoiDaiNhat}'),
      ],
    );
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonKetQua.capTiep:
        setState(() {
          _cap++;
          _batDau();
        });
      case LuaChonKetQua.choiLai:
        setState(_batDau);
      case LuaChonKetQua.veManChinh:
        Navigator.of(context).pop();
    }
  }

  Future<void> _moTamDung() async {
    if (_dangMoHop || _van.xong) return;
    setState(() => _tamDung = true);
    _dangMoHop = true;
    final chon = await moTamDung(context);
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonTamDung.tiepTuc:
        setState(() => _tamDung = false);
      case LuaChonTamDung.choiLai:
        setState(_batDau);
      case LuaChonTamDung.veManChinh:
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mau = MauTau.cua(context);
    final dangChoi = _van.daBatDau && !_van.xong;
    final kieuNut = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      backgroundColor: mau.bien,
      foregroundColor: mau.chu,
      disabledBackgroundColor: mau.bien.withValues(alpha: 0.6),
      shape: StadiumBorder(side: BorderSide(color: mau.vienBien, width: 2)),
    );
    return GiuVan(
      ban: _van.daBatDau,
      ghi: _ghiTruocKhoa,
      child: TuTamDung(
        khiAn: () {
          if (dangChoi && !_tamDung && !_dangMoHop) unawaited(_moTamDung());
        },
        child: PopScope(
          canPop: !dangChoi,
          onPopInvokedWithResult: (daPop, _) {
            if (!daPop) unawaited(_moTamDung());
          },
          child: NenBanDo(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Column(children: [
                  Text('Cấp ${_cap + 1} · ${_c.ten}'),
                  if (_c.don != KieuDon.giuNguyen)
                    Text('Sau mỗi lần nối: ${tenKieuDon(_c.don).toLowerCase()}',
                        textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: mau.chu)),
                ]),
                actions: [
                  IconButton(tooltip: 'Tạm dừng', onPressed: dangChoi ? _moTamDung : null, icon: const Icon(Icons.pause_rounded)),
                ],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    // Chữ quá lớn ở đây làm ô trên bàn nhỏ dưới 48 dp.
                    RepaintBoundary(
                      child: ListenableBuilder(listenable: Listenable.merge([_nhip, _nhipGio]), builder: (_, _) => _bangSo(mau)),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: LayoutBuilder(builder: (context, k) => ListenableBuilder(listenable: _nhip, builder: (_, _) => _veBan(k.biggest))),
                      ),
                    ),
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.5,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 640),
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: dangChoi && _van.goiYCon > 0 ? _xinGoiY : null,
                                icon: const Icon(Icons.lightbulb_rounded),
                                label: FittedBox(child: Text('Gợi ý (${_van.goiYCon})')),
                                style: kieuNut,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: dangChoi && _van.tronCon > 0 ? _tron : null,
                                icon: const Icon(Icons.shuffle_rounded),
                                label: FittedBox(child: Text('Trộn (${_van.tronCon})')),
                                style: kieuNut,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bangSo(MauTau mau) => Column(mainAxisSize: MainAxisSize.min, children: [
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 640),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              _so('Điểm', '${_van.diem}', mau),
              _so('Chuỗi', _van.chuoi > 1 ? 'x${_van.chuoi}' : '-', mau),
              _so('Cặp', '${_van.soCapDaNoi}/${_c.soCap}', mau),
              _van.thuGian ? _so('Thư giãn', dinhDangGiay(_van.msDaChoi ~/ 1000), mau) : _so('Còn', dinhDangGiay(_van.giayConLai), mau),
            ]),
          ),
        ),
        if (!_van.thuGian)
          Container(
            constraints: const BoxConstraints(maxWidth: 640),
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
            child: ThanhGio(con: _van.msConLai / (_c.giay * 1000), giay: _van.giayConLai),
          ),
      ]);

  Widget _so(String nhan, String so, MauTau mau) => Expanded(
        child: Semantics(
          label: '$nhan $so',
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(children: [
              Text(so, style: TextStyle(color: mau.chu, fontSize: 22, height: 1.1, fontWeight: FontWeight.w900, fontFeatures: const [FontFeature.tabularFigures()])),
              Text(nhan, style: TextStyle(color: mau.chu, fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      );

  /// Ô [d] kèm vị trí trên bàn. Mỗi ô một lớp vẽ riêng: ô nhấc lên, rơi xuống hay tuyến chạy qua không bắt cả bàn vẽ lại.
  Widget _veO(int id, Diem d, Rect khung, Duration truot, {required bool goiY}) {
    final loai = _van.ban.loai(d) - 1, dangChon = _van.dangChon == d, sai = _vuaSai == d, thoiLuong = _tl(160);
    return _nho(
      id,
      (d, _chuDe, loai, dangChon, goiY, sai, thoiLuong, khung, truot),
      () => AnimatedPositioned(
        key: ValueKey('o-$id'),
        duration: truot,
        curve: const _RoiNay(),
        left: khung.left,
        top: khung.top,
        width: khung.width,
        height: khung.height,
        child: RepaintBoundary(
          child: _O(
            key: ValueKey('o-${d.h}-${d.c}'),
            chuDe: _chuDe,
            loai: loai,
            dangChon: dangChon,
            goiY: goiY,
            sai: sai,
            khiCham: () => _cham(d),
            thoiLuong: thoiLuong,
          ),
        ),
      ),
    );
  }

  /// Bàn: ô rộng nhất có thể, cao hơn rộng tối đa 1,2 lần để lấp chỗ trống. Mép chừa 0,2 ô cho tuyến đi vòng ngoài.
  Widget _veBan(Size vung) {
    const le = 0.2;
    final hang = _c.hang, cot = _c.cot;
    var r = max(0.0, vung.width / (cot + 2 * le)), c = max(0.0, vung.height / (hang + 2 * le));
    r = min(r, c);
    c = min(c, r * 1.2);
    // Tâm của ô (h, c) trong lưới có viền; hàng/cột viền nằm giữa phần lề.
    double truc(int i, int n, double o) => i == 0 ? o * le * 0.45 : (i == n + 1 ? o * (n + le * 1.55) : o * (le + i - 0.5));
    Offset tam(Diem d) => Offset(truc(d.c, cot, r), truc(d.h, hang, c));
    final s = min(r, c);
    final mauTuyen = MauTau.tuyen[_maDuong % MauTau.tuyen.length];
    final truot = _tl(360);
    final g = _conGoiY ? _goiY : null;
    final diemTuyen = [for (final d in _duong ?? const <Diem>[]) tam(d)];
    return Center(
      child: SizedBox(
        width: r * (cot + 2 * le),
        height: c * (hang + 2 * le),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final MapEntry(key: d, value: id) in _id.entries)
              _veO(id, d, Rect.fromCenter(center: tam(d), width: r, height: c), truot, goiY: g != null && (g.$1 == d || g.$2 == d)),
            if (_duong case final dg?)
              for (final d in [dg.first, dg.last])
                Positioned(
                  left: tam(d).dx - r / 2,
                  top: tam(d).dy - c / 2,
                  width: r,
                  height: c,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: RepaintBoundary(child: TweenAnimationBuilder<double>(
                        key: ValueKey('tan-$_maDuong-${d.h}-${d.c}'),
                        tween: Tween(begin: 1, end: 0),
                        duration: _tl(_msNoi),
                        curve: const Interval(0.45, 1),
                        builder: (context, t, con) => Opacity(opacity: t, child: Transform.scale(scale: 0.3 + 0.7 * t + 0.35 * sin(t * pi), child: con)),
                        child: RepaintBoundary(child: OGo(chuDe: _chuDe, loai: _loaiVuaNoi, vien: mauTuyen)),
                      )),
                    ),
                  ),
                ),
            if (_duong != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(_maDuong),
                      tween: Tween(begin: 0, end: 1),
                      duration: _tl(_msNoi),
                      builder: (context, t, _) => CustomPaint(size: Size.infinite, painter: _VeDuong(diemTuyen, s, mauTuyen, t)),
                    ),
                  ),
                ),
              ),
            if (_noiNoi case final n?)
              Positioned(
                left: 0,
                right: 0,
                top: -4,
                child: IgnorePointer(
                  child: RepaintBoundary(child: TweenAnimationBuilder<double>(
                    key: ValueKey('noi-${n.ma}'),
                    tween: Tween(begin: 0, end: 1),
                    duration: _tl(900),
                    builder: (context, t, _) => Opacity(
                      opacity: (1 - t).clamp(0, 1),
                      child: Transform.translate(
                        offset: Offset(0, -18 * t),
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: MauTau.xanhBien, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white, width: 2)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              child: Text(
                                n.chuoi > 1 ? '+${n.diem}  ·  chuỗi x${n.chuoi}' : '+${n.diem}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _O extends StatelessWidget {
  const _O({
    super.key,
    required this.chuDe,
    required this.loai,
    required this.dangChon,
    required this.goiY,
    required this.sai,
    required this.khiCham,
    required this.thoiLuong,
  });

  final ChuDeO chuDe;
  final int loai;
  final bool dangChon;
  final bool goiY;
  final bool sai;
  final VoidCallback khiCham;
  final Duration thoiLuong;

  @override
  Widget build(BuildContext context) {
    final vien = sai ? MauTau.doDam : (dangChon ? MauTau.tuyen[1] : (goiY ? MauTau.tuyen[3] : null));
    final ten = chuDe.mat[loai % chuDe.mat.length].$1;
    return Semantics(
      button: true,
      selected: dangChon,
      label: '$ten${goiY ? ', gợi ý' : ''}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => khiCham(),
        child: AnimatedScale(
          scale: dangChon ? 1.08 : 1,
          duration: thoiLuong,
          curve: Curves.easeOutBack,
          // Nối không được thì ô lắc ngang rồi đứng lại.
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: sai ? 1 : 0),
            duration: sai ? thoiLuong * 2 : Duration.zero,
            builder: (context, v, con) => Transform.translate(offset: Offset(sin(v * pi * 5) * 5 * (1 - v), 0), child: con),
            child: ExcludeSemantics(child: OGo(chuDe: chuDe, loai: loai, vien: vien, noi: dangChon)),
          ),
        ),
      ),
    );
  }
}

/// Ô dồn lại: tăng tốc như vật rơi, chạm đáy thì nảy lên hai nhịp nhỏ dần.
class _RoiNay extends Curve {
  const _RoiNay();

  @override
  double transformInternal(double t) {
    if (t < 0.62) return (t / 0.62) * (t / 0.62);
    if (t < 0.86) return 1 - 0.07 * sin((t - 0.62) / 0.24 * pi);
    return 1 - 0.02 * sin((t - 0.86) / 0.14 * pi);
  }
}

/// Tuyến nối: chiếc ghe chạy từ ô đầu tới ô cuối, để lại vệt nước màu tuyến; tới nơi thì nước bắn lên rồi rơi xuống.
class _VeDuong extends CustomPainter {
  _VeDuong(this.duong, this.s, this.mau, this.t);
  final List<Offset> duong;
  final double s;
  final Color mau;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final ve = (t / 0.5).clamp(0.0, 1.0);
    final mo = t < 0.65 ? 1.0 : (1 - (t - 0.65) / 0.35).clamp(0.0, 1.0);
    final m = duongTuyen(duong, s * 0.35).computeMetrics().first;
    final doan = m.extractPath(0, m.length * ve);
    final day = max(6.0, s * 0.2);
    canvas
      ..drawPath(doan, butTuyen(Colors.white.withValues(alpha: mo), day + 5))
      ..drawPath(doan, butTuyen(mau.withValues(alpha: mo), day));
    veGa(canvas, duong.first, day * 0.9, mau.withValues(alpha: mo), ruot: Colors.white.withValues(alpha: mo));
    final dau = m.getTangentForOffset(m.length * ve);
    if (dau == null) return;
    veGhe(canvas, dau.position, atan2(dau.vector.dy, dau.vector.dx), s * 0.62, mau, mo);
    if (t > 0.45) {
      final g = (t - 0.45) / 0.55;
      for (var i = 0; i < 12; i++) {
        final goc = -pi / 2 + (i - 5.5) * 0.26, toc = s * (1.3 + 0.5 * ((i * 7) % 5) / 4);
        final o = dau.position + Offset(cos(goc), sin(goc)) * (toc * g) + Offset(0, s * 1.5 * g * g);
        canvas.drawCircle(o, s * (0.05 + 0.03 * (i % 3)) * (1 - 0.5 * g), Paint()..color = (i.isEven ? const Color(0xFF8FD6E0) : Colors.white).withValues(alpha: 1 - g));
      }
    }
  }

  @override
  bool shouldRepaint(_VeDuong old) => old.t != t || old.mau != mau;
}
