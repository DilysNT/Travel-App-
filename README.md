# 🌟 Travel Tour Backend API

Backend cho ứng dụng đặt tour du lịch được xây dựng với Node.js, Express và MySQL.

## ⚡ Quick Start

```bash
# 1. Cài đặt dependencies
npm install

# 2. Cấu hình database trong .env
DB_NAME=tour
DB_USER=root
DB_PASSWORD=""
DB_HOST=localhost

# 3. Chạy migration
node scripts/run-migration.js

# 4. Khởi động server
node server.js
```

Server chạy tại: **http://localhost:5000**

## 🔑 Test API

### Đăng nhập
```bash
POST /api/auth/login
{
    "ten_dang_nhap": "admin",
    "mat_khau": "admin123"
}
```

### Xem danh sách tour
```bash
GET /api/tours
```

### Đặt tour
```bash
POST /api/booking
Authorization: Bearer {token}
{
    "nguoi_dung_id": 1,
    "tour_id": 1,
    "ngay_khoi_hanh": "2024-12-01",
    "so_luong_nguoi_lon": 2,
    "so_luong_tre_em": 0,
    "phuong_thuc": "VNPay"
}
```

## 📋 Tính năng chính

- ✅ **Xác thực JWT**: Đăng nhập/đăng ký an toàn
- ✅ **Quản lý Tour**: CRUD tour với lịch trình chi tiết
- ✅ **Đặt Tour**: Đặt tour với nhiều ngày khởi hành
- ✅ **Thanh toán VNPay**: Tích hợp cổng thanh toán
- ✅ **Phân công HDV**: Quản lý hướng dẫn viên
- ✅ **Điểm danh**: Theo dõi khách hàng trong tour
- ✅ **Đánh giá**: Đánh giá chất lượng dịch vụ
- ✅ **Chat**: Giao tiếp giữa khách và HDV
- ✅ **Multi-role**: Hỗ trợ nhiều vai trò người dùng

## 🎭 Vai trò

| Vai trò | Quyền hạn |
|---------|-----------|
| **QuanTri** | Toàn quyền quản lý hệ thống |
| **NhanVien** | Xử lý đơn hàng, quản lý tour |
| **HuongDanVien** | Hướng dẫn tour, điểm danh |
| **KhachHang** | Đặt tour, thanh toán, đánh giá |

## 📊 Database Schema

```
nguoidung (Users)
tour (Tours)
dattour (Bookings)
phancongtour (Guide Assignments)
diemdanh (Attendance)
danhgia (Reviews)
itinerary (Itineraries)
```

## 🛠️ Tech Stack

- **Backend**: Node.js + Express.js
- **Database**: MySQL + Sequelize ORM
- **Auth**: JWT Token
- **Payment**: VNPay Integration
- **Upload**: Multer

## 📖 Chi tiết

Xem [USAGE_GUIDE.md](./USAGE_GUIDE.md) để biết hướng dẫn chi tiết.

---

**Phát triển bởi:** Team Travel Tour
**Version:** 1.0.0
