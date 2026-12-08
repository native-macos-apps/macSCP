# Danh mục nợ kỹ thuật MacSCP

Mỗi khoản có một mã TD cố định. P0, P1 và P2 là mức ưu tiên. Trạng thái theo dõi riêng gồm Đang mở, Đang xử lý, Tạm hoãn và Đã xử lý.

## Mục lục

| Mã | Khoản nợ | Ưu tiên | Trạng thái |
| --- | --- | --- | --- |
| [TD-001](#td-001) | Bản đã cài vẫn dùng feed Sparkle cũ | P1 | Đang mở |
| [TD-002](#td-002) | Scheme build local chưa được Git theo dõi | P2 | Đang mở |
| [TD-003](#td-003) | Build local khởi tạo Xcode hai lần cho mỗi lượt | P2 | Đã xử lý · 2026-12-08 |
| [TD-004](#td-004) | Khôi phục sau khi app dừng giữa hai lần ghi | P2 | Đang mở |
| [TD-005](#td-005) | Swift 6 cho toàn bộ target | P2 | Đã xử lý · 2026-12-08 |
| [TD-006](#td-006) | Đơn giản hóa AnalyticsService | P2 | Đã xử lý · 2026-12-08 |
| [TD-007](#td-007) | Danh sách file cấp cao nhất trong snapshot cuối | P2 | Đang mở |
| [TD-008](#td-008) | Thêm mock ở lớp AWS SDK cho S3Session | P2 | Tạm hoãn |
| [TD-009](#td-009) | Tô màu cú pháp theo snapshot toàn bộ file | P2 | Đang mở |
| [TD-010](#td-010) | Grammar YAML ghim bản vá SwiftPM | P2 | Đang mở |
| [TD-011](#td-011) | Chỉ mục số dòng được tạo lại khi thay đổi văn bản | P2 | Đang mở |
| [TD-012](#td-012) | CI bỏ qua xác thực build tool plugin của SwiftPM | P2 | Đã xử lý · 2026-12-08 |
| [TD-013](#td-013) | Build phase ghi phiên bản chạy lặp và không cập nhật plist | P2 | Đã xử lý · 2026-12-08 |
| [TD-014](#td-014) | Ghi stream lỗi làm mất nội dung file đích local | P0 | Đã xử lý · 2026-11-27 |
| [TD-015](#td-015) | Editor đánh dấu đã lưu các chỉnh sửa chưa được ghi | P0 | Đã xử lý · 2026-11-27 |
| [TD-016](#td-016) | Scanner bỏ file khi buffer đầy | P1 | Đã xử lý · 2026-11-27 |
| [TD-017](#td-017) | Lỗi liệt kê thư mục nguồn bị coi như thư mục rỗng | P1 | Đã xử lý · 2026-11-27 |
| [TD-018](#td-018) | Scanner local có thể làm phẳng cây thư mục khi upload | P1 | Đã xử lý · 2026-11-27 |
| [TD-019](#td-019) | S3 bỏ lỗi xóa theo từng object | P1 | Đã xử lý · 2026-11-27 |
| [TD-020](#td-020) | SwiftData và Keychain lệch trạng thái khi ghi hoặc xóa thất bại | P1 | Đã xử lý · 2026-11-27 |
| [TD-021](#td-021) | Unit tests chưa được chạy tự động trên pull request | P2 | Đã xử lý · 2026-11-27 |
| [TD-022](#td-022) | Scanner local dùng API duyệt thư mục đồng bộ trong ngữ cảnh async | P2 | Đã xử lý · 2026-11-27 |
| [TD-023](#td-023) | Prefix S3 chồng lấn khi đổi tên hoặc di chuyển | P0 | Đã xử lý · 2026-11-27 |
| [TD-024](#td-024) | Bảo mật và rò rỉ private key trong TerminalLauncher | P0 | Đã xử lý · 2026-11-26 |
| [TD-025](#td-025) | Race condition và rò rỉ session ở CommanderViewModel | P0 | Đã xử lý · 2026-11-26 |
| [TD-026](#td-026) | Data race trong bộ điều phối và stream reader | P0 | Đã xử lý · 2026-11-26 |
| [TD-027](#td-027) | Mất dữ liệu âm thầm khi đọc file non-UTF-8 | P0 | Đã xử lý · 2026-11-26 |
| [TD-028](#td-028) | Bug inactivity lock ở AppLockManager | P0 | Đã xử lý · 2026-11-26 |
| [TD-029](#td-029) | Rủi ro crash từ fatalError và force unwrap | P0 | Đã xử lý · 2026-11-26 |
| [TD-030](#td-030) | God Objects và các hàm quá dài | P1 | Đã xử lý · 2026-11-26 |
| [TD-031](#td-031) | Leaky abstraction theo loại kết nối | P1 | Đã xử lý · 2026-11-26 |
| [TD-032](#td-032) | Lạm dụng singleton gây khó dependency injection | P1 | Đã xử lý · 2026-11-26 |
| [TD-033](#td-033) | Rò rỉ bộ nhớ và file tạm trong Quick Look | P1 | Đã xử lý · 2026-11-26 |
| [TD-034](#td-034) | Trùng lặp mã nguồn trong các luồng dùng chung | P1 | Đã xử lý · 2026-11-26 |
| [TD-035](#td-035) | Dead code và API gây hiểu nhầm | P1 | Đã xử lý · 2026-11-26 |
| [TD-036](#td-036) | Thiếu nhất quán và xử lý lỗi mong manh | P1 | Đã xử lý · 2026-11-26 |
| [TD-037](#td-037) | File cá nhân của Xcode bị track trong Git | P2 | Đã xử lý · 2026-11-26 |
| [TD-038](#td-038) | Khoảng trống kiểm thử ở tầng ViewModel, Service và Repository | P2 | Đã xử lý · 2026-11-26 |
| [TD-039](#td-039) | Fallback icon dùng API AppKit đã deprecated | P2 | Đã xử lý · 2026-12-08 |
| [TD-040](#td-040) | Hai test Browser chưa xác nhận hành vi cần kiểm tra | P2 | Đã xử lý · 2026-12-08 |
| [TD-041](#td-041) | Unit test phụ thuộc quyền truy cập thư mục home | P2 | Đã xử lý · 2026-12-08 |
| [TD-042](#td-042) | Phím tắt New Folder và Refresh chưa gọi hành động | P2 | Đã xử lý · 2026-12-08 |

## Chi tiết từng khoản

### TD-001

**Bản đã cài vẫn dùng feed Sparkle cũ**

**Ưu tiên** P1 · **Trạng thái** Đang mở

- **Phạm vi.** Mỗi bản app đóng gói URL feed và khóa công khai Sparkle trong Info.plist. [Cấu hình trong repo mới](../macSCP/Info.plist#L7-L10)
- **Kiểm tra 2026-12-08.** App đang cài dùng feed và khóa cũ. Feed cũ vẫn phục vụ 0.2.7 với chữ ký Ed25519 hợp lệ theo khóa cũ. Feed mới đã phát hành 0.2.2 với chữ ký chỉ hợp lệ theo khóa mới. Tag 0.2.1 của repo mới dùng URL mới nhưng vẫn đóng gói khóa cũ. Hai app trong DMG đã kiểm tra đều ký ad hoc. [Feed cũ](https://raw.githubusercontent.com/macnev2013/macSCP/main/appcast.xml) · [Feed mới](https://raw.githubusercontent.com/native-macos-apps/macSCP/main/appcast.xml)
- **Hướng xử lý.** Cài thủ công bản chính thức dùng cả feed lẫn khóa mới để chuyển kênh. Nếu triển khai chuyển tự động, thiết kế đường nâng cấp xử lý cả URL và xác thực khóa cho từng nhóm bản cài, rồi xác nhận bằng luồng cập nhật Sparkle thực tế trước khi sửa feed đang phục vụ người dùng. [Tài liệu Sparkle về xoay khóa](https://sparkle-project.org/documentation/#rotating-signing-keys)

### TD-002

**Scheme build local chưa được Git theo dõi**

**Ưu tiên** P2 · **Trạng thái** Đang mở

[build-local.sh:12](../build-local.sh#L12) yêu cầu scheme `macSCP (Local)`. [.gitignore:43](../.gitignore#L43) loại thư mục dự án khỏi các tệp mới được theo dõi, nên bản checkout mới có thể thiếu scheme dù đã có project và script. Theo dõi tệp shared scheme và xác nhận `./build-local.sh` từ một checkout mới.

### TD-003

**Build local khởi tạo Xcode hai lần cho mỗi lượt**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-12-08

- **Vấn đề.** Script gọi thêm `xcodebuild -showBuildSettings` để tìm app bundle sau khi build. Lượt truy vấn riêng mất 28,37 giây trên Xcode 27.2.
- **Đã xử lý.** Truyền `SYMROOT` trong lệnh build để Xcode và SwiftPM dùng thư mục sản phẩm `build/.products`. Script chép app sang `build/macSCP.app`. Dữ liệu trung gian và cache SwiftPM vẫn nằm trong DerivedData. [Cấu hình build](../build-local.sh#L14) · [Sao chép app](../build-local.sh#L77)
- **Xác minh.** Hai lượt build thành công, mỗi lượt gọi `xcodebuild` đúng một lần. Lượt đầu sau khi đổi thư mục sản phẩm mất 121,13 giây. Lượt kế tiếp mất 30,98 giây với 0 tác vụ `SwiftCompile` và `CompileC`. App đầu ra vượt qua `codesign --verify --deep --strict` và có version `0.2.2`, build `12082026`. Bộ `macSCPTests` đạt 197/197 với cùng `SYMROOT`.

### TD-004

**Khôi phục sau khi app dừng giữa hai lần ghi**

**Ưu tiên** P2 · **Trạng thái** Đang mở

[ConnectionPersistence.swift:52–90](../macSCP/Data/Repositories/ConnectionPersistence.swift#L52-L90) bù trừ khi nhận lỗi trong tiến trình hiện hành. Nếu app bị dừng đột ngột giữa thao tác Keychain và SwiftData thì lần khởi động sau chưa tự đối soát được. Đề xuất dùng journal trong Keychain kèm trạng thái đối soát để khôi phục theo profile.

### TD-005

**Swift 6 cho toàn bộ target**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-12-08

- **Vấn đề.** Build Swift 5 báo cảnh báo về actor isolation trong session S3 và thao tác khóa đồng bộ trong test async. [S3Session.swift](../macSCP/Data/S3/S3Session.swift#L19) · [TransferCoreTests.swift](../macSCPTests/Services/TransferCoreTests.swift#L60-L85)
- **Đã xử lý.** Bật Swift 6 cho `macSCP`, `macSCPTests` và `macSCPUITests` trong Debug, Release và Local. Giữ `MainActor` mặc định cho app, khai báo các kiểu dữ liệu dùng chung là `nonisolated`, bảo vệ bộ đếm tiến độ và fixture bằng khóa theo phạm vi, giữ `NIOSSHHandler` trên event loop và dọn tài nguyên AppKit trên `MainActor`. [Cấu hình Xcode](../macSCP.xcodeproj/project.pbxproj#L534-L538) · [SSHConnection.swift](../macSCP/Data/SFTP/Engine/SSHConnection.swift#L113-L158)
- **Xác minh.** Xcode 27.2 tạo archive Release universal `arm64` / `x86_64` với deployment target macOS 15.0. Hai target test biên dịch bằng Swift 6 và `macSCPTests` đạt 196/196. Lượt chạy unit test dùng thư mục khởi động trống chỉ trong checkout thử để tránh kẹt khi đọc thư mục home. Chưa chạy UI test. [TD-041](#td-041) theo dõi việc cách ly thư mục khởi động của unit test.

### TD-006

**Đơn giản hóa AnalyticsService**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-12-08

- **Vấn đề.** Các thống kê ghi log debug cục bộ được lưu qua nhiều khóa UserDefaults và cập nhật bằng các đoạn `NSLock` riêng.
- **Đã xử lý.** Gom số lượt mở app, ngày mở đầu tiên, tổng kết nối đã tạo và tổng tệp đã truyền vào một bản ghi UserDefaults. Lần đầu đọc dữ liệu từ khóa cũ. Cập nhật và ghi bản ghi dưới cùng một khóa để các luồng truyền đồng thời giữ đúng tổng. Bỏ mã tạo ID ẩn danh không có nơi gọi. [AnalyticsService.swift](../macSCP/Services/AnalyticsService.swift#L11)
- **Xác minh.** 198 unit test đạt, gồm bài kiểm tra đọc và ghi lại dữ liệu cũ, đếm theo lô và 500 lượt tăng bộ đếm đồng thời. [AnalyticsServiceTests.swift](../macSCPTests/Services/AnalyticsServiceTests.swift#L11)

### TD-007

**Danh sách file cấp cao nhất trong snapshot cuối**

**Ưu tiên** P2 · **Trạng thái** Đang mở

`macSCP/Domain/Models/BatchTransferProgress.swift:465-468` gán `topFiles` nhưng bỏ qua biến này và xóa các mục đang chờ trước khi tạo snapshot. Kiểm tra hợp đồng của snapshot cuối, rồi chuyển tiếp danh sách hoặc bỏ biến thừa nếu việc xóa là chủ ý.

### TD-008

**Thêm mock ở lớp AWS SDK cho S3Session**

**Ưu tiên** P2 · **Trạng thái** Tạm hoãn

S3Session trực tiếp khởi tạo S3Client. Bản review đã kiểm thử bằng response giả lập. Bổ sung mock cho client SDK khi có công việc liên quan để kiểm tra giao tiếp qua lớp SDK. [S3Session.swift](../macSCP/Data/S3/S3Session.swift#L15-L58)

### TD-009

**Tô màu cú pháp theo snapshot toàn bộ file**

**Ưu tiên** P2 · **Trạng thái** Đang mở

`macSCP/Features/Editor/Components/EditorSyntaxHighlighter.swift:40-51` phân tích và truy vấn lại toàn bộ snapshot sau mỗi đợt nhập. Editor dùng màu mặc định khi vượt 1.048.576 đơn vị UTF-16 để giới hạn chi phí. Đo độ trễ trên JSON, Bash, YAML lớn rồi tận dụng cây cú pháp trước đó và chỉ cập nhật các vùng thay đổi.

### TD-010

**Grammar YAML ghim bản vá SwiftPM**

**Ưu tiên** P2 · **Trạng thái** Đang mở

`macSCP.xcodeproj/project.pbxproj:909-916` ghim fork `iliaskarim/tree-sitter-yaml` tại `36c673c7f3f0da95e8e300b0875a3b8c12e4fee6` để luôn biên dịch `src/scanner.c`.

- **Kiểm tra 2026-12-08.** Bản chính thức mới nhất [v0.7.2](https://github.com/tree-sitter-grammars/tree-sitter-yaml/releases/tag/v0.7.2) có `src/scanner.c`, nhưng [manifest SwiftPM](https://raw.githubusercontent.com/tree-sitter-grammars/tree-sitter-yaml/v0.7.2/Package.swift) chỉ thêm file này nếu kiểm tra đường dẫn tương đối thành công. Khi build một executable SwiftPM tiêu thụ grammar, v0.7.2 lỗi liên kết vì thiếu các symbol `tree_sitter_yaml_external_scanner_*`. Với cùng phép thử, fork đang ghim build thành công và phân tích được mẫu YAML trong test editor cùng một mẫu chuỗi nhiều dòng có escape xuống dòng. Phép thử chạy độc lập với bộ test Xcode của MacSCP.
- [PR Tree-sitter YAML #46](https://github.com/tree-sitter-grammars/tree-sitter-yaml/pull/46) vẫn xuất hiện trong [danh sách PR đang mở](https://github.com/tree-sitter-grammars/tree-sitter-yaml/pulls) tại thời điểm kiểm tra. Giữ pin hiện tại và đánh giá lại khi upstream phát hành bản đưa `src/scanner.c` vào nguồn build SwiftPM vô điều kiện. Xác nhận bằng build MacSCP và test YAML trước khi chuyển package.

### TD-011

**Chỉ mục số dòng được tạo lại khi thay đổi văn bản**

**Ưu tiên** P2 · **Trạng thái** Đang mở

`macSCP/Features/Editor/Components/EditorLineNumberRuler.swift:82-94` duyệt toàn bộ buffer để cập nhật vị trí đầu dòng. Với tài liệu lớn, có thể dùng vùng chỉnh sửa của TextKit để cập nhật chỉ các dòng liên quan. Cột số dòng hiện chỉ vẽ phần đang hiển thị.

### TD-012

**CI bỏ qua xác thực build tool plugin của SwiftPM**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-12-08

Hai workflow bỏ `-skipPackagePluginValidation` và dùng [script phê duyệt](../.github/scripts/approve-swiftterm-plugin.sh) để ghi riêng mục `SwiftTermBuildInfoPlugin` vào `~/Library/org.swift.swiftpm/security/plugins.json`. Script dừng trước khi ghi nếu revision của SwiftTerm trong `Package.resolved` khác fingerprint đã duyệt. Khi cập nhật SwiftTerm, rà soát plugin ở revision mới trước khi cập nhật fingerprint. [Workflow test](../.github/workflows/unit-tests.yml#L17) · [Workflow release](../.github/workflows/release.yml#L40)

- **Xác nhận trên runner sạch.** Hai runner `macos-latest` dùng Xcode 26.6 (17F113) đã chạy thành công `xcodebuild test` và `xcodebuild archive` với cùng mục phê duyệt riêng và xác thực plugin được bật. Log của cả hai job xác nhận Xcode áp dụng `SwiftTermBuildInfoPlugin` cho target `SwiftTerm`. [Log test](https://github.com/native-macos-apps/macSCP/actions/runs/48002315756/job/147260154719) · [Log archive](https://github.com/native-macos-apps/macSCP/actions/runs/48002315756/job/147260154496)

### TD-013

**Build phase ghi phiên bản chạy lặp và không cập nhật plist**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-12-08

`Stamp Version from Git Tag` từng đặt `alwaysOutOfDate = 1` và không khai báo đầu vào, đầu ra. Log build Local và Debug đều ghi nhận phase này chạy.

- **Tái hiện 2026-12-08.** Script Xcode sinh ra chứa 34 chuỗi `\n` nguyên văn, khiến phần lệnh nằm trong một dòng chú thích. Chạy script với bản sao plist và giá trị thử `9.8.7` / `987654` trả về thành công, nhưng plist vẫn giữ `0.1.0` / `02122026`. Sửa riêng ký tự xuống dòng chỉ cập nhật `CFBundleVersion` thành `987654`. Regex kiểm tra marketing version còn escape thừa ở dấu chấm, nên loại `9.8.7`. Sau khi sửa cả hai lỗi trên bản sao script, plist nhận đúng cả hai giá trị thử.
- **Đã xử lý 2026-12-08.** Bỏ phase và chuyển việc chọn version sang `build-local.sh`. Script truyền `MARKETING_VERSION` và `CURRENT_PROJECT_VERSION` để Xcode điền `CFBundleShortVersionString` và `CFBundleVersion`. Workflow release tiếp tục truyền hai build setting như trước. Trong checkout thử, plist của app Local nhận `9.8.7` / `987654`, còn plist của app Release và metadata trong archive nhận `9.8.8` / `987655`. Cả hai lượt đều thành công và không còn phase cũ trong log. [Script build local](../build-local.sh#L52) · [Workflow release](../.github/workflows/release.yml#L73-L74)
- **Kiểm tra script build local.** Bản build chạy từ checkout thử ghi đúng `0.2.2` / `12082026` khi dùng Git tag và ngày mặc định, và đúng `9.8.7` / `987654` khi dùng `MACSCP_VERSION` và `MACSCP_BUILD_NUMBER`.

### TD-014

**Ghi stream lỗi làm mất nội dung file đích local**

**Ưu tiên** P0 · **Trạng thái** Đã xử lý · 2026-11-27

- **Vị trí lúc review.** [LocalFileRepository.swift:290–312](../macSCP/Data/Repositories/LocalFileRepository.swift#L290-L312), [CommanderViewModel.swift:529–545](../macSCP/Features/Commander/CommanderViewModel.swift#L529-L545). `writeStream` xóa file đích rồi ghi thẳng vào đường dẫn cuối. Khi reader ném lỗi hoặc transfer bị hủy giữa chừng, file cũ đã mất và dữ liệu dở dang có thể xuất hiện ở đích. Thử nghiệm với mã repository và reader giả lập xác nhận sau lỗi, file `original` chỉ còn `partial`. Các đường copy local trực tiếp cũng xóa đích trước khi copy ([LocalFileRepository.swift:176–203](../macSCP/Data/Repositories/LocalFileRepository.swift#L176-L203)).
- **Đã xử lý — 2026-11-27.** Repository local ghi stream và copy vào vùng staging cùng volume. Chỉ thay đích nguyên tử sau khi thao tác thành công. Kiểm thử giữ nguyên đích cũ, không để lại đích mới khi lỗi, hủy giữa chừng và thay thế thư mục.

### TD-015

**Editor đánh dấu đã lưu các chỉnh sửa chưa được ghi**

**Ưu tiên** P0 · **Trạng thái** Đã xử lý · 2026-11-27

- **Vị trí lúc review.** [FileEditorViewModel.swift:103–117](../macSCP/Features/Editor/FileEditorViewModel.swift#L103-L117), [EditorWindowAccessor.swift:86–96](../macSCP/Features/Editor/Components/EditorWindowAccessor.swift#L86-L96). `save()` gửi `content` vào repository, rồi đọc lại `content` sau `await` để cập nhật `savedContent`. Thử nghiệm với repository giả lập trì hoãn ghi cho thấy repository nhận bản cũ, buffer chứa bản mới và `hasChanges == false`. Luồng Save khi đóng cửa sổ chỉ kiểm tra `error`, nên cũng có thể đóng khi còn chỉnh sửa.
- **Đã xử lý — 2026-11-27.** Editor cập nhật bản đã lưu bằng đúng snapshot gửi cho repository. Chỉnh sửa trong lúc lưu hoặc reload được giữ lại. Luồng xác nhận đóng chờ kết quả lưu và chỉ đóng khi buffer sạch.

### TD-016

**Scanner bỏ file khi buffer đầy**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-27

- **Vị trí lúc review.** [StreamingFileScanner.swift:50–55](../macSCP/Services/TransferCoordinator/StreamingFileScanner.swift#L50-L55), [StreamingFileScanner.swift:149–155](../macSCP/Services/TransferCoordinator/StreamingFileScanner.swift#L149-L155), [FileBrowserViewModel.swift:585–618](../macSCP/Features/Browser/FileBrowserViewModel.swift#L585-L618), [CommanderViewModel.swift:460–500](../macSCP/Features/Commander/CommanderViewModel.swift#L460-L500). Hai producer dùng `.bufferingNewest(100)` và bỏ qua kết quả `yield`. Hai caller lập batch từ các mục nhận được và bỏ qua tổng trong `.finished`. Thử nghiệm với 250 file và consumer đọc chậm chỉ nhận 99 sự kiện file, dù scanner báo tổng 250. Batch có thể hoàn tất theo danh sách thiếu.
- **Đã xử lý — 2026-11-27.** Hai entry point dùng chung kết quả `TransferScan`. Kế hoạch truyền chứa toàn bộ mục đã quét và không còn hàng đợi làm rơi sự kiện. Kiểm thử 251 file trong cùng batch.

### TD-017

**Lỗi liệt kê thư mục nguồn bị coi như thư mục rỗng**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-27

- **Vị trí lúc review.** [StreamingFileScanner.swift:175–187](../macSCP/Services/TransferCoordinator/StreamingFileScanner.swift#L175-L187), [StreamingFileScanner.swift:203–226](../macSCP/Services/TransferCoordinator/StreamingFileScanner.swift#L203-L226), [CommanderViewModel.swift:472–492](../macSCP/Features/Commander/CommanderViewModel.swift#L472-L492). `try?` bỏ lỗi `listFiles` sau khi scanner đã phát sự kiện tạo thư mục đích. Với repository giả lập trả lỗi quyền truy cập, stream vẫn kết thúc bình thường, có một sự kiện thư mục và tổng 0 file. Các nhánh khác vẫn có thể được chuyển, khiến kết quả trông đầy đủ.
- **Đã xử lý — 2026-11-27.** Lỗi liệt kê được trả kèm đường dẫn. Browser và Commander dừng trước khi ghi đích nếu chưa có kết quả quét hợp lệ.

### TD-018

**Scanner local có thể làm phẳng cây thư mục khi upload**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-27

- **Vị trí lúc review.** [StreamingFileScanner.swift:96–118](../macSCP/Services/TransferCoordinator/StreamingFileScanner.swift#L96-L118), [TransferCoreTests.swift:141–178](../macSCPTests/Services/TransferCoreTests.swift#L141-L178). Scanner tính đường dẫn tương đối bằng tiền tố chuỗi và rơi về `lastPathComponent` nếu đường dẫn gốc và đường dẫn do Foundation liệt kê khác cách biểu diễn. XCTest xác nhận file lẽ ra vào `/remote/folder/sub/leaf.txt` bị gửi đến `/remote/leaf.txt`. Thử nghiệm Foundation xác nhận trường hợp `/var` so với `/private/var`.
- **Đã xử lý — 2026-11-27.** Chuẩn hóa URL gốc và tính đường dẫn tương đối theo thành phần, giữ tên thư mục được chọn. Test alias, đường dẫn lồng nhau và file trùng tên ở hai nhánh đều đạt.

### TD-019

**S3 bỏ lỗi xóa theo từng object**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-27

- **Vị trí lúc review.** [S3Session.swift:241–274](../macSCP/Data/S3/S3Session.swift#L241-L274), [S3Session.swift:277–303](../macSCP/Data/S3/S3Session.swift#L277-L303), [S3Session.swift:367–381](../macSCP/Data/S3/S3Session.swift#L367-L381). `deleteDirectory` bỏ toàn bộ `DeleteObjectsOutput`, trong khi SDK trả lỗi riêng cho từng key qua `errors`. Lỗi xóa marker cũng bị bỏ qua. Xóa, đổi tên hoặc di chuyển thư mục có thể báo thành công dù một phần nguồn vẫn còn.
- **Đã xử lý — 2026-11-27.** Kiểm tra `DeleteObjectsOutput.errors` ở từng trang. Prefix marker được xử lý trong cùng batch và lỗi trả về bao gồm số key lỗi cùng các key đầu tiên. Kiểm thử response hỗn hợp qua nhiều trang.

### TD-020

**SwiftData và Keychain lệch trạng thái khi ghi hoặc xóa thất bại**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-27

- **Vị trí lúc review.** [ConnectionListViewModel.swift:136–206](../macSCP/Features/Connections/ConnectionListViewModel.swift#L136-L206). Các thao tác lưu và cập nhật ghi bản ghi trước khi cập nhật Keychain. Nếu Keychain thất bại, metadata mới vẫn tồn tại với credential cũ hoặc thiếu credential. Khi bỏ lưu mật khẩu hoặc xóa kết nối, `try?` che lỗi xóa Keychain và UI có thể báo thành công trong khi credential vẫn còn.
- **Đã xử lý — 2026-11-27.** `ConnectionPersistence` phân biệt credential thiếu với lỗi đọc, bù trừ thay đổi Keychain nếu commit thất bại và báo lỗi nếu không thể khôi phục. Thay đổi cùng một profile được điều phối giữa các cửa sổ. Thao tác thay credential không xóa bản cũ trước khi ghi.

### TD-021

**Unit tests chưa được chạy tự động trên pull request**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-11-27

- **Vị trí lúc review.** [release.yml:1–12](../.github/workflows/release.yml#L1-L12), [release.yml:49–67](../.github/workflows/release.yml#L49-L67). Workflow duy nhất được theo dõi chạy theo tag hoặc thủ công và archive ứng dụng mà không chạy XCTest. Các lỗi kiểm thử có thể lọt vào nhánh chính.
- **Đã xử lý — 2026-11-27.** Thêm workflow chạy `macSCPTests` trên pull request và push vào `main`. Đã kiểm tra YAML và chạy lệnh tương đương trên máy.

### TD-022

**Scanner local dùng API duyệt thư mục đồng bộ trong ngữ cảnh async**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-11-27

- **Vị trí lúc review.** [StreamingFileScanner.swift:96–106](../macSCP/Services/TransferCoordinator/StreamingFileScanner.swift#L96-L106), [project.pbxproj:541](../macSCP.xcodeproj/project.pbxproj#L541). Swift compiler cảnh báo `DirectoryEnumerator.makeIterator` không dùng được từ ngữ cảnh async và sẽ là lỗi khi chuyển sang Swift 6 language mode. Target dùng Swift 5 language mode tại thời điểm review.
- **Đã xử lý — 2026-11-27.** Vòng duyệt đồng bộ chạy trong tác vụ nền. Scanner và các kiểu dữ liệu truyền qua actor qua kiểm tra kiểu với Swift 6 và MainActor default isolation.

### TD-023

**Prefix S3 chồng lấn khi đổi tên hoặc di chuyển**

**Ưu tiên** P0 · **Trạng thái** Đã xử lý · 2026-11-27

Copy thư mục vào prefix chồng lấn có thể đặt bản mới trong phạm vi xóa nguồn. [S3Session.swift:357–376](../macSCP/Data/S3/S3Session.swift#L357-L376) kiểm tra trước khi copy/xóa. Test còn xác nhận đường dẫn thư mục giữ được ngữ nghĩa trong chế độ duyệt toàn tài khoản.

### TD-024

**Bảo mật và rò rỉ private key trong TerminalLauncher**

**Ưu tiên** P0 · **Trạng thái** Đã xử lý · 2026-11-26

* **Giải pháp đã triển khai:** Xóa bỏ hoàn toàn `TerminalLauncher.swift`, quyền Apple Events (`com.apple.security.temporary-exception.apple-events`) và `NSAppleEventsUsageDescription`. Thay thế bằng cửa sổ **Integrated SSH Terminal** (`macSCP/Features/Terminal/`, `SSHTerminalSession`, `SSHConnection.connectShell`) dùng `SwiftTerm` + `swift-nio-ssh`: private key được parse trực tiếp trong RAM (zero-disk), host key được xác thực qua `KnownHostsManager`, và `initialPath` được escape chuẩn POSIX single-quote (xem `SPEC-08` và `docs/plans/2026112601-integrated-swiftterm-terminal.md`).

### TD-025

**Race condition và rò rỉ session ở CommanderViewModel**

**Ưu tiên** P0 · **Trạng thái** Đã xử lý · 2026-11-26

* **Giải pháp đã triển khai:** Capture `previousRemoteVM` qua `detachRemoteViewModel(from:)` trước khi cập nhật `targetPane.contentType` / `targetPane.browserViewModel` trong `switchToLocal`, `switchToServers`, `disconnect`, và `completeConnect` (`CommanderViewModel.swift`). Đã bổ sung unit tests xác nhận session cũ được disconnect đúng và session mới không bị ngắt nhầm.

### TD-026

**Data race trong bộ điều phối và stream reader**

**Ưu tiên** P0 · **Trạng thái** Đã xử lý · 2026-11-26

Phạm vi đã xử lý gồm các điểm nóng P0 trong đợt review về @unchecked Sendable, vốn ghi nhận 29 vị trí.

* **Giải pháp đã triển khai:**
  * Thay `CancellationBox` và `ProgressState` (`@unchecked Sendable`) trong `BatchTransferCoordinator.swift` bằng `OSAllocatedUnfairLock` (`CancellationState` theo dõi cả `isCancelled` lẫn `cancelAction`) và biến local `itemIndex`.
  * Chuyển toàn bộ 4 `FileStreamReader` (`SFTPStreamReader`, `S3StreamReader`, `LocalFileStreamReader`, `MemoryStreamReader`) sang `actor`, loại bỏ hoàn toàn `@unchecked Sendable` và data race khi `readNextChunk()` / `close()` chạy đồng thời.

### TD-027

**Mất dữ liệu âm thầm khi đọc file non-UTF-8**

**Ưu tiên** P0 · **Trạng thái** Đã xử lý · 2026-11-26

* **Giải pháp đã triển khai:** Bổ sung `AppError.invalidFileEncoding` (`AppError.swift`) và kiểm tra strict UTF-8 trong `SFTPSession.readFileContent`, `S3Session.readFileContent` và `LocalFileRepository.readFileContent`; throw `AppError.invalidFileEncoding` thay vì trả về `""` hay decode lossy `U+FFFD`, ngăn ghi đè mất dữ liệu gốc.

### TD-028

**Bug inactivity lock ở AppLockManager**

**Ưu tiên** P0 · **Trạng thái** Đã xử lý · 2026-11-26

* **Giải pháp đã triển khai:** Đăng ký `NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown, .rightMouseDown, .scrollWheel])` với cơ chế throttle (`5s`) qua `handleUserInteraction(now:)`, dọn dẹp observers/monitor trong `deinit`, và mở `internal init(biometricService:userDefaults:activityThrottleInterval:installObservers:)` để unit test độc lập.

### TD-029

**Rủi ro crash từ fatalError và force unwrap**

**Ưu tiên** P0 · **Trạng thái** Đã xử lý · 2026-11-26

* **Giải pháp đã triển khai:**
  * `DataStore.swift`: Bổ sung fallback in-memory `ModelContainer`, lưu `isUsingInMemoryFallback` / `initializationError`, hiển thị cảnh báo cho người dùng tại `CommanderWorkspaceView`, và cập nhật `DataStore.preview` dùng `inMemoryOnly: true`.
  * `NativeServersTableView.swift`: Thay `fatalError()` trong `outlineView(_:child:ofItem:)` bằng kiểm tra kiểu + biên mảng an toàn, ghi log lỗi và trả về `NSNull()`.
  * `S3Session.swift`: Thay force unwrap `s3!` bằng biến local `let client = S3Client(config: configuration)`.

### TD-030

**God Objects và các hàm quá dài**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-26

Đã xử lý các điểm nóng chính đã liệt kê trong review.

| File | Trạng thái | Ghi chú |
| --- | :--- | --- |
| `macSCP/Features/Browser/FileBrowserViewModel.swift` | Đã tách (~610 dòng) | Đã tách `BrowserSessionProtocol`, `BrowserQuickLookController`, `FileTransferManager` |
| `macSCP/Data/S3/S3Session.swift` | Đã tách (~410 dòng) | Đã tách `S3PathResolver`, `S3ErrorMapper`, `S3Session+Transfers` (`writeStream` đã tách nhỏ) |
| `macSCP/Features/Commander/CommanderViewModel.swift` | Đã giảm (~550 dòng) | Đã dùng chung `FileTransferManager` thay vì lặp logic batch transfer |
| `macSCP/Features/Browser/Components/NativeFileTableView.swift` | Đã tách (~462 dòng) | Đã tách `NativeFileTableView+DragDrop.swift` (197 dòng) & `NativeFileTableView+ContextMenu.swift` (204 dòng) |
| `macSCP/Features/Commander/Components/NativeServersTableView.swift` | Đã tách (~327 dòng) | Đã tách `NativeServersTableView+ContextMenu.swift` (192 dòng) & `ServerTableCellViews.swift` (214 dòng) |

**Các hàm dài đã tách nhỏ (2026-11-26):**
* ~~`BatchTransferCoordinator.executeBatch` & `transferSingleItemWithRetry`~~ — đã tách `runWorkerPool`, `markRemainingItemsCancelled`, `executeTransferWithRetries`, `emitFailureOrCancel` (`BatchTransferCoordinator.swift`).
* ~~`FileTypeService.typeDescription`~~ — đã chuyển sang bảng tra cứu `extensionDescriptions` / `fileTypeDescriptions` (`FileTypeService.swift`).
* ~~`SFTPTransferEngine.uploadSingleFile` & `downloadSingleFile`~~ — đã tách `prepareLocalDestinationFile`, `downloadSmallFile`, `downloadWithSlidingWindow`, `uploadSmallFile`, `uploadWithSlidingWindow` (`SFTPTransferEngine.swift`).

### TD-031

**Leaky abstraction theo loại kết nối**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-26

* **Giải pháp đã triển khai:** Giới thiệu `BrowserSessionProtocol` (`macSCP/Features/Browser/BrowserSession.swift`) với 3 triển khai `LocalBrowserSession`, `SFTPBrowserSession`, và `S3BrowserSession`. `FileBrowserViewModel` không còn giữ trực tiếp `sftpSession`/`s3Session` hay phân nhánh theo giao thức.

### TD-032

**Lạm dụng singleton gây khó dependency injection**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-26

* **Giải pháp đã triển khai:** Bổ sung `transferSettings`, `batchTransferCoordinator`, `knownHostsManager`, `biometricAuthService` vào `DependencyContainer`; inject qua `init` tại `FileBrowserViewModel`, `CommanderViewModel`, và `SettingsView`; mở `internal init(userDefaults:)` cho `KnownHostsManager` và `SSHKeyStorageService` (cùng với `AppLockManager` đã mở ở P0).

### TD-033

**Rò rỉ bộ nhớ và file tạm trong Quick Look**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-26

* **Giải pháp đã triển khai:** Tách `BrowserQuickLookController` (`macSCP/Features/Browser/BrowserQuickLookController.swift`) sử dụng `NSCache` giới hạn bộ nhớ (50 entries / 50 MB), gọi `reset()` xóa cache khi `disconnect()`, không cache kết quả `.error(...)`, và dùng `defer` xóa file tạm ảnh/PDF trong mọi trường hợp lỗi/hủy.

### TD-034

**Trùng lặp mã nguồn trong các luồng dùng chung**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-26

* **Batch Transfer State & Snapshot:** Đã gom vào `FileTransferManager` dùng chung cho cả `FileBrowserViewModel` và `CommanderViewModel`, bảo vệ `lastAppliedSnapshotSequence` đồng nhất.
* **Keychain CRUD:** Đã gom vào `KeychainStore` (`macSCP/Data/Keychain/KeychainStore.swift`) dùng chung cho `KeychainService` và `SSHKeyStorageService` (kiểm tra đầy đủ `OSStatus` cho `SecItemDelete`).
* **Single Download:** Đã gom `startDownload` và `downloadToURL` trong `FileTransferManager`.
* **SFTP Connect:** Đã gom logic khởi tạo/cleanup chung vào `SFTPSession.establishConnection`.

### TD-035

**Dead code và API gây hiểu nhầm**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-26

* Đã xóa `FileBrowserViewModel.navigateWithoutHistory(to:)`, `DataStore.createWithRecovery()`, `AcceptAllServerAuthDelegate`.
* `DataStore.preview` đã dùng `inMemoryOnly: true` (từ P0).
* `SSHKeyParser.KeyError.unsupportedKeyType` đã đồng bộ thông báo chỉ hỗ trợ `Ed25519 (unencrypted OpenSSH format)`.

Các phần còn tồn đọng được theo dõi tại [TD-006](#td-006) và [TD-007](#td-007).

### TD-036

**Thiếu nhất quán và xử lý lỗi mong manh**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý · 2026-11-26

* **Giới hạn `recentTransfers`:** Chuẩn hóa đồng nhất `FileTransferManager.maxRecentTransfers = 30`.
* **`transferType` trong `BatchTransferCoordinator`:** Truyền tham số `transferType` (`.download` khi Commander truyền Remote → Local, `.upload` cho các trường hợp khác).
* **Cancellation & S3 error mapping:** Bỏ kiểm tra `String(describing: error).contains("CancellationError")`; tách `S3ErrorMapper` ưu tiên ánh xạ typed AWS/URLError trước khi fallback chuỗi.
* **Không bỏ qua batch âm thầm & Log category chuẩn:** Hiển thị `AppError` rõ ràng khi có batch đang chạy; dùng `session.logCategory` (`.local`/`.s3`/`.sftp`) cho toàn bộ thao tác CRUD. (Lỗi mở Terminal đã được xử lý khi chuyển sang Integrated SSH Terminal ở P0).
* **Bỏ overhead logging ở `S3Session`:** Gọi trực tiếp `logInfo(..., category: .s3)` thay vì bọc `Task { @MainActor ... }`.

### TD-037

**File cá nhân của Xcode bị track trong Git**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-11-26

Đã gỡ xcschememanagement.plist khỏi Git index. .gitignore đã chứa xcuserdata/.

### TD-038

**Khoảng trống kiểm thử ở tầng ViewModel, Service và Repository**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-11-26

* **Độ phủ Unit Tests:** Đã bổ sung unit tests cho `SSHKeyParser`, `KnownHostsManager`, `TransferRetryPolicy`, `StreamingFileScanner`, `RemoteDirectoryManager`, `S3PathResolver`, `S3ErrorMapper`, `BrowserQuickLookController`, `FileTransferManager`, `AppLockManager`, `FileTypeService`, `ConnectionRepository`, `FolderRepository`, `LocalFileRepository`, `SFTPMessages`, `SFTPFileAttributes`, `SFTPClient`, `SFTPTransferEngine`, và `SFTPSession` (tổng **176/176** unit tests pass).

- Các mốc mở rộng bộ kiểm thử ngày 2026-11-26 đạt 155/155 rồi 176/176. Đợt bổ sung kiểm thử sâu SFTP, Local và SwiftData đi cùng việc tách các điểm nóng trong [TD-030](#td-030). [Kế hoạch xử lý P2](plans/2026112604-deferred-p2-remediation.md)

### TD-039

**Fallback icon dùng API AppKit đã deprecated**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-12-08

- **Vấn đề.** Fallback trong `FileTypeService` gọi `NSWorkspace.icon(forFileType:)`, API đã deprecated từ macOS 12.
- **Đã xử lý và xác minh.** Dùng `NSWorkspace.icon(for: .item)` cho phần mở rộng chưa đăng ký hoặc bị thiếu. Unit test tạo phần mở rộng chưa đăng ký và xác nhận icon trả về khớp với icon chung của hệ thống. [FileTypeService.swift](../macSCP/Services/FileTypeService.swift#L19-L38) · [FileBrowserViewModelTests.swift](../macSCPTests/Features/FileBrowserViewModelTests.swift#L388-L397)

### TD-040

**Hai test Browser chưa xác nhận hành vi cần kiểm tra**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-12-08

- **Vấn đề.** Unit test lỗi kết nối bỏ qua `connect()`. UI test `Cmd+N` luôn thành công, còn handler của menu để trống.
- **Đã xử lý và xác minh.** Mock SFTP trả lỗi xác thực để unit test kiểm tra ViewModel ở trạng thái lỗi và repository chưa liệt kê tệp. Menu chuyển `Cmd+N` đến thao tác New Connection của cửa sổ Commander đang hoạt động. UI test xác nhận sheet **New Connection** xuất hiện sau khi nhấn phím tắt. [FileBrowserViewModelTests.swift](../macSCPTests/Features/FileBrowserViewModelTests.swift#L69-L88) · [MacSCPApp.swift](../macSCP/App/MacSCPApp.swift#L121-L137) · [BrowserFlowUITests.swift](../macSCPUITests/BrowserFlowUITests.swift#L81-L91)

### TD-041

**Unit test phụ thuộc quyền truy cập thư mục home**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-12-08

- **Vấn đề.** Pane Local lúc khởi động app host và pane Local thứ hai trong test cùng liệt kê thư mục home. Trên máy kiểm tra, bộ test kẹt khi đọc thuộc tính tệp qua `getxattr`.
- **Đã xử lý và xác minh.** App host của XCTest và app khởi chạy với `--uitesting` tạo một thư mục tạm riêng cho các pane Local mặc định trong mỗi tiến trình. Đường dẫn truyền tường minh vẫn được ưu tiên. Test Commander xác nhận hai pane dùng cùng thư mục trống, và toàn bộ 197 unit test chạy xong với Xcode 27.2. [DependencyContainer.swift](../macSCP/App/DependencyContainer.swift#L150-L179) · [CommanderViewModelTests.swift](../macSCPTests/Features/CommanderViewModelTests.swift#L42-L53)

### TD-042

**Phím tắt New Folder và Refresh chưa gọi hành động**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý · 2026-12-08

- **Vấn đề.** Menu đăng ký `Cmd+Shift+N` và `Cmd+R` với handler rỗng. UI test Refresh chỉ kiểm tra app vẫn ở foreground.
- **Đã xử lý.** `Cmd+Shift+N` mở hộp thoại tạo thư mục nhóm kết nối của Commander. `Cmd+R` gọi Refresh cho pane Commander đang hoạt động hoặc cửa sổ Browser độc lập đang hoạt động. [Menu](../macSCP/App/MacSCPApp.swift#L118) · [Commander](../macSCP/Features/Commander/CommanderWorkspaceView.swift#L62) · [Browser](../macSCP/Features/Browser/FileBrowserWindow.swift#L35)
- **Xác minh.** Ba UI test đạt. `Cmd+Shift+N` mở đúng hộp thoại, `Cmd+R` làm thư mục mới xuất hiện ở pane Commander đang hoạt động và `Cmd+N` vẫn mở New Connection. [BrowserFlowUITests.swift](../macSCPUITests/BrowserFlowUITests.swift#L77)

## Lịch sử kiểm chứng

### Review 2026-11-27

Mốc review là commit c453374 với 30.223 dòng Swift được Git theo dõi. Các khoản chính nằm trong [TD-014](#td-014) đến [TD-022](#td-022). Phát hiện khi triển khai gồm [TD-023](#td-023), [TD-004](#td-004) và [TD-005](#td-005).

**Kiểm chứng.** Chạy target `macSCPTests` bằng Xcode 27.2. Kết quả 175/176 test case đạt. `testStreamingFileScanner_LocalURLsTreeAndHiddenSkip` thất bại ở hai assertion tại dòng 174 và 176.

GitNexus đã được lập chỉ mục tại `c453374`. Impact ghi nhận `CRITICAL` cho `S3Session.deleteDirectory` qua các luồng xóa, dán và đổi tên. Impact ghi nhận `HIGH` cho Editor `save` và các thao tác cập nhật/xóa kết nối qua các entry point UI. Hai scanner và `LocalFileRepository.writeStream` có mức `LOW` theo call graph, với đường gọi qua protocol được đối chiếu thêm trong mã nguồn. Chỉ mục có giới hạn số execution trace nên các số liệu flow phản ánh phần đồ thị truy vấn được.

**Kiểm chứng bản sửa.** Xcode 27.2 chạy 189/189 unit test đạt. Scanner qua kiểm tra kiểu Swift 6 riêng. S3 kiểm thử bằng response giả lập và các lỗi persistence được chèn qua mock.
