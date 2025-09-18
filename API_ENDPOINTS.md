# 📋 API ENDPOINTS SUMMARY

## 🔐 Authentication
| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/api/auth/login` | Đăng nhập | ❌ |
| POST | `/api/auth/register` | Đăng ký | ❌ |
| GET | `/api/auth/users` | Danh sách users | ✅ Admin |

## 🏞️ Tours
| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/api/tours` | Danh sách tour | ❌ |
| GET | `/api/tours/:id` | Chi tiết tour | ❌ |
| POST | `/api/tours` | Tạo tour mới | ✅ Admin |
| PUT | `/api/tours/:id` | Cập nhật tour | ✅ Admin |
| DELETE | `/api/tours/:id` | Xóa tour | ✅ Admin |
| GET | `/api/tours/:id/departures` | Ngày khởi hành | ❌ |
| GET | `/api/tours/:id/itinerary` | Lịch trình tour | ❌ |

## 📋 Bookings
| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/api/booking` | Đặt tour | ✅ |
| GET | `/api/booking/my-bookings` | Đơn hàng của tôi | ✅ |
| GET | `/api/booking/my-bookings/:id` | Chi tiết đơn hàng | ✅ |
| PUT | `/api/booking/admin/confirm/:id` | Xác nhận đơn | ✅ Admin |
| PUT | `/api/booking/admin/reject/:id` | Từ chối đơn | ✅ Admin |

## 👨‍🏫 Guide Management
| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/api/phan-cong-tour` | Phân công HDV | ✅ Admin |
| GET | `/api/phan-cong-tour/guide/:id` | Tour của HDV | ✅ |
| GET | `/api/phan-cong-tour/tour/:id/participants` | Danh sách khách | ✅ HDV |
| PUT | `/api/phan-cong-tour/:id/complete` | Hoàn thành tour | ✅ HDV |

## ✅ Attendance
| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/api/diem-danh` | Điểm danh | ✅ HDV |
| GET | `/api/diem-danh/tour/:id` | Lịch sử điểm danh | ✅ |

## ⭐ Reviews
| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/api/danh-gia-huong-dan-vien` | Đánh giá HDV | ✅ |
| GET | `/api/danh-gia-huong-dan-vien/tour/:id` | Đánh giá theo tour | ❌ |
| GET | `/api/danh-gia-huong-dan-vien/guide/:id` | Đánh giá theo HDV | ❌ |

## 💰 Payment
| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/api/vnpay/create-payment` | Tạo thanh toán | ❌ |
| GET | `/api/vnpay/return` | Callback VNPay | ❌ |

## 💬 Chat & Notifications
| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/api/chat/tour/:id` | Tin nhắn tour | ✅ |
| POST | `/api/chat/send` | Gửi tin nhắn | ✅ |
| GET | `/api/thong-bao` | Thông báo | ✅ |
| POST | `/api/fcm/send` | Gửi FCM | ✅ Admin |

## 🏨 Supporting Data
| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/api/tours/destinations` | Danh sách địa điểm | ❌ |
| GET | `/api/tours/exclusions` | Dịch vụ loại trừ | ❌ |
| GET | `/api/hotels` | Danh sách khách sạn | ❌ |
| GET | `/api/inclusions` | Dịch vụ bao gồm | ❌ |

---

## 🎯 Common Status Codes

| Code | Meaning |
|------|---------|
| 200 | Success |
| 201 | Created |
| 400 | Bad Request |
| 401 | Unauthorized |
| 403 | Forbidden |
| 404 | Not Found |
| 500 | Server Error |

## 🔑 Authentication Header

Cho các API cần xác thực, thêm header:
```
Authorization: Bearer {your_jwt_token}
```

## 📝 Common Request Bodies

### Đăng nhập
```json
{
    "ten_dang_nhap": "username",
    "mat_khau": "password"
}
```

### Đặt tour
```json
{
    "nguoi_dung_id": 1,
    "tour_id": 1,
    "ngay_khoi_hanh": "2024-12-01",
    "so_luong_nguoi_lon": 2,
    "so_luong_tre_em": 1,
    "phuong_thuc": "VNPay"
}
```

### Điểm danh
```json
{
    "dat_tour_id": 1,
    "trang_thai": "CoMat",
    "ghi_chu": "Có mặt đúng giờ"
}
```
