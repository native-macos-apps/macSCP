# Tô màu cú pháp dotenv

- Cập nhật [SPEC-07](../specs/07-file-editor.md) và [SPEC-05](../specs/05-file-browser.md) để trình duyệt và editor nhận diện cùng một nhóm tên file dotenv.
- Tô màu tên biến, giá trị, chú thích và từ khóa `export` bằng bảng màu hiện có. Giữ hành vi Enter, Tab và Shift+Tab mặc định của AppKit cho dotenv.
- Kiểm thử đường mở file qua trình duyệt và vùng tô màu UTF-16 với chuỗi có dấu `#`, emoji và xuống dòng CRLF.
