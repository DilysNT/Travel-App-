# 📚 HƯỚNG DẪN SỬ DỤNG BACKEND APP ĐẶT TOUR

## 🚀 kiểm tra


### 1. Cài đặt Dependencies
```bash
npm install
```

### 2. Cấu hình Environment
Tạo file `.env` với nội dung:
```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=""
DB_NAME=tour
PORT=5000
JWT_SECRET="your-jwt-secret-key"
VNP_TMN_CODE="your-vnpay-tmn-code"
VNP_HASH_SECRET="your-vnpay-hash-secret"
```

### 3. Chuẩn bị Database
- Tạo database MySQL với tên `tour`
- Import file SQL có sẵn hoặc để Sequelize tự tạo bảng

### 4. Chạy Migration (nếu cần)
```bash
node scripts/run-migration.js
```

### 5. Khởi động Server
```bash
node server.js
```
Server sẽ chạy tại: `http://localhost:5000`

---

## 🔐 API Authentication

### Đăng nhập
```http
POST /api/auth/login
Content-Type: application/json

{
    "ten_dang_nhap": "admin",
    "mat_khau": "password123"
}
```

**Response thành công:**
```json
{
    "message": "Đăng nhập thành công",
    "user": {
        "nguoi_dung_id": 1,
        "ten_dang_nhap": "admin",
        "ho_ten": "Administrator",
        "email": "admin@example.com",
        "vai_tro": "QuanTri"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### Đăng ký
```http
POST /api/auth/register
Content-Type: application/json

{
    "ten_dang_nhap": "newuser",
    "ho_ten": "Nguyen Van A",
    "email": "user@example.com",
    "so_dien_thoai": "0123456789",
    "mat_khau": "password123"
}
```

---

## 🎯 API Chính

### 🏞️ Quản lý Tour

#### Lấy danh sách tour
```http
GET /api/tours
```

#### Lấy chi tiết tour
```http
GET /api/tours/{tour_id}
```

#### Tạo tour mới (Admin)
```http
POST /api/tours
Authorization: Bearer {token}
Content-Type: application/json

{
    "ma_tour": "T001",
    "ten_tour": "Tour Đà Lạt 3N2Đ",
    "diem_khoi_hanh": "TP.HCM",
    "diem_den": "Đà Lạt",
    "gia": 2500000,
    "so_luong_toi_thieu": 10,
    "so_luong_toi_da": 30,
    "mo_ta": "Tour tham quan Đà Lạt",
    "nhom_tour": "TrongNuoc",
    "ngay_khoi_hanh_list": ["2024-12-01", "2024-12-15"]
}
```

### 📋 Đặt Tour

#### Tạo đơn đặt tour
```http
POST /api/booking
Authorization: Bearer {token}
Content-Type: application/json

{
    "nguoi_dung_id": 2,
    "tour_id": 1,
    "ngay_khoi_hanh": "2024-12-01",
    "so_luong_nguoi_lon": 2,
    "so_luong_tre_em": 1,
    "phuong_thuc": "VNPay"
}
```

#### Xem đơn đặt tour của tôi
```http
GET /api/booking/my-bookings
Authorization: Bearer {token}
```

#### Admin xác nhận đơn hàng
```http
PUT /api/booking/admin/confirm/{dat_tour_id}
Authorization: Bearer {token}
```

### 👨‍🏫 Quản lý Hướng dẫn viên

#### Phân công hướng dẫn viên (Admin)
```http
POST /api/phan-cong-tour
Authorization: Bearer {token}
Content-Type: application/json

{
    "tour_id": 1,
    "huong_dan_vien_id": 3,
    "ngay_khoi_hanh_id": 1,
    "ghi_chu": "Hướng dẫn viên có kinh nghiệm"
}
```

#### Xem tour được phân công (Hướng dẫn viên)
```http
GET /api/phan-cong-tour/guide/{huong_dan_vien_id}
Authorization: Bearer {token}
```

#### Điểm danh khách hàng
```http
POST /api/diem-danh
Authorization: Bearer {token}
Content-Type: application/json

{
    "dat_tour_id": 1,
    "trang_thai": "CoMat",
    "ghi_chu": "Có mặt đúng giờ"
}
```

### 💰 Thanh toán VNPay

#### Tạo link thanh toán
```http
POST /api/vnpay/create-payment
Content-Type: application/json

{
    "orderInfo": "Thanh toan tour T001",
    "amount": 2500000,
    "orderId": "DT001"
}
```

### ⭐ Đánh giá

#### Đánh giá hướng dẫn viên
```http
POST /api/danh-gia-huong-dan-vien
Authorization: Bearer {token}
Content-Type: application/json

{
    "dat_tour_id": 1,
    "tour_id": 1,
    "huong_dan_vien_id": 3,
    "nguoi_dung_id": 2,
    "diem_ky_nang": 5,
    "nhan_xet_ky_nang": "Rất chuyên nghiệp",
    "diem_thai_do": 5,
    "nhan_xet_thai_do": "Nhiệt tình, thân thiện",
    "diem_to_chuc": 4,
    "nhan_xet_to_chuc": "Tổ chức tốt"
}
```

---

## 🎭 Vai trò người dùng

### 👑 QuanTri (Admin)
- Quản lý toàn bộ hệ thống
- Tạo/sửa/xóa tour
- Xác nhận/từ chối đơn đặt tour
- Phân công hướng dẫn viên
- Xem báo cáo, thống kê

### 👨‍💼 NhanVien
- Xử lý đơn đặt tour
- Quản lý thông tin tour
- Hỗ trợ khách hàng

### 👨‍🏫 HuongDanVien
- Xem tour được phân công
- Điểm danh khách hàng
- Chat với khách hàng
- Cập nhật trạng thái tour

### 👤 KhachHang
- Xem và đặt tour
- Thanh toán online
- Xem lịch sử đặt tour
- Đánh giá dịch vụ

---

## 🔧 Trạng thái hệ thống

### Trạng thái Tour
- `ChoDuyet`: Chờ duyệt
- `DaDuyet`: Đã duyệt  
- `DangBan`: Đang bán
- `TamNgung`: Tạm ngưng

### Trạng thái Đặt Tour
- `ChoXuLy`: Chờ xử lý
- `DaXacNhan`: Đã xác nhận
- `DaHuy`: Đã hủy
- `DaHoanThanh`: Đã hoàn thành

### Trạng thái Thanh toán
- `ChoThanhToan`: Chờ thanh toán
- `DaThanhToan`: Đã thanh toán
- `DaHoan`: Đã hoàn
- `HoanThanh`: Hoàn thành

---

## 🛠️ Lỗi thường gặp

### 1. Lỗi kết nối Database
```
Error: Unable to connect to the database
```
**Giải pháp:** Kiểm tra MySQL service, thông tin kết nối trong `.env`

### 2. Lỗi thiếu cột database
```
Unknown column 'fcm_token' in 'field list'
```
**Giải pháp:** Chạy migration
```bash
node scripts/run-migration.js
```

### 3. Lỗi JWT token
```
Token không hợp lệ
```
**Giải pháp:** Kiểm tra JWT_SECRET trong `.env`, đăng nhập lại

### 4. Lỗi VNPay
```
Cấu hình VNPay bị thiếu
```
**Giải pháp:** Cấu hình đúng `VNP_TMN_CODE` và `VNP_HASH_SECRET`

---

## 📝 Testing với Postman/cURL

### 1. Đăng nhập để lấy token
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"ten_dang_nhap":"admin","mat_khau":"admin123"}'
```

### 2. Sử dụng token cho các API khác
```bash
curl -X GET http://localhost:5000/api/tours \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

---

## 🔄 Workflow cơ bản

1. **Admin** tạo tour mới
2. **Khách hàng** xem và đặt tour
3. **Admin** xác nhận đơn đặt tour
4. **Admin** phân công hướng dẫn viên
5. **Khách hàng** thanh toán qua VNPay
6. **Hướng dẫn viên** điểm danh trong tour
7. **Khách hàng** đánh giá sau tour

---

## 📞 Hỗ trợ

Nếu gặp vấn đề, kiểm tra:
- Log trong console
- Cấu hình `.env`
- Kết nối database
- Phiên bản Node.js (khuyến nghị >= 14.x)

**Base URL:** `http://localhost:5000`
**API Documentation:** Tất cả endpoint đều có prefix `/api`
