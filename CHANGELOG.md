# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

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
