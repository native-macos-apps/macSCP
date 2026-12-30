---
id: SPEC-00
title: Kiến trúc Tổng thể MacSCP
status: active
last_updated: 2026-12-29
related_files:
  - scripts/run-local.sh
  - scripts/find-app-path.sh
  - MacSCP/App/MacSCPApp.swift
  - MacSCP/App/DependencyContainer.swift
  - MacSCP/Data/SwiftData/DataStore.swift
  - MacSCP/Core/Utilities/WindowManager.swift
  - MacSCP/Core/Errors/AppError.swift
related_debt:
  - docs/technical-debt.md#td-002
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

Toàn bộ dependency bên ngoài được khai báo tập trung trong [Packages/MacSCPDeps/Package.swift](../../Packages/MacSCPDeps/Package.swift) (local Swift package `MacSCPDeps`), và `macSCP.xcodeproj` chỉ liên kết sản phẩm `MacSCPDeps`. Phiên bản vẫn được khóa trong `macSCP.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`.

- **`swift-nio-ssh` & `SwiftNIO`**: Triển khai SSHv2 (SFTP pipelined + Interactive PTY Shell) bất đồng bộ hiệu năng cao.
- **`SwiftTerm`**: Terminal emulator (VT100/Xterm) tích hợp trực tiếp trong ứng dụng cho phiên SSH tương tác.
- [aws-sdk-swift-s3](https://github.com/native-macos-apps/aws-sdk-swift-s3) cung cấp `AWSS3` và runtime dùng chung. Mỗi tag tương ứng với phiên bản AWS SDK Swift gốc. Tệp `UPSTREAM` ghi lại commit nguồn.
- **`Sparkle`**: Cơ chế kiểm tra và cập nhật phiên bản tự động (`SPUStandardUpdaterController`, `appcast.xml`).

### Build local

- `./scripts/run-local.sh` dùng scheme `macSCP` và cấu hình `Debug` (team `PVTM39BSFL`), rồi mở trực tiếp `Build/Products/Debug/macSCP.app` trong DerivedData. Chỉ tùy chọn `--install` chép ứng dụng vào `/Applications`.
- Mỗi lượt build gọi `xcodebuild` một lần với đường dẫn DerivedData mặc định. Debug và Release của cùng một checkout dùng chung thư mục dự án trong `~/Library/Developer/Xcode/DerivedData`. Các script không tạo `build/` hoặc `.build/` ở gốc dự án.
- `scripts/find-app-path.sh` đối chiếu `WorkspacePath` trong `info.plist` với `macSCP.xcodeproj` của checkout đang chạy. Script dừng nếu không xác định được duy nhất một app của cấu hình yêu cầu.
- `scripts/run-local.sh` truyền `MARKETING_VERSION` và `CURRENT_PROJECT_VERSION` để Xcode tạo `Info.plist`. Script ưu tiên `MACSCP_VERSION` và `MACSCP_BUILD_NUMBER`. Khi không có giá trị ghi đè, script lấy version từ Git tag `v*` gần nhất nếu đúng dạng `vX.Y.Z` và lấy build number theo ngày (`MMDDYYYY`). Nếu không xác định được version hợp lệ, Xcode dùng `MARKETING_VERSION` của project.
- Các lần chạy dùng lại dữ liệu trung gian và cache SwiftPM trong DerivedData của Xcode. Script cố định `PATH` của công cụ build và dùng pipe cho log để đầu vào của các tác vụ build ổn định giữa các phiên terminal. SwiftPM bỏ kiểm tra cập nhật và dùng thẳng `Package.resolved` khi build local.
- Hai lần build liên tiếp mà mã nguồn, toolchain, cấu hình và dependency không đổi phải dùng lại kết quả biên dịch Swift/C.

### Build trên GitHub Actions

- Các target `macSCP`, `macSCPTests` và `macSCPUITests` dùng Swift 6 language mode trong Debug và Release. Target app tiếp tục mặc định cô lập trên `MainActor`. Các package bên ngoài dùng cấu hình của từng package.
- Workflow unit tests và release dùng các phiên bản dependency đã ghi trong `Package.resolved`. Trước khi build, cả hai workflow ghi mục phê duyệt riêng cho `SwiftTermBuildInfoPlugin` và `SmithyCodeGeneratorPlugin` vào `plugins.json` của SwiftPM. Nếu revision `swiftterm` hoặc `smithy-swift` khác fingerprint đã duyệt, job dừng trước khi build. `xcodebuild test` và `xcodebuild archive` vẫn bật xác thực build tool plugin.

---

## 6. Nguyên tắc Thiết kế & Invariants
1. **100% Local & Private:** `AnalyticsService` chỉ ghi log debug cục bộ. Số lượt mở app, ngày mở đầu tiên, tổng kết nối đã tạo và tổng tệp đã truyền được lưu trong một bản ghi UserDefaults. Lần đầu dùng định dạng mới, service đọc các giá trị từ khóa cũ và ghi bản ghi khi cập nhật số liệu.
2. **Sandbox-Safe:** Ứng dụng chạy trong macOS App Sandbox; truy cập local filesystem phải qua `LocalBookmarkService` (Security-Scoped Bookmarks) và SSH key dùng Keychain-backed `SSHKeyStorageService` (không phụ thuộc đường dẫn `~/.ssh/` legacy).
3. **Protocol Abstraction:** `DependencyContainer.makeFileSession(for:password:)` chọn Local, SFTP hoặc S3. Mỗi lần gọi tạo một phiên riêng. `FileSessionProtocol` cung cấp repository và quản lý kết nối. `BrowserSessionProtocol` bổ sung điều hướng và URL S3. Editor dùng API văn bản của repository. Transfer dùng repository của pane và API stream khi truyền theo khối.
4. **Concurrency Safety:** Toàn bộ ViewModel chạy trên `@MainActor` với `@Observable`; các session mạng (`SFTPSession`, `S3Session`) tách biệt xử lý I/O nền bằng `actor` / `async-await`.

---

## 7. Known Gaps & Technical Debt

- [TD-002](../technical-debt.md#td-002) — Scheme build local chưa được Git theo dõi.
