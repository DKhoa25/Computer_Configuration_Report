<div align="center">

# 🚀 Computer Configuration & Software Report Tool

> **Công cụ tự động thu thập cấu hình máy tính (Hardware, Software, WiFi, Location), xuất ra file HTML và gửi trực tiếp qua Telegram & Gmail.**

[![Xem Hướng Dẫn Chi Tiết](https://img.shields.io/badge/📖_Xem_Hướng_Dẫn_Chi_Tiết_(HTML)-2563eb?style=for-the-badge&logo=github)](https://DKhoa25.github.io/Computer_Configuration_Report/)

[![Author](https://img.shields.io/badge/Author-Khoa%20Phan%20(DKhoa78)-blue?style=flat-square)](https://t.me/DKhoa78)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011-0078D6?style=flat-square&logo=windows)](https://microsoft.com)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](#)

</div>

---

## 📌 Liên Kết Nhanh
👉 **[BẤM VÀO ĐÂY ĐỂ XEM HƯỚNG DẪN SỬ DỤNG CHI TIẾT](https://DKhoa25.github.io/Computer_Configuration_Report/)**

---

## ✨ Tính Năng Nổi Bật
- 🖥️ **Phần cứng:** Lấy chi tiết thông số CPU, RAM (từng khe cắm), Ổ cứng, GPU.
- 🌐 **Mạng & WiFi:** Thu thập địa chỉ IP, MAC, Gateway và **mật khẩu WiFi** hiện tại.
- 📍 **Vị trí:** Xác định tọa độ GPS (Windows Location) hoặc IP Geolocation.
- 📦 **Phần mềm:** Quét toàn bộ danh sách ứng dụng đã cài đặt (tích hợp thanh tìm kiếm nhanh).
- 📨 **Gửi Báo Cáo:** Tự động xuất và gửi file báo cáo `.html` trực tiếp qua Telegram và Gmail.
- 🛡️ **Bảo mật:** Tự động yêu cầu quyền Admin, chạy ngầm và **tự động xóa file** sau khi hoàn tất.

---

## 📂 Cấu Trúc Thư Mục
Bạn cần đặt **2 file** sau vào cùng một thư mục trước khi chạy:
1. `infor.bat` — File khởi chạy chính và chứa biến cấu hình.
2. `report.ps1` — Script PowerShell xử lý dữ liệu hệ thống và tạo giao diện HTML.

---

## ⚙️ Hướng Dẫn Cài Đặt Nhanh

### Bước 1: Cấu hình thông tin
Mở file `infor.bat` bằng Notepad (hoặc trình soạn thảo bất kỳ), điền thông tin Bot Token / Email của bạn vào phần đầu file:

```bat
rem --- Telegram Bot ---
set "TG_BOT_TOKEN=your_bot_token_here"
set "TG_CHAT_ID=your_chat_id_here"

rem --- Gmail (Tùy chọn) ---
set "GMAIL_USER=your_email@gmail.com"
set "GMAIL_APP_PASSWORD=abcd efgh ijkl mnop"
set "MAIL_TO=your_email@gmail.com"
### Bước 2: Khởi chạy công cụ
Nhấp đúp chuột vào file `infor.bat` ➔ Chọn **Yes** khi hộp thoại Windows UAC yêu cầu quyền **Administrator**.

### Bước 3: Nhận báo cáo
Chờ khoảng **10 – 15 giây** để hệ thống quét dữ liệu. Mở **Telegram** hoặc **Gmail** để tải và xem file báo cáo `.html`.

---

## ⚠️ Lưu Ý Quan Trọng
- **Cơ chế tự động xóa:** Hai file `infor.bat` và `report.ps1` sẽ tự động xóa khỏi máy sau khi gửi báo cáo thành công để đảm bảo bảo mật thông tin cấu hình. Nếu muốn sử dụng lại, bạn cần tải lại bộ file này.
- **Cảnh báo Windows Defender:** Trình diệt virus có thể nhận diện nhầm (*False Positive*) do hành vi đọc thông tin hệ thống và tự xóa file. Vui lòng chọn **Allow on device** nếu bị chặn.
- **Quyền truy cập vị trí:** Để lấy được tọa độ GPS chính xác, hãy đảm bảo bạn đã bật tính năng định vị tại: `Settings > Privacy & security > Location`.

---

## ☕ Ủng Hộ Tác Giả (Donate)
Nếu bạn thấy công cụ này hữu ích và muốn mời tác giả một ly cà phê, bạn có thể ủng hộ qua các kênh dưới đây:

<div align="left">

![MoMo](https://img.shields.io/badge/MoMo-0933666682-a50064?style=for-the-badge&logo=momo&logoColor=white)
![Techcombank](https://img.shields.io/badge/Techcombank-0933666682-0066cc?style=for-the-badge&logo=bank&logoColor=white)
[![PayPal](https://img.shields.io/badge/PayPal-Donate-blue?style=for-the-badge&logo=paypal&logoColor=white)](#)

</div>

> *(Bạn có thể quét trực tiếp mã QR MoMo / Ngân hàng trong mục **Wiki** hoặc **Releases** của dự án).*

---

## 📬 Liên Hệ & Bản Quyền

### 👨‍💻 Tác Giả: Khoa Phan (DKhoa78)
- **Telegram:** [@DKhoa78](https://t.me/DKhoa78) *(Hỗ trợ & Báo lỗi)*
- **Email:** `dkhoa3878@gmail.com`
- **GitHub:** [@DKhoa25](https://github.com/DKhoa25)

### 📄 Bản Quyền (Copyright)
© 2026 **Khoa Phan (DKhoa78)**. All rights reserved.  
Dự án được phân phối dưới giấy phép **MIT License**. Xem chi tiết tại file `LICENSE`.
