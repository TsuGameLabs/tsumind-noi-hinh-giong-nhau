/// Cấp độ Nối Hình - 8 cấp giữ từ bản web (`web/levels.json`: tên, số loại, thời gian, điểm gốc), lưới xoay đứng
/// (hàng ≥ cột) cho màn điện thoại dọc, thêm kiểu dồn ô đổi dần để cấp sau khó hơn.
library;

import 'ban_co.dart';

class CapDo {
  const CapDo({
    required this.ten,
    required this.hang,
    required this.cot,
    required this.soLoai,
    required this.giay,
    required this.diemGoc,
    required this.chuDe,
    required this.don,
  });

  final String ten;
  final int hang;
  final int cot;
  final int soLoai;

  /// Thời gian của ván (giây). Hết giờ là thua.
  final int giay;
  final int diemGoc;
  final String chuDe;
  final KieuDon don;

  int get soCap => hang * cot ~/ 2;

  /// Sao theo phần thời gian còn lại khi dọn sạch bàn: ≥ 50% ba sao, ≥ 25% hai sao, còn lại một sao.
  int saoTheoGiayCon(int giayCon) {
    final ti = giayCon / giay;
    return ti >= 0.5 ? 3 : (ti >= 0.25 ? 2 : 1);
  }
}

const soGoiYMoiVan = 3;
const soTronMoiVan = 2;

/// Cửa sổ giữ chuỗi nối liên tiếp (ms). Bản web dùng 1,2 giây cho chuột; điện thoại cần lâu hơn để mắt dò cặp kế tiếp.
const msGiuChuoi = 4000;

const dsCapDo = <CapDo>[
  CapDo(ten: 'Làm quen', hang: 4, cot: 4, soLoai: 4, giay: 210, diemGoc: 40, chuDe: 'con-so', don: KieuDon.giuNguyen),
  CapDo(ten: 'Nhanh mắt', hang: 6, cot: 4, soLoai: 6, giay: 190, diemGoc: 55, chuDe: 'con-so', don: KieuDon.giuNguyen),
  CapDo(ten: 'Tập trung', hang: 6, cot: 5, soLoai: 8, giay: 170, diemGoc: 70, chuDe: 'dong-vat', don: KieuDon.xuong),
  CapDo(ten: 'Ghi nhớ', hang: 8, cot: 5, soLoai: 10, giay: 160, diemGoc: 90, chuDe: 'dong-vat', don: KieuDon.xuong),
  CapDo(ten: 'Tăng tốc', hang: 8, cot: 6, soLoai: 12, giay: 170, diemGoc: 115, chuDe: 'trai-cay', don: KieuDon.trai),
  CapDo(ten: 'Đường dài', hang: 10, cot: 6, soLoai: 14, giay: 190, diemGoc: 145, chuDe: 'trai-cay', don: KieuDon.phai),
  CapDo(ten: 'Siêu tốc', hang: 10, cot: 7, soLoai: 16, giay: 200, diemGoc: 175, chuDe: 'hinh-khoi', don: KieuDon.xuong),
  CapDo(ten: 'Cao thủ', hang: 10, cot: 8, soLoai: 18, giay: 220, diemGoc: 220, chuDe: 'hinh-khoi', don: KieuDon.trai),
];
