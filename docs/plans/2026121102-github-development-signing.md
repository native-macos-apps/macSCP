# Ký Apple Development cho DMG chạy thử trên GitHub Actions

Tham chiếu [SPEC-09](../specs/09-security-and-settings.md) và [TD-043](../technical-debt.md#td-043).

1. Lần chạy thủ công từ nhánh nạp danh tính Apple Development từ tệp `.p12` vào keychain tạm và cài provisioning profile từ Actions secrets. Dọn cả hai khi kết thúc bước build.
2. Dùng lại `create-dmg.sh` với cấu hình ký thủ công của Xcode. Xác thực chữ ký, entitlement và profile đã nhúng trước khi tải artifact. Giữ quy trình ký ad hoc và chữ ký Sparkle cho bản theo tag.
3. Kiểm tra workflow bằng actionlint và kiểm tra phân nhánh ký của script. Khi có đủ secrets, chạy workflow từ nhánh và mở DMG trên máy Mac đã đăng ký trong profile.
