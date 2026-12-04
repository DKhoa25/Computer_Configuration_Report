<div align="center">

# 🚀 Computer Configuration & Software Report Tool

> **Công cụ tự động thu thập cấu hình máy tính (Hardware, Software, WiFi, Location) và xuất ra file HTML, gửi trực tiếp qua Telegram & Gmail.**

[![Xem Hướng Dẫn Chi Tiết](https://img.shields.io/badge/📖_Xem_Hướng_Dẫn_Chi_Tiết_(HTML)-2563eb?style=for-the-badge&logo=github)](https://DKhoa25.github.io/Computer_Configuration_Report/)
[![Author](https://img.shields.io/badge/Author-Khoa%20Phan%20(DKhoa78)-blue?style=flat-square)](https://t.me/DKhoa78)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011-0078D6?style=flat-square&logo=windows)](https://microsoft.com)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](#)

</div>

---

## 📌 Liên Kết Nhanh
👉 **[BẤM VÀO ĐÂY ĐỂ XEM HƯỚNG DẪN SỬ DỤNG](https://DKhoa25.github.io/Computer_Configuration_Report/)**

---

## ✨ Tính Năng Nổi Bật
- 🖥️ **Phần cứng:** Lấy chi tiết CPU, RAM (từng khe), Ổ cứng, GPU.
- 🌐 **Mạng & WiFi:** Lấy IP, MAC, Gateway và **mật khẩu WiFi** hiện tại.
- 📍 **Vị trí:** Lấy tọa độ GPS (Windows Location) hoặc IP Geolocation.
- 📦 **Phần mềm:** Quét toàn bộ ứng dụng đã cài đặt (kèm tính năng tìm kiếm).
- 📨 **Gửi Báo Cáo:** Tự động gửi file `.html` qua Telegram và Gmail.
- 🛡️ **Bảo mật:** Tự động xin quyền Admin, chạy ẩn và **tự động xóa file** sau khi chạy xong.

---

## 📂 Cấu Trúc File
Bạn cần đặt **2 file** này vào cùng một thư mục:
1. `infor.bat` - File khởi chạy chính.
2. `report.ps1` - File xử lý dữ liệu và tạo HTML.

---

## ⚙️ Hướng Dẫn Cài Đặt Nhanh

### Bước 1: Cấu hình thông tin
Mở file `infor.bat` bằng Notepad, điền thông tin Token/Email của bạn vào phần đầu:
```bat
rem --- Telegram Bot ---
set "TG_BOT_TOKEN=your_bot_token_here"
set "TG_CHAT_ID=your_chat_id_here"

rem --- Gmail (Tùy chọn) ---
set "GMAIL_USER=your_email@gmail.com"
set "GMAIL_APP_PASSWORD=abcd efgh ijkl mnop"
set "MAIL_TO=your_email@gmail.com"

<div align="center">
### Bước 2: Chạy Tool

Nhấp đúp chuột vào infor.bat -> Chọn Yes khi Windows hỏi quyền Admin.
### Bước 3: Nhận Báo Cáo

Chờ 10-15 giây. Mở Telegram/Email để nhận file báo cáo .html.
⚠️ Lưu Ý Quan Trọng

    Tự động xóa: File infor.bat và report.ps1 sẽ tự xóa sau khi chạy xong để bảo mật. Nếu muốn chạy lại, bạn cần tải lại 2 file này.

    Windows Defender: Có thể cảnh báo nhầm (False Positive) do hành vi tự xóa và đọc thông tin hệ thống. Vui lòng chọn "Allow on device" nếu bị chặn.

    Vị trí: Để lấy được GPS, bạn cần bật Location trong Cài đặt Windows (Settings > Privacy & security > Location).

### ☕ Ủng Hộ Tác Giả (Donate)

Nếu bạn thấy công cụ này hữu ích và muốn mời tác giả một ly cà phê, bạn có thể ủng hộ qua các kênh sau:

https://img.shields.io/badge/MoMo-0933666682-a50064?style=for-the-badge&logo=momo&logoColor=white
https://img.shields.io/badge/Techcombank-0933666682-0066cc?style=for-the-badge&logo=bank&logoColor=white
https://img.shields.io/badge/PayPal-Donate-blue?style=for-the-badge&logo=paypal&logoColor=white

(Bạn có thể quét mã QR Momo/Ngân hàng trong phần Wiki hoặc Releases của dự án).
### 📬 Liên Hệ & Bản Quyền

### 👨‍💻 Tác Giả: Khoa Phan (DKhoa78)

    Telegram: @DKhoa78 (Hỗ trợ & Báo lỗi)

    Email: dkhoa3878@gmail.com

    GitHub: @DKhoa25

### 📄 Bản Quyền (Copyright):
© 2026 Khoa Phan (DKhoa78). All rights reserved.
Dự án được phân phối dưới giấy phép MIT License. Xem file LICENSE để biết thêm chi tiết.
Chờ 10-15 giây. Mở Telegram/Email để nhận file báo cáo .html.</div>
