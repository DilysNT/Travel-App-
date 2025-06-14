const jwt = require('jsonwebtoken');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const { User, Agency } = require('../models/associations');

const authenticateToken = async (req, res, next) => {
    try {
        const authHeader = req.headers['authorization'];
        const token = authHeader && authHeader.split(' ')[1];

        if (!token) {
            return res.status(401).json({ message: 'Không tìm thấy token xác thực' });
        }

        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        const user = await User.findByPk(decoded.nguoi_dung_id);

        if (!user) {
            return res.status(401).json({ message: 'Người dùng không tồn tại' });
        }

        // Kiểm tra trạng thái tài khoản - chỉ khóa nếu bị khóa
        if (user.trang_thai === 'BiKhoa') {
            return res.status(403).json({ message: 'Tài khoản của bạn đã bị khóa' });
        }

        // Nếu là Agency, kiểm tra trạng thái duyệt
        if (user.vai_tro === 'Agency') {
            const agency = await Agency.findOne({
                where: { nguoi_dung_id: user.nguoi_dung_id }
            });

            if (!agency || agency.trang_thai_duyet !== 'DaDuyet') {
                return res.status(403).json({ 
                    message: 'Tài khoản agency chưa được duyệt hoặc đã bị từ chối' 
                });
            }

            req.user.agency_id = agency.agency_id;
        }

        req.user = user;
        next();
    } catch (error) {
        return res.status(403).json({ message: 'Token không hợp lệ' });
    }
};

const isAdmin = (req, res, next) => {
    if (req.user.vai_tro !== 'QuanTriVien') {
        return res.status(403).json({ message: 'Không có quyền truy cập' });
    }
    next();
};

const isAgency = (req, res, next) => {
    if (req.user.vai_tro !== 'Agency') {
        return res.status(403).json({ message: 'Không có quyền truy cập' });
    }
    next();
};

const isHuongDanVien = (req, res, next) => {
    if (req.user.vai_tro !== 'HuongDanVien') {
        return res.status(403).json({ message: 'Chỉ hướng dẫn viên mới có quyền thực hiện chức năng này' });
    }
    next();
};

// Tạo thư mục uploads nếu chưa tồn tại
const uploadDir = path.join(__dirname, '../uploads');
console.log('Multer upload directory:', uploadDir);
if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, uploadDir);
    },
    filename: (req, file, cb) => {
        // Tạo tên file an toàn
        const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
        const ext = path.extname(file.originalname).toLowerCase();
        cb(null, uniqueSuffix + ext);
    }
});

// Cấu hình multer
const upload = multer({
    storage: storage,
    fileFilter: (req, file, cb) => {
        // Kiểm tra loại file
        const filetypes = /jpeg|jpg|png|jfif/;
        const extname = filetypes.test(path.extname(file.originalname).toLowerCase());
        const mimetype = filetypes.test(file.mimetype);

        if (extname && mimetype) {
            cb(null, true);
        } else {
            cb(new Error('Chỉ chấp nhận file ảnh JPEG và PNG'));
        }
    },
    limits: {
        fileSize: 5 * 1024 * 1024, // Giới hạn 5MB
        files: 1 // Chỉ cho phép upload 1 file
    }
});

// Middleware xử lý lỗi multer
const handleMulterError = (err, req, res, next) => {
    if (err instanceof multer.MulterError) {
        if (err.code === 'LIMIT_FILE_SIZE') {
            return res.status(400).json({ message: 'Kích thước file quá lớn. Giới hạn là 5MB' });
        }
        return res.status(400).json({ message: 'Lỗi upload file: ' + err.message });
    } else if (err) {
        return res.status(400).json({ message: err.message });
    }
    next();
};

module.exports = {
    authenticateToken,
    isAdmin,
    isAgency,
    isHuongDanVien,
    upload,
    handleMulterError
};
