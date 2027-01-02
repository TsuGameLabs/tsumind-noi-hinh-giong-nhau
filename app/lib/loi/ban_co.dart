/// Bàn cờ Nối Hình - Dart thuần, không phụ thuộc Flutter.
///
/// Lưới có viền rỗng một ô bốn phía (giữ đúng luật bản web `web/modules/gridManager.js`): đường nối được đi vòng ngoài
/// mép bàn. Toạ độ công khai (`Diem`) là toạ độ trong lưới có viền: ô chơi được nằm ở hàng 1..hang, cột 1..cot.
library;

import 'dart:collection';
import 'dart:math';

/// Một ô trên lưới có viền.
typedef Diem = ({int h, int c});

/// Kiểu dồn ô sau mỗi lần nối - đổi theo cấp để tăng độ khó.
enum KieuDon { giuNguyen, xuong, trai, phai }

class BanCo {
  BanCo(this.hang, this.cot) : _o = List.generate(hang + 2, (_) => List.filled(cot + 2, 0));

  /// Tạo bàn mới: `soLoai` loại hình rải đều thành từng cặp, xáo ngẫu nhiên, bảo đảm có ít nhất một nước đi.
  factory BanCo.taoMoi({required int hang, required int cot, required int soLoai, required Random ngauNhien}) {
    assert((hang * cot).isEven, 'Số ô phải chẵn');
    final b = BanCo(hang, cot);
    final ds = <int>[];
    for (var i = 0; i < hang * cot ~/ 2; i++) {
      final loai = i % soLoai + 1;
      ds
        ..add(loai)
        ..add(loai);
    }
    var k = 0;
    ds.shuffle(ngauNhien);
    for (var h = 1; h <= hang; h++) {
      for (var c = 1; c <= cot; c++) {
        b._o[h][c] = ds[k++];
      }
    }
    if (b.timCapBatKy() == null) b.tron(ngauNhien);
    return b;
  }

  /// Dựng từ ma trận ô chơi (không viền) - cho test và khôi phục.
  factory BanCo.tuMaTran(List<List<int>> m) {
    final b = BanCo(m.length, m.first.length);
    for (var h = 0; h < m.length; h++) {
      for (var c = 0; c < m.first.length; c++) {
        b._o[h + 1][c + 1] = m[h][c];
      }
    }
    return b;
  }

  final int hang;
  final int cot;
  final List<List<int>> _o;

  /// Loại hình ở ô (0 = trống). Ô viền luôn 0.
  int loai(Diem d) => _o[d.h][d.c];

  bool trong(Diem d) => _o[d.h][d.c] == 0;

  int get soOConLai {
    var n = 0;
    for (var h = 1; h <= hang; h++) {
      for (var c = 1; c <= cot; c++) {
        if (_o[h][c] != 0) n++;
      }
    }
    return n;
  }

  bool get daSach => soOConLai == 0;

  Iterable<Diem> get cacOCoHinh sync* {
    for (var h = 1; h <= hang; h++) {
      for (var c = 1; c <= cot; c++) {
        if (_o[h][c] != 0) yield (h: h, c: c);
      }
    }
  }

  static const _huong = [(-1, 0), (0, 1), (1, 0), (0, -1)];

  /// Đường nối hai ô cùng loại với tối đa hai lần rẽ (ba đoạn thẳng), chỉ đi qua ô trống hoặc viền.
  /// Trả về các điểm gấp khúc gồm cả hai đầu (2-4 điểm), hoặc null nếu không nối được.
  /// BFS 0-1 theo (ô, hướng) với chi phí = số lần rẽ: luôn tìm đường ít lần rẽ nhất, rồi ngắn nhất trong số đó.
  List<Diem>? timDuong(Diem a, Diem b) {
    if (a == b || trong(a) || loai(a) != loai(b)) return null;
    final soHang = hang + 2, soCot = cot + 2;
    int ma(int h, int c, int d) => (h * soCot + c) * 4 + d;
    final reTot = List.filled(soHang * soCot * 4, 99);
    final cha = List.filled(soHang * soCot * 4, -1);
    final q = ListQueue<(int, int, int, int)>(); // h, c, hướng, số lần rẽ
    for (var d = 0; d < 4; d++) {
      final h = a.h + _huong[d].$1, c = a.c + _huong[d].$2;
      if (h < 0 || h >= soHang || c < 0 || c >= soCot) continue;
      if ((h, c) != (b.h, b.c) && _o[h][c] != 0) continue;
      reTot[ma(h, c, d)] = 0;
      cha[ma(h, c, d)] = -2; // đi thẳng từ a
      q.addLast((h, c, d, 0));
    }
    while (q.isNotEmpty) {
      final (h, c, d, re) = q.removeFirst();
      if (re > reTot[ma(h, c, d)]) continue;
      if (h == b.h && c == b.c) return _dungDuong(a, ma(h, c, d), cha, soCot);
      for (var nd = 0; nd < 4; nd++) {
        if (nd == (d + 2) % 4) continue; // không quay đầu
        final nre = re + (nd == d ? 0 : 1);
        if (nre > 2) continue;
        final nh = h + _huong[nd].$1, nc = c + _huong[nd].$2;
        if (nh < 0 || nh >= soHang || nc < 0 || nc >= soCot) continue;
        if ((nh, nc) != (b.h, b.c) && _o[nh][nc] != 0) continue;
        final k = ma(nh, nc, nd);
        if (nre >= reTot[k]) continue;
        reTot[k] = nre;
        cha[k] = ma(h, c, d);
        nd == d ? q.addFirst((nh, nc, nd, nre)) : q.addLast((nh, nc, nd, nre));
      }
    }
    return null;
  }

  List<Diem> _dungDuong(Diem a, int cuoi, List<int> cha, int soCot) {
    final o = <Diem>[];
    var k = cuoi;
    while (k >= 0) {
      final x = k ~/ 4;
      o.add((h: x ~/ soCot, c: x % soCot));
      k = cha[k];
    }
    o
      ..add(a)
      ..setAll(0, o.reversed.toList());
    // Rút gọn thành các điểm gấp khúc.
    final g = <Diem>[o.first];
    for (var i = 1; i < o.length - 1; i++) {
      final t = o[i - 1], n = o[i + 1];
      if ((o[i].h - t.h, o[i].c - t.c) != (n.h - o[i].h, n.c - o[i].c)) g.add(o[i]);
    }
    return g..add(o.last);
  }

  /// Nối được hay không, không dựng đường: cùng kết quả với `timDuong(a, b) != null` nhưng nhanh hơn nhiều, để dò cả bàn sau mỗi lần nối.
  /// Tối đa hai lần rẽ nghĩa là có một đoạn thẳng đứng (hoặc ngang) trống nối vùng đi ngang (hoặc dọc) của hai ô.
  bool noiDuoc(Diem a, Diem b) {
    if (a == b || trong(a) || loai(a) != loai(b)) return false;
    if ((a.h - b.h).abs() + (a.c - b.c).abs() == 1) return true;
    return _noiQua(a.h, a.c, b.h, b.c, cot + 2, (h, c) => _o[h][c]) || _noiQua(a.c, a.h, b.c, b.h, hang + 2, (c, h) => _o[h][c]);
  }

  /// Ô (h1, c1) và (h2, c2): đi ngang, rồi dọc theo một cột, rồi đi ngang. [n] là số cột.
  static bool _noiQua(int h1, int c1, int h2, int c2, int n, int Function(int, int) o) {
    (int, int) vung(int h, int c) {
      var t = c, p = c;
      while (t > 0 && o(h, t - 1) == 0) {
        t--;
      }
      while (p < n - 1 && o(h, p + 1) == 0) {
        p++;
      }
      return (t, p);
    }

    final (t1, p1) = vung(h1, c1);
    final (t2, p2) = vung(h2, c2);
    final tren = min(h1, h2), duoi = max(h1, h2);
    for (var c = max(t1, t2); c <= min(p1, p2); c++) {
      var h = tren + 1;
      while (h < duoi && o(h, c) == 0) {
        h++;
      }
      if (h >= duoi) return true;
    }
    return false;
  }

  /// Một cặp nối được bất kỳ (dùng cho gợi ý và phát hiện bế tắc), hoặc null.
  (Diem, Diem)? timCapBatKy() {
    final theoLoai = <int, List<Diem>>{};
    for (final d in cacOCoHinh) {
      (theoLoai[loai(d)] ??= []).add(d);
    }
    for (final ds in theoLoai.values) {
      for (var i = 0; i < ds.length; i++) {
        for (var j = i + 1; j < ds.length; j++) {
          if (noiDuoc(ds[i], ds[j])) return (ds[i], ds[j]);
        }
      }
    }
    return null;
  }

  void xoaCap(Diem a, Diem b) {
    _o[a.h][a.c] = 0;
    _o[b.h][b.c] = 0;
  }

  /// Xáo lại các hình còn lại trên đúng các ô đang có hình, tới khi có nước đi. Trả về false nếu bàn đã sạch.
  bool tron(Random ngauNhien) {
    final o = cacOCoHinh.toList();
    if (o.isEmpty) return false;
    final loaiCon = [for (final d in o) loai(d)];
    for (var lan = 0; lan < 200; lan++) {
      loaiCon.shuffle(ngauNhien);
      for (var i = 0; i < o.length; i++) {
        _o[o[i].h][o[i].c] = loaiCon[i];
      }
      if (timCapBatKy() != null) return true;
    }
    // Rất hiếm (bàn gần kín, nhiều loại): đặt chắc một cặp cạnh nhau.
    for (var i = 0; i < o.length; i++) {
      for (var j = 0; j < o.length; j++) {
        if (i != j && (o[i].h - o[j].h).abs() + (o[i].c - o[j].c).abs() == 1) {
          final l = loai(o[i]);
          final k = [for (var x = 0; x < o.length; x++) x].firstWhere((x) => x != i && loai(o[x]) == l);
          final t = _o[o[j].h][o[j].c];
          _o[o[j].h][o[j].c] = l;
          _o[o[k].h][o[k].c] = t;
          return true;
        }
      }
    }
    return true;
  }

  /// Dồn ô theo kiểu của cấp. Trả về bản đồ vị trí cũ -> mới của các ô đã dời (cho hoạt ảnh).
  Map<Diem, Diem> don(KieuDon kieu) {
    final doi = <Diem, Diem>{};
    void dat(Diem cu, Diem moi) {
      if (cu != moi) {
        _o[moi.h][moi.c] = _o[cu.h][cu.c];
        _o[cu.h][cu.c] = 0;
        doi[cu] = moi;
      }
    }

    switch (kieu) {
      case KieuDon.giuNguyen:
        break;
      case KieuDon.xuong:
        for (var c = 1; c <= cot; c++) {
          var dich = hang;
          for (var h = hang; h >= 1; h--) {
            if (_o[h][c] != 0) dat((h: h, c: c), (h: dich--, c: c));
          }
        }
      case KieuDon.trai:
        for (var h = 1; h <= hang; h++) {
          var dich = 1;
          for (var c = 1; c <= cot; c++) {
            if (_o[h][c] != 0) dat((h: h, c: c), (h: h, c: dich++));
          }
        }
      case KieuDon.phai:
        for (var h = 1; h <= hang; h++) {
          var dich = cot;
          for (var c = cot; c >= 1; c--) {
            if (_o[h][c] != 0) dat((h: h, c: c), (h: h, c: dich--));
          }
        }
    }
    return doi;
  }

  List<List<int>> get maTran => [
        for (var h = 1; h <= hang; h++) [for (var c = 1; c <= cot; c++) _o[h][c]],
      ];
}
