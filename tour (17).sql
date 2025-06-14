-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Jun 11, 2025 at 03:56 PM
-- Server version: 8.3.0
-- PHP Version: 8.2.18

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `tour`
--

-- --------------------------------------------------------

--
-- Table structure for table `activity_logs`
--

DROP TABLE IF EXISTS `activity_logs`;
CREATE TABLE IF NOT EXISTS `activity_logs` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `action` varchar(255) NOT NULL,
  `log_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `agency`
--

DROP TABLE IF EXISTS `agency`;
CREATE TABLE IF NOT EXISTS `agency` (
  `agency_id` int NOT NULL AUTO_INCREMENT COMMENT 'ID của đại lý',
  `nguoi_dung_id` int NOT NULL COMMENT 'ID người dùng liên kết (1-1 với nguoidung)',
  `ten_dai_ly` varchar(100) NOT NULL COMMENT 'Tên đại lý du lịch',
  `ma_so_thue` varchar(20) DEFAULT NULL COMMENT 'Mã số thuế của đại lý',
  `dia_chi` varchar(255) DEFAULT NULL COMMENT 'Địa chỉ đại lý',
  `so_dien_thoai` varchar(15) DEFAULT NULL COMMENT 'Số điện thoại liên hệ',
  `email` varchar(100) DEFAULT NULL COMMENT 'Email liên hệ của đại lý',
  `trang_thai_duyet` enum('ChoDuyet','DaDuyet','TuChoi') NOT NULL DEFAULT 'ChoDuyet' COMMENT 'Trạng thái duyệt: Chờ duyệt, Đã duyệt, Từ chối',
  `ghi_chu_admin` varchar(255) DEFAULT NULL COMMENT 'Ghi chú của admin khi duyệt/từ chối',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  `nguoi_cap_nhat` int DEFAULT NULL COMMENT 'Người cập nhật (liên kết với nguoi_dung_id)',
  PRIMARY KEY (`agency_id`),
  UNIQUE KEY `nguoi_dung_id` (`nguoi_dung_id`) COMMENT 'Đảm bảo 1-1 với nguoidung',
  KEY `nguoi_cap_nhat` (`nguoi_cap_nhat`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin đại lý du lịch';

--
-- Dumping data for table `agency`
--

INSERT INTO `agency` (`agency_id`, `nguoi_dung_id`, `ten_dai_ly`, `ma_so_thue`, `dia_chi`, `so_dien_thoai`, `email`, `trang_thai_duyet`, `ghi_chu_admin`, `thoi_gian_tao`, `thoi_gian_cap_nhat`, `nguoi_cap_nhat`) VALUES
(1, 10, 'Công Ty Du Lịch ABC', '1234567890', '123 Đường ABC, Quận 1, TP.HCM', '0912345678', 'agency@example.com', 'ChoDuyet', NULL, '2025-06-06 20:00:00', '2025-06-06 20:00:00', NULL);

--
-- Triggers `agency`
--
DROP TRIGGER IF EXISTS `before_insert_agency`;
DELIMITER $$
CREATE TRIGGER `before_insert_agency` BEFORE INSERT ON `agency` FOR EACH ROW BEGIN
  DECLARE user_role enum('KhachHang','Agency','QuanTriVien','HuongDanVien');
  SELECT vai_tro INTO user_role FROM `nguoidung` WHERE nguoi_dung_id = NEW.nguoi_dung_id;
  IF user_role != 'Agency' THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Chỉ người dùng có vai trò Agency được phép tạo đại lý';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

DROP TABLE IF EXISTS `bookings`;
CREATE TABLE IF NOT EXISTS `bookings` (
  `id` int NOT NULL AUTO_INCREMENT,
  `booking_code` varchar(50) NOT NULL,
  `user_id` int DEFAULT NULL,
  `tour_id` int NOT NULL,
  `schedule_id` int NOT NULL,
  `contact_name` varchar(255) NOT NULL,
  `contact_email` varchar(255) NOT NULL,
  `contact_phone` varchar(20) NOT NULL,
  `contact_address` text,
  `adult_count` int DEFAULT '0',
  `child_count` int DEFAULT '0',
  `infant_count` int DEFAULT '0',
  `total_amount` decimal(12,2) NOT NULL,
  `discount_amount` decimal(12,2) DEFAULT '0.00',
  `final_amount` decimal(12,2) NOT NULL,
  `special_requests` text,
  `status` enum('pending','confirmed','paid','cancelled','completed','refunded') DEFAULT 'pending',
  `payment_status` enum('pending','partial','paid','refunded') DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `booking_code` (`booking_code`),
  KEY `schedule_id` (`schedule_id`),
  KEY `idx_bookings_user` (`user_id`),
  KEY `idx_bookings_tour` (`tour_id`),
  KEY `idx_bookings_status` (`status`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `booking_travelers`
--

DROP TABLE IF EXISTS `booking_travelers`;
CREATE TABLE IF NOT EXISTS `booking_travelers` (
  `id` int NOT NULL AUTO_INCREMENT,
  `booking_id` int NOT NULL,
  `full_name` varchar(255) NOT NULL,
  `date_of_birth` date DEFAULT NULL,
  `gender` enum('male','female','other') DEFAULT NULL,
  `nationality` varchar(100) DEFAULT NULL,
  `id_number` varchar(50) DEFAULT NULL,
  `passport_number` varchar(50) DEFAULT NULL,
  `passport_expiry` date DEFAULT NULL,
  `traveler_type` enum('adult','child','infant') NOT NULL,
  `special_requirements` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `booking_id` (`booking_id`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `chat_groups`
--

DROP TABLE IF EXISTS `chat_groups`;
CREATE TABLE IF NOT EXISTS `chat_groups` (
  `group_id` int NOT NULL AUTO_INCREMENT COMMENT 'ID của nhóm chat',
  `tour_id` int NOT NULL COMMENT 'ID của tour liên kết',
  `group_name` varchar(100) NOT NULL COMMENT 'Tên nhóm chat (ví dụ: Tên tour + Ngày khởi hành)',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  PRIMARY KEY (`group_id`),
  UNIQUE KEY `tour_id_unique` (`tour_id`) COMMENT 'Mỗi tour chỉ có một nhóm chat'
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin nhóm chat';

--
-- Dumping data for table `chat_groups`
--

INSERT INTO `chat_groups` (`group_id`, `tour_id`, `group_name`, `thoi_gian_tao`, `thoi_gian_cap_nhat`) VALUES
(1, 1, 'Tour Đà Lạt - 26/06/2025', '2025-06-08 17:28:02', '2025-06-08 20:21:43'),
(2, 2, 'Tour Nha Trang - 10/06/2025', '2025-06-08 17:28:02', '2025-06-08 17:28:02');

-- --------------------------------------------------------

--
-- Table structure for table `chat_group_members`
--

DROP TABLE IF EXISTS `chat_group_members`;
CREATE TABLE IF NOT EXISTS `chat_group_members` (
  `id` int NOT NULL AUTO_INCREMENT,
  `group_id` int NOT NULL,
  `nguoi_dung_id` int NOT NULL,
  `thoi_gian_them` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_member` (`group_id`,`nguoi_dung_id`),
  KEY `nguoi_dung_id` (`nguoi_dung_id`)
) ENGINE=MyISAM AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `chat_group_members`
--

INSERT INTO `chat_group_members` (`id`, `group_id`, `nguoi_dung_id`, `thoi_gian_them`) VALUES
(4, 1, 2, '2025-06-09 00:18:24'),
(2, 1, 9, '2025-06-09 00:09:40'),
(3, 1, 5, '2025-06-09 00:16:27'),
(5, 1, 4, '2025-06-09 00:18:32');

-- --------------------------------------------------------

--
-- Table structure for table `danhgia`
--

DROP TABLE IF EXISTS `danhgia`;
CREATE TABLE IF NOT EXISTS `danhgia` (
  `danh_gia_id` int NOT NULL AUTO_INCREMENT,
  `dat_tour_id` int NOT NULL COMMENT 'Đơn đặt tour được đánh giá (1 đánh giá/đơn)',
  `so_sao` int NOT NULL COMMENT 'Số sao (1-5)',
  `nhan_xet` varchar(100) NOT NULL COMMENT 'Nhận xét, tối đa 100 ký tự',
  `so_lan_chinh_sua` int DEFAULT '0' COMMENT 'Số lần chỉnh sửa (tối đa 1 lần trong 48 giờ)',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  PRIMARY KEY (`danh_gia_id`),
  UNIQUE KEY `dat_tour_id` (`dat_tour_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin đánh giá tour';

--
-- Dumping data for table `danhgia`
--

INSERT INTO `danhgia` (`danh_gia_id`, `dat_tour_id`, `so_sao`, `nhan_xet`, `so_lan_chinh_sua`, `thoi_gian_tao`, `thoi_gian_cap_nhat`) VALUES
(1, 1, 5, 'Tour rất tuyệt, hướng dẫn viên nhiệt tình', 0, '2025-04-17 04:05:43', '2025-04-17 04:05:43'),
(2, 2, 4, 'Cảnh đẹp, nhưng thời gian hơi gấp', 0, '2025-04-17 04:05:43', '2025-04-17 04:05:43'),
(3, 3, 3, 'Dịch vụ ổn, cần cải thiện bữa ăn', 0, '2025-04-17 04:05:43', '2025-04-17 04:05:43');

-- --------------------------------------------------------

--
-- Table structure for table `dattour`
--

DROP TABLE IF EXISTS `dattour`;
CREATE TABLE IF NOT EXISTS `dattour` (
  `dat_tour_id` int NOT NULL AUTO_INCREMENT,
  `nguoi_dung_id` int NOT NULL COMMENT 'Khách hàng đặt tour',
  `tour_id` int NOT NULL COMMENT 'Tour được đặt',
  `ngay_dat` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Ngày đặt tour',
  `ngay_khoi_hanh` datetime NOT NULL COMMENT 'Ngày khởi hành',
  `so_luong_nguoi_lon` int NOT NULL COMMENT 'Số lượng người lớn',
  `so_luong_tre_em` int NOT NULL COMMENT 'Số lượng trẻ em',
  `tong_tien` decimal(10,2) NOT NULL COMMENT 'Tổng tiền (VNĐ)',
  `trang_thai_don` enum('ChoXuLy','DaXacNhan','DaHuy','DaHoanThanh') NOT NULL DEFAULT 'ChoXuLy' COMMENT 'Trạng thái đơn hàng',
  `trang_thai_thanh_toan` enum('DaThanhToan','ChuaThanhToan','DaHoanTien') NOT NULL DEFAULT 'ChuaThanhToan' COMMENT 'Trạng thái thanh toán',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  `nguoi_cap_nhat` int DEFAULT NULL COMMENT 'Người cập nhật (liên kết với nguoi_dung_id)',
  PRIMARY KEY (`dat_tour_id`),
  KEY `nguoi_cap_nhat` (`nguoi_cap_nhat`),
  KEY `idx_dattour_nguoi_dung_id` (`nguoi_dung_id`),
  KEY `idx_dattour_tour_id` (`tour_id`)
) ENGINE=InnoDB AUTO_INCREMENT=167 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin đơn đặt tour';

--
-- Dumping data for table `dattour`
--

INSERT INTO `dattour` (`dat_tour_id`, `nguoi_dung_id`, `tour_id`, `ngay_dat`, `ngay_khoi_hanh`, `so_luong_nguoi_lon`, `so_luong_tre_em`, `tong_tien`, `trang_thai_don`, `trang_thai_thanh_toan`, `thoi_gian_tao`, `thoi_gian_cap_nhat`, `nguoi_cap_nhat`) VALUES
(1, 2, 1, '2025-04-17 04:05:43', '2025-06-26 08:00:00', 2, 1, 7500000.00, 'DaXacNhan', 'DaThanhToan', '2025-04-17 04:05:43', '2025-06-08 20:18:49', NULL),
(2, 4, 2, '2025-04-17 04:05:43', '2025-06-01 09:00:00', 3, 0, 15000000.00, 'DaXacNhan', 'DaThanhToan', '2025-04-17 04:05:43', '2025-04-17 04:05:43', NULL),
(3, 2, 3, '2025-04-17 04:05:43', '2025-07-01 07:00:00', 1, 2, 10000000.00, 'DaXacNhan', 'DaThanhToan', '2025-04-17 04:05:43', '2025-04-17 04:05:43', NULL),
(4, 5, 1, '2025-05-29 07:59:03', '2025-06-26 01:00:00', 1, 0, 3000000.00, 'DaXacNhan', 'DaThanhToan', '2025-05-29 07:59:03', '2025-06-09 02:52:18', NULL),
(5, 5, 1, '2025-05-29 07:59:09', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 07:59:09', '2025-05-29 07:59:09', NULL),
(6, 5, 1, '2025-05-29 07:59:16', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 07:59:16', '2025-05-29 07:59:16', NULL),
(7, 5, 1, '2025-05-29 07:59:24', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 07:59:24', '2025-05-29 07:59:24', NULL),
(8, 5, 1, '2025-05-29 08:07:48', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:07:48', '2025-05-29 08:07:48', NULL),
(9, 5, 1, '2025-05-29 08:07:53', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:07:53', '2025-05-29 08:07:53', NULL),
(10, 5, 1, '2025-05-29 08:08:12', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:08:12', '2025-05-29 08:08:12', NULL),
(11, 5, 1, '2025-05-29 08:08:44', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:08:44', '2025-05-29 08:08:44', NULL),
(12, 5, 1, '2025-05-29 08:08:59', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:08:59', '2025-05-29 08:08:59', NULL),
(13, 5, 1, '2025-05-29 08:10:43', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:10:43', '2025-05-29 08:10:43', NULL),
(14, 5, 1, '2025-05-29 08:15:56', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:15:56', '2025-05-29 08:15:56', NULL),
(15, 5, 1, '2025-05-29 08:17:16', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:17:16', '2025-05-29 08:17:16', NULL),
(16, 5, 1, '2025-05-29 08:18:16', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:18:16', '2025-05-29 08:18:16', NULL),
(17, 5, 1, '2025-05-29 08:25:33', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:25:33', '2025-05-29 08:25:33', NULL),
(18, 5, 1, '2025-05-29 08:49:09', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:49:09', '2025-05-29 08:49:09', NULL),
(19, 5, 1, '2025-05-29 08:52:07', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:52:07', '2025-05-29 08:52:07', NULL),
(20, 5, 1, '2025-05-29 08:53:31', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-29 08:53:31', '2025-05-29 08:53:31', NULL),
(21, 5, 1, '2025-05-30 05:47:49', '2025-05-01 01:00:00', 2, 0, 6000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 05:47:49', '2025-05-30 05:47:49', NULL),
(22, 2, 1, '2025-05-30 05:50:13', '2025-05-01 01:00:00', 2, 0, 6000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 05:50:13', '2025-05-30 05:50:13', NULL),
(23, 5, 1, '2025-05-30 05:50:45', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 05:50:45', '2025-05-30 05:50:45', NULL),
(24, 5, 1, '2025-05-30 06:09:11', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:09:11', '2025-05-30 06:09:11', NULL),
(25, 5, 1, '2025-05-30 06:25:40', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:25:40', '2025-05-30 06:25:40', NULL),
(26, 5, 1, '2025-05-30 06:25:52', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:25:52', '2025-05-30 06:25:52', NULL),
(27, 5, 1, '2025-05-30 06:25:58', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:25:58', '2025-05-30 06:25:58', NULL),
(28, 2, 1, '2025-05-30 06:28:10', '2025-05-01 01:00:00', 2, 0, 6000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:28:10', '2025-05-30 06:28:10', NULL),
(29, 5, 1, '2025-05-30 06:29:46', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:29:46', '2025-05-30 06:29:46', NULL),
(30, 5, 1, '2025-05-30 06:39:35', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:39:35', '2025-05-30 06:39:35', NULL),
(31, 5, 1, '2025-05-30 06:39:43', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:39:43', '2025-05-30 06:39:43', NULL),
(32, 5, 1, '2025-05-30 06:40:33', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:40:33', '2025-05-30 06:40:33', NULL),
(33, 5, 1, '2025-05-30 06:40:47', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:40:47', '2025-05-30 06:40:47', NULL),
(34, 5, 1, '2025-05-30 06:40:57', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:40:57', '2025-05-30 06:40:57', NULL),
(35, 5, 1, '2025-05-30 06:41:21', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:41:21', '2025-05-30 06:41:21', NULL),
(36, 5, 1, '2025-05-30 06:42:13', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:42:13', '2025-05-30 06:42:13', NULL),
(37, 5, 1, '2025-05-30 06:42:20', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:42:20', '2025-05-30 06:42:20', NULL),
(38, 5, 1, '2025-05-30 06:43:48', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:43:48', '2025-05-30 06:43:48', NULL),
(39, 5, 1, '2025-05-30 06:46:04', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:46:04', '2025-05-30 06:46:04', NULL),
(40, 5, 1, '2025-05-30 06:49:14', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:14', '2025-05-30 06:49:14', NULL),
(41, 5, 1, '2025-05-30 06:49:15', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:15', '2025-05-30 06:49:15', NULL),
(42, 5, 1, '2025-05-30 06:49:15', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:15', '2025-05-30 06:49:15', NULL),
(43, 5, 1, '2025-05-30 06:49:15', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:15', '2025-05-30 06:49:15', NULL),
(44, 5, 1, '2025-05-30 06:49:16', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:16', '2025-05-30 06:49:16', NULL),
(45, 5, 1, '2025-05-30 06:49:16', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:16', '2025-05-30 06:49:16', NULL),
(46, 5, 1, '2025-05-30 06:49:16', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:16', '2025-05-30 06:49:16', NULL),
(47, 5, 1, '2025-05-30 06:49:16', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:16', '2025-05-30 06:49:16', NULL),
(48, 5, 1, '2025-05-30 06:49:23', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:23', '2025-05-30 06:49:23', NULL),
(49, 5, 1, '2025-05-30 06:49:31', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:31', '2025-05-30 06:49:31', NULL),
(50, 5, 1, '2025-05-30 06:49:59', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 06:49:59', '2025-05-30 06:49:59', NULL),
(51, 5, 1, '2025-05-30 08:40:22', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 08:40:22', '2025-05-30 08:40:22', NULL),
(52, 5, 1, '2025-05-30 08:55:41', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 08:55:41', '2025-05-30 08:55:41', NULL),
(53, 5, 1, '2025-05-30 09:41:23', '2025-05-01 01:00:00', 1, 1, 4500000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:41:23', '2025-05-30 09:41:23', NULL),
(54, 5, 1, '2025-05-30 09:42:39', '2025-05-01 01:00:00', 1, 1, 4500000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:42:39', '2025-05-30 09:42:39', NULL),
(55, 5, 1, '2025-05-30 09:42:57', '2025-05-01 01:00:00', 1, 1, 4500000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:42:57', '2025-05-30 09:42:57', NULL),
(56, 5, 1, '2025-05-30 09:43:03', '2025-05-01 01:00:00', 1, 1, 4500000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:43:03', '2025-05-30 09:43:03', NULL),
(57, 5, 1, '2025-05-30 09:43:09', '2025-05-01 01:00:00', 1, 1, 4500000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:43:09', '2025-05-30 09:43:09', NULL),
(58, 5, 1, '2025-05-30 09:43:25', '2025-05-01 01:00:00', 1, 1, 4500000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:43:25', '2025-05-30 09:43:25', NULL),
(59, 5, 1, '2025-05-30 09:47:04', '2025-05-01 01:00:00', 1, 1, 4500000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:47:04', '2025-05-30 09:47:04', NULL),
(60, 5, 1, '2025-05-30 09:51:33', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:51:33', '2025-05-30 09:51:33', NULL),
(61, 5, 1, '2025-05-30 09:51:42', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:51:42', '2025-05-30 09:51:42', NULL),
(62, 5, 1, '2025-05-30 09:58:07', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:58:07', '2025-05-30 09:58:07', NULL),
(63, 5, 1, '2025-05-30 09:58:13', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:58:13', '2025-05-30 09:58:13', NULL),
(64, 5, 1, '2025-05-30 09:58:19', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 09:58:19', '2025-05-30 09:58:19', NULL),
(65, 5, 1, '2025-05-30 10:00:41', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 10:00:41', '2025-05-30 10:00:41', NULL),
(66, 5, 1, '2025-05-30 10:15:49', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 10:15:49', '2025-05-30 10:15:49', NULL),
(67, 5, 1, '2025-05-30 10:15:58', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 10:15:58', '2025-05-30 10:15:58', NULL),
(68, 5, 1, '2025-05-30 10:16:55', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 10:16:55', '2025-05-30 10:16:55', NULL),
(69, 5, 1, '2025-05-30 10:17:27', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 10:17:27', '2025-05-30 10:17:27', NULL),
(70, 5, 1, '2025-05-30 10:22:29', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 10:22:29', '2025-05-30 10:22:29', NULL),
(71, 5, 1, '2025-05-30 10:22:34', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 10:22:34', '2025-05-30 10:22:34', NULL),
(72, 5, 1, '2025-05-30 10:30:17', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 10:30:17', '2025-05-30 10:30:17', NULL),
(73, 5, 1, '2025-05-30 10:39:38', '2025-05-01 00:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 10:39:38', '2025-05-30 10:39:38', NULL),
(74, 5, 1, '2025-05-30 12:12:12', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 12:12:12', '2025-05-30 12:12:12', NULL),
(75, 5, 1, '2025-05-30 12:25:07', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 12:25:07', '2025-05-30 12:25:07', NULL),
(76, 5, 1, '2025-05-30 12:27:31', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 12:27:31', '2025-05-30 12:27:31', NULL),
(77, 5, 1, '2025-05-30 12:27:58', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 12:27:58', '2025-05-30 12:27:58', NULL),
(78, 5, 1, '2025-05-30 12:44:13', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 12:44:13', '2025-05-30 12:44:13', NULL),
(79, 5, 1, '2025-05-30 12:49:16', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', 'ChuaThanhToan', '2025-05-30 12:49:16', '2025-05-30 12:49:16', NULL),
(80, 5, 1, '2025-05-30 13:14:21', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 13:14:21', '2025-05-30 13:14:21', NULL),
(81, 5, 1, '2025-05-30 13:18:02', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 13:18:02', '2025-05-30 13:18:02', NULL),
(82, 5, 1, '2025-05-30 13:19:56', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 13:19:56', '2025-05-30 13:19:56', NULL),
(83, 5, 1, '2025-05-30 13:21:18', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 13:21:18', '2025-05-30 13:21:18', NULL),
(84, 5, 1, '2025-05-30 13:24:41', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 13:24:41', '2025-05-30 13:24:41', NULL),
(85, 5, 1, '2025-05-30 13:31:10', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 13:31:10', '2025-05-30 13:31:10', NULL),
(86, 5, 1, '2025-05-30 14:06:16', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:06:16', '2025-05-30 14:06:16', NULL),
(87, 5, 1, '2025-05-30 14:16:10', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:16:10', '2025-05-30 14:16:10', NULL),
(88, 5, 1, '2025-05-30 14:16:46', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:16:46', '2025-05-30 14:16:46', NULL),
(89, 5, 1, '2025-05-30 14:18:09', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:18:09', '2025-05-30 14:18:09', NULL),
(90, 5, 1, '2025-05-30 14:20:19', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:20:19', '2025-05-30 14:20:19', NULL),
(91, 5, 1, '2025-05-30 14:25:19', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:25:19', '2025-05-30 14:25:19', NULL),
(92, 5, 1, '2025-05-30 14:28:19', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:28:19', '2025-05-30 14:28:19', NULL),
(93, 5, 1, '2025-05-30 14:28:45', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:28:45', '2025-05-30 14:28:45', NULL),
(94, 5, 1, '2025-05-30 14:40:45', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:40:45', '2025-05-30 14:40:45', NULL),
(95, 5, 1, '2025-05-30 14:43:43', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:43:43', '2025-05-30 14:43:43', NULL),
(96, 5, 1, '2025-05-30 14:45:03', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:45:03', '2025-05-30 14:45:03', NULL),
(97, 5, 1, '2025-05-30 14:53:39', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:53:39', '2025-05-30 14:53:39', NULL),
(98, 5, 1, '2025-05-30 14:57:37', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:57:37', '2025-05-30 14:57:37', NULL),
(99, 5, 1, '2025-05-30 14:59:19', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:59:19', '2025-05-30 14:59:19', NULL),
(100, 5, 1, '2025-05-30 14:59:21', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 14:59:21', '2025-05-30 14:59:21', NULL),
(101, 5, 1, '2025-05-30 15:01:23', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 15:01:23', '2025-05-30 15:01:23', NULL),
(102, 5, 1, '2025-05-30 15:03:01', '2025-06-01 01:00:00', 2, 1, 7500000.00, 'ChoXuLy', '', '2025-05-30 15:03:01', '2025-05-30 15:03:01', NULL),
(103, 5, 1, '2025-05-30 15:23:00', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:23:00', '2025-05-30 15:23:00', NULL),
(104, 5, 1, '2025-05-30 15:23:38', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:23:38', '2025-05-30 15:23:38', NULL),
(105, 5, 1, '2025-05-30 15:23:59', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:23:59', '2025-05-30 15:23:59', NULL),
(106, 5, 1, '2025-05-30 15:24:26', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:24:26', '2025-05-30 15:24:26', NULL),
(107, 5, 1, '2025-05-30 15:24:45', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:24:45', '2025-05-30 15:24:45', NULL),
(108, 5, 1, '2025-05-30 15:27:12', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:27:12', '2025-05-30 15:27:12', NULL),
(109, 5, 1, '2025-05-30 15:27:39', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:27:39', '2025-05-30 15:27:39', NULL),
(110, 5, 1, '2025-05-30 15:27:42', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:27:42', '2025-05-30 15:27:42', NULL),
(111, 5, 1, '2025-05-30 15:28:20', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:28:20', '2025-05-30 15:28:20', NULL),
(112, 5, 1, '2025-05-30 15:29:13', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:29:13', '2025-05-30 15:29:13', NULL),
(113, 5, 1, '2025-05-30 15:29:42', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:29:42', '2025-05-30 15:29:42', NULL),
(114, 5, 1, '2025-05-30 15:30:25', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:30:25', '2025-05-30 15:30:25', NULL),
(115, 5, 1, '2025-05-30 15:30:37', '2025-06-01 01:00:00', 2, 1, 2.50, 'ChoXuLy', '', '2025-05-30 15:30:37', '2025-05-30 15:30:37', NULL),
(116, 5, 1, '2025-05-30 15:30:59', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 15:30:59', '2025-05-30 15:30:59', NULL),
(117, 5, 1, '2025-05-30 15:32:57', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 15:32:57', '2025-05-30 15:32:57', NULL),
(118, 5, 1, '2025-05-30 15:34:35', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 15:34:35', '2025-05-30 15:34:35', NULL),
(119, 5, 1, '2025-05-30 15:36:29', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 15:36:29', '2025-05-30 15:36:29', NULL),
(120, 5, 1, '2025-05-30 15:48:01', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 15:48:01', '2025-05-30 15:48:01', NULL),
(121, 5, 1, '2025-05-30 17:54:09', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 17:54:09', '2025-05-30 17:54:09', NULL),
(122, 5, 1, '2025-05-30 18:03:18', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 18:03:18', '2025-05-30 18:03:18', NULL),
(123, 5, 1, '2025-05-30 18:43:27', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 18:43:27', '2025-05-30 18:43:27', NULL),
(124, 5, 1, '2025-05-30 18:50:45', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 18:50:45', '2025-05-30 18:50:45', NULL),
(125, 5, 1, '2025-05-30 18:54:41', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 18:54:41', '2025-05-30 18:54:41', NULL),
(126, 5, 1, '2025-05-30 18:58:35', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 18:58:35', '2025-05-30 18:58:35', NULL),
(127, 5, 1, '2025-05-30 19:46:39', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 19:46:39', '2025-05-30 19:46:39', NULL),
(128, 5, 1, '2025-05-30 20:00:15', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 20:00:15', '2025-05-30 20:00:15', NULL),
(129, 5, 1, '2025-05-30 20:10:54', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 20:10:54', '2025-05-30 20:10:54', NULL),
(130, 5, 1, '2025-05-30 20:15:32', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 20:15:32', '2025-05-30 20:15:32', NULL),
(131, 5, 1, '2025-05-30 20:19:17', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 20:19:17', '2025-05-30 20:19:17', NULL),
(132, 5, 1, '2025-05-30 20:20:32', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 20:20:32', '2025-05-30 20:20:32', NULL),
(133, 5, 1, '2025-05-30 20:29:39', '2025-06-01 01:00:00', 2, 1, 2500000.00, 'ChoXuLy', '', '2025-05-30 20:29:39', '2025-05-30 20:29:39', NULL),
(134, 5, 1, '2025-05-30 20:33:14', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-30 20:33:14', '2025-05-30 20:33:14', NULL),
(135, 5, 1, '2025-05-30 20:43:27', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-30 20:43:27', '2025-05-30 20:43:27', NULL),
(136, 5, 2, '2025-05-30 20:55:49', '2025-06-01 02:00:00', 1, 2, 2000000.00, 'ChoXuLy', '', '2025-05-30 20:55:49', '2025-05-30 20:55:49', NULL),
(137, 5, 1, '2025-05-30 21:12:09', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-30 21:12:09', '2025-05-30 21:12:09', NULL),
(138, 5, 1, '2025-05-31 02:28:29', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-31 02:28:29', '2025-05-31 02:28:29', NULL),
(139, 5, 1, '2025-05-31 02:29:02', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-31 02:29:02', '2025-05-31 02:29:02', NULL),
(140, 5, 1, '2025-05-31 02:31:22', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-31 02:31:22', '2025-05-31 02:31:22', NULL),
(141, 5, 1, '2025-05-31 02:32:57', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-31 02:32:57', '2025-05-31 02:32:57', NULL),
(142, 5, 1, '2025-05-31 02:35:46', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-31 02:35:46', '2025-05-31 02:35:46', NULL),
(143, 5, 1, '2025-05-31 02:37:11', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-31 02:37:11', '2025-05-31 02:37:11', NULL),
(144, 5, 1, '2025-05-31 02:37:42', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-31 02:37:42', '2025-05-31 02:37:42', NULL),
(145, 5, 1, '2025-05-31 02:47:46', '2025-05-01 01:00:00', 1, 1, 1500000.00, 'ChoXuLy', '', '2025-05-31 02:47:46', '2025-05-31 02:47:46', NULL),
(146, 5, 1, '2025-05-31 02:48:41', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', '', '2025-05-31 02:48:41', '2025-05-31 02:48:41', NULL),
(147, 5, 1, '2025-05-31 02:50:53', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', '', '2025-05-31 02:50:53', '2025-05-31 02:50:53', NULL),
(148, 5, 1, '2025-05-31 02:54:42', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', '', '2025-05-31 02:54:42', '2025-05-31 02:54:42', NULL),
(149, 5, 1, '2025-05-31 02:54:50', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', '', '2025-05-31 02:54:50', '2025-05-31 02:54:50', NULL),
(150, 5, 2, '2025-05-31 03:23:10', '2025-06-01 02:00:00', 1, 0, 5000000.00, 'ChoXuLy', '', '2025-05-31 03:23:10', '2025-05-31 03:23:10', NULL),
(151, 5, 2, '2025-05-31 03:23:24', '2025-06-01 02:00:00', 1, 0, 5000000.00, 'ChoXuLy', '', '2025-05-31 03:23:24', '2025-05-31 03:23:24', NULL),
(152, 5, 3, '2025-05-31 03:30:20', '2025-07-01 00:00:00', 1, 0, 4000000.00, 'ChoXuLy', '', '2025-05-31 03:30:20', '2025-05-31 03:30:20', NULL),
(153, 5, 4, '2025-05-31 03:32:38', '2025-06-24 02:10:59', 1, 0, 29500000.00, 'ChoXuLy', '', '2025-05-31 03:32:38', '2025-05-31 03:32:38', NULL),
(154, 5, 3, '2025-05-31 03:43:01', '2025-07-01 00:00:00', 1, 0, 4000000.00, 'ChoXuLy', '', '2025-05-31 03:43:01', '2025-05-31 03:43:01', NULL),
(155, 5, 4, '2025-05-31 03:45:49', '2025-06-24 02:10:59', 1, 0, 29500000.00, 'ChoXuLy', '', '2025-05-31 03:45:49', '2025-05-31 03:45:49', NULL),
(156, 5, 4, '2025-05-31 03:53:19', '2025-06-24 02:10:59', 1, 0, 29500000.00, 'ChoXuLy', '', '2025-05-31 03:53:19', '2025-05-31 03:53:19', NULL),
(157, 5, 1, '2025-05-31 03:57:39', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', '', '2025-05-31 03:57:39', '2025-05-31 03:57:39', NULL),
(158, 5, 1, '2025-05-31 04:06:05', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', '', '2025-05-31 04:06:05', '2025-05-31 04:06:05', NULL),
(159, 5, 2, '2025-05-31 04:07:57', '2025-06-01 02:00:00', 1, 0, 5000000.00, 'ChoXuLy', '', '2025-05-31 04:07:57', '2025-05-31 04:07:57', NULL),
(160, 5, 3, '2025-05-31 04:09:51', '2025-07-01 00:00:00', 1, 0, 4000000.00, 'ChoXuLy', '', '2025-05-31 04:09:51', '2025-05-31 04:09:51', NULL),
(161, 5, 2, '2025-05-31 04:14:10', '2025-06-01 02:00:00', 1, 0, 5000000.00, 'ChoXuLy', '', '2025-05-31 04:14:10', '2025-05-31 04:14:10', NULL),
(162, 5, 1, '2025-05-31 04:15:42', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', '', '2025-05-31 04:15:42', '2025-05-31 04:15:42', NULL),
(163, 5, 1, '2025-05-31 04:18:45', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'DaThanhToan', '2025-05-31 04:18:45', '2025-05-31 04:19:23', NULL),
(164, 5, 1, '2025-06-02 00:42:02', '2025-05-01 01:00:00', 1, 0, 3000000.00, 'ChoXuLy', 'DaThanhToan', '2025-06-02 00:42:02', '2025-06-02 00:43:16', NULL),
(165, 5, 1, '2025-06-05 04:51:12', '2025-06-26 01:00:00', 1, 1, 4500000.00, 'ChoXuLy', 'DaThanhToan', '2025-06-05 04:51:12', '2025-06-05 04:51:54', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `diadiem`
--

DROP TABLE IF EXISTS `diadiem`;
CREATE TABLE IF NOT EXISTS `diadiem` (
  `dia_diem_id` int NOT NULL AUTO_INCREMENT,
  `ma_dia_diem` varchar(10) NOT NULL COMMENT 'Mã địa điểm, định dạng DDXXX (ví dụ: DD001)',
  `mo_ta` varchar(255) NOT NULL COMMENT 'Mô tả địa điểm',
  `vi_tri` varchar(100) NOT NULL COMMENT 'Vị trí địa lý (ví dụ: tọa độ hoặc mô tả vị trí)',
  `ten_dia_diem` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'Tên địa điểm',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  PRIMARY KEY (`dia_diem_id`),
  UNIQUE KEY `ma_dia_diem` (`ma_dia_diem`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin địa điểm';

--
-- Dumping data for table `diadiem`
--

INSERT INTO `diadiem` (`dia_diem_id`, `ma_dia_diem`, `mo_ta`, `vi_tri`, `ten_dia_diem`, `thoi_gian_tao`, `thoi_gian_cap_nhat`) VALUES
(1, 'DD001', 'Hồ nước thơ mộng giữa lòng Đà Lạt', '11.9412, 108.4388', 'Hồ Xuân Hương', '2025-06-02 06:21:55', '2025-06-02 06:21:55'),
(2, 'DD002', 'Đồi chè xanh mướt, không khí trong lành', '11.8791, 108.5605', 'Đồi chè Cầu Đất', '2025-06-02 06:21:55', '2025-06-02 06:21:55'),
(3, 'DD003', 'Bãi biển đẹp với cát trắng mịn', '10.1759, 104.8151', 'Bãi Sao', '2025-06-02 06:21:55', '2025-06-02 06:21:55'),
(4, 'DD004', 'Khu vui chơi giải trí lớn nhất Phú Quốc', '10.2135, 103.9592', 'Vinpearl Phú Quốc', '2025-06-02 06:21:55', '2025-06-02 06:21:55'),
(5, 'DD005', 'Vịnh biển với nhiều đảo nhỏ', '12.2489, 109.1947', 'Vịnh Nha Phu', '2025-06-02 06:21:55', '2025-06-02 06:21:55'),
(6, 'DD006', 'Khu du lịch nổi tiếng với cáp treo dài nhất', '12.0075, 108.9876', 'Vinpearl Nha Trang', '2025-06-02 06:21:55', '2025-06-02 06:21:55'),
(7, 'DD007', 'Khu du lịch nổi tiếng với cáp treo và làng Pháp', '16.0245,108.1487', 'Bà Nà Hills', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(8, 'DD008', 'Quần thể núi đá vôi với hang động và chùa', '16.0036,108.2629', 'Ngũ Hành Sơn', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(9, 'DD009', 'Điểm cực Bắc Việt Nam tại Hà Giang', '23.3608,105.3094', 'Cột cờ Lũng Cú', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(10, 'DD010', 'Con đèo hùng vĩ với cảnh quan núi non', '23.1617,105.3447', 'Đèo Mã Pí Lèng', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(11, 'DD011', 'Khu vui chơi giải trí và nghỉ dưỡng', '12.2031,109.1978', 'Vinpearl Nha Trang', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(12, 'DD012', 'Bãi biển đẹp với cát trắng mịn', '10.1689,104.3507', 'Bãi Sao', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(13, 'DD013', 'Thác nước hùng vĩ giữa rừng thông Đà Lạt, nổi tiếng với hoạt động canyoning và cảnh quan tuyệt đẹp', '11.9017,108.4512', 'Thác Datanla', '2025-06-02 17:00:00', '2025-06-02 17:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `diem_danh`
--

DROP TABLE IF EXISTS `diem_danh`;
CREATE TABLE IF NOT EXISTS `diem_danh` (
  `diem_danh_id` int NOT NULL AUTO_INCREMENT,
  `dat_tour_id` int NOT NULL COMMENT 'ID đơn đặt tour',
  `nguoi_dung_id` int NOT NULL COMMENT 'ID người tham gia',
  `huong_dan_vien_id` int NOT NULL COMMENT 'ID hướng dẫn viên điểm danh',
  `ngay_diem_danh` date NOT NULL COMMENT 'Ngày điểm danh',
  `trang_thai` enum('CoMat','VangMat','CoPhep') NOT NULL DEFAULT 'VangMat' COMMENT 'Trạng thái điểm danh',
  `ghi_chu` text COMMENT 'Ghi chú về điểm danh',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  PRIMARY KEY (`diem_danh_id`),
  KEY `dat_tour_id` (`dat_tour_id`),
  KEY `nguoi_dung_id` (`nguoi_dung_id`),
  KEY `huong_dan_vien_id` (`huong_dan_vien_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng điểm danh người tham gia tour';

-- --------------------------------------------------------

--
-- Table structure for table `exclusions`
--

DROP TABLE IF EXISTS `exclusions`;
CREATE TABLE IF NOT EXISTS `exclusions` (
  `exclusion_id` int NOT NULL AUTO_INCREMENT,
  `tour_id` int NOT NULL COMMENT 'Tour liên kết với loại trừ',
  `noi_dung` text NOT NULL COMMENT 'Nội dung điều kiện loại trừ',
  `mo_ta` text NOT NULL COMMENT 'Mô tả các khoản không bao gồm trong tour',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  PRIMARY KEY (`exclusion_id`),
  KEY `tour_id` (`tour_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu các khoản loại trừ của tour';

--
-- Dumping data for table `exclusions`
--

INSERT INTO `exclusions` (`exclusion_id`, `tour_id`, `noi_dung`, `mo_ta`, `thoi_gian_tao`, `thoi_gian_cap_nhat`) VALUES
(4, 2, 'Chi phí lặn ngắm san hô', 'Phí lặn ngắm san hô hoặc các hoạt động biển ngoài chương trình.', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(5, 3, 'Chi phí di chuyển ngoài chương trình', 'Không bao gồm chi phí taxi, xe máy thuê, hoặc dịch vụ giặt là.', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(6, 3, 'Vé tham quan Vinpearl', 'Vé vào cổng Vinpearl Land không bao gồm trong giá tour.', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(7, 4, 'Chi phí cá nhân và đồ uống', 'Không bao gồm nước uống, rượu bia, và chi phí mua sắm cá nhân.', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(8, 4, 'Phí chụp ảnh tại điểm tham quan', 'Chi phí chụp ảnh chuyên nghiệp hoặc thuê trang phục dân tộc.', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(11, 8, 'Vé tham quan Bà Nà Hills và các hoạt động tự chọn', 'Vé cáp treo, trò chơi tại Bà Nà Hills, và team building bãi biển.', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(12, 8, 'Chi phí cá nhân, thuế VAT', 'Không bao gồm chi phí giặt là, nâng hạng phòng, và bồi dưỡng HDV.', '2025-06-02 17:00:00', '2025-06-02 17:00:00'),
(16, 1, 'Chi phí cá nhân và đồ uống', 'Không bao gồm nước uống, chi phí cá nhân như giặt là, điện thoại, mua sắm.', '2025-06-06 15:02:03', '2025-06-06 15:02:03'),
(17, 1, 'Vé vào cổng các địa điểm ngoài chương trình', 'Chi phí vào cổng các điểm tham quan không được đề cập trong chương trình tour.', '2025-06-06 15:02:03', '2025-06-06 15:02:03'),
(20, 1, 'Chi phí cá nhân và đồ uống', 'Không bao gồm nước uống, chi phí cá nhân như giặt là, điện thoại, mua sắm.', '2025-06-06 15:02:38', '2025-06-06 15:02:38'),
(21, 1, 'Vé vào cổng các địa điểm ngoài chương trình', 'Chi phí vào cổng các điểm tham quan không được đề cập trong chương trình tour.', '2025-06-06 15:02:38', '2025-06-06 15:02:38');

-- --------------------------------------------------------

--
-- Table structure for table `hoantien`
--

DROP TABLE IF EXISTS `hoantien`;
CREATE TABLE IF NOT EXISTS `hoantien` (
  `hoan_tien_id` int NOT NULL AUTO_INCREMENT,
  `dat_tour_id` int NOT NULL,
  `so_tien` decimal(10,2) NOT NULL COMMENT 'Số tiền hoàn lại (VNĐ)',
  `ly_do` text NOT NULL COMMENT 'Lý do hoàn tiền',
  `trang_thai` enum('DangXuLy','DaHoanThanh') NOT NULL DEFAULT 'DangXuLy' COMMENT 'Trạng thái hoàn tiền',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  `nguoi_cap_nhat` int DEFAULT NULL COMMENT 'Người thực hiện hoàn tiền',
  PRIMARY KEY (`hoan_tien_id`),
  KEY `nguoi_cap_nhat` (`nguoi_cap_nhat`),
  KEY `idx_hoantien_dat_tour_id` (`dat_tour_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin hoàn tiền';

--
-- Dumping data for table `hoantien`
--

INSERT INTO `hoantien` (`hoan_tien_id`, `dat_tour_id`, `so_tien`, `ly_do`, `trang_thai`, `thoi_gian_tao`, `thoi_gian_cap_nhat`, `nguoi_cap_nhat`) VALUES
(1, 1, 6000000.00, 'Hủy tour trước 48 giờ', 'DangXuLy', '2025-04-17 04:05:43', '2025-04-17 04:05:43', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `hotel_list`
--

DROP TABLE IF EXISTS `hotel_list`;
CREATE TABLE IF NOT EXISTS `hotel_list` (
  `hotel_id` int NOT NULL AUTO_INCREMENT,
  `ten_khach_san` varchar(200) NOT NULL COMMENT 'Tên khách sạn',
  `dia_chi` varchar(200) NOT NULL COMMENT 'Địa chỉ khách sạn',
  `mo_ta` text COMMENT 'Mô tả về khách sạn',
  `thoi_gian_tao` datetime DEFAULT NULL COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` datetime DEFAULT NULL COMMENT 'Thời gian cập nhật',
  `vi_tri` varchar(100) DEFAULT NULL COMMENT 'Vị trí của khách sạn (ví dụ: thành phố, khu vực)',
  PRIMARY KEY (`hotel_id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `hotel_list`
--

INSERT INTO `hotel_list` (`hotel_id`, `ten_khach_san`, `dia_chi`, `mo_ta`, `thoi_gian_tao`, `thoi_gian_cap_nhat`, `vi_tri`) VALUES
(1, 'NATURE Garden Hotel Dalat', '52 Luong The Vinh, Đà Lạt, Việt Nam', 'Khách sạn 3 sao với khu vườn, Wi-Fi miễn phí, và dịch vụ đưa đón sân bay. Gần Hồ Xuân Hương.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(2, 'Ana Mandara Villas Dalat', 'Le Lai, Đà Lạt, Việt Nam', 'Resort 5 sao với không gian biệt thự cổ, gần đồi chè và các điểm tham quan ngoại ô.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(3, 'Vinpearl Resort & Spa Phú Quốc', 'Bãi Dài, Phú Quốc, Việt Nam', 'Resort 5 sao với bãi biển riêng, gần Bãi Sao và làng chài Hàm Ninh.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(4, 'Sol by Meliá Phú Quốc', 'Dương Tơ, Phú Quốc, Việt Nam', 'Khách sạn 4 sao với hồ bơi vô cực, gần Vinpearl và suối Tranh.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(5, 'Novotel Phú Quốc Resort', 'Dương Tơ, Phú Quốc, Việt Nam', 'Resort 5 sao với không gian thoải mái, lý tưởng cho ngày tự do.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(6, 'Vinpearl Resort Nha Trang', 'Hòn Tre, Nha Trang, Việt Nam', 'Resort 5 sao trên đảo Hòn Tre, tích hợp công viên giải trí Vinpearl.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(7, 'Amiana Resort Nha Trang', 'Phạm Văn Đồng, Nha Trang, Việt Nam', 'Resort 5 sao với bãi biển riêng, gần vịnh Nha Phu.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(8, 'P’apiu Resort', 'Yên Minh, Hà Giang, Việt Nam', 'Resort boutique với cảnh quan núi non, gần cột cờ Lũng Cú.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(9, 'Hà Giang Historic Hotel', 'Đồng Văn, Hà Giang, Việt Nam', 'Khách sạn 3 sao với kiến trúc truyền thống, gần đèo Mã Pí Lèng.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(12, 'Moonlight Hotel Da Nang', '136-140 Phan Châu Trinh, Hải Châu, Đà Nẵng, Việt Nam', 'Khách sạn 3 sao với Wi-Fi miễn phí, gần Bà Nà Hills.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(13, 'Hyatt Regency Đà Nẵng', 'Ngũ Hành Sơn, Đà Nẵng, Việt Nam', 'Resort 5 sao với bãi biển riêng, gần Ngũ Hành Sơn.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL),
(14, 'Furama Resort Đà Nẵng', 'Võ Nguyên Giáp, Đà Nẵng, Việt Nam', 'Resort 5 sao với bãi biển Mỹ Khê, lý tưởng cho ngày tự do.', '2025-06-03 00:00:00', '2025-06-03 00:00:00', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `inclusion`
--

DROP TABLE IF EXISTS `inclusion`;
CREATE TABLE IF NOT EXISTS `inclusion` (
  `inclusion_id` int NOT NULL AUTO_INCREMENT,
  `inclusion_description` varchar(255) NOT NULL COMMENT 'Mô tả dịch vụ bao gồm (ví dụ: vé tham quan, bữa sáng)',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  PRIMARY KEY (`inclusion_id`),
  UNIQUE KEY `inclusion_description_unique` (`inclusion_description`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu các dịch vụ bao gồm của tour';

--
-- Dumping data for table `inclusion`
--

INSERT INTO `inclusion` (`inclusion_id`, `inclusion_description`, `thoi_gian_tao`) VALUES
(1, 'Lớp học nấu ăn Việt Nam', '2025-06-03 03:52:00'),
(2, 'Chuyến đi xe đạp ở vùng nông thôn', '2025-06-03 03:52:00'),
(3, 'Tour đi bộ thưởng thức ẩm thực đường phố', '2025-06-03 03:52:00'),
(4, 'Chuyến phiêu lưu lặn biển', '2025-06-03 03:52:00'),
(5, 'Hội thảo làm đèn lồng', '2025-06-03 03:52:00'),
(11, 'Chèo kayak ở vịnh Hạ Long', '2025-06-03 03:55:00'),
(12, 'Tham quan làng gốm', '2025-06-03 03:55:00'),
(13, 'Biểu diễn âm nhạc truyền thống', '2025-06-03 03:55:00'),
(14, 'Buổi tập yoga trên bãi biển', '2025-06-03 03:55:00'),
(15, 'Khám phá chợ địa phương', '2025-06-03 03:55:00');

-- --------------------------------------------------------

--
-- Table structure for table `itinerary`
--

DROP TABLE IF EXISTS `itinerary`;
CREATE TABLE IF NOT EXISTS `itinerary` (
  `itinerary_id` int NOT NULL AUTO_INCREMENT,
  `tour_id` int NOT NULL COMMENT 'Tour liên kết với lịch trình',
  `ngay` int NOT NULL COMMENT 'Ngày thứ mấy trong tour (1, 2, 3,...)',
  `tieu_de` varchar(200) NOT NULL COMMENT 'Tiêu đề lịch trình',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  `gio` time DEFAULT NULL COMMENT 'Giờ thực hiện hoạt động trong ngày',
  PRIMARY KEY (`itinerary_id`),
  KEY `tour_id` (`tour_id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin lịch trình của tour';

--
-- Dumping data for table `itinerary`
--

INSERT INTO `itinerary` (`itinerary_id`, `tour_id`, `ngay`, `tieu_de`, `thoi_gian_tao`, `thoi_gian_cap_nhat`, `gio`) VALUES
(1, 1, 1, 'Khám phá trung tâm Đà Lạt', '2025-06-02 17:00:00', '2025-06-06 05:50:44', '08:00:00'),
(2, 1, 2, 'Tham quan ngoại ô Đà Lạt', '2025-06-02 17:00:00', '2025-06-06 05:50:44', '14:00:00'),
(3, 2, 1, 'Khám phá bãi Sao và làng chài', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '08:30:00'),
(4, 2, 2, 'Tham quan Vinpearl và suối Tranh', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '14:00:00'),
(5, 2, 3, 'Tự do khám phá Phú Quốc', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '09:00:00'),
(6, 3, 1, 'Tham quan Vinpearl Nha Trang', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '10:00:00'),
(7, 3, 2, 'Khám phá vịnh Nha Phu', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '14:00:00'),
(8, 4, 1, 'Hành trình đến cột cờ Lũng Cú', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '07:00:00'),
(9, 4, 2, 'Khám phá đèo Mã Pí Lèng', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '13:00:00'),
(12, 8, 1, 'Tham quan Bà Nà Hills', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '09:00:00'),
(13, 8, 2, 'Khám phá Ngũ Hành Sơn', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '14:30:00'),
(14, 8, 3, 'Tự do tại bãi biển Mỹ Khê', '2025-06-02 17:00:00', '2025-06-06 09:39:07', '16:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `itinerary_diadiems`
--

DROP TABLE IF EXISTS `itinerary_diadiems`;
CREATE TABLE IF NOT EXISTS `itinerary_diadiems` (
  `itinerary_id` int NOT NULL,
  `dia_diem_id` int NOT NULL,
  PRIMARY KEY (`itinerary_id`,`dia_diem_id`),
  UNIQUE KEY `itinerary_diadiems_dia_diem_id_itinerary_id_unique` (`itinerary_id`,`dia_diem_id`),
  UNIQUE KEY `itinerary_diadiems_itinerary_id_dia_diem_id` (`itinerary_id`,`dia_diem_id`),
  KEY `dia_diem_id` (`dia_diem_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `itinerary_diadiems`
--

INSERT INTO `itinerary_diadiems` (`itinerary_id`, `dia_diem_id`) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 6),
(7, 7),
(12, 7),
(8, 8),
(13, 8),
(9, 9),
(1, 13);

-- --------------------------------------------------------

--
-- Table structure for table `lichsudattour`
--

DROP TABLE IF EXISTS `lichsudattour`;
CREATE TABLE IF NOT EXISTS `lichsudattour` (
  `lich_su_id` int NOT NULL AUTO_INCREMENT,
  `dat_tour_id` int NOT NULL,
  `nguoi_cap_nhat` int DEFAULT NULL COMMENT 'Người thực hiện chỉnh sửa',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian chỉnh sửa',
  `trang_thai_don` enum('ChoXuLy','DaXacNhan','DaHuy','DaHoanThanh') DEFAULT NULL COMMENT 'Trạng thái đơn hàng tại thời điểm chỉnh sửa',
  `trang_thai_thanh_toan` enum('DaThanhToan','ChuaThanhToan','DaHoanTien') DEFAULT NULL COMMENT 'Trạng thái thanh toán tại thời điểm chỉnh sửa',
  `ly_do` text COMMENT 'Lý do chỉnh sửa hoặc từ chối',
  PRIMARY KEY (`lich_su_id`),
  KEY `dat_tour_id` (`dat_tour_id`),
  KEY `nguoi_cap_nhat` (`nguoi_cap_nhat`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu lịch sử chỉnh sửa đơn đặt tour';

--
-- Dumping data for table `lichsudattour`
--

INSERT INTO `lichsudattour` (`lich_su_id`, `dat_tour_id`, `nguoi_cap_nhat`, `thoi_gian_cap_nhat`, `trang_thai_don`, `trang_thai_thanh_toan`, `ly_do`) VALUES
(1, 2, 1, '2025-04-17 04:05:43', 'DaXacNhan', 'DaThanhToan', 'Xác nhận đơn hàng bởi quản trị viên');

-- --------------------------------------------------------

--
-- Table structure for table `mediatour`
--

DROP TABLE IF EXISTS `mediatour`;
CREATE TABLE IF NOT EXISTS `mediatour` (
  `media_id` int NOT NULL AUTO_INCREMENT,
  `tour_id` int NOT NULL,
  `loai_media` enum('HinhAnh','Video') NOT NULL COMMENT 'Loại media: Hình ảnh hoặc Video',
  `url_media` varchar(255) NOT NULL COMMENT 'URL hoặc đường dẫn đến file',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  PRIMARY KEY (`media_id`),
  KEY `tour_id` (`tour_id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu trữ hình ảnh/video của tour';

--
-- Dumping data for table `mediatour`
--

INSERT INTO `mediatour` (`media_id`, `tour_id`, `loai_media`, `url_media`, `thoi_gian_tao`) VALUES
(1, 1, 'HinhAnh', '/uploads/da_lat3.jpeg', '2025-04-17 04:05:43'),
(2, 2, 'HinhAnh', '/uploads/Phu_Quoc_1.jpeg', '2025-05-31 02:14:22'),
(3, 3, 'HinhAnh', '/uploads/nha_trang_2.jpeg', '2025-04-17 04:05:43'),
(4, 4, 'HinhAnh', '/uploads/ha_giang_1.jpeg', '2025-05-31 02:15:26'),
(5, 1, 'HinhAnh', '/uploads/da_lat2.jpeg', '2025-06-01 09:23:14'),
(6, 1, 'HinhAnh', '/uploads/da_lat4.jpeg', '2025-06-01 09:59:25'),
(7, 1, 'HinhAnh', '/uploads/da_lat1.jpeg', '2025-06-01 10:00:35'),
(8, 2, 'HinhAnh', '/uploads/Phu_Quoc_2.jpeg', '2025-06-02 17:19:50'),
(9, 2, 'HinhAnh', '/uploads/Phu_Quoc_3.jpeg', '2025-06-02 17:19:50'),
(10, 8, 'HinhAnh', '/uploads/da_nang_1.jpeg', '2025-06-02 04:13:58'),
(11, 2, 'HinhAnh', '/uploads/Phu_Quoc_4.jpeg', '2025-06-02 17:19:50'),
(12, 3, 'HinhAnh', '/uploads/nha_trang_1.jpeg', '2025-06-02 17:22:55'),
(13, 3, 'HinhAnh', '/uploads/nha_trang_3.jpeg', '2025-06-02 17:22:55'),
(14, 3, 'HinhAnh', '/uploads/nha_trang_4.jpeg', '2025-06-02 17:23:32'),
(15, 4, 'HinhAnh', '/uploads/ha_giang_2.jpeg', '2025-06-02 17:24:21'),
(16, 4, 'HinhAnh', '/uploads/ha_giang_3.jpeg', '2025-06-02 17:24:21'),
(17, 4, 'HinhAnh', '/uploads/ha_giang_4.jpeg', '2025-06-02 17:25:01'),
(18, 8, 'HinhAnh', '/uploads/da_nang_3.jpeg', '2025-06-02 17:25:49'),
(19, 8, 'HinhAnh', '/uploads/da_nang_2.jpeg', '2025-06-02 17:25:49'),
(20, 8, 'HinhAnh', '/uploads/da_nang_4.jpeg', '2025-06-02 17:26:24');

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--

DROP TABLE IF EXISTS `messages`;
CREATE TABLE IF NOT EXISTS `messages` (
  `message_id` int NOT NULL AUTO_INCREMENT COMMENT 'ID của tin nhắn',
  `group_id` int NOT NULL COMMENT 'ID của nhóm chat',
  `sender_id` int NOT NULL COMMENT 'ID của người gửi (liên kết với nguoidung)',
  `content` text NOT NULL COMMENT 'Nội dung tin nhắn',
  `is_notification` tinyint(1) DEFAULT '0' COMMENT 'True nếu là thông báo từ hướng dẫn viên',
  `thoi_gian_gui` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian gửi',
  PRIMARY KEY (`message_id`),
  KEY `group_id` (`group_id`),
  KEY `sender_id` (`sender_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin tin nhắn';

--
-- Dumping data for table `messages`
--

INSERT INTO `messages` (`message_id`, `group_id`, `sender_id`, `content`, `is_notification`, `thoi_gian_gui`) VALUES
(1, 1, 2, 'Chào mọi người, mình là Nguyễn Văn A. Mong được đồng hành cùng các bạn!', 0, '2025-06-08 17:30:49'),
(2, 1, 4, 'Rất vui được tham gia tour này cùng mọi người!', 0, '2025-06-08 17:30:49'),
(3, 1, 5, 'Hello cả nhóm ^^', 0, '2025-06-08 17:30:49'),
(4, 1, 9, 'Chào các bạn, mình là hướng dẫn viên của tour Đà Lạt. Mọi thắc mắc cứ hỏi mình nhé!', 1, '2025-06-08 17:30:49'),
(5, 1, 9, 'Nhớ tập trung tại điểm xuất phát lúc 7:00 sáng ngày 26/06/2025 nhé!', 1, '2025-06-08 17:30:49'),
(6, 1, 9, 'd', 0, '2025-06-11 06:00:05'),
(7, 1, 9, 'Moi nguoi tap trung an trua luc 11:00 nha', 0, '2025-06-11 06:01:13');

-- --------------------------------------------------------

--
-- Table structure for table `ngay_khoi_hanh`
--

DROP TABLE IF EXISTS `ngay_khoi_hanh`;
CREATE TABLE IF NOT EXISTS `ngay_khoi_hanh` (
  `ngay_khoi_hanh_id` int NOT NULL AUTO_INCREMENT,
  `tour_id` int NOT NULL COMMENT 'Mã tour liên kết',
  `ngay_khoi_hanh` datetime NOT NULL COMMENT 'Ngày khởi hành của tour',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `ghi_chu` varchar(255) DEFAULT NULL COMMENT 'Ghi chú thêm nếu cần',
  PRIMARY KEY (`ngay_khoi_hanh_id`),
  KEY `tour_id` (`tour_id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu các ngày khởi hành theo từng tour';

--
-- Dumping data for table `ngay_khoi_hanh`
--

INSERT INTO `ngay_khoi_hanh` (`ngay_khoi_hanh_id`, `tour_id`, `ngay_khoi_hanh`, `thoi_gian_tao`, `ghi_chu`) VALUES
(1, 1, '2025-06-12 08:00:00', '2025-06-03 06:18:38', 'Đợt 1'),
(2, 1, '2025-07-10 08:00:00', '2025-06-03 06:18:38', 'Đợt 2'),
(3, 2, '2025-06-10 09:00:00', '2025-06-26 06:18:38', NULL),
(4, 3, '2025-06-01 07:00:00', '2025-06-03 06:18:38', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `nguoidung`
--

DROP TABLE IF EXISTS `nguoidung`;
CREATE TABLE IF NOT EXISTS `nguoidung` (
  `nguoi_dung_id` int NOT NULL AUTO_INCREMENT,
  `ten_dang_nhap` varchar(50) NOT NULL COMMENT 'Tên đăng nhập, duy nhất',
  `ho_ten` varchar(100) NOT NULL COMMENT 'Họ và tên',
  `email` varchar(100) NOT NULL COMMENT 'Email, duy nhất',
  `so_dien_thoai` varchar(15) NOT NULL COMMENT 'Số điện thoại, duy nhất',
  `mat_khau` varchar(255) DEFAULT NULL,
  `vai_tro` enum('KhachHang','Agency','QuanTriVien','HuongDanVien') NOT NULL DEFAULT 'KhachHang' COMMENT 'Vai trò: Khách hàng, Đại lý, Quản trị viên, Hướng dẫn viên',
  `trang_thai` enum('BinhThuong','BiKhoa') NOT NULL DEFAULT 'BinhThuong' COMMENT 'Trạng thái: Bình thường, Bị khóa',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  `nguoi_cap_nhat` int DEFAULT NULL COMMENT 'Người cập nhật (liên kết với nguoi_dung_id)',
  PRIMARY KEY (`nguoi_dung_id`),
  UNIQUE KEY `ten_dang_nhap` (`ten_dang_nhap`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `so_dien_thoai` (`so_dien_thoai`),
  KEY `nguoi_cap_nhat` (`nguoi_cap_nhat`),
  KEY `idx_nguoidung_email` (`email`),
  KEY `idx_nguoidung_so_dien_thoai` (`so_dien_thoai`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin người dùng';

--
-- Dumping data for table `nguoidung`
--

INSERT INTO `nguoidung` (`nguoi_dung_id`, `ten_dang_nhap`, `ho_ten`, `email`, `so_dien_thoai`, `mat_khau`, `vai_tro`, `trang_thai`, `thoi_gian_tao`, `thoi_gian_cap_nhat`, `nguoi_cap_nhat`) VALUES
(1, 'admin1', 'Quản Trị Viên 1', 'admin1@xai.com', '0901234567', 'hashed_password', 'QuanTriVien', 'BinhThuong', '2025-04-17 04:05:43', '2025-06-06 06:39:32', NULL),
(2, 'user1', 'Nguyễn Văn A', 'user1@xai.com', '0901234568', 'hashed_password', 'KhachHang', 'BinhThuong', '2025-04-17 04:05:43', '2025-04-17 04:05:43', NULL),
(3, 'employee', 'Trần Thị B', 'employee1@xai.com', '0901234569', 'hashed_password', 'HuongDanVien', 'BinhThuong', '2025-04-17 04:05:43', '2025-06-06 06:39:24', NULL),
(4, 'user2', 'Lê Văn B', 'user2@xai.com', '0901234570', 'hashed_password', 'KhachHang', 'BinhThuong', '2025-04-17 04:05:43', '2025-04-17 04:05:43', NULL),
(5, 'tuyen', 'tra thi ngoc tuyen', 'tuyen@gmail.com', '0223456789', '$2b$10$NdwYY2uSJTBfrj/cNQiW9..FBckcS2SxwjBy9DEOjvkrV8dL5kbrO', 'KhachHang', 'BinhThuong', '2025-05-29 07:58:49', '2025-05-29 07:58:49', NULL),
(6, 'admin', 'Administrator', 'admin@tourapp.com', '', '$2b$10$o4uyYCMLnZuo9ZDz7cskweWSgRh1JBfyU/KeLjEGlmvxc.Rn0txWu', 'QuanTriVien', 'BinhThuong', '2025-06-01 13:26:14', '2025-06-06 06:39:04', NULL),
(7, 'QTV', 'quantrivien', 'admin@gmail.com', '0123456795', 'admin123', 'QuanTriVien', 'BinhThuong', '2025-06-04 07:44:21', '2025-06-06 06:38:51', NULL),
(8, 'nam', 'Nguyen Van Nam', 'nam@gmail.com', '0123456876', '$2b$10$DpmlOXqq/bKVgM0iGc5mgOpyaB9fn/2w.1g7/hftVZBwRnv2/VLiG', 'KhachHang', 'BinhThuong', '2025-06-02 00:45:29', '2025-06-02 00:45:29', NULL),
(9, 'huongdanvien', 'huong dan vien', 'hdv@gmail.com', '032145689', '$2b$10$iUTeBYDi.FXhwHJ6vGxKWuhW7nBFlrYh6lTwH.ESC5QU8kEM2XDEa', 'HuongDanVien', 'BinhThuong', '2025-06-06 15:13:43', '2025-06-06 15:15:01', NULL),
(10, 'agency', 'Công Ty Du Lịch ABC', 'agency@example.com', '0912345678', '9fef29478216ca1675e9f435809a618fadd9f24f11b57d46f3cb4dddbee4d67e', 'Agency', 'BinhThuong', '2025-06-06 20:00:00', '2025-06-06 20:00:00', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `phanhoidanhgia`
--

DROP TABLE IF EXISTS `phanhoidanhgia`;
CREATE TABLE IF NOT EXISTS `phanhoidanhgia` (
  `phan_hoi_id` int NOT NULL AUTO_INCREMENT,
  `danh_gia_id` int NOT NULL,
  `nhan_vien_id` int NOT NULL COMMENT 'Nhân viên phản hồi',
  `noi_dung_phan_hoi` text NOT NULL COMMENT 'Nội dung phản hồi',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian phản hồi',
  PRIMARY KEY (`phan_hoi_id`),
  KEY `danh_gia_id` (`danh_gia_id`),
  KEY `nhan_vien_id` (`nhan_vien_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu trữ phản hồi của nhân viên cho đánh giá';

--
-- Dumping data for table `phanhoidanhgia`
--

INSERT INTO `phanhoidanhgia` (`phan_hoi_id`, `danh_gia_id`, `nhan_vien_id`, `noi_dung_phan_hoi`, `thoi_gian_tao`) VALUES
(1, 1, 3, 'Cảm ơn bạn đã đánh giá! Chúng tôi rất vui được phục vụ.', '2025-04-17 04:05:43'),
(2, 2, 3, 'Cảm ơn ý kiến của bạn, chúng tôi sẽ điều chỉnh lịch trình.', '2025-04-17 04:05:43');

-- --------------------------------------------------------

--
-- Table structure for table `phan_cong_tour`
--

DROP TABLE IF EXISTS `phan_cong_tour`;
CREATE TABLE IF NOT EXISTS `phan_cong_tour` (
  `phan_cong_id` int NOT NULL AUTO_INCREMENT,
  `tour_id` int NOT NULL COMMENT 'ID của tour',
  `huong_dan_vien_id` int NOT NULL COMMENT 'ID của hướng dẫn viên (liên kết với nguoi_dung_id)',
  `trang_thai` enum('ChuaNhan','DaNhan','HoanThanh') NOT NULL DEFAULT 'ChuaNhan' COMMENT 'Trạng thái phân công',
  `ghi_chu` text COMMENT 'Ghi chú (tùy chọn)',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  `ngay_khoi_hanh_id` int NOT NULL,
  PRIMARY KEY (`phan_cong_id`),
  KEY `tour_id` (`tour_id`),
  KEY `huong_dan_vien_id` (`huong_dan_vien_id`),
  KEY `fk_phancong_ngaykhoihanh` (`ngay_khoi_hanh_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin phân công tour cho hướng dẫn viên';

--
-- Dumping data for table `phan_cong_tour`
--

INSERT INTO `phan_cong_tour` (`phan_cong_id`, `tour_id`, `huong_dan_vien_id`, `trang_thai`, `ghi_chu`, `thoi_gian_tao`, `thoi_gian_cap_nhat`, `ngay_khoi_hanh_id`) VALUES
(2, 1, 3, 'DaNhan', 'Ghi chú thêm', '2025-06-06 16:50:05', '2025-06-09 06:32:16', 1),
(6, 1, 9, 'DaNhan', 'ghi chú', '2025-06-07 02:32:22', '2025-06-09 06:32:16', 1),
(7, 2, 9, 'DaNhan', 'Đang thực hiện tour Phú Quốc', '2025-06-09 05:55:34', '2025-06-09 06:36:57', 2),
(8, 3, 9, 'HoanThanh', 'Đã hoàn thành tour Nha Trang', '2025-06-09 05:56:50', '2025-06-09 06:32:16', 4);

-- --------------------------------------------------------

--
-- Table structure for table `thanhtoan`
--

DROP TABLE IF EXISTS `thanhtoan`;
CREATE TABLE IF NOT EXISTS `thanhtoan` (
  `thanh_toan_id` int NOT NULL AUTO_INCREMENT,
  `dat_tour_id` int NOT NULL,
  `txn_ref` varchar(50) DEFAULT NULL COMMENT 'Mã giao dịch VNPay',
  `so_tien` decimal(10,2) NOT NULL COMMENT 'Số tiền thanh toán (VNĐ)',
  `ngay_thanh_toan` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Ngày thanh toán',
  `phuong_thuc` enum('MoMo','ZaloPay','ChuyenKhoan','VNPay') NOT NULL COMMENT 'Phương thức thanh toán',
  `trang_thai` enum('ThanhCong','ThatBai','ChoXuLy') NOT NULL DEFAULT 'ChoXuLy' COMMENT 'Trạng thái thanh toán',
  `thong_bao_loi` varchar(255) DEFAULT NULL COMMENT 'Thông tin lỗi nếu thanh toán thất bại',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  `nguoi_cap_nhat` int DEFAULT NULL COMMENT 'Người cập nhật (liên kết với nguoi_dung_id)',
  PRIMARY KEY (`thanh_toan_id`),
  KEY `nguoi_cap_nhat` (`nguoi_cap_nhat`),
  KEY `idx_thanhtoan_dat_tour_id` (`dat_tour_id`)
) ENGINE=InnoDB AUTO_INCREMENT=71 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin thanh toán';

--
-- Dumping data for table `thanhtoan`
--

INSERT INTO `thanhtoan` (`thanh_toan_id`, `dat_tour_id`, `txn_ref`, `so_tien`, `ngay_thanh_toan`, `phuong_thuc`, `trang_thai`, `thong_bao_loi`, `thoi_gian_tao`, `thoi_gian_cap_nhat`, `nguoi_cap_nhat`) VALUES
(1, 1, NULL, 7500000.00, '2025-04-17 04:05:43', 'MoMo', 'ChoXuLy', NULL, '2025-04-17 04:05:43', '2025-04-17 04:05:43', NULL),
(2, 2, NULL, 15000000.00, '2025-04-17 04:05:43', 'ZaloPay', 'ThanhCong', NULL, '2025-04-17 04:05:43', '2025-04-17 04:05:43', NULL),
(3, 3, NULL, 10000000.00, '2025-04-17 04:05:43', 'ChuyenKhoan', 'ThanhCong', NULL, '2025-04-17 04:05:43', '2025-04-17 04:05:43', NULL),
(4, 83, 'TOUR_83_1748611278829', 7500000.00, '2025-05-30 13:21:18', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 13:21:18', '2025-05-30 13:21:18', NULL),
(5, 84, 'TOUR_84_1748611481161', 7500000.00, '2025-05-30 13:24:41', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 13:24:41', '2025-05-30 13:24:41', NULL),
(6, 85, 'TOUR_85_1748611870180', 7500000.00, '2025-05-30 13:31:10', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 13:31:10', '2025-05-30 13:31:10', NULL),
(7, 86, 'TOUR_86_1748613976584', 7500000.00, '2025-05-30 14:06:16', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 14:06:16', '2025-05-30 14:06:16', NULL),
(8, 87, 'TOUR_87_1748614570976', 7500000.00, '2025-05-30 14:16:10', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 14:16:10', '2025-05-30 14:16:10', NULL),
(9, 88, 'TOUR_88_1748614606963', 7500000.00, '2025-05-30 14:16:46', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 14:16:46', '2025-05-30 14:16:46', NULL),
(10, 89, 'TOUR_89_1748614689316', 7500000.00, '2025-05-30 14:18:09', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 14:18:09', '2025-05-30 14:18:09', NULL),
(11, 90, 'TOUR_90_1748614819682', 7500000.00, '2025-05-30 14:20:19', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 14:20:19', '2025-05-30 14:20:19', NULL),
(12, 91, 'TOUR_91_1748615119698', 7500000.00, '2025-05-30 14:25:19', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 14:25:19', '2025-05-30 14:25:19', NULL),
(13, 92, 'TOUR_92_1748615299023', 7500000.00, '2025-05-30 14:28:19', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 14:28:19', '2025-05-30 14:28:19', NULL),
(14, 93, 'TOUR_93_1748615325669', 7500000.00, '2025-05-30 14:28:45', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 14:28:45', '2025-05-30 14:28:45', NULL),
(15, 94, 'TOUR_94_1748616045554', 7500000.00, '2025-05-30 14:40:45', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 14:40:45', '2025-05-30 14:40:45', NULL),
(17, 113, '113', 2.50, '2025-05-30 15:29:42', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 15:29:42', '2025-05-30 15:29:42', NULL),
(18, 114, '114', 2.50, '2025-05-30 15:30:25', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 15:30:25', '2025-05-30 15:30:25', NULL),
(19, 115, '115', 2.50, '2025-05-30 15:30:37', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 15:30:37', '2025-05-30 15:30:37', NULL),
(20, 116, '116', 2500000.00, '2025-05-30 15:30:59', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 15:30:59', '2025-05-30 15:30:59', NULL),
(21, 117, '117', 2500000.00, '2025-05-30 15:32:57', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 15:32:57', '2025-05-30 15:32:57', NULL),
(22, 118, '118', 2500000.00, '2025-05-30 15:34:35', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 15:34:35', '2025-05-30 15:34:35', NULL),
(23, 119, '119', 2500000.00, '2025-05-30 15:36:29', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 15:36:29', '2025-05-30 15:36:29', NULL),
(24, 120, '120', 2500000.00, '2025-05-30 15:48:01', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 15:48:01', '2025-05-30 15:48:01', NULL),
(25, 121, '121', 2500000.00, '2025-05-30 17:54:09', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 17:54:09', '2025-05-30 17:54:09', NULL),
(26, 122, '122', 2500000.00, '2025-05-30 18:03:18', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 18:03:18', '2025-05-30 18:03:18', NULL),
(27, 123, '123', 2500000.00, '2025-05-30 18:43:27', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 18:43:27', '2025-05-30 18:43:27', NULL),
(28, 124, '124', 2500000.00, '2025-05-30 18:50:45', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 18:50:45', '2025-05-30 18:50:45', NULL),
(29, 125, '125', 2500000.00, '2025-05-30 18:54:41', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 18:54:41', '2025-05-30 18:54:41', NULL),
(30, 126, '126', 2500000.00, '2025-05-30 18:58:35', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 18:58:35', '2025-05-30 18:58:35', NULL),
(31, 127, '127', 2500000.00, '2025-05-30 19:46:39', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 19:46:39', '2025-05-30 19:46:39', NULL),
(32, 128, '128', 2500000.00, '2025-05-30 20:00:15', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 20:00:15', '2025-05-30 20:00:15', NULL),
(33, 129, '129', 2500000.00, '2025-05-30 20:10:55', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 20:10:55', '2025-05-30 20:10:55', NULL),
(34, 130, '130', 2500000.00, '2025-05-30 20:15:32', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 20:15:32', '2025-05-30 20:15:32', NULL),
(35, 131, '131', 2500000.00, '2025-05-30 20:19:17', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 20:19:17', '2025-05-30 20:19:17', NULL),
(36, 132, '132', 2500000.00, '2025-05-30 20:20:32', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 20:20:32', '2025-05-30 20:20:32', NULL),
(37, 133, '133', 2500000.00, '2025-05-30 20:29:39', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 20:29:39', '2025-05-30 20:29:39', NULL),
(38, 134, '134', 1500000.00, '2025-05-30 20:33:14', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 20:33:14', '2025-05-30 20:33:14', NULL),
(39, 135, '135', 1500000.00, '2025-05-30 20:43:27', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 20:43:27', '2025-05-30 20:43:27', NULL),
(40, 136, '136', 2000000.00, '2025-05-30 20:55:49', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 20:55:49', '2025-05-30 20:55:49', NULL),
(41, 137, '137', 1500000.00, '2025-05-30 21:12:09', 'VNPay', 'ChoXuLy', NULL, '2025-05-30 21:12:09', '2025-05-30 21:12:09', NULL),
(42, 138, '138', 1500000.00, '2025-05-31 02:28:29', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:28:29', '2025-05-31 02:28:29', NULL),
(43, 139, '139', 1500000.00, '2025-05-31 02:29:02', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:29:02', '2025-05-31 02:29:02', NULL),
(44, 140, '140', 1500000.00, '2025-05-31 02:31:22', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:31:22', '2025-05-31 02:31:22', NULL),
(45, 141, '141', 1500000.00, '2025-05-31 02:32:57', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:32:57', '2025-05-31 02:32:57', NULL),
(46, 142, '142', 1500000.00, '2025-05-31 02:35:46', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:35:46', '2025-05-31 02:35:46', NULL),
(47, 143, '143', 1500000.00, '2025-05-31 02:37:11', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:37:11', '2025-05-31 02:37:11', NULL),
(48, 144, '144', 1500000.00, '2025-05-31 02:37:42', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:37:42', '2025-05-31 02:37:42', NULL),
(49, 145, '145', 1500000.00, '2025-05-31 02:47:46', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:47:46', '2025-05-31 02:47:46', NULL),
(50, 146, '146', 3000000.00, '2025-05-31 02:48:42', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:48:42', '2025-05-31 02:48:42', NULL),
(51, 147, '147', 3000000.00, '2025-05-31 02:50:53', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:50:53', '2025-05-31 02:50:53', NULL),
(52, 148, '148', 3000000.00, '2025-05-31 02:54:42', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:54:42', '2025-05-31 02:54:42', NULL),
(53, 149, '149', 3000000.00, '2025-05-31 02:54:50', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 02:54:50', '2025-05-31 02:54:50', NULL),
(54, 150, '150', 5000000.00, '2025-05-31 03:23:10', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 03:23:10', '2025-05-31 03:23:10', NULL),
(55, 151, '151', 5000000.00, '2025-05-31 03:23:24', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 03:23:24', '2025-05-31 03:23:24', NULL),
(56, 152, '152', 4000000.00, '2025-05-31 03:30:20', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 03:30:20', '2025-05-31 03:30:20', NULL),
(57, 153, '153', 29500000.00, '2025-05-31 03:32:38', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 03:32:38', '2025-05-31 03:32:38', NULL),
(58, 154, '154', 4000000.00, '2025-05-31 03:43:01', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 03:43:01', '2025-05-31 03:43:01', NULL),
(59, 155, '155', 29500000.00, '2025-05-31 03:45:49', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 03:45:49', '2025-05-31 03:45:49', NULL),
(60, 156, '156', 29500000.00, '2025-05-31 03:53:19', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 03:53:19', '2025-05-31 03:53:19', NULL),
(61, 157, '157', 3000000.00, '2025-05-31 03:57:39', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 03:57:39', '2025-05-31 03:57:39', NULL),
(62, 158, '158', 3000000.00, '2025-05-31 04:06:05', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 04:06:05', '2025-05-31 04:06:05', NULL),
(63, 159, '159', 5000000.00, '2025-05-31 04:07:57', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 04:07:57', '2025-05-31 04:07:57', NULL),
(64, 160, '160', 4000000.00, '2025-05-31 04:09:51', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 04:09:51', '2025-05-31 04:09:51', NULL),
(65, 161, '161', 5000000.00, '2025-05-31 04:14:10', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 04:14:10', '2025-05-31 04:14:10', NULL),
(66, 162, '162', 3000000.00, '2025-05-31 04:15:42', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 04:15:42', '2025-05-31 04:15:42', NULL),
(67, 163, '163', 3000000.00, '2025-05-31 04:18:45', 'VNPay', 'ChoXuLy', NULL, '2025-05-31 04:18:45', '2025-05-31 04:18:45', NULL),
(68, 164, '164', 3000000.00, '2025-06-02 00:42:02', 'VNPay', 'ChoXuLy', NULL, '2025-06-02 00:42:02', '2025-06-02 00:42:02', NULL),
(69, 165, '165', 4500000.00, '2025-06-05 04:51:12', 'VNPay', 'ChoXuLy', NULL, '2025-06-05 04:51:12', '2025-06-05 04:51:12', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `thongbao`
--

DROP TABLE IF EXISTS `thongbao`;
CREATE TABLE IF NOT EXISTS `thongbao` (
  `thong_bao_id` int NOT NULL AUTO_INCREMENT,
  `tieu_de` varchar(50) NOT NULL COMMENT 'Tiêu đề thông báo, tối đa 50 ký tự',
  `mo_ta` varchar(500) NOT NULL COMMENT 'Mô tả thông báo, tối đa 500 ký tự',
  `lien_ket` varchar(255) DEFAULT NULL COMMENT 'Đường dẫn liên quan (tùy chọn)',
  `trang_thai` enum('Nhap','DaGui') NOT NULL DEFAULT 'Nhap' COMMENT 'Trạng thái: Nháp, Đã gửi',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `nguoi_tao` int NOT NULL COMMENT 'Người tạo thông báo',
  `thoi_gian_het_han` timestamp NULL DEFAULT NULL COMMENT 'Thời gian hết hạn (7 ngày sau khi gửi)',
  `da_het_han` tinyint(1) DEFAULT '0' COMMENT 'Trạng thái hết hạn',
  PRIMARY KEY (`thong_bao_id`),
  KEY `nguoi_tao` (`nguoi_tao`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin thông báo';

--
-- Dumping data for table `thongbao`
--

INSERT INTO `thongbao` (`thong_bao_id`, `tieu_de`, `mo_ta`, `lien_ket`, `trang_thai`, `thoi_gian_tao`, `nguoi_tao`, `thoi_gian_het_han`, `da_het_han`) VALUES
(1, 'Khuyến mãi tháng 5', 'Giảm 10% cho tất cả tour Đà Lạt', NULL, 'Nhap', '2025-04-17 04:05:43', 1, NULL, 0),
(2, 'Thông báo mới', 'Tour Phú Quốc mở bán từ 1/6', NULL, 'DaGui', '2025-04-17 04:05:43', 1, NULL, 0),
(3, 'Cập nhật lịch trình', 'Tour Nha Trang có thêm điểm tham quan mới', NULL, 'Nhap', '2025-04-17 04:05:43', 1, NULL, 0);

-- --------------------------------------------------------

--
-- Table structure for table `tourdulich`
--

DROP TABLE IF EXISTS `tourdulich`;
CREATE TABLE IF NOT EXISTS `tourdulich` (
  `tour_id` int NOT NULL AUTO_INCREMENT,
  `ma_tour` varchar(4) NOT NULL COMMENT 'Mã tour, định dạng TXXX (ví dụ: T001)',
  `ten_tour` varchar(100) NOT NULL COMMENT 'Tên tour',
  `diem_khoi_hanh` varchar(100) NOT NULL COMMENT 'Điểm khởi hành',
  `diem_den` varchar(100) NOT NULL COMMENT 'Điểm đến',
  `gia` decimal(10,2) NOT NULL COMMENT 'Giá tour (VNĐ)',
  `so_luong_toi_thieu` int NOT NULL COMMENT 'Số lượng tối thiểu',
  `so_luong_toi_da` int NOT NULL COMMENT 'Số lượng tối đa',
  `mo_ta` text NOT NULL COMMENT 'Mô tả chi tiết tour',
  `nhom_tour` enum('GiaDinh','PhieuLuu','NghiDuong','GiaoDuc','TheoMua') NOT NULL COMMENT 'Nhóm tour',
  `trang_thai` enum('Mo','Day','Huy','ChoDuyet','HoanThanh') NOT NULL DEFAULT 'ChoDuyet' COMMENT 'Trạng thái tour',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  `thoi_gian_cap_nhat` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật',
  `nguoi_cap_nhat` int DEFAULT NULL COMMENT 'Người cập nhật (liên kết với nguoi_dung_id)',
  `ngay_ket_thuc` datetime DEFAULT NULL COMMENT 'Ngày kết thúc tour',
  `ngay_khoi_hanh_id` int DEFAULT NULL COMMENT 'ID ngày khởi hành chính',
  `agency_id` int DEFAULT NULL COMMENT 'ID của đại lý tạo tour',
  PRIMARY KEY (`tour_id`),
  UNIQUE KEY `ma_tour` (`ma_tour`),
  UNIQUE KEY `tourdulich_ma_tour` (`ma_tour`),
  KEY `nguoi_cap_nhat` (`nguoi_cap_nhat`),
  KEY `idx_tour_code` (`ma_tour`),
  KEY `fk_tourdulich_ngay_khoi_hanh` (`ngay_khoi_hanh_id`),
  KEY `tourdulich_ibfk_2` (`agency_id`)
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng lưu thông tin tour du lịch';

--
-- Dumping data for table `tourdulich`
--

INSERT INTO `tourdulich` (`tour_id`, `ma_tour`, `ten_tour`, `diem_khoi_hanh`, `diem_den`, `gia`, `so_luong_toi_thieu`, `so_luong_toi_da`, `mo_ta`, `nhom_tour`, `trang_thai`, `thoi_gian_tao`, `thoi_gian_cap_nhat`, `nguoi_cap_nhat`, `ngay_ket_thuc`, `ngay_khoi_hanh_id`, `agency_id`) VALUES
(1, 'T001', 'Tour Đà Lạt 3N2Đ', 'TP.HCM', 'Đà Lạt', 3000000.00, 10, 20, 'Khám phá Đà Lạt thơ mộng trong 3 ngày 2 đêm! Tham quan Hồ Xuân Hương lấp lánh, đồi chè Cầu Đất xanh mướt, và Thung Lũng Tình Yêu ngập hoa. Trải nghiệm chợ đêm sôi động, thưởng thức cà phê sáng trong không khí se lạnh, và khám phá văn hóa cồng chiêng Tây Nguyên. Hành trình mang đến kỳ nghỉ thư giãn, lý tưởng cho gia đình và bạn bè.', 'GiaDinh', 'Huy', '2025-04-17 04:05:43', '2025-06-04 19:25:37', NULL, '2025-05-29 18:00:00', 1, NULL),
(2, 'T002', 'Tour Phú Quốc 4N3Đ', 'Hà Nội', 'Phú Quốc', 5000000.00, 15, 30, 'Tham gia hành trình 4 ngày 3 đêm đến Phú Quốc, hòn đảo ngọc tuyệt đẹp! Thư giãn tại Bãi Sao cát trắng mịn, khám phá làng chài Hàm Ninh mộc mạc, và vui chơi tại Vinpearl Land sôi động. Thưởng thức hải sản tươi ngon, lặn ngắm san hô, và trải nghiệm hoàng hôn rực rỡ. Tour phiêu lưu này hứa hẹn mang lại những kỷ niệm khó quên!', 'PhieuLuu', 'Huy', '2025-04-17 04:05:43', '2025-06-04 18:47:41', NULL, '2025-06-23 17:00:00', 3, NULL),
(3, 'T003', 'Tour Nha Trang 3N2Đ', 'Đà Nẵng', 'Nha Trang', 4000000.00, 8, 25, 'Khám phá Nha Trang trong 3 ngày 2 đêm đầy thú vị! Tham quan Vinpearl Land với các trò chơi hấp dẫn, ngắm cảnh vịnh Nha Phu thơ mộng, và thư giãn tại bãi biển Dốc Lết. Trải nghiệm lặn biển ngắm san hô, thưởng thức đặc sản hải sản, và khám phá văn hóa Chăm tại tháp Bà Ponagar. Hành trình nghỉ dưỡng hoàn hảo cho mọi du khách yêu biển!', 'NghiDuong', 'Huy', '2025-04-17 04:05:43', '2025-06-04 18:47:10', NULL, '2025-07-03 16:00:00', 4, NULL),
(4, 'T004', 'Tour Hà Giang 3N2Đ', 'Tp.HCM', 'Hà Giang', 29500000.00, 1, 2, 'Hành trình 3 ngày 2 đêm đến Hà Giang đưa bạn chạm đến cực Bắc Việt Nam! Khám phá cột cờ Lũng Cú hùng vĩ, chiêm ngưỡng đèo Mã Pí Lèng ngoạn mục, và ghé chợ phiên Đồng Văn đầy màu sắc. Trải nghiệm văn hóa dân tộc H’Mông, thưởng thức thắng cố, và ngắm hoa tam giác mạch. Tour dành cho những tâm hồn yêu thiên nhiên và phiêu lưu!', 'GiaDinh', 'Huy', '2025-05-31 02:10:59', '2025-06-08 23:10:46', NULL, '2025-05-27 09:10:59', 4, NULL),
(8, 'T008', 'Tour Đà Nẵng 4N3Đ', 'TP.HCM', 'Đà Nẵng', 3500000.00, 5, 20, 'Khám phá Đà Nẵng trong 4 ngày 3 đêm đầy thư giãn! Tham quan Bà Nà Hills với làng Pháp cổ kính, chiêm ngưỡng Ngũ Hành Sơn độc đáo, và tận hưởng bãi biển Mỹ Khê xanh mát. Trải nghiệm cầu Rồng phun lửa, thưởng thức đặc sản miền Trung, và tự do mua sắm tại chợ Hàn. Tour nghỉ dưỡng lý tưởng cho gia đình và nhóm bạn!', 'NghiDuong', 'Huy', '2025-06-02 02:29:00', '2025-06-08 23:10:57', NULL, '2025-07-03 11:00:00', 4, NULL);

--
-- Triggers `tourdulich`
--
DROP TRIGGER IF EXISTS `after_tour_confirmed`;
DELIMITER $$
CREATE TRIGGER `after_tour_confirmed` AFTER UPDATE ON `tourdulich` FOR EACH ROW BEGIN
  IF NEW.trang_thai = 'Mo' AND OLD.trang_thai != 'Mo' THEN
    INSERT INTO `chat_groups` (`tour_id`, `group_name`)
    SELECT NEW.tour_id, CONCAT(NEW.ten_tour, ' - ', DATE_FORMAT(NEW.ngay_khoi_hanh_id, '%d/%m/%Y'))
    FROM `tourdulich` WHERE tour_id = NEW.tour_id;
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `tour_diadiem`
--

DROP TABLE IF EXISTS `tour_diadiem`;
CREATE TABLE IF NOT EXISTS `tour_diadiem` (
  `tour_diadiem_id` int NOT NULL AUTO_INCREMENT,
  `tour_id` int NOT NULL COMMENT 'ID của tour',
  `dia_diem_id` int NOT NULL COMMENT 'ID của địa điểm',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  PRIMARY KEY (`tour_diadiem_id`),
  UNIQUE KEY `tour_dia_diem_unique` (`tour_id`,`dia_diem_id`),
  KEY `tour_id` (`tour_id`),
  KEY `dia_diem_id` (`dia_diem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=47 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng liên kết giữa tour và địa điểm';

--
-- Dumping data for table `tour_diadiem`
--

INSERT INTO `tour_diadiem` (`tour_diadiem_id`, `tour_id`, `dia_diem_id`, `thoi_gian_tao`) VALUES
(1, 1, 1, '2025-06-02 17:00:00'),
(2, 1, 2, '2025-06-02 17:00:00'),
(3, 2, 12, '2025-06-02 17:00:00'),
(4, 2, 4, '2025-06-02 17:00:00'),
(5, 3, 11, '2025-06-02 17:00:00'),
(6, 3, 5, '2025-06-02 17:00:00'),
(7, 4, 9, '2025-06-02 17:00:00'),
(8, 4, 10, '2025-06-02 17:00:00'),
(11, 8, 7, '2025-06-02 17:00:00'),
(12, 8, 8, '2025-06-02 17:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `tour_hotel`
--

DROP TABLE IF EXISTS `tour_hotel`;
CREATE TABLE IF NOT EXISTS `tour_hotel` (
  `tour_hotel_id` int NOT NULL AUTO_INCREMENT,
  `tour_id` int NOT NULL COMMENT 'ID của tour',
  `hotel_id` int NOT NULL COMMENT 'ID của khách sạn',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  PRIMARY KEY (`tour_hotel_id`),
  UNIQUE KEY `tour_hotel_unique` (`tour_id`,`hotel_id`),
  KEY `tour_id` (`tour_id`),
  KEY `hotel_id` (`hotel_id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng liên kết giữa tour và khách sạn';

--
-- Dumping data for table `tour_hotel`
--

INSERT INTO `tour_hotel` (`tour_hotel_id`, `tour_id`, `hotel_id`, `thoi_gian_tao`) VALUES
(1, 1, 1, '2025-06-03 01:43:00'),
(2, 1, 2, '2025-06-03 01:43:00'),
(3, 2, 3, '2025-06-03 01:43:00'),
(4, 2, 4, '2025-06-03 01:43:00'),
(5, 3, 5, '2025-06-03 01:43:00'),
(6, 4, 6, '2025-06-03 01:43:00'),
(7, 8, 7, '2025-06-03 01:43:00');

-- --------------------------------------------------------

--
-- Table structure for table `tour_inclusion`
--

DROP TABLE IF EXISTS `tour_inclusion`;
CREATE TABLE IF NOT EXISTS `tour_inclusion` (
  `tour_inclusion_id` int NOT NULL AUTO_INCREMENT,
  `tour_id` int NOT NULL COMMENT 'ID của tour',
  `inclusion_id` int NOT NULL COMMENT 'ID của dịch vụ bao gồm',
  `thoi_gian_tao` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo',
  PRIMARY KEY (`tour_inclusion_id`),
  UNIQUE KEY `tour_inclusion_unique` (`tour_id`,`inclusion_id`),
  KEY `tour_id` (`tour_id`),
  KEY `inclusion_id` (`inclusion_id`)
) ENGINE=InnoDB AUTO_INCREMENT=56 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bảng liên kết giữa tour và dịch vụ bao gồm';

--
-- Dumping data for table `tour_inclusion`
--

INSERT INTO `tour_inclusion` (`tour_inclusion_id`, `tour_id`, `inclusion_id`, `thoi_gian_tao`) VALUES
(23, 1, 13, '2025-06-03 03:55:00'),
(24, 1, 15, '2025-06-03 03:55:00'),
(25, 2, 13, '2025-06-03 03:55:00'),
(26, 2, 15, '2025-06-03 03:55:00'),
(27, 3, 14, '2025-06-03 03:55:00'),
(28, 8, 14, '2025-06-03 03:55:00'),
(29, 8, 15, '2025-06-03 03:55:00');

--
-- Constraints for dumped tables
--

--
-- Constraints for table `agency`
--
ALTER TABLE `agency`
  ADD CONSTRAINT `agency_ibfk_1` FOREIGN KEY (`nguoi_dung_id`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `agency_ibfk_2` FOREIGN KEY (`nguoi_cap_nhat`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE SET NULL;

--
-- Constraints for table `chat_groups`
--
ALTER TABLE `chat_groups`
  ADD CONSTRAINT `chat_groups_ibfk_1` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE;

--
-- Constraints for table `danhgia`
--
ALTER TABLE `danhgia`
  ADD CONSTRAINT `danhgia_ibfk_1` FOREIGN KEY (`dat_tour_id`) REFERENCES `dattour` (`dat_tour_id`) ON DELETE CASCADE;

--
-- Constraints for table `dattour`
--
ALTER TABLE `dattour`
  ADD CONSTRAINT `dattour_ibfk_1` FOREIGN KEY (`nguoi_dung_id`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `dattour_ibfk_2` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `dattour_ibfk_3` FOREIGN KEY (`nguoi_cap_nhat`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE SET NULL;

--
-- Constraints for table `diem_danh`
--
ALTER TABLE `diem_danh`
  ADD CONSTRAINT `diem_danh_ibfk_1` FOREIGN KEY (`dat_tour_id`) REFERENCES `dattour` (`dat_tour_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `diem_danh_ibfk_2` FOREIGN KEY (`nguoi_dung_id`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `diem_danh_ibfk_3` FOREIGN KEY (`huong_dan_vien_id`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE CASCADE;

--
-- Constraints for table `exclusions`
--
ALTER TABLE `exclusions`
  ADD CONSTRAINT `exclusions_ibfk_1` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE;

--
-- Constraints for table `hoantien`
--
ALTER TABLE `hoantien`
  ADD CONSTRAINT `hoantien_ibfk_1` FOREIGN KEY (`dat_tour_id`) REFERENCES `dattour` (`dat_tour_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `hoantien_ibfk_2` FOREIGN KEY (`nguoi_cap_nhat`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE SET NULL;

--
-- Constraints for table `itinerary`
--
ALTER TABLE `itinerary`
  ADD CONSTRAINT `itinerary_ibfk_1` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE;

--
-- Constraints for table `itinerary_diadiems`
--
ALTER TABLE `itinerary_diadiems`
  ADD CONSTRAINT `itinerary_diadiems_ibfk_1` FOREIGN KEY (`itinerary_id`) REFERENCES `itinerary` (`itinerary_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `itinerary_diadiems_ibfk_2` FOREIGN KEY (`dia_diem_id`) REFERENCES `diadiem` (`dia_diem_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `lichsudattour`
--
ALTER TABLE `lichsudattour`
  ADD CONSTRAINT `lichsudattour_ibfk_1` FOREIGN KEY (`dat_tour_id`) REFERENCES `dattour` (`dat_tour_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `lichsudattour_ibfk_2` FOREIGN KEY (`nguoi_cap_nhat`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE SET NULL;

--
-- Constraints for table `mediatour`
--
ALTER TABLE `mediatour`
  ADD CONSTRAINT `mediatour_ibfk_1` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE;

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`group_id`) REFERENCES `chat_groups` (`group_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`sender_id`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE CASCADE;

--
-- Constraints for table `ngay_khoi_hanh`
--
ALTER TABLE `ngay_khoi_hanh`
  ADD CONSTRAINT `ngay_khoi_hanh_ibfk_1` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE;

--
-- Constraints for table `nguoidung`
--
ALTER TABLE `nguoidung`
  ADD CONSTRAINT `nguoidung_ibfk_1` FOREIGN KEY (`nguoi_cap_nhat`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE SET NULL;

--
-- Constraints for table `phanhoidanhgia`
--
ALTER TABLE `phanhoidanhgia`
  ADD CONSTRAINT `phanhoidanhgia_ibfk_1` FOREIGN KEY (`danh_gia_id`) REFERENCES `danhgia` (`danh_gia_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `phanhoidanhgia_ibfk_2` FOREIGN KEY (`nhan_vien_id`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE CASCADE;

--
-- Constraints for table `phan_cong_tour`
--
ALTER TABLE `phan_cong_tour`
  ADD CONSTRAINT `fk_phancong_ngaykhoihanh` FOREIGN KEY (`ngay_khoi_hanh_id`) REFERENCES `ngay_khoi_hanh` (`ngay_khoi_hanh_id`),
  ADD CONSTRAINT `phan_cong_tour_ibfk_1` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `phan_cong_tour_ibfk_2` FOREIGN KEY (`huong_dan_vien_id`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE CASCADE;

--
-- Constraints for table `thanhtoan`
--
ALTER TABLE `thanhtoan`
  ADD CONSTRAINT `thanhtoan_ibfk_1` FOREIGN KEY (`dat_tour_id`) REFERENCES `dattour` (`dat_tour_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `thanhtoan_ibfk_2` FOREIGN KEY (`nguoi_cap_nhat`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE SET NULL;

--
-- Constraints for table `thongbao`
--
ALTER TABLE `thongbao`
  ADD CONSTRAINT `thongbao_ibfk_1` FOREIGN KEY (`nguoi_tao`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE CASCADE;

--
-- Constraints for table `tourdulich`
--
ALTER TABLE `tourdulich`
  ADD CONSTRAINT `fk_tourdulich_ngay_khoi_hanh` FOREIGN KEY (`ngay_khoi_hanh_id`) REFERENCES `ngay_khoi_hanh` (`ngay_khoi_hanh_id`) ON DELETE SET NULL,
  ADD CONSTRAINT `tourdulich_ibfk_1` FOREIGN KEY (`nguoi_cap_nhat`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE SET NULL,
  ADD CONSTRAINT `tourdulich_ibfk_2` FOREIGN KEY (`agency_id`) REFERENCES `agency` (`agency_id`) ON DELETE SET NULL;

--
-- Constraints for table `tour_diadiem`
--
ALTER TABLE `tour_diadiem`
  ADD CONSTRAINT `tour_diadiem_ibfk_1` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `tour_diadiem_ibfk_2` FOREIGN KEY (`dia_diem_id`) REFERENCES `diadiem` (`dia_diem_id`) ON DELETE CASCADE;

--
-- Constraints for table `tour_hotel`
--
ALTER TABLE `tour_hotel`
  ADD CONSTRAINT `tour_hotel_ibfk_1` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `tour_hotel_ibfk_2` FOREIGN KEY (`hotel_id`) REFERENCES `hotel_list` (`hotel_id`) ON DELETE CASCADE;

--
-- Constraints for table `tour_inclusion`
--
ALTER TABLE `tour_inclusion`
  ADD CONSTRAINT `tour_inclusion_ibfk_1` FOREIGN KEY (`tour_id`) REFERENCES `tourdulich` (`tour_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `tour_inclusion_ibfk_2` FOREIGN KEY (`inclusion_id`) REFERENCES `inclusion` (`inclusion_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
