# LimitApp

App iPhone để cho người khác mượn máy: chỉ dùng được các app bạn chọn, trong thời gian bạn đặt.
Hết giờ, mọi app khóa được sẽ bị khóa cho tới khi chủ máy xác nhận bằng Face ID hoặc mật mã.

## Tính năng

- **Kịch bản**: lưu sẵn "ai mượn, dùng app gì, bao lâu", bắt đầu bằng một chạm. Có sẵn "Gọi nhờ".
- **Cho thêm giờ**: chủ máy xác thực rồi thêm 5, 15 hoặc 30 phút, kể cả khi đã hết giờ.
- **Xin thêm giờ**: người mượn bấm trên màn hình chặn, chủ máy nhận thông báo.
- **Đếm ngược** trên màn hình khóa và Dynamic Island.
- **Phím tắt / Siri / Nút tác vụ** cho từng kịch bản.
- **Bảo vệ thêm**: chặn mua hàng trong app, lọc web người lớn.
- **Lịch sử** 100 lần cho mượn gần nhất, chỉ lưu trên máy.

## Chạy app

Cần Mac có Xcode, iPhone thật chạy iOS 17 trở lên và tài khoản Apple Developer trả phí
(Family Controls không dùng được với tài khoản miễn phí).

1. `brew install xcodegen`
2. Trong `project.yml`, đổi `BASE_BUNDLE_ID` và `DEVELOPMENT_TEAM` thành của bạn.
3. `xcodegen generate && open LimitApp.xcodeproj`
4. Chọn iPhone của bạn rồi Run.

Tài khoản miễn phí ("Personal Team") sẽ báo lỗi không hỗ trợ Family Controls.

Các bước phát hành nằm trong [docs/phat-hanh.md](docs/phat-hanh.md).
Để đưa lên TestFlight hoặc App Store, phải xin Apple cấp quyền **Family Controls (Distribution)**
cho 4 bundle ID: app, `.monitor`, `.shield` và `.shieldaction`.

## Giới hạn của iOS

- App không biết app nào đang mở, nên bạn phải chọn trước app được phép.
- App không tắt màn hình hay khóa máy được. "Khóa" ở đây là phủ màn hình chặn lên các app.
- Điện thoại và Cài đặt không khóa được. Các app trong **Thời gian sử dụng > Luôn được phép**
  (như Tin nhắn) chỉ bị khóa sau khi bạn bỏ chúng khỏi danh sách đó.
- Muốn giữ cứng trên một app, dùng thêm **Truy cập được hướng dẫn** (Guided Access) của iOS.

## Bản thử miễn phí

Tài khoản Apple miễn phí không dùng được Family Controls, nhưng cài được bản thử lên iPhone để xem cách app hoạt động:
kịch bản, đếm ngược, Face ID, cho thêm giờ, lịch sử. **Bản này không khóa app nào.**

1. `brew install xcodegen && xcodegen generate --spec project-free.yml && open LimitAppFree.xcodeproj`
2. Trong Signing & Capabilities, chọn Team "Personal Team" cho **cả hai** target `LimitAppFree` và `LimitAppFreeWidget`.
3. Chọn iPhone rồi Run. Nếu iPhone báo chưa tin cậy: Cài đặt > Cài đặt chung > VPN & Quản lý thiết bị > Tin cậy.

App hết hạn sau 7 ngày, bấm Run lại để dùng tiếp.

## Ngôn ngữ

App có tiếng Việt và tiếng Anh, theo ngôn ngữ của iPhone. Ngôn ngữ khác sẽ hiện tiếng Anh.
Chuỗi gốc trong code là tiếng Việt, bản dịch nằm trong `Shared/Localization` và `App/Localization`.
Sau khi thêm hoặc sửa chuỗi, chạy `python3 scripts/check_strings.py` để tìm chỗ thiếu bản dịch.

## Bảo mật

App không kết nối mạng, không có tài khoản hay SDK bên ngoài. Dữ liệu chỉ nằm trong App Group trên máy.

Đã chặn: người mượn tự gia hạn hoặc kết thúc, xóa app, chỉnh giờ, đổi mật mã, đổi tài khoản Apple,
đổi SIM, cài app mới, dùng Siri đọc dữ liệu, dùng Siri trên máy đang khóa để kích hoạt phiên.

**Rủi ro còn lại:** Cài đặt không khóa được, nên người mượn có thể vào đó tắt quyền Thời gian sử dụng
của LimitApp. iOS không cho app ngăn việc này. LimitApp cảnh báo khi được mở lại và ghi vào lịch sử.
Với người không tin tưởng, hãy dùng Truy cập được hướng dẫn.

## Cấu trúc

- `App/`: giao diện, xác thực chủ máy, phím tắt "Cho mượn máy".
- `MonitorExtension/`: hệ thống gọi khi hết giờ, kể cả khi app đã tắt.
- `ShieldExtension/`: màn hình hiện trên app bị khóa.
- `ShieldActionExtension/`: nút "Xin thêm giờ".
- `WidgetExtension/`: đếm ngược (Live Activity).
- `Shared/`: logic phiên cho mượn.

Lịch của iOS tối thiểu 15 phút; phiên ngắn hơn dùng `warningTime`, xem `Shared/LendTiming.swift`.

## Cần thử trên máy thật

- Phiên 5 phút và phiên 30 phút, tắt hẳn LimitApp: app được phép bị khóa đúng giờ.
- Phiên qua nửa đêm, và phiên có khởi động lại máy.
- Trong phiên: không xóa được LimitApp, và LimitApp vẫn mở được để kết thúc.
- Khi hết giờ: chạy lại phím tắt không gia hạn được.
- Cho thêm giờ khi đang chạy và khi đã hết giờ; lịch cũ không được khóa sớm phiên mới.
- "Xin thêm giờ" có gửi thông báo; đếm ngược hiện cả khi bắt đầu bằng phím tắt.
- Trong phiên, vào Cài đặt tắt quyền của LimitApp: iOS có hỏi Face ID không, và LimitApp có cảnh báo không.
- Trong phiên, không đổi được mật mã, tài khoản Apple, SIM; Siri không trả lời. Kết thúc thì trở lại bình thường.
- App đa nhiệm và thông báo có lộ nội dung của app bị khóa không.
- Chặn mua hàng và lọc web có hiệu lực.

Xem giao diện với dữ liệu mẫu trên simulator (bản Debug): đặt biến môi trường `LIMITAPP_DEMO`
thành `home`, `start`, `edit`, `active`, `expired`, `owner`, `history`, `tampered`, `help` hoặc `permission`.
