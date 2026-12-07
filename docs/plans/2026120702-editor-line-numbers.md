# Số dòng cho file editor

Đặc tả [SPEC-07](../specs/07-file-editor.md).

1. Gắn thước dọc AppKit vào scroll view hiện có. Dùng vị trí dòng của TextKit để vẽ số dòng trong vùng đang hiển thị.
2. Cập nhật danh mục dòng khi text thay đổi. Kiểm tra dòng trống, CRLF, cuộn và dòng dài tự ngắt.
