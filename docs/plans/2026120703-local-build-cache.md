# Ổn định cache build local

Tham chiếu [SPEC-00](../specs/00-architecture.md).

1. Chuẩn hóa môi trường của `xcodebuild` để các phiên terminal dùng chung kết quả incremental build trong DerivedData hiện tại.
2. Dùng cùng tùy chọn SwiftPM cho build và truy vấn vị trí app. Tận dụng cache package và bỏ lượt kiểm tra cập nhật từ xa trong luồng build local.
3. Đo hai lần chạy liên tiếp với `PATH` và cách nối terminal khác nhau. Kiểm tra thời gian, số tác vụ biên dịch và app bundle đầu ra.

## Kết quả

Trên Xcode 27.2, lượt đầu sau khi đổi môi trường build mất 116,71 giây. Hai lượt kế tiếp mất 55,76 và 44,78 giây, mỗi lượt có 0 tác vụ `SwiftCompile` và `CompileC`. Các lượt chạy dùng `PATH` khác nhau và lượt thứ hai có pseudo-terminal. App bundle đầu ra vượt qua `codesign --verify --deep --strict`.
