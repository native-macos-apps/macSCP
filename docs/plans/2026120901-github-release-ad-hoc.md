# Ký ad hoc cho bản phát hành GitHub

Tham chiếu [SPEC-05](../specs/05-file-browser.md) và [SPEC-09](../specs/09-security-and-settings.md).

1. Dùng một script tạo DMG cho cả máy phát triển và GitHub. Build cấu hình Release, ký ad hoc và bỏ Keychain access group yêu cầu provisioning profile.
2. Kiểm tra chữ ký và các entitlement của app trước khi đóng gói. Giữ chữ ký Sparkle cho các bản phát hành theo tag.
3. Mở thư mục đã khôi phục bookmark khi ngăn Local không có đường dẫn được chỉ định.
4. Chạy workflow thủ công từ nhánh và tải DMG từ artifact `macSCP-test-dmg`. Chọn Desktop trong ngăn Local và lưu mật khẩu của một kết nối thử. Thoát hẳn rồi mở lại cùng bản build hai lần để xác nhận quyền Desktop và mật khẩu đã lưu.

## Kiểm chứng tại máy phát triển

- DMG 0.2.4 chứa app ký ad hoc cho `arm64` và `x86_64`. App lấy từ DMG vượt qua kiểm tra chữ ký và có đủ entitlement cho App Sandbox, thư mục người dùng chọn và bookmark.
- Trên máy Apple Silicon có quyền Desktop đã cấp trước đó, ngăn Local đọc được Desktop qua hai lần thoát hẳn rồi mở lại cùng app. Form chỉnh sửa kết nối đọc lại mật khẩu thử từ Keychain ở cả hai lần. Đã dọn bản ghi và mật khẩu thử.
- Chưa kiểm tra lần cấp quyền mới trên tài khoản macOS sạch, nâng cấp từ bản cũ hoặc chạy workflow trên GitHub.
