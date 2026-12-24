import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noi_hinh_giong_nhau/giao_dien/man_choi.dart';
import 'package:noi_hinh_giong_nhau/giao_dien/man_phu.dart';
import 'package:noi_hinh_giong_nhau/loi/cap_do.dart';
import 'package:noi_hinh_giong_nhau/loi/van_choi.dart';
import 'package:noi_hinh_giong_nhau/main.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

NoiLuuBoNho noiDaXemHuongDan() {
  final n = NoiLuuBoNho();
  CaiDat(n, thongTinGame.id).daXemHuongDan = true;
  return n;
}

Future<void> chamO(WidgetTester t, ({int h, int c}) d) async {
  await t.tap(find.byKey(ValueKey('o-${d.h}-${d.c}')));
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('màn chính: tên game, nút chơi, nút phụ', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(find.text('Nối Hình'), findsOneWidget);
    expect(find.text('Chơi ngay'), findsOneWidget);
    expect(find.text('Chọn cấp'), findsOneWidget);
    expect(find.text('Chủ đề hình'), findsOneWidget);
  });

  testWidgets('chọn cấp: cấp 1 mở, cấp 2 khoá', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChonCap()));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^Cấp 1, Làm quen.*sao')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Cấp 2, .*đang khoá')), findsOneWidget);
  });

  testWidgets('dọn sạch cấp 1: 3 sao, kỷ lục, mở cấp 2', (t) async {
    const hat = 7;
    final n = noiDaXemHuongDan();
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(chiSoCap: 0, hatGiong: hat)));
    await t.pumpAndSettle();
    final mau = VanChoi(dsCapDo[0], hatGiong: hat);
    while (!mau.xong) {
      final (a, b) = mau.ban.timCapBatKy()!;
      mau
        ..cham(a)
        ..cham(b);
      await chamO(t, a);
      await chamO(t, b);
      await t.pump(const Duration(milliseconds: 400));
    }
    await t.pumpAndSettle();
    expect(find.text('Hoàn thành cấp 1'), findsOneWidget);
    expect(find.bySemanticsLabel('3 trên 3 sao'), findsOneWidget);
    expect(find.text('Kỷ lục mới!'), findsOneWidget);
    expect(SoKyLuc(n, thongTinGame.id).daMo(1), isTrue);
  });

  testWidgets('hết giờ: hộp "Hết giờ!", không mở cấp 2', (t) async {
    const hat = 2;
    final n = noiDaXemHuongDan();
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(chiSoCap: 0, hatGiong: hat)));
    await t.pumpAndSettle();
    final mau = VanChoi(dsCapDo[0], hatGiong: hat);
    await chamO(t, mau.ban.cacOCoHinh.first); // bắt đầu đồng hồ
    await t.pump(Duration(seconds: dsCapDo[0].giay + 1));
    await t.pumpAndSettle();
    expect(find.text('Hết giờ!'), findsOneWidget);
    expect(SoKyLuc(n, thongTinGame.id).daMo(1), isFalse);
  });

  testWidgets('gợi ý trừ lượt và đánh dấu hai ô', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChoi(chiSoCap: 0, hatGiong: 5)));
    await t.pumpAndSettle();
    final mau = VanChoi(dsCapDo[0], hatGiong: 5);
    await chamO(t, mau.ban.cacOCoHinh.first);
    await chamO(t, mau.ban.cacOCoHinh.first); // bỏ chọn, đồng hồ đã chạy
    await t.tap(find.text('Gợi ý ($soGoiYMoiVan)'));
    await t.pump();
    expect(find.text('Gợi ý (${soGoiYMoiVan - 1})'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r', gợi ý$')), findsNWidgets(2));
  });
}
