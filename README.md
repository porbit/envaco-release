# Envaco — kho phát hành module

Kho **công khai** chứa các gói `.uim` đã ký và chỉ mục production cho Envaco. Mã nguồn module và nội dung biên soạn nằm tại dự án `porbit/envaco`; đây là kho artifact, không phải nguồn biên soạn. Không đưa khóa bí mật, dữ liệu người dùng hoặc nội dung riêng tư lên kho này.

## Phát hành thay đổi

Điều kiện: `uim` tương thích, Git đã xác thực có quyền push, checkout Envaco và kho này đặt cạnh nhau; khóa production được bảo quản tại `/Volumes/Demo/dev/app-config/envaco/uim-signing/production.secret`. Có thể chỉ định đường dẫn bằng `ENVACO_SOURCE` và `UIM_RELEASE_KEY`. Không đưa khóa vào kho hoặc log.

1. Sửa module trong checkout Envaco, tăng **phiên bản module** theo quy ước dự án và chạy kiểm thử liên quan. Các artifact đã phát hành bất biến; không sửa nội dung dưới cùng ID và phiên bản.
2. Từ checkout kho này, phát hành tất cả module: `./scripts/publish.sh`. Hoặc chỉ một module: `./scripts/publish.sh com.porbit.envaco.home`. Lệnh kiểm tra checkout sạch, đồng bộ `origin/main` theo fast-forward, dry-run, kiểm thử và ký, rồi commit/push artifact. Đọc output và kiểm tra thành công trên GitHub; push thất bại để lại commit cục bộ, không xóa hoặc force-push.
3. Nếu có thay đổi phụ thuộc giữa các module hoặc manifest app, phát hành đồng bộ tất cả module và kiểm tra tương thích. Đừng coi phát hành một module độc lập là nghiệm thu tích hợp.

Chỉ mục công khai: `https://raw.githubusercontent.com/porbit/envaco-release/main/index-production.json`. Chữ ký và nội dung được tạo bằng `uim app release`; khóa công khai được quản lý trong repo nguồn Envaco. Chỉ mục hết hạn sau 365 ngày kể từ lúc phát hành: theo dõi bằng `uim index status --help` và ký lại trước khi hết hạn. Hủy/rollback phải dùng cơ chế `uim app release --revoke` theo hướng dẫn SDK, không sửa hay xóa thủ công các artifact đã phát hành.

## Giới hạn

Ứng dụng build 1 đã gửi Apple có `update_index_url` rỗng: **chưa tự tải cập nhật từ kho này**. Để bật OTA cần build app mới có URL, kiểm thử thiết bị, chính sách Apple và quy trình phát hành riêng. Tranh/âm thanh trong `media/` được đóng gói cùng app, không nằm trong gói cập nhật module này. Nội dung công khai ở đây có thể được bất kỳ ai tải về.
