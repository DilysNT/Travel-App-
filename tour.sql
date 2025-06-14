-- --------------------------------------------------------

--
-- Table structure for table `thong_bao`
--

DROP TABLE IF EXISTS `thong_bao`;
CREATE TABLE IF NOT EXISTS `thong_bao` (
  `thong_bao_id` int NOT NULL AUTO_INCREMENT,
  `nguoi_dung_id` int NOT NULL,
  `tieu_de` varchar(255) NOT NULL,
  `noi_dung` text NOT NULL,
  `loai_thong_bao` enum('DiemDanh','DatTour','ThanhToan','Khac') NOT NULL DEFAULT 'Khac',
  `trang_thai` enum('ChuaDoc','DaDoc') NOT NULL DEFAULT 'ChuaDoc',
  `thoi_gian_tao` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`thong_bao_id`),
  KEY `nguoi_dung_id` (`nguoi_dung_id`),
  CONSTRAINT `thong_bao_ibfk_1` FOREIGN KEY (`nguoi_dung_id`) REFERENCES `nguoidung` (`nguoi_dung_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Add thong_bao_id column to diem_danh table
--

ALTER TABLE `diem_danh`
ADD COLUMN `thong_bao_id` int DEFAULT NULL,
ADD CONSTRAINT `diem_danh_ibfk_3` FOREIGN KEY (`thong_bao_id`) REFERENCES `thong_bao` (`thong_bao_id`) ON DELETE SET NULL; 