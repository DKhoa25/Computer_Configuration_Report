# 🚀 Computer Configuration & Software Report Tool

> **Công cụ tự động thu thập cấu hình máy tính (Hardware, Software, WiFi, Location) và xuất ra file HTML, gửi trực tiếp qua Telegram & Gmail.**

[![Xem Hướng Dẫn Chi Tiết](https://img.shields.io/badge/📖_Xem_Hướng_Dẫn_Chi_Tiết_(HTML)-2563eb?style=for-the-badge&logo=github)](https://DKhoa25.github.io/Tên-Repo-Của-Bạn/)
[![Author](https://img.shields.io/badge/Author-Khoa%20Phan%20(DKhoa78)-blue?style=flat-square)](https://t.me/DKhoa78)
[![Telegram](https://img.shields.io/badge/Telegram-@DKhoa78-2CA5E0?style=flat-square&logo=telegram)](https://t.me/DKhoa78)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011-0078D6?style=flat-square&logo=windows)](https://microsoft.com)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](#)

---

## 📌 Liên Kết Nhanh
👉 **[BẤM VÀO ĐÂY ĐỂ XEM HƯỚNG DẪN SỬ DỤNG (CÓ HÌNH ẢNH & MÀU SẮC)](https://DKhoa25.github.io/Computer_Configuration_Report/)**

---

## ✨ Tính Năng Nổi Bật
- 🖥️ **Phần cứng:** Lấy chi tiết CPU, RAM (từng khe), Ổ cứng, GPU.
- 🌐 **Mạng & WiFi:** Lấy IP, MAC, Gateway và **mật khẩu WiFi** hiện tại.
- 📍 **Vị trí:** Lấy tọa độ GPS (Windows Location) hoặc IP Geolocation.
- 📦 **Phần mềm:** Quét toàn bộ ứng dụng đã cài đặt (kèm tính năng tìm kiếm).
- 📨 **Gửi Báo Cáo:** Tự động gửi file `.html` qua Telegram và Gmail.
- 🛡️ **Bảo mật:** Tự động xin quyền Admin, chạy ẩn và **tự động xóa file** sau khi chạy xong.

---

## 📂 Cấu trúc File
Bạn cần đặt **2 file** này vào cùng một thư mục:
1. `infor.bat` - File khởi chạy chính.
2. `report.ps1` - File xử lý dữ liệu và tạo HTML.

---

## ⚙️ Hướng Dẫn Cài Đặt Nhanh

**Bước 1:** Mở file `infor.bat` bằng Notepad, điền thông tin Token/Email của bạn vào phần đầu:
```bat
rem --- Telegram Bot ---
set "TG_BOT_TOKEN=your_bot_token_here"
set "TG_CHAT_ID=your_chat_id_here"

rem --- Gmail (Tùy chọn) ---
set "GMAIL_USER=your_email@gmail.com"
set "GMAIL_APP_PASSWORD=abcd efgh ijkl mnop"
set "MAIL_TO=your_email@gmail.com"
