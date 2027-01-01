import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noi_hinh_giong_nhau/giao_dien/ban_do.dart';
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
    expect(t.widget<GiuVan>(find.byType(GiuVan)).ban, isFalse, reason: 'chưa bắt đầu thì không hoãn khoá cập nhật');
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
    expect(t.widget<GiuVan>(find.byType(GiuVan)).ban, isTrue, reason: 'hộp kết quả còn mở: vẫn hoãn khoá');
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.bySemanticsLabel('3 trên 3 sao')), findsOneWidget);
    expect(find.text('Kỷ lục mới!'), findsOneWidget);
    expect(SoKyLuc(n, thongTinGame.id).daMo(1), isTrue);
    await t.widget<GiuVan>(find.byType(GiuVan)).ghi!();
    expect(SoKyLuc(n, thongTinGame.id).top(0).length, 1, reason: 'ghi trước khi khoá không ghi trùng kỷ lục');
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

  testWidgets('chọn Thư giãn: lưu lại, màn chơi không có thanh giờ và không thua', (t) async {
    final n = noiDaXemHuongDan();
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChonCap()));
    await t.pumpAndSettle();
    await t.tap(find.text('Thư giãn'));
    await t.pumpAndSettle();
    await t.tap(find.text('Làm quen'));
    await t.pumpAndSettle();
    expect(find.byType(ThanhGio), findsNothing);
    await t.tap(find.byKey(const ValueKey('o-1-1')));
    await t.pump(const Duration(minutes: 10));
    await t.pumpAndSettle();
    expect(find.text('Hết giờ!'), findsNothing);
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

  // Cổng ADR-0002 mục 3.3: 4,7 inch, máy tính bảng dọc/ngang, cỡ chữ hệ thống 1,3 và 2,0, Sáng/Tối.
  for (final (ten, co) in const [('4,7 inch', Size(375, 667)), ('nhỏ 320', Size(320, 568)), ('dài', Size(412, 915)), ('bảng dọc', Size(800, 1280)), ('bảng ngang', Size(1280, 800))]) {
    for (final chu in const [1.0, 1.3, 2.0]) {
      testWidgets('không tràn: $ten, chữ $chu', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = co;
        t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        t.platformDispatcher.textScaleFactorTestValue = chu;
        t.platformDispatcher.platformBrightnessTestValue = chu == 1.3 ? Brightness.dark : Brightness.light;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        final n = noiDaXemHuongDan();
        await SoKyLuc(n, thongTinGame.id).ghi(0, KetQuaLuot(diem: 1234, sao: 2, giay: 65, luot: 7, ngay: DateTime(2026)));
        for (final man in <Widget>[const ManChinh(), const ManChoi(chiSoCap: 4, hatGiong: 6), const ManChoi(chiSoCap: 0, hatGiong: 6), const ManChonCap(), const ManChuDe(), const ManKyLuc()]) {
          await t.pumpWidget(UngDungGame(key: UniqueKey(), thongTin: thongTinGame, noi: n, manDau: (_) => man));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: '${man.runtimeType}');
          // Màn 320 dp nhỏ hơn mức hỗ trợ (4,7 inch): chỉ cần không tràn.
          if (co.width >= 360) await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        }
      });
    }
  }

  testWidgets('giảm chuyển động: màn chính hiện đủ ngay, không chờ hoạt ảnh', (t) async {
    final n = noiDaXemHuongDan();
    CaiDat(n, thongTinGame.id).giamChuyenDong = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChinh()));
    await t.pump();
    await t.pump();
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('màn 384x592: nút chơi thấy ngay, không phải cuộn', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(384, 592);
    t.view.padding = const FakeViewPadding(top: 24);
    addTearDown(t.view.reset);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(t.getRect(find.text('Kỷ lục')).bottom, lessThanOrEqualTo(592));
  });
}
