# Envaco — kho phát hành module

Kho **công khai, chỉ đọc** chứa các gói module `.uim` đã ký và chỉ mục production của app Envaco. Danh sách dễ đọc: https://porbit.github.io/envaco-release/

| Thứ | Địa chỉ |
|---|---|
| Chỉ mục đã ký (app đọc) | `https://porbit.github.io/envaco-release/index-production.json` |
| Khóa ký production | `35da97ad00d95be4` (khóa công khai: repo nguồn `porbit/envaco`, `keys/production.pub`) |
| Kênh | `production` |

## App dùng kho này thế nào

- App Envaco **1.1.0 trở lên** chỉ tải bản mới của **module khóa học** `com.porbit.envaco.course.*` (bài học, từ vựng, nội dung). `home`, `lesson`, `parent` (luồng dạy, cổng phụ huynh) chỉ đổi khi phát hành bản app mới qua App Review.
- Trên máy, trước khi dùng: kiểm chữ ký chỉ mục và gói, SHA-256, kích thước, kênh, hạn, chống hạ cấp; gói không được xin thêm quyền hay thành phần so với bản trong app, chỉ được mở module dạy học. Bản mới dùng từ **lần mở app sau**; lỗi trước màn hình đầu thì tự quay về bản cũ.
- Yêu cầu tải là GET tĩnh qua HTTPS, không cookie, không tham số, không định danh thiết bị. Không có mạng thì app vẫn học bình thường.
- Hình ảnh và âm thanh nằm sẵn trong app, không tải qua kho này.

Gói `.uim` là nội dung khai báo (màn hình, bài học, bản dịch) do runtime trong app thông dịch, không chứa mã thực thi gốc.

## Phát hành (người bảo trì)

Điều kiện: `uim`, quyền push vào kho, checkout `porbit/envaco` đặt cạnh kho này, khóa production tại `/Volumes/Demo/dev/app-config/envaco/uim-signing/production.secret` (hoặc biến `UIM_RELEASE_KEY`). Không đưa khóa vào kho hay log.

1. Sửa nội dung trong `porbit/envaco` (`content/`), chạy `node tools/build-courses.mjs`, **tăng phiên bản module** và chạy kiểm thử.
2. Trong kho này: `./scripts/publish.sh com.porbit.envaco.course.g3` (một module) hoặc `./scripts/publish.sh` (tất cả).
   Script kiểm checkout sạch, đồng bộ `main`, dry-run, kiểm thử, ký, **từ chối nếu gói đã phát hành bị đổi**, kiểm chữ ký chỉ mục, cập nhật `index.html`, rồi commit và push.
3. GitHub Pages cập nhật sau vài phút; app nhận ở lần mở kế tiếp có mạng.

Phát hành dần: `uim app release … --rollout 10` (10% thiết bị). Thu hồi: `uim app release … --revoke <id>@<version>:<lý do>`; thiết bị chặn bản đó và quay về bản khỏe trước. Không sửa hay xóa thủ công gói đã phát hành.

**Hạn chỉ mục:** 365 ngày kể từ lần ký gần nhất (xem `index.html`). Ký lại trước hạn bằng `./scripts/publish.sh` (không cần đổi module).

## Bảo vệ kho

Nhánh `main` có ruleset: không force-push, không xóa nhánh. Chỉ người bảo trì có quyền ghi; mọi người khác chỉ đọc.
