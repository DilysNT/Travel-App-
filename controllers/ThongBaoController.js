const { ThongBao } = require('../models');
const { Op } = require('sequelize');

// Lấy danh sách thông báo của người dùng
const getThongBao = async (req, res) => {
    try {
        const nguoi_dung_id = req.user.nguoi_dung_id;
        const { page = 1, limit = 10 } = req.query;
        const offset = (page - 1) * limit;

        const { count, rows: thongBao } = await ThongBao.findAndCountAll({
            where: { nguoi_dung_id },
            attributes: [
                'thong_bao_id',
                'nguoi_dung_id',
                'tieu_de',
                'noi_dung',
                'loai_thong_bao',
                'trang_thai',
                'thoi_gian_tao',
            ],
            order: [['thoi_gian_tao', 'DESC']],
            limit: parseInt(limit),
            offset: parseInt(offset)
        });

        res.json({
            message: 'Lấy danh sách thông báo thành công',
            thongBao,
            pagination: {
                total: count,
                page: parseInt(page),
                limit: parseInt(limit),
                total_pages: Math.ceil(count / limit)
            }
        });
    } catch (error) {
        console.error('Lỗi khi lấy thông báo:', error);
        res.status(500).json({ message: 'Lỗi server khi lấy thông báo' });
    }
};

// Đánh dấu thông báo đã đọc
const markAsRead = async (req, res) => {
    try {
        const { thong_bao_id } = req.params;
        const nguoi_dung_id = req.user.nguoi_dung_id;

        const thongBao = await ThongBao.findOne({
            where: {
                thong_bao_id,
                nguoi_dung_id
            }
        });

        if (!thongBao) {
            return res.status(404).json({ message: 'Không tìm thấy thông báo' });
        }

        await thongBao.update({ trang_thai: 'DaDoc' });

        res.json({
            message: 'Đã đánh dấu thông báo đã đọc',
            thongBao
        });
    } catch (error) {
        console.error('Lỗi khi đánh dấu thông báo:', error);
        res.status(500).json({ message: 'Lỗi server khi đánh dấu thông báo' });
    }
};

module.exports = {
    getThongBao,
    markAsRead
};