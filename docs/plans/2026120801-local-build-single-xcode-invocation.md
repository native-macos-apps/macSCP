# Một lượt gọi Xcode cho build local

Tham chiếu [SPEC-00](../specs/00-architecture.md) và [TD-003](../technical-debt.md#td-003).

1. Đo riêng thời gian `xcodebuild -showBuildSettings` với scheme Local.
2. Đặt thư mục gốc của sản phẩm qua `SYMROOT` trong lệnh build để SwiftTerm tìm được công cụ sinh mã. Giữ DerivedData hiện tại cho dữ liệu trung gian và SwiftPM, rồi chép `macSCP.app` từ thư mục sản phẩm sang `build/macSCP.app`.
3. Chạy script hai lần liên tiếp. Kiểm tra số lượt gọi Xcode, số tác vụ biên dịch ở lượt sau, metadata phiên bản và chữ ký của app đầu ra.
