# PLAN.md - tsumind-noi-hinh-giong-nhau

> Kế hoạch theo Phase (`.standards/docs/AGENT_PROTOCOL.md` mục 4.2). Phase TM7 (đổi tên TsuDEV → TsuMIND) đã xong ở
> PR `chore(brand): đổi tên TsuDEV → TsuMIND (TM7)`; phần dưới là phần chờ, làm ngay khi điều kiện đạt.

## Phase TM7b - Phần chờ của TM7 (làm ngay khi điều kiện đạt, không chờ phiếu mới)

- [x] **B9 bật tên miền mới** (01/12/2026, phiếu game-kit TM7H: canonical/og/og-image sang `tsumind.com`, đã deploy) - mở khoá khi `curl -sI https://noi-hinh-giong-nhau.tsumind.com` trả `200` VÀ game-kit đã đặt
      `danh-muc.json` `mien.hien_hanh = "tsumind.com"` (TM7b game-kit). Việc: chạy lại `chuan-hoa-tsumind.py noi-hinh-giong-nhau`
      (canonical / og:url / og:image), README mục Tên miền, gỡ các dòng `tsudev\.com` khỏi `allowlist-legacy.txt`,
      deploy Pages. Pages project `tsudev-noi-hinh-giong-nhau` giữ tên (hạ tầng, D-07); `noi-hinh-giong-nhau.tsudev.com` còn 301 tới TM11.
- [x] **B7 CI kiểm tên nghiêm** - bước `NAMING_LEGACY=full NAMING_STRICT=1 .standards/scripts/check-naming.sh` thêm ở
      `khung/.github/workflows/standards.yml` của game-kit rồi đồng bộ về (không sửa tại đây). Repo này đã thoát 0 khi TM7 xong.
      - Xong 01/12/2026: game-kit #13 thêm bước nghiêm vào `khung/` CI, đồng bộ về repo này ở #9.
- [ ] **Email `@tsumind.com`** - mở khoá khi TM10 báo xong; repo hiện không có địa chỉ email riêng.

## Phase G3 - App Android, bỏ chơi trên trình duyệt (ADR-0002 game-kit, chủ dự án 25/12/2026)

Nguồn: TsuGameLabs/tsumind-game-kit `docs/adr/0002-tro-choi-la-app-android-truoc-bo-choi-tren-trinh-duyet.md`. Thứ tự toàn mảng: G1 Lật Mảnh Ghép → G2 trang giới thiệu 6 game → G3 Nối Hình → G4 Chú Chim → G5 Xin Chào Núi Cấm → G6 Luyện Gõ Phím.

- [x] (rà 29/12/2026: `minSdk` 24, `applicationId` đúng, lõi `app/lib/loi/` không import Flutter) Thư mục `app/`: Flutter 3.50.3, `applicationId` `com.tsumind.noihinhgiongnhau`, lõi luật chơi Dart thuần ở `app/lib/loi/` (không import
      Flutter) + test đơn vị phủ mọi luật; giao diện: widget Flutter + `CustomPainter` (vẽ đường nối); khung chung qua gói `tsumind_game_kit` chép một chiều vào `app/goi/` (`tools/dong-bo-goi-flutter.mjs` của game-kit; repo riêng tư nên CI không kéo git dependency được).
- [ ] Giữ luật nối tối đa hai lần rẽ, điểm, combo, cấp độ tăng dần; tìm đường bằng BFS trong lõi Dart thuần, có test cho mọi dạng đường.
- [ ] Đủ màn: mở đầu, chọn cấp/chặng, hướng dẫn lần đầu, tạm dừng/tiếp tục (tự dừng khi rời app), kết quả + sao, kỷ lục, cài đặt âm thanh/rung,
      giới thiệu + quyền riêng tư; toàn bộ tiếng Việt.
- [ ] (rà 29/12/2026: quyền và kích thước ĐẠT, CI kiểm ở mọi PR; còn khởi động lạnh và khung hình, cần máy thật) Không quyền `INTERNET`; APK mỗi ABI tải ≤ 10 MiB (thô ≤ 20 MiB); khởi động lạnh ≤ 2 giây; 60 khung hình/giây không khung > 32 ms (ADR-0002 mục 3.3).
- [x] (rà 29/12/2026: CI Android đạt ở PR 1.1.0, mọi action ghim SHA) Workflow CI `android.yml`: phân tích, test, dựng APK tách ABI + AAB ở mọi PR, kiểm quyền và kích thước; action ghim SHA.
- [x] Gỡ `web/` (26/12/2026, ADR-0003 game-kit mục 4.4 sửa 26/12/2026 - chưa có người chơi thật nên không chờ APK đầu tiên): trang giới thiệu ở `game.tsumind.com/noi-hinh-giong-nhau/`, giữ trong lịch sử git.
- [ ] Cổng phát hành (ADR-0002 mục 3.4): chơi thử trên máy thật/giả lập, ảnh chụp app thật, `app-integrity.json` `platforms: ["android"]`,
      ghi ngày đạt cổng vào `docs/ARCHITECTURE.md`. Khoá ký phát hành: chỉ chủ dự án (Environment duyệt tay).

## Phase G8 - Giao diện riêng, bản 1.1.0 (phiếu game-kit BG-0043, chủ dự án duyệt 29/12/2026)

- [x] Giao diện bản đồ tàu điện + test: 5 cỡ màn x 3 cỡ chữ, vùng chạm (cấp 5), nhãn trợ năng, giảm chuyển động (29/12/2026).
- [x] Chạy bản phát hành trên giả lập Android 7.0: thao tác ngẫu nhiên, 0 lỗi (29/12/2026).
- [ ] Máy thật (chủ dự án): khởi động lạnh ≤ 2 giây, 60 khung hình/giây, TalkBack.
- [ ] Chủ dự án ký + đăng 1.1.0, rồi ảnh mới lên `game.tsumind.com`.
