---
id: SPEC-09
title: Bảo mật Ứng dụng (App Lock), Cài đặt & Tự động Cập nhật
status: active
last_updated: 2026-12-30
related_files:
  - macSCP/Data/Keychain/KeychainStore.swift
  - macSCP/Data/Keychain/SSHKeyStorageService.swift
  - .github/workflows/release.yml
  - scripts/notarize-dmg.sh
  - scripts/build-dmg.sh
  - scripts/find-app-path.sh
  - MacSCP/Services/AppLockManager.swift
  - MacSCP/Services/BiometricAuthService.swift
  - MacSCP/Features/AppLock/AppLockView.swift
  - MacSCP/Features/AppLock/AppLockOverlayModifier.swift
  - MacSCP/Features/Settings/SettingsView.swift
  - MacSCP/Features/Settings/Components/ImportKeySheet.swift
  - MacSCP/Features/Settings/CheckForUpdatesView.swift
  - MacSCP/Features/Settings/CheckForUpdatesViewModel.swift
  - MacSCP/Services/TransferSettings.swift
  - MacSCP/Data/SFTP/Engine/KnownHostsManager.swift
---

# SPEC-09: Bảo mật Ứng dụng (App Lock), Cài đặt & Tự động Cập nhật

## 1. Tổng quan & Mục tiêu
Bảo vệ toàn bộ cửa sổ và kết nối trong MacSCP bằng **Touch ID / xác thực thiết bị macOS**, cung cấp trung tâm cấu hình thống nhất (`SettingsView`, phím tắt `Cmd+,`) và cơ chế tự động cập nhật phần mềm qua **Sparkle**.

---

## 2. User Flows & Hành vi chính

### Flow 1: App Lock & Xác thực Sinh trắc học (`AppLockManager`)
- Toàn bộ 5 Scene trong `MacSCPApp` đều được phủ modifier `.appLockOverlay()` (`AppLockOverlayModifier`). Khi `isLocked == true`, che nội dung cửa sổ bằng `AppLockView`.
- **Bật khóa (`enableBiometricLock`):** Không yêu cầu xác thực trước, lưu vào `UserDefaults` (`com.macSCP.biometricLockEnabled`).
- **Tắt khóa (`disableBiometricLock`):** **Bắt buộc** xác thực sinh trắc học thành công trước khi tắt.
- **Các chế độ kích hoạt khóa:**
  1. **Khi khởi động app (`lockIfNeeded`):** Tự động khóa nếu `isBiometricLockEnabled == true`.
  2. **Khi ứng dụng nền/quay lại (`lockOnAppResume`):** Lắng nghe `NSApplication.didResignActiveNotification` để khóa khi app rời foreground.
  3. **Trước khi kết nối server (`lockBeforeConnection`):** Gọi `authenticateForConnection()` trước mỗi lần mở kết nối mới.
  4. **Sau thời gian không hoạt động (`lockAfterInactivity`):** Hẹn giờ tự động khóa với các mốc `InactivityTimeout`: `1m` (60s), `5m` (300s — mặc định), `15m` (900s), `30m` (1800s), `1h` (3600s).

### Flow 2: Cài đặt Ứng dụng (`SettingsView` — `Cmd+,`, 560×420)
Gồm 4 tab (`SettingsTab`):
1. **Transfers:** Chọn số luồng truyền tải đồng thời (`TransferSettings.maxConcurrentTransfers`, từ `1` đến `8` streams, mặc định `3`).
2. **SSH Keys:** Danh sách khóa trong Keychain (tên, loại khóa, `shortFingerprint`), nút **Import Key…** (`ImportKeySheet`), copy Public Key, và xóa khóa (có `confirmationDialog`).
3. **Known Hosts:** Danh sách các host đã tin cậy (`host:port` + SHA256 fingerprint) từ `KnownHostsManager`, cho phép xóa từng host khi server đổi khóa.
4. **Security:** Cấu hình bật/tắt Touch ID Lock và các tùy chọn `lockOnAppResume`, `lockBeforeConnection`, `lockAfterInactivity`, `inactivityTimeout` (kiểm tra khả dụng phần cứng qua `BiometricAuthService.isBiometricAvailable()`).

### Flow 3: Tự động Cập nhật (Sparkle)
- `MacSCPApp` khởi tạo `SPUStandardUpdaterController(startingUpdater: true, ...)`.
- Nhóm cửa sổ chính đăng ký một mục **Check for Updates…** trong menu macSCP.
- Menu **Check for Updates…** (`CheckForUpdatesView` + `CheckForUpdatesViewModel`) và các lần kiểm tra tự động cùng đọc feed khai báo tại `SUFeedURL` trong `macSCP/Info.plist`. [Feed Sparkle](https://raw.githubusercontent.com/native-macos-apps/macSCP/main/appcast.xml)
- Vì app bật App Sandbox, `macSCP/Info.plist` bật `SUEnableInstallerLauncherService` và `macSCP/macSCP.entitlements` khai báo `com.apple.security.temporary-exception.mach-lookup.global-name` cho `$(PRODUCT_BUNDLE_IDENTIFIER)-spks` và `$(PRODUCT_BUNDLE_IDENTIFIER)-spki` để Sparkle cài bản cập nhật qua XPC service.
- Workflow gọi `scripts/build-dmg.sh` để build cấu hình Release cho cả `arm64` và `x86_64`. Đóng gói, xác minh chữ ký, kiểm tra provisioning profile và đọc phiên bản macOS tối thiểu cho Sparkle cùng dùng app Release trong DerivedData của checkout hiện tại. Chữ ký phải chứa entitlement App Sandbox, đọc/ghi thư mục do người dùng chọn, bookmark phạm vi ứng dụng và mach-lookup exception của Sparkle.
- Lần chạy thủ công từ nhánh dùng Apple Development và provisioning profile của `com.macscp.macSCP`, giữ entitlement Keychain access group và lưu DMG làm artifact `macSCP-test-dmg` để cài trên máy Mac đã đăng ký. Runner lấy danh tính ký và profile từ Actions secrets, sau đó dọn keychain tạm và profile.
- Bản phát hành theo tag ký các helper Sparkle, framework và app bằng Developer ID Application với hardened runtime và timestamp. App giữ entitlement sandbox và dùng Keychain đăng nhập của macOS. Workflow ký DMG, chờ Apple notarize, đính kèm ticket và xác thực bằng Gatekeeper.
- Có thể chạy lại bản chưa công bố từ `main` bằng tham số `release_tag`. Workflow build mã app từ tag và dùng script đóng gói của revision workflow hiện hành.
- Sau khi xác thực DMG đã đính kèm ticket, workflow ký DMG bằng `SPARKLE_PRIVATE_KEY`, tải lên GitHub Releases rồi cập nhật `appcast.xml` trên `main`. Khóa Sparkle phải tương ứng với `SUPublicEDKey` của ứng dụng.

---

## 3. Data Models & Contracts
- **`SSHKeyStorageService`** dùng `KeychainStoreProtocol` để lưu, đọc và xóa khóa. Chỉ trả `nil` khi không tìm thấy mục. Lỗi đọc và dữ liệu rỗng, toàn khoảng trắng hoặc không phải UTF-8 trả `AppError.keychainReadFailed`. Nếu ghi hoặc xóa thất bại, giữ nguyên metadata.
- **`InactivityTimeout`**: Enum `Int` (`60`, `300`, `900`, `1800`, `3600`).
- **`BiometricAuthServiceProtocol`**: Trừu tượng hóa `LAContext` để kiểm tra khả dụng sinh trắc học và thực hiện `authenticate(reason:)`.
- **`UserDefaults` Keys:**
  - `com.macSCP.biometricLockEnabled`
  - `com.macSCP.lockOnAppResume`
  - `com.macSCP.lockBeforeConnection`
  - `com.macSCP.lockAfterInactivity`
  - `com.macSCP.inactivityTimeout`
  - `app.settings.maxConcurrentTransfers`
  - `com.macSCP.knownHosts`

---

## 4. Kiến trúc & Entry Points
- **App Lock:** `AppLockManager`, `BiometricAuthService`, `AppLockView`, `AppLockOverlayModifier`.
- **Settings:** `SettingsView`, `ImportKeySheet`, `TransferSettings`.
- **Updates:** `CheckForUpdatesView`, `CheckForUpdatesViewModel`, `SPUStandardUpdaterController`.

---

## 5. Edge Cases & Xử lý lỗi
| Tình huống | Hành vi mong đợi |
| :--- | :--- |
| Người dùng bấm Cancel trên hộp thoại Touch ID | Ghi log, giữ nguyên trạng thái khóa, không hiển thị chuỗi lỗi đỏ khó chịu (`authenticationError = nil`). |
| Gọi `performAuthentication` khi đang có phiên xác thực chạy | Guard `!isAuthenticating` để tránh hiện chồng nhiều popup hệ thống. |
| Máy Mac không có Touch ID | `BiometricAuthService` kiểm tra khả dụng và fallback theo chính sách thiết bị / ẩn tùy chọn không hỗ trợ. |

---

## 6. Security, Concurrency & Invariants
- Workflow dừng trước khi đăng DMG hoặc cập nhật appcast nếu chữ ký app hay entitlement không hợp lệ, Apple notarization chưa được chấp nhận, Gatekeeper từ chối DMG hoặc chữ ký Sparkle không tạo được.
- `AppLockManager` dọn timer và observer AppKit trên `MainActor` khi giải phóng.
- **Disable Guard Invariant:** Không bao giờ tắt `isBiometricLockEnabled` mà chưa xác thực thành công.
- **Multi-Window Coverage Invariant:** Mọi Scene mới thêm vào `MacSCPApp` **bắt buộc** phải gắn `.appLockOverlay()` để không bị lộ dữ liệu khi app đang khóa.

---

## 7. Acceptance Criteria
- [ ] Unit test SSH key dùng kho trong bộ nhớ và metadata tách biệt. Để kiểm tra lưu, đọc lại và xóa trên macOS, đặt `MACSCP_RUN_KEYCHAIN_TESTS=1` trong môi trường Test của scheme rồi chạy `SSHKeychainIntegrationTests`. Test dùng service và dữ liệu riêng.
- [ ] Bật App Lock khóa toàn bộ cửa sổ khi mở lại app; tắt App Lock yêu cầu xác thực thành công.
- [ ] Cả 4 tab trong Settings lưu và áp dụng thay đổi ngay lập tức.
- [ ] Menu **Check for Updates…** đọc feed trong `SUFeedURL` và có thể cài bản cập nhật đã ký từ GitHub Releases.
- [ ] Lần chạy thủ công từ nhánh tạo được DMG có app ký bằng Apple Development, nhúng đúng provisioning profile và mở được trên máy Mac đã đăng ký.
- [ ] Sau khi cài DMG đã ký vào Applications và cấp quyền Desktop cho ngăn Local, thoát hẳn và mở lại hai lần. Ngăn Local vẫn mở được Desktop mà không yêu cầu cấp quyền lại.
- [ ] Sau khi lưu mật khẩu cho kết nối thử và mở lại cùng bản build hai lần, màn hình chỉnh sửa kết nối vẫn đọc được mật khẩu từ Keychain.
- [ ] Người dùng tải DMG qua trình duyệt, kéo app vào Applications và mở lần đầu với cấu hình mặc định của Gatekeeper.

---

## 8. Known Gaps & Technical Debt

- Đã xác minh lưu, đọc lại và xóa SSH key qua Keychain hệ thống trong app host `macSCP.app` bằng `SSHKeychainIntegrationTests` với `MACSCP_RUN_KEYCHAIN_TESTS=1` (2026-12-30). [TD-044](../technical-debt.md#td-044)
- v1.0.1 đã hoàn thành kiểm tra Developer ID và notarization cho bản phát hành công khai. [TD-043](../technical-debt.md#td-043)
