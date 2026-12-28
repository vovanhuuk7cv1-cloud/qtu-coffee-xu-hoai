# QTU Coffee xứ Hoài

Ứng dụng Flutter đặt đồ uống tại quầy. Khi chưa cấu hình Firebase, ứng dụng chạy bằng dữ liệu thử nghiệm, không cần mạng. Cách nối Firebase nằm trong `FIREBASE.md`.

## Chạy ứng dụng

```
cd C:\projects\qtu_coffee
flutter pub get
flutter run -d chrome
```

Kiểm tra mã: `flutter analyze` và `flutter test`.

## Cấu trúc lib/

| Thư mục | Vai trò |
|---|---|
| `core/` | Dùng chung: đường dẫn (`router`), màu sắc (`theme`), định dạng và kiểm tra dữ liệu nhập (`utils`) |
| `data/models/` | Các lớp dữ liệu: `DoUong`, `GioHang`, `DonHang` |
| `data/services/` | Lưu trên máy, phiên đăng nhập (thử nghiệm và Firebase), thông báo, quầy giả lập |
| `data/repositories/` | Đọc, ghi thực đơn và đơn hàng, mỗi loại có bản giả lập và bản Firestore |
| `dich_vu.dart` | Nơi duy nhất chọn giữa bản thử nghiệm và Firebase |
| `ui/` | Màn hình và Provider, chia theo tính năng |

Luồng xử lý: màn hình → ViewModel/Provider → Repository/Service → nguồn dữ liệu.

## Khi bạn muốn sửa

| Muốn sửa | Mở tệp |
|---|---|
| Món, giá, mô tả | `lib/data/services/quay_gia_lap.dart` |
| Màu sắc | `lib/core/theme/app_theme.dart` |
| Phụ thu cỡ M, L | `lib/data/models/gio_hang.dart` |
| Ảnh món, logo, mã QR thanh toán | thay tệp trong `assets/images/` (giữ nguyên tên) |
| Lời chào và ngày lễ | `lib/ui/thuc_don/loi_chao.dart` |
| Mức giảm giá sinh nhật | `lib/core/utils/sinh_nhat.dart` |
| Thời gian đơn tự chuyển trạng thái (bản thử nghiệm) | `lib/data/repositories/don_hang_gia_lap.dart` (biến `buoc`) |
| Quyền đọc, ghi dữ liệu | `firestore.rules`, rồi Publish lại trong Console |

## Khác với giáo trình

- Flutter 3.50 tách Material thành gói riêng, nên mã dùng `package:material_ui/material_ui.dart` thay cho `package:flutter/material.dart`.
- Danh mục là Cà phê, Trà, Trà sữa, Đá xay. Giỏ hàng nằm trong mục Đặt đơn. Bấm dấu cộng sẽ thêm cỡ S.
- Mã đơn tạm sinh theo thời gian.

## Ký APK bản nộp

Nhóm tự tạo khóa ký và giữ mật khẩu, không đưa hai tệp này lên GitHub:

```
keytool -genkey -v -keystore android/qtu.jks -keyalg RSA -keysize 2048 -validity 10000 -alias qtu
```

Tạo tệp `android/key.properties`:

```
storeFile=qtu.jks
storePassword=<mật khẩu>
keyAlias=qtu
keyPassword=<mật khẩu>
```

Chưa có tệp này thì APK được ký bằng khóa thử nghiệm.

## Mã QR trên bàn

Mỗi mã chứa chuỗi `QTU-BAN-01`, `QTU-BAN-02`... Tệp in sẵn gửi kèm bên ngoài (MaQR_Ban_01-10.pdf).

## Giới hạn hiện tại

- Quyền thông báo chỉ được hỏi khi khách bấm "Báo cho tôi khi món xong" ở chi tiết đơn.
- Thông báo đơn sẵn sàng là thông báo cục bộ, chỉ hiện khi ứng dụng còn chạy (kể cả chạy nền).
- Tổng tiền và giảm giá sinh nhật do ứng dụng tính; Security Rules chưa đối chiếu với giá trong thực đơn.
- Đơn giao và đơn tại bàn chưa kiểm tra khoảng cách hay bàn còn trống.
- Khách tự bấm Đã thanh toán xong, ứng dụng chưa đối soát với ngân hàng.
- Quên mật khẩu thì chưa tự lấy lại được vì tài khoản không có email.
- Ngày Tết và Trung thu có sẵn từ 2027 đến 2031.
- Món yêu thích và giỏ hàng lưu trên từng máy.
