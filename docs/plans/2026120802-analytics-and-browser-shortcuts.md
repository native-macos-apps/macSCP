# Thống kê cục bộ và phím tắt trình duyệt

Tham chiếu [SPEC-00](../specs/00-architecture.md), [SPEC-01](../specs/01-commander-workspace.md), [SPEC-05](../specs/05-file-browser.md), [TD-006](../technical-debt.md#td-006) và [TD-042](../technical-debt.md#td-042).

1. Gom thống kê thành một bản ghi UserDefaults, đọc các giá trị cũ khi chưa có bản ghi và giữ cập nhật đồng bộ cho luồng truyền tệp.
2. Nối menu với cửa sổ đang hoạt động. New Folder mở hộp thoại của Commander. Refresh tải lại pane của Commander hoặc cửa sổ Browser.
3. Kiểm thử dữ liệu cũ, cập nhật đồng thời, hộp thoại New Folder và danh sách tệp sau Refresh.
