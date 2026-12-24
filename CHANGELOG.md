# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

### Đổi
- **Bỏ chơi trên trình duyệt** (ADR-0002 game-kit Phase G2, chủ dự án 25/12/2026): `web/index.html` thành trang giới thiệu app
  Android, sinh bởi `tsumind-game-kit/tools/sinh-gioi-thieu.mjs` từ `danh-muc.json` (chỉ HTML + CSS `shared/gioi-thieu.css`,
  JSON-LD `SoftwareApplication`); ảnh chụp app thật ở `web/anh/` (dựng từ app bằng `flutter test`, WebP 540 px). Gỡ mã chơi web
  (vẫn còn trong lịch sử git). `tools/kiem-tra.mjs` (khung) cho phép không gian tên `schema.org`.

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
