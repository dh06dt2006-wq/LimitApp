# Nội dung trang App Store

| Mục | Nội dung |
|---|---|
| Tên (tối đa 30 ký tự) | LimitApp: Cho mượn máy |
| Phụ đề (tối đa 30 ký tự) | Khóa app khi đưa máy |
| Danh mục | Tiện ích |
| Từ khóa (tối đa 100 ký tự) | cho mượn,khóa app,giới hạn,thời gian,trẻ em,riêng tư,hẹn giờ,màn hình |
| URL quyền riêng tư | https://github.com/dh06dt2006-wq/LimitApp/blob/main/docs/privacy.md |
| URL hỗ trợ | https://github.com/dh06dt2006-wq/LimitApp/issues |
| Quyền riêng tư của app | Không thu thập dữ liệu |

URL quyền riêng tư chỉ mở được sau khi code được gộp vào nhánh `main`.

## Mô tả

Có người mượn điện thoại? Chọn app họ được dùng, đặt thời gian, rồi đưa máy.

- Kịch bản sẵn cho từng người: gọi nhờ, cho con xem, bạn mượn, chơi game.
- Cho phép một hoặc nhiều app, các app khác bị khóa.
- Hết giờ, app được phép cũng khóa. Mở lại bằng Face ID hoặc mật mã của bạn.
- Cho thêm 5, 15 hoặc 30 phút khi cần. Người mượn có thể xin thêm giờ.
- Đếm ngược trên màn hình khóa và Dynamic Island.
- Bắt đầu nhanh bằng Phím tắt, Siri hoặc Nút tác vụ.
- Không tài khoản, không quảng cáo, không thu thập dữ liệu.

Lưu ý: iOS không cho phép khóa Điện thoại và Cài đặt. Một số app hệ thống chỉ khóa được sau khi bạn bỏ chúng khỏi
danh sách "Luôn được phép" trong Thời gian sử dụng.

## Bản tiếng Anh (English)

| Mục | Nội dung |
|---|---|
| Name | LimitApp: Lend Your Phone |
| Subtitle | Lock apps before you share |
| Keywords | lend,lock apps,guest mode,time limit,kids,privacy,timer,screen time,share phone |

Someone wants to borrow your iPhone? Choose the apps they can use, set a time, and hand it over.

- Ready-made profiles: a quick call, your child, a friend, playing games.
- Allow one app or several. All other apps are locked.
- When time is up, the allowed apps lock too. Unlock with your Face ID or passcode.
- Add 5, 15 or 30 minutes when needed. The borrower can ask for more time.
- Countdown on the Lock Screen and in the Dynamic Island.
- Start quickly with Shortcuts, Siri or the Action button.
- No account, no ads, no data collection.

Note: iOS does not allow locking Phone and Settings. Some system apps can be locked only after you remove them from
Always Allowed in Screen Time.

## Ghi chú cho người duyệt (App Review)

> LimitApp helps an iPhone owner lend their phone. It uses Family Controls with individual authorization on the
> owner's own device. No account is needed. The app UI is in English and Vietnamese.
>
> To test (the device must have a passcode):
> 1. Tap "Allow access to start" and allow Screen Time access and notifications.
> 2. Swipe left on "Quick call", tap "Edit", tap "Choose allowed apps", pick one app, then tap "Save".
> 3. Tap the play button. Every other app is now shielded.
> 4. After 5 minutes the allowed app is shielded too. Tap "Ask for more time" on the shield to request more time.
> 5. In LimitApp, tap "I’m the owner", authenticate, then add time or tap "End and unlock" to remove all limits.
>
> The app makes no network connections and collects no data.

## Đơn xin quyền Family Controls (Distribution)

> LimitApp lets an iPhone owner temporarily lend their own device to another person, such as a child or a friend.
> The owner picks allowed apps with FamilyActivityPicker and sets a time limit. We use individual authorization,
> ManagedSettings to shield other apps, DeviceActivity to end the session on time, and shield extensions to explain the
> lock and request more time. Only the owner can extend or end a session, using Face ID or the device passcode.
> All data stays on the device. The app has no network access, ads or analytics.
