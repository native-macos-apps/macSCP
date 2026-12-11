# Ký và notarize DMG phát hành macSCP

Tham chiếu [SPEC-09](../specs/09-security-and-settings.md) và [TD-043](../technical-debt.md#td-043).

1. Dùng danh tính Developer ID Application trong keychain tạm của runner. Build app universal bằng Xcode với hardened runtime, timestamp và các entitlement sandbox hiện có của bản phát hành.
2. Ký DMG, gửi Apple notarize, đính kèm ticket và kiểm tra bằng Gatekeeper. Tạo chữ ký Sparkle sau khi đã đính kèm ticket.
3. Chạy kiểm tra workflow và ký thử bản Release. Phát hành qua tag `v1.0.1`, kiểm tra appcast và xác nhận Gatekeeper chấp nhận DMG đã tải từ GitHub.
