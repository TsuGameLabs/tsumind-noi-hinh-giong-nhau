import 'package:noi_hinh_giong_nhau/giao_dien/mat_o.dart';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:noi_hinh_giong_nhau/loi/ban_co.dart';
import 'package:noi_hinh_giong_nhau/loi/cap_do.dart';
import 'package:noi_hinh_giong_nhau/loi/van_choi.dart';

Diem d(int h, int c) => (h: h, c: c);

Map<int, int> demLoai(BanCo b) {
  final m = <int, int>{};
  for (final o in b.cacOCoHinh) {
    m[b.loai(o)] = (m[b.loai(o)] ?? 0) + 1;
  }
  return m;
}

void main() {
  group('tìm đường (tối đa 2 lần rẽ)', () {
    test('kề nhau và thẳng hàng qua ô trống: 0 lần rẽ', () {
      final b = BanCo.tuMaTran([
        [1, 1, 2],
        [3, 0, 3],
        [2, 4, 4],
      ]);
      expect(b.timDuong(d(1, 1), d(1, 2)), [d(1, 1), d(1, 2)]);
      expect(b.timDuong(d(2, 1), d(2, 3)), [d(2, 1), d(2, 3)]);
    });

    test('một lần rẽ (chữ L)', () {
      final b = BanCo.tuMaTran([
        [1, 0, 0],
        [5, 6, 1],
      ]);
      expect(b.timDuong(d(1, 1), d(2, 3)), [d(1, 1), d(1, 3), d(2, 3)]);
    });

    test('ba lần rẽ mới tới được (đi vòng ngoài): không nối', () {
      final b = BanCo.tuMaTran([
        [1, 0, 5],
        [6, 7, 1],
        [8, 9, 6],
      ]);
      expect(b.timDuong(d(1, 1), d(2, 3)), isNull);
    });

    test('hai lần rẽ đi vòng ngoài mép bàn', () {
      final b = BanCo.tuMaTran([
        [1, 2, 1],
        [3, 4, 5],
      ]);
      expect(b.timDuong(d(1, 1), d(1, 3)), [d(1, 1), d(0, 1), d(0, 3), d(1, 3)]);
    });

    test('cần 3 lần rẽ thì không nối được', () {
      // Hai số 1 ở hai góc chéo của vùng bị bao kín, chỉ có đường chữ Z ba lần rẽ bên trong.
      final b = BanCo.tuMaTran([
        [9, 9, 9, 9, 9],
        [9, 1, 0, 8, 9],
        [9, 7, 0, 0, 9],
        [9, 6, 5, 1, 9],
        [9, 9, 9, 9, 9],
      ]);
      // (2,2)->(2,3)->(3,3)->(3,4)->(4,4): rẽ 3 lần. Mọi đường khác bị chặn.
      expect(b.timDuong(d(2, 2), d(4, 4)), isNull);
    });

    test('khác loại, cùng ô, ô trống: null', () {
      final b = BanCo.tuMaTran([
        [1, 2],
        [0, 0],
      ]);
      expect(b.timDuong(d(1, 1), d(1, 2)), isNull);
      expect(b.timDuong(d(1, 1), d(1, 1)), isNull);
      expect(b.timDuong(d(2, 1), d(2, 2)), isNull);
    });

    test('ưu tiên đường ít lần rẽ nhất', () {
      final b = BanCo.tuMaTran([
        [1, 0, 0, 1],
      ]);
      expect(b.timDuong(d(1, 1), d(1, 4)), [d(1, 1), d(1, 4)]);
    });
  });

  group('dồn ô', () {
    List<List<int>> sau(KieuDon k) {
      final b = BanCo.tuMaTran([
        [1, 0, 2],
        [0, 3, 0],
        [4, 0, 0],
      ]);
      b.don(k);
      return b.maTran;
    }

    test('giữ nguyên', () => expect(sau(KieuDon.giuNguyen), [[1, 0, 2], [0, 3, 0], [4, 0, 0]]));
    test('rơi xuống', () => expect(sau(KieuDon.xuong), [[0, 0, 0], [1, 0, 0], [4, 3, 2]]));
    test('dồn trái', () => expect(sau(KieuDon.trai), [[1, 2, 0], [3, 0, 0], [4, 0, 0]]));
    test('dồn phải', () => expect(sau(KieuDon.phai), [[0, 1, 2], [0, 0, 3], [0, 0, 4]]));

    test('trả về bản đồ dời đúng', () {
      final b = BanCo.tuMaTran([
        [1],
        [0],
      ]);
      expect(b.don(KieuDon.xuong), {d(1, 1): d(2, 1)});
    });
  });

  group('tạo bàn và trộn', () {
    test('mọi cấp: đủ cặp, mỗi loại số chẵn, luôn có nước đi', () {
      for (final c in dsCapDo) {
        for (var hat = 0; hat < 20; hat++) {
          final b = BanCo.taoMoi(hang: c.hang, cot: c.cot, soLoai: c.soLoai, ngauNhien: Random(hat));
          expect(b.soOConLai, c.hang * c.cot);
          expect(demLoai(b).values.every((n) => n.isEven), isTrue);
          expect(demLoai(b).length, c.soLoai);
          expect(b.timCapBatKy(), isNotNull, reason: '${c.ten} hạt $hat');
        }
      }
    });

    test('trộn giữ nguyên tập hình và vị trí ô có hình, tạo được nước đi', () {
      final b = BanCo.tuMaTran([
        [1, 2, 0],
        [2, 1, 0],
      ]);
      // Không nước đi? (1,1)-(2,2) chéo cần vòng: (1,1)->(0,1)... thực tế có thể nối; chỉ kiểm bất biến.
      final truoc = demLoai(b);
      final oTruoc = b.cacOCoHinh.toSet();
      expect(b.tron(Random(1)), isTrue);
      expect(demLoai(b), truoc);
      expect(b.cacOCoHinh.toSet(), oTruoc);
      expect(b.timCapBatKy(), isNotNull);
    });
  });

  group('ván chơi', () {
    test('giải hết bàn bằng gợi ý nội bộ: thắng, sao theo thời gian', () {
      for (var cap = 0; cap < dsCapDo.length; cap++) {
        final v = VanChoi(dsCapDo[cap], hatGiong: cap);
        var buoc = 0;
        while (!v.xong) {
          final cap0 = v.ban.timCapBatKy()!;
          expect(v.cham(cap0.$1).loai, LoaiSuKien.chon);
          final sk = v.cham(cap0.$2);
          expect(sk.loai, anyOf(LoaiSuKien.noi, LoaiSuKien.thang));
          expect(sk.diemCong, greaterThan(0));
          expect(++buoc, lessThanOrEqualTo(dsCapDo[cap].soCap));
        }
        expect(v.thang, isTrue);
        expect(v.soCapDaNoi, dsCapDo[cap].soCap);
        expect(v.sao, 3);
      }
    });

    test('chuỗi tăng khi nối nhanh, đứt khi quá cửa sổ giữ chuỗi', () {
      final v = VanChoi(dsCapDo[0], hatGiong: 3);
      void noi() {
        final c = v.ban.timCapBatKy()!;
        v
          ..cham(c.$1)
          ..cham(c.$2);
      }

      noi();
      expect(v.chuoi, 1);
      noi();
      expect(v.chuoi, 2);
      v.troiThoiGian(msGiuChuoi + 1);
      noi();
      expect(v.chuoi, 1);
      expect(v.chuoiDaiNhat, 2);
    });

    test('hết giờ là thua, 0 sao, không nhận chạm nữa', () {
      final v = VanChoi(dsCapDo[0], hatGiong: 1);
      final c = v.ban.timCapBatKy()!;
      v.cham(c.$1);
      expect(v.troiThoiGian(dsCapDo[0].giay * 1000).loai, LoaiSuKien.thua);
      expect(v.thua, isTrue);
      expect(v.sao, 0);
      expect(v.cham(c.$2).loai, LoaiSuKien.boQua);
    });

    test('thư giãn: không bao giờ hết giờ, thắng được một sao', () {
      final v = VanChoi(dsCapDo[0], hatGiong: 3, thuGian: true);
      v.cham(v.ban.cacOCoHinh.first);
      v.troiThoiGian(dsCapDo[0].giay * 5000);
      expect(v.thua, isFalse);
      expect(v.msDaChoi, dsCapDo[0].giay * 5000);
      v.cham(v.dangChon!);
      while (!v.xong) {
        final (a, b) = v.ban.timCapBatKy()!;
        v
          ..cham(a)
          ..cham(b);
      }
      expect(v.sao, 1);
    });

    test('đồng hồ chỉ chạy sau lần chạm đầu', () {
      final v = VanChoi(dsCapDo[0], hatGiong: 1);
      v.troiThoiGian(5000);
      expect(v.msConLai, dsCapDo[0].giay * 1000);
    });

    test('chọn / bỏ chọn / đổi chọn khi khác loại', () {
      final v = VanChoi(dsCapDo[1], hatGiong: 4);
      final o = v.ban.cacOCoHinh.toList();
      final a = o.first;
      final khac = o.firstWhere((x) => v.ban.loai(x) != v.ban.loai(a));
      expect(v.cham(a).loai, LoaiSuKien.chon);
      expect(v.cham(a).loai, LoaiSuKien.boChon);
      expect(v.dangChon, isNull);
      v.cham(a);
      expect(v.cham(khac).loai, LoaiSuKien.doiChon);
      expect(v.dangChon, khac);
    });

    test('gợi ý và trộn có giới hạn lượt', () {
      final v = VanChoi(dsCapDo[2], hatGiong: 2);
      for (var i = 0; i < soGoiYMoiVan; i++) {
        final g = v.goiY();
        expect(g, isNotNull);
        expect(v.ban.timDuong(g!.$1, g.$2), isNotNull);
      }
      expect(v.goiY(), isNull);
      for (var i = 0; i < soTronMoiVan; i++) {
        expect(v.tronLai(), isTrue);
      }
      expect(v.tronLai(), isFalse);
    });

    test('ngưỡng sao theo thời gian còn', () {
      final c = dsCapDo[0];
      expect(c.saoTheoGiayCon(c.giay), 3);
      expect(c.saoTheoGiayCon((c.giay * 0.5).ceil()), 3);
      expect(c.saoTheoGiayCon((c.giay * 0.3).ceil()), 2);
      expect(c.saoTheoGiayCon(1), 1);
    });
  });

  test('dò nhanh noiDuoc cho cùng kết quả với tìm đường', () {
    final nn = Random(7);
    for (var v = 0; v < 300; v++) {
      final h = 2 + nn.nextInt(5), c = 2 + nn.nextInt(5), day = 0.2 + 0.7 * nn.nextDouble();
      final b = BanCo.tuMaTran([
        for (var i = 0; i < h; i++) [for (var j = 0; j < c; j++) nn.nextDouble() < day ? 1 + nn.nextInt(2) : 0],
      ]);
      final o = [for (var i = 1; i <= h; i++) for (var j = 1; j <= c; j++) (h: i, c: j)];
      for (final x in o) {
        for (final y in o) {
          expect(b.noiDuoc(x, y), b.timDuong(x, y) != null, reason: 'ván $v: $x - $y');
        }
      }
    }
  });

  test('chủ đề đã lưu ở bản cũ mà nay bỏ thì về chủ đề đầu', () {
    for (final cu in ['dong-vat', 'trai-cay']) {
      expect(chuDeTheoId(cu).id, 'cho-noi');
    }
    expect(chuDeTheoId('hinh-khoi').id, 'hinh-khoi');
  });
}
