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
    TuyChon.cua(n).chuDe = 'hinh-khoi'; // ảnh không dùng emoji (môi trường test không có phông emoji)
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
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/1-man-chinh.png'));
  });

  testWidgets('2-dang-noi', (t) async {
    manHinh(t);
    const hat = 6;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChoi(chiSoCap: 4, hatGiong: hat)));
    await t.pumpAndSettle();
    final v = VanChoi(dsCapDo[4], hatGiong: hat);
    Future<void> cham(({int h, int c}) d) async {
      await t.tap(find.byKey(ValueKey('o-${d.h}-${d.c}')));
      await t.pump(const Duration(milliseconds: 60));
    }

    for (var k = 0; k < 6; k++) {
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
    await t.pump(const Duration(milliseconds: 150));
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/2-dang-noi.png'));
    await t.pumpAndSettle();
  });

  testWidgets('3-chon-cap', (t) async {
    manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChonCap()));
    await t.pumpAndSettle();
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/3-chon-cap.png'));
  });
}
