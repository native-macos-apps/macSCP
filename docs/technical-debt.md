# Danh mục nợ kỹ thuật MacSCP

Mỗi khoản có một mã TD cố định. P0, P1 và P2 là mức ưu tiên. Trạng thái theo dõi riêng gồm Đang mở, Đang xử lý, Tạm hoãn và Đã xử lý.

Mã TD cao nhất đã cấp là `TD-044`. Dùng số tiếp theo sau mốc này khi thêm khoản nợ mới và cập nhật mốc sau khi cấp mã.

## Mục lục

| Mã | Khoản nợ | Ưu tiên | Trạng thái |
| --- | --- | --- | --- |
| [TD-002](#td-002) | Scheme build local chưa được Git theo dõi | P2 | Đã xử lý |
| [TD-004](#td-004) | Khôi phục sau khi app dừng giữa hai lần ghi | P2 | Đang mở |
| [TD-007](#td-007) | Danh sách file cấp cao nhất trong snapshot cuối | P2 | Đang mở |
| [TD-008](#td-008) | Thêm mock ở lớp AWS SDK cho S3Session | P2 | Đã xử lý |
| [TD-009](#td-009) | Tô màu cú pháp theo snapshot toàn bộ file | P2 | Đang mở |
| [TD-010](#td-010) | Grammar YAML ghim bản vá SwiftPM | P2 | Đang mở |
| [TD-011](#td-011) | Chỉ mục số dòng được tạo lại khi thay đổi văn bản | P2 | Đang mở |
| [TD-043](#td-043) | Ký Developer ID và notarize DMG phát hành công khai | P2 | Đã xử lý |
| [TD-044](#td-044) | Xác minh lưu SSH key trong app host trên macOS | P1 | Đã xử lý |

## Chi tiết từng khoản

### TD-002

**Scheme build local chưa được Git theo dõi**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý

[scripts/run-local.sh:13](../scripts/run-local.sh#L13) yêu cầu scheme `macSCP`. Trước đây `.gitignore` chứa `*.xcodeproj` nên `macSCP.xcodeproj/xcshareddata/xcschemes/macSCP.xcscheme` bị bỏ qua khi theo dõi tệp mới.

**Giải quyết 2026-12-30.** Đã xóa dòng `*.xcodeproj` khỏi [.gitignore](../.gitignore#L42-L45) (`xcuserdata/` vẫn bị loại ở dòng 6) và theo dõi `macSCP.xcodeproj/xcshareddata/xcschemes/macSCP.xcscheme` trong Git. Kiểm chứng bằng `git check-ignore`, `git ls-files` và `xcodebuild -list -project macSCP.xcodeproj` xác nhận `macSCP` xuất hiện trong mục Schemes.

### TD-004

**Khôi phục sau khi app dừng giữa hai lần ghi**

**Ưu tiên** P2 · **Trạng thái** Đang mở

[ConnectionPersistence.swift:52–90](../macSCP/Data/Repositories/ConnectionPersistence.swift#L52-L90) bù trừ khi nhận lỗi trong tiến trình hiện hành. Nếu app bị dừng đột ngột giữa thao tác Keychain và SwiftData thì lần khởi động sau chưa tự đối soát được. Đề xuất dùng journal trong Keychain kèm trạng thái đối soát để khôi phục theo profile.

### TD-007

**Danh sách file cấp cao nhất trong snapshot cuối**

**Ưu tiên** P2 · **Trạng thái** Đang mở

`macSCP/Domain/Models/BatchTransferProgress.swift:465-468` gán `topFiles` nhưng bỏ qua biến này và xóa các mục đang chờ trước khi tạo snapshot. Kiểm tra hợp đồng của snapshot cuối, rồi chuyển tiếp danh sách hoặc bỏ biến thừa nếu việc xóa là chủ ý.

### TD-008

**Thêm mock ở lớp AWS SDK cho S3Session**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý

Trước đây, các test dùng response giả lập nên chưa kiểm tra request do AWS SDK tạo ra. [S3Session.swift](../macSCP/Data/S3/S3Session.swift#L16-L70) cho phép truyền HTTP client của Smithy vào cấu hình `S3Client`. Khi không truyền, SDK vẫn chọn HTTP client mặc định.

Hoàn thành ngày 2026-12-30. [S3SDKTests.swift](../macSCPTests/Services/S3SDKTests.swift#L6-L98) kiểm tra `ListBuckets`, `HeadBucket`, phân trang `ListObjectsV2` và xử lý HTTP 404 qua SDK thật với HTTP client giả lập. Chạy XCTest độc lập trên mã nguồn S3, cả 3 test mới và 2 test `S3EndpointTests` đều đạt.

### TD-009

**Tô màu cú pháp theo snapshot toàn bộ file**

**Ưu tiên** P2 · **Trạng thái** Đang mở

[EditorSyntaxHighlighter.swift](../macSCP/Features/Editor/Components/EditorSyntaxHighlighter.swift#L35) tô màu lại toàn bộ snapshot sau mỗi đợt nhập, kể cả khi dùng biểu thức chính quy cho dotenv. Editor dùng màu mặc định khi vượt 1.048.576 đơn vị UTF-16 để giới hạn chi phí. Đo độ trễ trên file lớn, tận dụng cây cú pháp trước đó cho JSON, Bash và YAML, rồi chỉ cập nhật các vùng thay đổi.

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

### TD-043

**Ký Developer ID và notarize DMG phát hành công khai**

**Ưu tiên** P2 · **Trạng thái** Đã xử lý

Bản v1.0.0 ký app ad hoc nên Gatekeeper có thể cảnh báo khi mở bản tải từ GitHub Releases. Từ v1.0.1, workflow ký các helper Sparkle và app bằng Developer ID Application với hardened runtime, sau đó ký, notarize và đính kèm ticket cho DMG. [build-dmg.sh:67](../scripts/build-dmg.sh#L67) · [notarize-dmg.sh:48](../scripts/notarize-dmg.sh#L48)

**Kiểm chứng 2026-12-11.** Workflow đã phát hành DMG và cập nhật appcast Sparkle. Trên máy Mac, `stapler validate` xác nhận ticket của DMG tải từ GitHub Releases. `spctl` chấp nhận cả DMG lẫn app bên trong với nguồn `Notarized Developer ID`. [Lượt phát hành v1.0.1](https://github.com/native-macos-apps/macSCP/actions/runs/48768859113)

### TD-044

**Xác minh lưu SSH key trong app host trên macOS**

**Ưu tiên** P1 · **Trạng thái** Đã xử lý

Ngày 2026-12-28, `macSCPTests/Services/SSHKeychainIntegrationTests.swift:7-28` chạy bằng XCTest độc lập gặp `OSStatus -50` tại `macSCP/Data/Keychain/KeychainStore.swift:27-33`. Truy vấn tối giản và kiểm tra trạng thái Keychain cũng thất bại trong môi trường này. Chưa xác định ứng dụng có gặp lỗi khi nhập khóa hay không. Unit test dùng bộ nhớ không kiểm chứng được quyền truy cập Keychain của app.

**Kiểm chứng 2026-12-30.** Chạy `TEST_RUNNER_MACSCP_RUN_KEYCHAIN_TESTS=1 xcodebuild test -project macSCP.xcodeproj -scheme macSCP -destination 'platform=macOS' -only-testing:macSCPTests/SSHKeychainIntegrationTests` trong app host `macSCP.app` trên macOS đã đăng nhập. Kết quả `TEST SUCCEEDED`: `testSaveReadDeleteUsingSystemKeychain` pass (0.234s), xác nhận lưu, đọc lại và xóa SSH key Ed25519 qua Keychain hệ thống đều thành công, không tái hiện `OSStatus -50`.

*(Lưu ý phụ: Security framework cảnh báo Performance Diagnostics về việc gọi Keychain API trên main thread vì test được đánh dấu `@MainActor`.)*
