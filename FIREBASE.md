# Nối ứng dụng với Firebase

`lib/core/cau_hinh_firebase.dart` đã điền sẵn dự án `qtu-coffee`, nên ứng dụng dùng Firebase. Xóa trống App ID của nền tảng nào thì nền tảng đó chạy bằng dữ liệu thử nghiệm. Phần dưới dùng khi cần tạo dự án khác.

## Tạo dự án (làm một lần)

1. Vào https://console.firebase.google.com, tạo dự án tên `qtu-coffee`. Phần Google Analytics có thể tắt.
2. **Authentication → Get started → Sign-in method → Email/Password**: bật dòng đầu tiên rồi lưu.
3. **Firestore Database → Create database**: chọn vị trí `asia-southeast1 (Singapore)`, chọn **Production mode**.
4. **Firestore Database → Rules**: xóa nội dung cũ, dán toàn bộ tệp `firestore.rules`, bấm **Publish**.
5. **Project settings → Your apps → Android**: nhập tên gói `vn.edu.qtu.qtu_coffee`, bấm Register, tải `google-services.json`.
6. Cũng ở **Your apps**, thêm ứng dụng **Web** (biểu tượng `</>`) để chạy trên Chrome, rồi chép đoạn `firebaseConfig`.

Khách đăng nhập bằng tên đăng nhập. Ứng dụng tự ghép thành email nội bộ `<tên đăng nhập>@khach.example.com`, nên trong Authentication bạn sẽ thấy email dạng này.

## Điền cấu hình

| Biến trong `cau_hinh_firebase.dart` | Lấy ở đâu |
|---|---|
| `_projectId` | `project_id` trong google-services.json |
| `_soDuAn` | `project_number` |
| `_androidAppId` | `mobilesdk_app_id` |
| `_androidApiKey` | `current_key` |
| `_webAppId`, `_webApiKey` | `appId`, `apiKey` trong `firebaseConfig` của ứng dụng Web |

## Tạo tài khoản nhân viên quầy

1. Đăng ký một tài khoản trong ứng dụng.
2. Vào **Authentication → Users**, chép cột **User UID** của tài khoản đó.
3. Vào **Firestore Database → Data → Start collection**, đặt tên `nhanVien`. Ở ô Document ID dán UID vừa chép, thêm một trường bất kỳ, ví dụ `ten` = `Quầy`.
4. Đăng xuất rồi đăng nhập lại. Trong thẻ Tài khoản có thêm mục **Quầy pha chế**.
5. Mở mục đó, sang thẻ **Thực đơn**, bấm **Nạp thực đơn mẫu**.

## Dữ liệu

- `doUong/{id}`: ten, gia, danhMuc, moTa, hinhAnh, conHang
- `donHang/{ma}`: uid, loai, thanhToan, cacMuc (có ghiChu từng món), giamGia, tongTien, thoiGianDat, nguoiNhan, soDienThoai, diaChi, soBan, trangThai
- `nguoiDung/{uid}`: hoTen, ngaySinh
- `nhanVien/{uid}`: có tài liệu nghĩa là nhân viên
