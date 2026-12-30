/// Một ván Nối Hình - Dart thuần. Giao diện chỉ gọi `cham`, `goiY`, `tronLai`, `troiThoiGian` và đọc trạng thái.
library;

import 'dart:math';

import 'ban_co.dart';
import 'cap_do.dart';

enum LoaiSuKien { boQua, chon, boChon, doiChon, khongNoiDuoc, noi, thang, thua }

class SuKien {
  const SuKien(this.loai, {this.duong, this.diemCong = 0, this.don = const {}, this.tuTron = false});
  final LoaiSuKien loai;

  /// Đường nối (điểm gấp khúc, toạ độ lưới có viền) khi `noi`/`thang`.
  final List<Diem>? duong;
  final int diemCong;

  /// Ô đã dời do dồn (cũ -> mới).
  final Map<Diem, Diem> don;

  /// Bàn bế tắc sau lần nối và đã tự xáo lại (không tốn lượt trộn).
  final bool tuTron;
}

class VanChoi {
  VanChoi(this.capDo, {int? hatGiong, this.thuGian = false})
      : _ngauNhien = Random(hatGiong),
        msConLai = capDo.giay * 1000 {
    ban = BanCo.taoMoi(hang: capDo.hang, cot: capDo.cot, soLoai: capDo.soLoai, ngauNhien: _ngauNhien);
  }

  final CapDo capDo;

  /// Thư giãn: không giới hạn thời gian, dọn sạch bàn được một sao (đủ để mở cấp kế tiếp).
  final bool thuGian;
  int _msThuGian = 0;
  final Random _ngauNhien;
  late final BanCo ban;

  Diem? dangChon;
  int diem = 0;
  int chuoi = 0;
  int chuoiDaiNhat = 0;
  int soCapDaNoi = 0;
  int goiYCon = soGoiYMoiVan;
  int tronCon = soTronMoiVan;
  int msConLai;
  int _msLanNoiCuoi = -1 << 30;
  bool daBatDau = false;

  bool get xong => thang || thua;
  bool get thang => ban.daSach;
  bool get thua => msConLai <= 0 && !ban.daSach;
  int get msDaChoi => thuGian ? _msThuGian : capDo.giay * 1000 - msConLai;
  int get giayConLai => (msConLai / 1000).ceil();
  int get sao => !thang ? 0 : (thuGian ? 1 : capDo.saoTheoGiayCon(giayConLai));

  /// Trừ thời gian. Trả về sự kiện thua nếu vừa hết giờ.
  SuKien troiThoiGian(int ms) {
    if (!daBatDau || xong) return const SuKien(LoaiSuKien.boQua);
    if (thuGian) {
      _msThuGian += ms;
      return const SuKien(LoaiSuKien.boQua);
    }
    msConLai = max(0, msConLai - ms);
    return thua ? const SuKien(LoaiSuKien.thua) : const SuKien(LoaiSuKien.boQua);
  }

  SuKien cham(Diem d) {
    if (xong || ban.trong(d)) return const SuKien(LoaiSuKien.boQua);
    daBatDau = true;
    final a = dangChon;
    if (a == null) {
      dangChon = d;
      return const SuKien(LoaiSuKien.chon);
    }
    if (a == d) {
      dangChon = null;
      return const SuKien(LoaiSuKien.boChon);
    }
    if (ban.loai(a) != ban.loai(d)) {
      dangChon = d;
      return const SuKien(LoaiSuKien.doiChon);
    }
    final duong = ban.timDuong(a, d);
    if (duong == null) {
      dangChon = d;
      return const SuKien(LoaiSuKien.khongNoiDuoc);
    }
    dangChon = null;
    ban.xoaCap(a, d);
    soCapDaNoi++;
    final msNay = msDaChoi;
    chuoi = msNay - _msLanNoiCuoi <= msGiuChuoi ? chuoi + 1 : 1;
    _msLanNoiCuoi = msNay;
    chuoiDaiNhat = max(chuoiDaiNhat, chuoi);
    // Giữ công thức bản web (scoreManager.js): +25% mỗi bậc chuỗi (tối đa 12 bậc), tới +60% theo thời gian còn lại.
    final heSoChuoi = 1 + min(chuoi - 1, 12) * 0.25;
    final heSoGio = thuGian ? 1.0 : 1 + (msConLai / (capDo.giay * 1000)) * 0.6;
    final cong = max(1, (capDo.diemGoc * heSoChuoi * heSoGio).round());
    diem += cong;
    if (ban.daSach) return SuKien(LoaiSuKien.thang, duong: duong, diemCong: cong);
    final don = ban.don(capDo.don);
    var tuTron = false;
    if (ban.timCapBatKy() == null) {
      ban.tron(_ngauNhien);
      tuTron = true;
    }
    return SuKien(LoaiSuKien.noi, duong: duong, diemCong: cong, don: don, tuTron: tuTron);
  }

  /// Một cặp nối được; trừ một lượt gợi ý. Null nếu hết lượt.
  (Diem, Diem)? goiY() {
    if (goiYCon <= 0 || xong) return null;
    final cap = ban.timCapBatKy();
    if (cap != null) goiYCon--;
    return cap;
  }

  /// Xáo lại bàn; trừ một lượt trộn.
  bool tronLai() {
    if (tronCon <= 0 || xong) return false;
    tronCon--;
    dangChon = null;
    ban.tron(_ngauNhien);
    return true;
  }
}
