# Danh mục nợ kỹ thuật MacSCP

Mỗi khoản có một mã TD cố định. P0, P1 và P2 là mức ưu tiên. Trạng thái theo dõi riêng gồm Đang mở, Đang xử lý, Tạm hoãn và Đã xử lý.

Mã TD cao nhất đã cấp là `TD-042`. Dùng số tiếp theo sau mốc này khi thêm khoản nợ mới và cập nhật mốc sau khi cấp mã.

## Mục lục

| Mã | Khoản nợ | Ưu tiên | Trạng thái |
| --- | --- | --- | --- |
| [TD-001](#td-001) | Bản đã cài vẫn dùng feed Sparkle cũ | P1 | Đang mở |
| [TD-002](#td-002) | Scheme build local chưa được Git theo dõi | P2 | Đang mở |
| [TD-004](#td-004) | Khôi phục sau khi app dừng giữa hai lần ghi | P2 | Đang mở |
| [TD-007](#td-007) | Danh sách file cấp cao nhất trong snapshot cuối | P2 | Đang mở |
| [TD-008](#td-008) | Thêm mock ở lớp AWS SDK cho S3Session | P2 | Tạm hoãn |
| [TD-009](#td-009) | Tô màu cú pháp theo snapshot toàn bộ file | P2 | Đang mở |
| [TD-010](#td-010) | Grammar YAML ghim bản vá SwiftPM | P2 | Đang mở |
| [TD-011](#td-011) | Chỉ mục số dòng được tạo lại khi thay đổi văn bản | P2 | Đang mở |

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
