# Phát hành LimitApp

1. **Đăng ký** [Apple Developer Program](https://developer.apple.com/programs/enroll/) (99 USD mỗi năm).
2. **Chọn bundle ID** của riêng bạn, đặt `BASE_BUNDLE_ID` và `DEVELOPMENT_TEAM` trong `project.yml`, chạy
   `xcodegen generate`. Không đổi được bundle ID sau khi phát hành.
3. **Xin quyền** [Family Controls (Distribution)](https://developer.apple.com/contact/request/family-controls-distribution)
   cho app, `.monitor`, `.shield` và `.shieldaction`. Nội dung đơn có trong [app-store.md](app-store.md).
   Nên xin sớm vì Apple duyệt thủ công. Trong lúc chờ vẫn chạy được trên iPhone của bạn.
4. **Thử trên iPhone thật** theo danh sách trong README. Không phát hành khi chưa thử xong phần khóa đúng giờ.
5. **Gộp vào `main`** để đường dẫn chính sách quyền riêng tư hoạt động.
6. **Tạo app** trên [App Store Connect](https://appstoreconnect.apple.com), điền nội dung từ `app-store.md`.
7. **Tải lên**: trong Xcode chọn Any iOS Device > Product > Archive > Distribute App.
   Mỗi lần tải lên phải tăng `CURRENT_PROJECT_VERSION`.
8. **TestFlight** cho vài người dùng thử thật, sửa lỗi, rồi gửi duyệt.
