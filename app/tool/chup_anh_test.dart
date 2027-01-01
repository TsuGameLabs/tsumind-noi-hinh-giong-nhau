// Ảnh chụp app cho trang giới thiệu (Phase G2) - KHÔNG phải test CI (nằm ngoài test/).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noi_hinh_giong_nhau/giao_dien/man_choi.dart';
import 'package:noi_hinh_giong_nhau/giao_dien/man_phu.dart';
import 'package:noi_hinh_giong_nhau/giao_dien/tuy_chon.dart';
import 'package:noi_hinh_giong_nhau/loi/cap_do.dart';
import 'package:noi_hinh_giong_nhau/loi/van_choi.dart';
import 'package:noi_hinh_giong_nhau/main.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'phong_chup.dart';

void main() {
  setUpAll(napPhong);

  NoiLuuBoNho noi() {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    return n;
  }

  void manHinh(WidgetTester t) {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
  }

  testWidgets('1-man-chinh', (t) async {
    manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/1-man-chinh.png');
  });

  testWidgets('2-dang-noi', (t) async {
    manHinh(t);
    const hat = 6;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChoi(chiSoCap: 4, hatGiong: hat)));
    await t.pumpAndSettle();
    await choAnh(t);
    final v = VanChoi(dsCapDo[4], hatGiong: hat);
    Future<void> cham(({int h, int c}) d) async {
      await t.tap(find.byKey(ValueKey('o-${d.h}-${d.c}')));
      await t.pump(const Duration(milliseconds: 60));
    }

    // Nối tới khi gặp cặp có tuyến dài để thấy rõ chiếc ghe.
    bool dai((({int h, int c}), ({int h, int c})) x) => (x.$1.h - x.$2.h).abs() + (x.$1.c - x.$2.c).abs() >= 4;
    for (var k = 0; k < 14 && (k < 5 || !dai(v.ban.timCapBatKy()!)); k++) {
      final (a, b) = v.ban.timCapBatKy()!;
      v
        ..cham(a)
        ..cham(b);
      await cham(a);
      await cham(b);
      await t.pump(const Duration(milliseconds: 500));
    }
    // Chụp giữa lúc đường nối đang vẽ.
    final (a, b) = v.ban.timCapBatKy()!;
    await cham(a);
    await cham(b);
    await t.pump(const Duration(milliseconds: 190));
    await chup(t, 'anh/2-dang-noi.png');
    await t.pumpAndSettle();
  });

  testWidgets('3-chon-cap', (t) async {
    manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChonCap()));
    await t.pumpAndSettle();
    await chup(t, 'anh/3-chon-cap.png');
  });

  // Ảnh rà soát (không đưa lên trang): Tối, cỡ chữ lớn, màn nhỏ, máy tính bảng ngang.
  Future<void> raSoat(WidgetTester t, String ten, Widget man, {bool toi = false, Size co = const Size(1080, 2340), double dpr = 2.625, double chu = 1, bool thuGian = false}) async {
    t.view.physicalSize = co;
    t.view.devicePixelRatio = dpr;
    t.view.padding = FakeViewPadding(top: 24 * dpr, bottom: 24 * dpr);
    t.platformDispatcher.textScaleFactorTestValue = chu;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final n = noi();
    CaiDat(n, thongTinGame.id).cheDoSang = toi ? CheDoSang.toi : CheDoSang.sang;
    TuyChon.cua(n).thuGian = thuGian;
    for (var i = 0; i < 3; i++) {
      await SoKyLuc(n, thongTinGame.id).ghi(i, KetQuaLuot(diem: 320 - i * 40, sao: 3 - i, giay: 65, luot: 9, ngay: DateTime(2026, 12, 27)));
    }
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => man));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/ra-soat/$ten.png');
  }

  testWidgets('rs chinh-toi', (t) => raSoat(t, 'chinh-toi', const ManChinh(), toi: true));
  testWidgets('rs chinh-chu-2', (t) => raSoat(t, 'chinh-chu-2', const ManChinh(), co: const Size(750, 1334), dpr: 2, chu: 2));
  testWidgets('rs chinh-ngang', (t) => raSoat(t, 'chinh-ngang', const ManChinh(), co: const Size(1280, 800), dpr: 1));
  testWidgets('rs choi-toi', (t) => raSoat(t, 'choi-toi', const ManChoi(chiSoCap: 2, hatGiong: 4), toi: true));
  testWidgets('rs choi-10x8', (t) => raSoat(t, 'choi-10x8', const ManChoi(chiSoCap: 7, hatGiong: 4), co: const Size(750, 1334), dpr: 2));
  testWidgets('rs choi-ngang', (t) => raSoat(t, 'choi-ngang', const ManChoi(chiSoCap: 4, hatGiong: 4), co: const Size(1280, 800), dpr: 1));
  testWidgets('rs cap', (t) => raSoat(t, 'cap', const ManChonCap()));
  testWidgets('rs cap-toi-13', (t) => raSoat(t, 'cap-toi-13', const ManChonCap(), toi: true, chu: 1.3));
  testWidgets('rs chu-de', (t) => raSoat(t, 'chu-de', const ManChuDe()));
  testWidgets('rs ky-luc', (t) => raSoat(t, 'ky-luc', const ManKyLuc()));
  testWidgets('rs thu-gian', (t) => raSoat(t, 'thu-gian', const ManChoi(chiSoCap: 2, hatGiong: 4), thuGian: true));
}

/// Chụp có bóng đổ thật (flutter test mặc định vẽ bóng thành khối đen).
Future<void> chup(WidgetTester t, String tep) async {
  debugDisableShadows = false;
  void veLai(RenderObject o) {
    o.markNeedsPaint();
    o.visitChildren(veLai);
  }

  veLai(t.binding.renderViews.first);
  await t.pump();
  await expectLater(find.byType(UngDungGame), matchesGoldenFile(tep));
  debugDisableShadows = true;
}
