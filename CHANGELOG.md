# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

## [1.2.1] - 02/01/2027

### Sửa

- Hình không còn khựng mỗi khi phát tiếng.
- Chạm mượt hơn: mỗi lượt chỉ vẽ lại chỗ thay đổi.

## [1.2.0] - 02/01/2027

### Thêm
- Chủ đề "Chợ nổi miền Tây": 18 hình tự vẽ đặt trong khay gỗ (ghe, nón lá, khăn rằn, sầu riêng, hủ tiếu...).
- Nối đúng thì có chiếc ghe chạy dọc tuyến, tới nơi nước bắn lên. Nối không được thì ô lắc ngang.

### Đổi
- Mục Quyền riêng tư ở màn Giới thiệu chỉ nói nơi lưu tiến độ và các kết nối mạng.
- Ô dồn lại rơi có gia tốc và nảy nhẹ. Các chuyển động này tắt khi máy bật giảm chuyển động.
- Nền là bản đồ kênh rạch có lục bình; con số và hình khối vẽ lại trên cùng khay gỗ.

### Bỏ
- Hai chủ đề biểu tượng cảm xúc "Động vật" và "Trái cây". Máy đang chọn hai chủ đề này tự chuyển sang "Chợ nổi miền Tây".

## [1.1.2] - 01/01/2027

### Đổi
- Có bản mới khi đang chơi thì màn "Cần cập nhật ứng dụng" chờ tới hết ván (tối đa 10 phút), không làm mất ván và kết quả.
- Kết quả luôn được ghi xuống máy trước khi màn này hiện.

## [1.1.0] - 30/12/2026

### Thêm
- Nhịp chơi Thư giãn: không giới hạn giờ, dọn sạch bàn được 1 sao và mở cấp kế tiếp. Chọn ở màn Chọn cấp.
- Bộ âm thanh riêng tự tổng hợp cho chạm, đúng, sai, thắng thay tiếng "tách" của hệ thống; tắt được trong Cài đặt.

### Đổi
- Giao diện riêng (phiếu game-kit BG-0043): bản đồ tàu điện. Mỗi lần nối là một tuyến màu chạy từ ga này tới ga kia rồi hai ô tan đi; màn chính tự vẽ năm tuyến mẫu; chọn cấp là lộ trình tám ga.
- Ô hình lớn hơn, lấp chỗ trống trên màn. Thanh giờ có hai ga ghi mốc 3 sao và 2 sao.
- Chủ đề Hình khối có thêm kiểu rỗng và có chấm để phân biệt không cần nhìn màu.

### Sửa
- Chế độ Tối: chữ và nút màu nhấn đạt tương phản 4,5:1. Cỡ chữ hệ thống 2,0 không còn tràn. Biểu tượng thanh trạng thái đọc được.

### Giới hạn đã biết
- Cấp 7 và 8 (7 và 8 cột): trên điện thoại hẹp, ô rộng khoảng 43 đến 47 dp, dưới mức 48 dp, vì bề ngang màn không đủ.

### Thêm
- App Android `app/` (Flutter 3.50.3, `com.tsumind.noihinhgiongnhau`, ADR-0002 game-kit Phase G3): 8 cấp giữ từ bản web (tên, số
  loại, điểm gốc), lưới xoay đứng cho điện thoại, luật nối tối đa hai lần rẽ đi vòng mép (BFS 0-1 ưu tiên ít lần rẽ), kiểu dồn ô
  đổi theo cấp (giữ nguyên, rơi xuống, dồn trái, dồn phải), chuỗi nối nhân điểm, đếm ngược và 3 sao theo thời gian còn, 3 gợi ý +
  2 lần trộn mỗi ván, tự xáo khi bế tắc, 4 chủ đề hình vẽ bằng Flutter, kỷ lục, tạm dừng/tự dừng khi rời app, không quyền mạng.
  26 test (21 luật chơi + 5 giao diện). CI `android.yml`.

### Đổi
- Đổi tên TsuDEV → TsuMIND (TM7, 01/12/2026): khung `tsumind-*` (chân trang, lõi game, biểu tượng TsuMIND), `<head>` sinh bởi `chuan-hoa-tsumind.py` (tiêu đề `| TsuMIND`), README / giấy phép / `package.json` `@tsumind/*`, kiểm tên nghiêm thoát 0 (ngoại lệ ở `allowlist-legacy.txt`). Tên miền giữ `*.tsudev.com` tới khi `tsumind.com` trả 200 (`docs/PLAN.md` Phase TM7b).

### Sửa
- `<html data-theme="dark">`, `<body data-platform="web">`: token màu tsudev có giá trị (12/11/2026).
- `app.js` tải `levels.json` / `assets/` theo vị trí module (`import.meta.url`), không theo URL trang (12/11/2026).

### Gỡ
- Trang ví dụ nhúng `web/sdk/` + `docs/SDK.md` (404 `levels.json`, `tileset.svg`; game độc lập, nơi khác tích hợp bằng liên kết) (12/11/2026).

### Bảo mật
- CSP bỏ `'unsafe-inline'` (script-src + style-src) (12/11/2026): `style=""` (HTML + chuỗi `innerHTML` danh sách bản lưu) -> lớp CSS trong `web/game-sau.css`; `sdk/example.html` tách `example.js` / `example.css`.
- `kiem-tra` (khung): chặn `'unsafe-inline'` trong `_headers`, `<script>` / `<style>` / `style=""` / `on*=""` nội tuyến
  trong HTML và chuỗi `style=""` trong mã nguồn JS.

### Thêm
- Triển khai production https://noi-hinh-giong-nhau.tsudev.com (Cloudflare Pages `tsudev-noi-hinh-giong-nhau`) (12/11/2026).
- Repo độc lập trong hệ sinh thái tsudev (12/11/2026): bộ quy ước tsudev v3.5.0, nhận diện tsudev (siêu dữ liệu,
  chân trang, token, bộ favicon / og-image / manifest), CSP, cổng kiểm `kiem-tra` + CI + hook gitleaks.

### Sửa
- `kiem-tra`: trong bản build bỏ qua `http://localhost` trần (không cổng, không đường dẫn) - thư viện dùng làm URL gốc
  để phân tích đường dẫn, không gọi mạng; mã nguồn vẫn bắt mọi dạng (12/11/2026).
