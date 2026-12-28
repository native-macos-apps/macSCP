---
id: SPEC-07
title: Built-in File Editor
status: active
last_updated: 2026-12-28
related_files:
  - MacSCP/Features/Browser/BrowserSession.swift
  - MacSCP/App/DependencyContainer.swift
  - MacSCP/Features/Editor/FileEditorWindow.swift
  - MacSCP/Features/Editor/FileEditorView.swift
  - MacSCP/Features/Editor/FileEditorViewModel.swift
  - MacSCP/Features/Editor/Components/EditorHeaderView.swift
  - MacSCP/Features/Editor/Components/EditorContentView.swift
  - MacSCP/Features/Editor/Components/EditorSyntaxHighlighter.swift
  - MacSCP/Features/Editor/Components/EditorTextView.swift
  - macSCP/Features/Editor/Components/EditorLineNumberRuler.swift
  - MacSCP/Features/Editor/Components/EditorStatusBar.swift
  - MacSCP/Features/Editor/Components/SearchReplaceBar.swift
  - MacSCP/Features/Editor/Components/EditorWindowAccessor.swift
related_debt:
  - docs/technical-debt.md#td-009
  - docs/technical-debt.md#td-010
  - docs/technical-debt.md#td-011
---

# SPEC-07: Built-in File Editor

## 1. Tổng quan & Mục tiêu
Cho phép người dùng mở và chỉnh sửa trực tiếp các file văn bản, mã nguồn và cấu hình (`FileType.isEditable`: `.text`, `.code`, `.configuration`) trên máy chủ SFTP, S3 hoặc Local trong một cửa sổ riêng biệt (`FileEditorWindow`) mà không cần tải xuống và upload lại thủ công.

---

## 2. User Flows & Hành vi chính

### Flow 1: Mở & Chỉnh sửa File
1. Người dùng chọn mở/chỉnh sửa một file từ File Browser.
2. Nội dung file được đọc qua `fileRepository.readFileContent(at:)` và nạp vào `FileEditorViewModel` trong cửa sổ `FileEditorWindow` (hỗ trợ mở nhiều cửa sổ song song).
   - Với Local, editor dùng ngay nội dung File Browser đã đọc và dùng `LocalFileRepository` để lưu hoặc tải lại. Không khởi tạo phiên SFTP hay S3.
3. Theo dõi trạng thái thay đổi (`hasChanges = content != savedContent`) để hiển thị chỉ báo chưa lưu trên `EditorHeaderView` / tiêu đề cửa sổ.
4. `EditorStatusBar` hiển thị thời gian thực: số dòng (`lineCount`), số từ (`wordCount`), số ký tự (`characterCount`).
5. Editor AppKit tô màu cú pháp cục bộ bằng Tree-sitter cho JSON (`.json`), Bash (`.sh`, `.bash`) và YAML (`.yaml`, `.yml`). Với dotenv (`.env`, `.env.*`, `*.env`), editor tô màu tên biến, giá trị, chú thích `#` và từ khóa `export`. Các file khác hiển thị văn bản thuần.
6. Với ba ngôn ngữ trên, Enter giữ khoảng trắng đầu dòng và tăng một mức sau ký hiệu mở khối thông dụng. Tab chèn hai space hoặc thụt các dòng được chọn. Shift+Tab giảm một mức. Với file khác, editor dùng hành vi nhập liệu mặc định của AppKit.
7. Cột bên trái hiển thị số dòng từ 1 cho mọi file văn bản và cuộn cùng nội dung. Mỗi dòng trong file có một số, kể cả dòng trống. Khi một dòng dài chiếm nhiều hàng hiển thị, chỉ hàng đầu có nhãn số.

### Flow 2: Lưu, Tải lại & Hoàn tác
- **Save (`save()`):** Chụp snapshot buffer, ghi qua repository và cập nhật `savedContent` bằng snapshot đã ghi thành công. Chỉnh sửa phát sinh trong khi ghi vẫn được đánh dấu chưa lưu.
- **Reload (`reload()`):** Đọc phiên bản mới nhất và áp dụng nếu buffer chưa đổi trong lúc đọc. Mỗi cửa sổ thực hiện tối đa một Save hoặc Reload tại một thời điểm.
- **Revert (`revertChanges()`):** Hoàn tác toàn bộ chỉnh sửa cục bộ về `savedContent` mà không cần gọi mạng.

### Flow 3: Tìm kiếm & Thay thế (`SearchReplaceBar`)
- Bật/tắt thanh tìm kiếm (`toggleSearch()`).
- Hỗ trợ tùy chọn `isCaseSensitive` và `isWholeWord` (kiểm tra ranh giới từ trước/sau bằng `!isLetter`).
- Điều hướng kết quả vòng tròn (`findNext()`, `findPrevious()`), hiển thị trạng thái `"X of Y"` hoặc `"No results"`.
- Hỗ trợ `replaceCurrent()` và `replaceAll()` (có tôn trọng `isCaseSensitive` và `isWholeWord`).

### Flow 4: Đóng cửa sổ & Dọn dẹp Session
- Mỗi cửa sổ tạo `FileSessionProtocol` riêng qua `DependencyContainer.makeFileSession(for:password:)`. Đóng Browser hoặc chuyển pane vẫn cho phép editor lưu và tải lại.
- Khi đóng cửa sổ, `cleanup()` gọi `session.disconnect()`. Nếu kết nối thất bại hoặc bị hủy, giải phóng phiên đó trước khi thử lại.
- Nếu người dùng chọn lưu trong hộp thoại xác nhận, chỉ tự đóng khi lưu thành công và buffer đã sạch.

---

## 3. Data Models & Contracts
- **`FileEditorViewModel`** (`@MainActor @Observable`): quản lý `content`, `savedContent`, `state: ViewState<Void>`, `error: AppError?`, trạng thái search/replace, và `session: FileSessionProtocol`. Đọc và ghi văn bản qua `session.repository`.
- **`FileEditorWindowData`** chứa đường dẫn, tên file, nội dung ban đầu, `Connection` và mật khẩu hoặc secret của phiên.
- **Editable extensions (`RemoteFile.swift`):**
  - `.text`: `txt`, `md`, `markdown`, `rtf`, `log`
  - `.code`: `swift`, `js`, `ts`, `jsx`, `tsx`, `py`, `rb`, `go`, `rs`, `java`, `kt`, `c`, `cpp`, `h`, `hpp`, `m`, `mm`, `cs`, `php`, `html`, `htm`, `css`, `scss`, `sass`, `less`, `sql`, `sh`, `bash`, `zsh`, `fish`, `ps1`, `bat`, `cmd`
  - `.configuration`: `json`, `yaml`, `yml`, `xml`, `plist`, `ini`, `conf`, `config`, `env`, `gitignore`, `dockerfile`, `makefile`, `toml`

---

## 4. Kiến trúc & Entry Points
- **Window & Root View:** `FileEditorWindow` (Scene `WindowID.fileEditor`), `FileEditorView`.
- **Components:** `EditorHeaderView`, `EditorContentView`, `EditorStatusBar`, `SearchReplaceBar`, `EditorWindowAccessor`.
- **ViewModel:** `FileEditorViewModel`.

---

## 5. Edge Cases & Xử lý lỗi
| Tình huống | Hành vi mong đợi |
| :--- | :--- |
| Lưu file thất bại (mất mạng / không có quyền ghi) | Giữ nguyên `content` và `hasChanges == true`, hiển thị `AppError` để người dùng thử lại. |
| File có encoding không phải UTF-8 | **Cần chặn mở/lưu** với lỗi encoding rõ ràng để tránh ghi đè làm mất dữ liệu (xem Known Gaps). |
| Tìm kiếm với `searchText` rỗng | Reset `searchResults = []`, `currentSearchIndex = 0`, không vòng lặp vô hạn. |

---

## 6. Security, Concurrency & Invariants
- Không bao giờ mất nội dung người dùng đang soạn khi thao tác `save()` thất bại.
- Đóng cửa sổ editor phải giải phóng session mạng đã cấp riêng cho cửa sổ đó.
- Màu cú pháp là thuộc tính hiển thị. Buffer lưu file là văn bản thuần. File vượt 1.048.576 đơn vị UTF-16 vẫn chỉnh sửa và thụt lề được với màu văn bản mặc định.

---

## 7. Acceptance Criteria
- [ ] Mở, sửa, lưu, reload, revert file trên cả SFTP, S3 và Local hoạt động chính xác.
- [ ] Find, Find Next/Previous, Replace, Replace All với Case Sensitive & Whole Word trả về kết quả đúng.
- [ ] Mở nhiều cửa sổ Editor cùng lúc hoạt động độc lập. Ngắt kết nối Browser không làm mất khả năng lưu hoặc tải lại của Editor.
- [ ] JSON, Bash, YAML và dotenv được tô màu khi mở và sau khi sửa. Màu không thay đổi nội dung, lựa chọn văn bản hoặc lịch sử Undo.
- [ ] Với dotenv, dấu `#` trong giá trị có dấu nháy được tô cùng màu với giá trị. Enter, Tab và Shift+Tab dùng hành vi mặc định của AppKit.
- [ ] Enter, Tab và Shift+Tab giữ đúng mức thụt lề và hoạt động với Undo.
- [ ] Số dòng cập nhật khi thêm hoặc xóa dòng, cuộn, hoặc tải lại file. Dòng trống cuối file có số dòng riêng và file rỗng bắt đầu từ dòng 1.

---

## 8. Known Gaps & Technical Debt

- [TD-009](../technical-debt.md#td-009) — Highlight theo snapshot.
- [TD-010](../technical-debt.md#td-010) — Bản vá SwiftPM của grammar YAML.
- [TD-011](../technical-debt.md#td-011) — Chỉ mục số dòng được tạo lại khi thay đổi văn bản.
