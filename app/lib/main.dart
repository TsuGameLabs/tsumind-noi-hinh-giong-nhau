import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'giao_dien/man_phu.dart';

const thongTinGame = ThongTinGame(
  id: 'noi-hinh-giong-nhau',
  ten: 'Nối Hình',
  moTa: 'Nối hai hình giống nhau bằng đường gấp khúc tối đa hai lần rẽ trước khi hết giờ - 8 cấp, 4 chủ đề, chuỗi nối liên tiếp nhân điểm.',
  phienBan: '1.1.1',
  logo: 'assets/logo.png',
  mauNhan: Color(0xFF064A81),
  trangWeb: 'game.tsumind.com/noi-hinh-giong-nhau/',
  cachChoi: [
    ('Chọn hai hình giống nhau', 'Chạm một hình rồi chạm hình giống nó. Nếu nối được bằng đường gấp khúc tối đa hai lần rẽ đi qua ô trống, cặp hình biến mất.', Icons.touch_app_rounded),
    ('Đường đi vòng mép', 'Đường nối được đi vòng ra ngoài mép bàn. Từ cấp 3 các hình còn lại sẽ rơi xuống hoặc dồn sang một bên sau mỗi lần nối.', Icons.turn_right_rounded),
    ('Nhanh tay, giữ chuỗi', 'Nối liên tiếp trong 4 giây để nhân điểm. Dọn sạch bàn khi còn nhiều thời gian để được 3 sao. Có Gợi ý và Trộn khi bí.', Icons.bolt_rounded),
    ('Thư giãn không tính giờ', 'Muốn chơi thong thả thì vào Chọn cấp, bật Thư giãn: không giới hạn thời gian, dọn sạch bàn được 1 sao và mở cấp kế tiếp.', Icons.spa_rounded),
  ],
);

Future<void> main() => chayGame(thongTin: thongTinGame, manDau: (_) => const ManChinh());
