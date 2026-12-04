<div align="center">

# 🚀 Computer Configuration & Software Report Tool

> **Công cụ tự động thu thập cấu hình máy tính (Hardware, Software, WiFi, Location) và xuất báo cáo trực tiếp ra file HTML tại Desktop.**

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
- 🖥️ **Phần cứng:** Lấy thông tin CPU, RAM (tổng dung lượng và chi tiết từng khe), ổ cứng (phân vùng kèm thanh % dung lượng đã dùng), GPU, nhà sản xuất, số Serial và phiên bản BIOS[cite: 6].
- 🌐 **Mạng & WiFi:** Liệt kê các adapter mạng đang bật (IPv4, Gateway, MAC) cùng tên (SSID) và mật khẩu WiFi hiện tại[cite: 6].
- 📍 **Vị trí:** Thu thập tọa độ qua Windows Location Service hoặc IP Geolocation (kèm liên kết mở trực tiếp trên Google Maps)[cite: 6].
- 📦 **Phần mềm:** Quét toàn bộ danh sách ứng dụng đã cài đặt từ Registry (tên, phiên bản, nhà phát triển, ngày cài) kèm ô tìm kiếm lọc nhanh[cite: 6].
- 📄 **Xuất Báo Cáo HTML Nội Bộ:** Tạo file `ComputerReport_<TÊN-MÁY>_<THỜI-GIAN>.html` lưu trực tiếp trên **Desktop** (không gửi qua Telegram hay Gmail, không xuất file `.txt`)[cite: 6, 8].
- 🛡️ **Tự Động Hóa & Dọn Dẹp:** Tự động nâng quyền Administrator, kích hoạt dịch vụ Location nếu đang tắt, chạy ẩn và tự xóa `infor.bat` cùng `report.ps1` sau khi hoàn tất[cite: 7, 8].

---

## 📂 Cấu Trúc Thư Mục
Bạn cần đặt **2 file** sau vào cùng một thư mục trước khi chạy:
1. `infor.bat` — File khởi chạy chính: tự xin quyền Admin, bật dịch vụ vị trí, gọi `report.ps1` xuất báo cáo ra Desktop và tự xóa file nguồn sau khi chạy[cite: 7, 8].
2. `report.ps1` — Script PowerShell thu thập dữ liệu hệ thống và xuất file báo cáo `.html`[cite: 6, 8].

---

## ⚙️ Hướng Dẫn Cài Đặt & Sử Dụng

### Bước 1: Chuẩn bị thư mục
Giải nén và đặt cả **2 file** `infor.bat` và `report.ps1` nằm **cùng một thư mục**. Công cụ chạy trực tiếp trên máy và không cần cấu hình Bot Token hay Gmail.

### Bước 2: Khởi chạy công cụ
Nhấp đúp chuột vào file `infor.bat` ➔ Chọn **Yes** khi hộp thoại Windows UAC yêu cầu quyền Administrator[cite: 7, 8].

### Bước 3: Nhận và xem báo cáo
Chờ khoảng **5 – 15 giây** để hệ thống quét dữ liệu. Sau đó mở **Desktop** và mở file `ComputerReport_<TÊN-MÁY>_<THỜI-GIAN>.html` bằng trình duyệt web bất kỳ để xem toàn bộ báo cáo[cite: 6, 8].

---

## ⚠️ Lưu Ý Quan Trọng
- **Cơ chế tự động xóa:** Hai file `infor.bat` và `report.ps1` sẽ tự động xóa khỏi thư mục chạy sau khi hoàn tất (giữ nguyên file báo cáo `.html` trên Desktop)[cite: 7, 8]. Hãy lưu trữ bản gốc ở nơi khác (như USB) nếu cần dùng lại trên máy khác.
- **Cảnh báo Windows Defender:** Trình diệt virus có thể nhận diện nhầm (False Positive) do hành vi chạy lệnh PowerShell đọc thông tin hệ thống, lấy mật khẩu WiFi và tự xóa file. Vui lòng chọn **Allow on device** nếu bị chặn.
- **Quyền truy cập vị trí & WiFi:** Cần quyền Administrator để lấy mật khẩu WiFi đang kết nối và bật dịch vụ Location[cite: 7, 8]. Nếu máy không có GPS/WiFi, tọa độ sẽ fallback sang định vị theo IP khi có kết nối mạng[cite: 6, 8].

---

## ☕ Ủng Hộ Tác Giả (Donate)
Nếu bạn thấy công cụ này hữu ích và muốn mời tác giả một ly cà phê, bạn có thể ủng hộ qua các kênh dưới đây:

1. **Số tài khoản Donate (Ngân hàng):**  
   <br>
   <img width="220" alt="Mã QR Donate" src="https://github.com/user-attachments/assets/e185e4f4-5a3d-4cf1-aff7-491c049d78cc" />

2. **PayPal:** [paypal.me/DKhoa78](https://paypal.me/DKhoa78)

---

## 📬 Liên Hệ & Bản Quyền
👨‍💻 **Tác Giả:** Khoa Phan (DKhoa78)
- **Telegram:** [@DKhoa78](https://t.me/DKhoa78) (Hỗ trợ & Báo lỗi)
- **Email:** dkhoa3878@gmail.com
- **GitHub:** [@DKhoa25](https://github.com/DKhoa25)

### 📄 Bản Quyền (Copyright)
© 2026 Khoa Phan (DKhoa78). All rights reserved.

Dự án được phân phối dưới giấy phép **MIT License**. Xem chi tiết tại file `LICENSE`.
