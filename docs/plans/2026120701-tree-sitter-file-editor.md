# Tô màu cú pháp và thụt lề trong file editor

Đặc tả [SPEC-07](../specs/07-file-editor.md).

1. Thay lớp nhập liệu bằng `NSTextView` trong `EditorContentView`, đồng bộ với buffer hiện tại để Save, Reload, Revert và Find & Replace tiếp tục dùng chung nội dung.
2. Thêm SwiftTreeSitter và ba grammar JSON, Bash, YAML. Chọn grammar theo tên file, phân tích snapshot ở nền và dùng thuộc tính hiển thị tạm thời để áp màu.
3. Xử lý Enter, Tab và Shift+Tab cho ba chế độ cú pháp qua cơ chế chỉnh sửa của AppKit để hỗ trợ Undo.
4. Kiểm thử grammar, vị trí UTF-16, thụt lề và các hành vi chỉnh sửa hiện có.

Grammar YAML dùng commit của [PR #46](https://github.com/tree-sitter-grammars/tree-sitter-yaml/pull/46) để SwiftPM biên dịch scanner.
