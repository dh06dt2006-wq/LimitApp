# LimitApp

App iPhone để cho người khác mượn máy: chỉ dùng được các app bạn chọn, trong thời gian bạn đặt.
Hết giờ, mọi app khóa được sẽ bị khóa cho tới khi chủ máy xác nhận bằng Face ID hoặc mật mã.

## Chạy app

Cần Mac có Xcode, iPhone thật chạy iOS 17 trở lên và tài khoản Apple Developer trả phí
(Family Controls không dùng được với tài khoản miễn phí).

1. `brew install xcodegen`
2. Trong `project.yml`, đổi `BASE_BUNDLE_ID` và `DEVELOPMENT_TEAM` thành của bạn.
3. `xcodegen generate && open LimitApp.xcodeproj`
4. Chọn iPhone của bạn rồi Run.

Để đưa lên TestFlight hoặc App Store, phải xin Apple cấp quyền **Family Controls (Distribution)**
cho cả 3 bundle ID (app, `.monitor`, `.shield`).

## Giới hạn của iOS

- App không biết app nào đang mở, nên bạn phải chọn trước app được phép.
- App không tắt màn hình hay khóa máy được. "Khóa" ở đây là phủ màn hình chặn lên các app.
- Điện thoại và Cài đặt không khóa được. Các app trong **Thời gian sử dụng > Luôn được phép**
  (như Tin nhắn) chỉ bị khóa sau khi bạn bỏ chúng khỏi danh sách đó.
- Muốn giữ cứng trên một app, dùng thêm **Truy cập được hướng dẫn** (Guided Access) của iOS.

## Cấu trúc

- `App/`: giao diện, xác thực chủ máy, phím tắt "Cho mượn máy".
- `MonitorExtension/`: hệ thống gọi khi hết giờ, kể cả khi app đã tắt.
- `ShieldExtension/`: màn hình hiện trên app bị khóa.
- `Shared/`: logic phiên cho mượn.

Lịch của iOS tối thiểu 15 phút; phiên ngắn hơn dùng `warningTime`, xem `Shared/LendTiming.swift`.

## Cần thử trên máy thật

- Phiên 5 phút và phiên 30 phút, tắt hẳn LimitApp: app được phép bị khóa đúng giờ.
- Phiên qua nửa đêm, và phiên có khởi động lại máy.
- Trong phiên: không xóa được LimitApp, và LimitApp vẫn mở được để kết thúc.
- Khi hết giờ: chạy lại phím tắt không gia hạn được.
