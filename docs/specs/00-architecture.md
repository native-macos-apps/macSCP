---
id: SPEC-00
title: Kiến trúc Tổng thể MacSCP
status: active
last_updated: 2026-12-08
related_files:
  - MacSCP/App/MacSCPApp.swift
  - MacSCP/App/DependencyContainer.swift
  - MacSCP/Data/SwiftData/DataStore.swift
  - MacSCP/Core/Utilities/WindowManager.swift
  - MacSCP/Core/Errors/AppError.swift
related_debt:
  - docs/technical-debt.md#td-003
  - docs/technical-debt.md#td-005
  - docs/technical-debt.md#td-006
  - docs/technical-debt.md#td-029
  - docs/technical-debt.md#td-032
---

# SPEC-00: Kiến trúc Tổng thể MacSCP

## 1. Tổng quan
**MacSCP** là ứng dụng macOS native (yêu cầu **macOS 15.0+**, SwiftUI, Swift Concurrency) hỗ trợ quản lý tập tin đa giao thức: **SFTP**, **Amazon S3 / S3-Compatible**, và **Local File System** trong giao diện **Dual-Pane Commander** (phong cách Transmit 5), đi kèm trình soạn thảo văn bản tích hợp, Quick Look, tích hợp macOS Terminal và bảo mật sinh trắc học.

---

## 2. Phân tầng Kiến trúc (Clean Architecture + MVVM)

```mermaid
flowchart TD
    App["App Layer (MacSCPApp, DependencyContainer)"] --> Features["Features Layer (SwiftUI Views + @Observable ViewModels)"]
    Features --> Services["Services Layer (Transfer, AppLock, Clipboard, Bookmarks, Navigation)"]
    Features --> Domain["Domain Layer (Models, RepositoryProtocols, FileStream)"]
    Services --> Domain
    Data["Data Layer (SwiftData, Keychain, SFTP Engine, S3 Session, Repositories)"] --> Domain
    Core["Core Layer (AppError, Logger, WindowManager, TerminalLauncher, Extensions)"] -.-> Features
    Core -.-> Services
    Core -.-> Data
```

| Tầng | Thư mục | Trách nhiệm |
| :--- | :--- | :--- |
| **App** | `MacSCP/App/` | Entry point (`MacSCPApp`), khởi tạo scenes, Sparkle updater, `DependencyContainer`. |
| **Features** | `MacSCP/Features/` | Giao diện SwiftUI & ViewModels (`@MainActor @Observable`): `Commander`, `Connections`, `Browser`, `Editor`, `FileInfo`, `AppLock`, `Settings`. |
| **Services** | `MacSCP/Services/` | Logic nghiệp vụ dùng chung: `BatchTransferCoordinator`, `RemoteStreamTransferEngine`, `AppLockManager`, `BiometricAuthService`, `ClipboardService`, `LocalBookmarkService`, `FileTypeService`, `NavigationService`, `TransferSettings`. |
| **Domain** | `MacSCP/Domain/` | Domain Models thuần (`Connection`, `Folder`, `RemoteFile`, `SSHKeyItem`, `TransferProgress`, `BatchTransferProgress`, `ClipboardItem`), Repository Protocols và `FileStreamReader`. |
| **Data** | `MacSCP/Data/` | Triển khai lưu trữ & giao thức mạng: `SwiftData` (`DataStore`, Entities, Mappers), `Keychain` (`KeychainService`, `SSHKeyStorageService`), `SFTP` (`SFTPSession`, `Engine/*`), `S3` (`S3Session`), `Repositories/*`. |
| **Core** | `MacSCP/Core/` | Tiện ích lõi: `AppError`, `ViewState`, `Logger`, `Constants`, `WindowManager`, `TerminalLauncher`, Extensions. |
| **Shared** | `MacSCP/Shared/` | SwiftUI reusable components: `BadgeView`, `EmptyStateView`, `ErrorView`, `LoadingView`, `NameInputSheet`. |

---

## 3. Multi-Window Scene Architecture

Ứng dụng định nghĩa 6 SwiftUI Scenes trong `MacSCPApp.swift` (tất cả đều gắn `.appLockOverlay()`):

| Scene | Window ID | Mục đích |
| :--- | :--- | :--- |
| Main `WindowGroup` | Default | `CommanderWorkspaceView` — không gian làm việc Dual-Pane chính. |
| File Browser `WindowGroup` | `WindowID.fileBrowser` | `FileBrowserWindow` — cửa sổ duyệt file độc lập cho từng session. |
| File Editor `WindowGroup` | `WindowID.fileEditor` | `FileEditorWindow` — cửa sổ soạn thảo text/code trực tiếp trên remote. |
| Integrated Terminal `WindowGroup` | `WindowID.terminal` | `TerminalWindow` — cửa sổ SSH Terminal tích hợp (`SwiftTerm` + `swift-nio-ssh`). |
| File Info `WindowGroup` | `WindowID.fileInfo` | `FileInfoWindow` — hộp thoại thông tin chi tiết file/folder (content-sized). |
| `Settings` | `Cmd+,` | `SettingsView` — cài đặt ứng dụng (Transfers, SSH Keys, Known Hosts, Security). |

Quản lý trạng thái giữa các cửa sổ được điều phối qua `WindowManager` (`MacSCP/Core/Utilities/WindowManager.swift`).

---

## 4. Lưu trữ Dữ liệu (Persistence Strategy)

| Loại dữ liệu | Cơ chế lưu trữ | Thành phần quản lý |
| :--- | :--- | :--- |
| Connection profiles & Folders | **SwiftData** (`ConnectionEntity`, `FolderEntity`) | `DataStore`, `ConnectionRepository`, `FolderRepository` |
| Passwords & AWS Secret Access Keys | **macOS Keychain** (`kSecClassGenericPassword`) | `KeychainService` |
| SSH Private Keys | **macOS Keychain** (`com.macSCP.sshKeys`) | `SSHKeyStorageService` |
| SSH Key Metadata, Known Hosts, AppLock prefs, Transfer settings, Local Bookmark | **UserDefaults** | `SSHKeyStorageService`, `KnownHostsManager`, `AppLockManager`, `TransferSettings`, `LocalBookmarkService` |

---

## 5. Thư viện & Dependencies chính (SPM)

- **`swift-nio-ssh` & `SwiftNIO`**: Triển khai SSHv2 (SFTP pipelined + Interactive PTY Shell) bất đồng bộ hiệu năng cao.
- **`SwiftTerm`**: Terminal emulator (VT100/Xterm) tích hợp trực tiếp trong ứng dụng cho phiên SSH tương tác.
- **`aws-sdk-swift`**: Kết nối Amazon S3 và các dịch vụ S3-compatible (MinIO, DigitalOcean Spaces, Cloudflare R2, v.v.).
- **`Sparkle`**: Cơ chế kiểm tra và cập nhật phiên bản tự động (`SPUStandardUpdaterController`, `appcast.xml`).

### Build local

- `./run-local.sh` dùng scheme `macSCP (Local)` và cấu hình `Local`, ký ad hoc rồi mở `build/macSCP.app`.
- Mỗi lượt build gọi `xcodebuild` một lần. Script đặt `SYMROOT` thành `build/.products` và chép `build/.products/Local/macSCP.app` sang `build/macSCP.app` sau khi build thành công.
- `build-local.sh` truyền `MARKETING_VERSION` và `CURRENT_PROJECT_VERSION` để Xcode tạo `Info.plist`. Script ưu tiên `MACSCP_VERSION` và `MACSCP_BUILD_NUMBER`. Khi không có giá trị ghi đè, script lấy version từ Git tag `v*` gần nhất nếu đúng dạng `vX.Y.Z` và lấy build number theo ngày (`MMDDYYYY`). Nếu không xác định được version hợp lệ, Xcode dùng `MARKETING_VERSION` của project.
- Các lần chạy dùng lại dữ liệu trung gian và cache SwiftPM trong DerivedData của Xcode. Script cố định `PATH` của công cụ build và dùng pipe cho log để đầu vào của các tác vụ build ổn định giữa các phiên terminal. SwiftPM bỏ kiểm tra cập nhật từ xa khi build local.
- Hai lần build liên tiếp mà mã nguồn, toolchain, cấu hình và dependency không đổi phải dùng lại kết quả biên dịch Swift/C.

### Build trên GitHub Actions

- Các target `macSCP`, `macSCPTests` và `macSCPUITests` dùng Swift 6 language mode trong Debug, Release và Local. Target app tiếp tục mặc định cô lập trên `MainActor`. Các package bên ngoài dùng cấu hình của từng package.
- Workflow unit tests và release dùng các phiên bản dependency đã ghi trong `Package.resolved`. Trước khi build, cả hai workflow ghi mục phê duyệt riêng cho `SwiftTermBuildInfoPlugin` vào `plugins.json` của SwiftPM. Nếu revision SwiftTerm khác fingerprint đã duyệt, job dừng trước khi build. `xcodebuild test` và `xcodebuild archive` vẫn bật xác thực build tool plugin.

---

## 6. Nguyên tắc Thiết kế & Invariants
1. **100% Local & Private:** `AnalyticsService` chỉ ghi log debug cục bộ. Số lượt mở app, ngày mở đầu tiên, tổng kết nối đã tạo và tổng tệp đã truyền được lưu trong một bản ghi UserDefaults. Lần đầu dùng định dạng mới, service đọc các giá trị từ khóa cũ và ghi bản ghi khi cập nhật số liệu.
2. **Sandbox-Safe:** Ứng dụng chạy trong macOS App Sandbox; truy cập local filesystem phải qua `LocalBookmarkService` (Security-Scoped Bookmarks) và SSH key dùng Keychain-backed `SSHKeyStorageService` (không phụ thuộc đường dẫn `~/.ssh/` legacy).
3. **Protocol Abstraction:** Tầng Browser và Transfer tương tác với SFTP, S3 và Local thông qua `FileRepositoryProtocol` (hỗ trợ cả file transfer và `FileStreamReader`/`writeStream`).
4. **Concurrency Safety:** Toàn bộ ViewModel chạy trên `@MainActor` với `@Observable`; các session mạng (`SFTPSession`, `S3Session`) tách biệt xử lý I/O nền bằng `actor` / `async-await`.

---

## 7. Known Gaps & Technical Debt
- ~~**P2 — CI chưa chạy unit tests trên pull request**~~ (Đã xử lý — 2026-11-27: workflow `unit-tests.yml` chạy `macSCPTests` trên pull request và push vào `main`).
- [TD-003](../technical-debt.md#td-003) — Build local dùng một lượt `xcodebuild` để tạo và định vị app bundle.
- [TD-005](../technical-debt.md#td-005) — Đã chuyển app, unit test và UI test sang Swift 6 language mode.
- [TD-006](../technical-debt.md#td-006) — Thống kê cục bộ dùng chung một bản ghi UserDefaults.
- ~~`DataStore.swift:38` đang dùng `fatalError` khi khởi tạo `ModelContainer` thất bại; `DataStore.preview` chưa dùng `isStoredInMemoryOnly: true`~~ (Đã xử lý — 2026-11-26: bổ sung in-memory fallback + cảnh báo người dùng tại `CommanderWorkspaceView` và `DataStore(inMemoryOnly: true)` cho preview).
- ~~Nhiều ViewModel/Service còn gọi trực tiếp `.shared` thay vì nhận qua `DependencyContainer`~~ (Đã xử lý — 2026-11-26: mở rộng `DependencyContainer` và inject vào `FileBrowserViewModel`, `CommanderViewModel`, `SettingsView`).
