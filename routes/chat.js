const express = require('express');
const router = express.Router();
const mysql = require('mysql2/promise');
// const admin = require('firebase-admin');
const jwt = require('jsonwebtoken');
const { authenticateToken } = require('../middleware/auth');
const { User, DatTour, Tour } = require('../models');
const { Op } = require('sequelize');
const { sendFCMNotificationToMultipleUsers, sendFCMNotification, sendFCMNotificationWithToken } = require('../utils/fcm');

// Kết nối MySQL
const db = mysql.createPool({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'tour'
});

// Lấy thông tin nhóm chat
router.get('/groups/:tour_id', authenticateToken, async (req, res) => {
    try {
        const { tour_id } = req.params;
        const user_id = req.user.nguoi_dung_id;
        console.log('Getting chat group for tour_id:', tour_id, 'user_id:', user_id);
        console.log('User role:', req.user.vai_tro);

        // Kiểm tra xem user có thuộc tour này không (chỉ lấy đơn đã xác nhận)
        const [booking] = await db.query(
            'SELECT * FROM dattour WHERE nguoi_dung_id = ? AND tour_id = ? AND trang_thai_don = ?',
            [user_id, tour_id, 'DaXacNhan']
        );
        console.log('Booking check result:', booking);
        console.log('Booking query:', 'SELECT * FROM dattour WHERE nguoi_dung_id = ' + user_id + ' AND tour_id = ' + tour_id + ' AND trang_thai_don = \'DaXacNhan\'');

        // Kiểm tra tất cả đơn đặt tour của user
        const [allBookings] = await db.query(
            'SELECT * FROM dattour WHERE nguoi_dung_id = ?',
            [user_id]
        );
        console.log('All bookings for user:', allBookings);

        // Kiểm tra xem user có phải là thành viên của nhóm chat không
        const [member] = await db.query(
            'SELECT * FROM chat_group_members WHERE nguoi_dung_id = ? AND group_id = (SELECT group_id FROM chat_groups WHERE tour_id = ?)',
            [user_id, tour_id]
        );
        console.log('Member check result:', member);
        console.log('Member query:', 'SELECT * FROM chat_group_members WHERE nguoi_dung_id = ' + user_id + ' AND group_id = (SELECT group_id FROM chat_groups WHERE tour_id = ' + tour_id + ')');

        // Kiểm tra xem user có phải là hướng dẫn viên của tour không
        const [guideTour] = await db.query(`
            SELECT DISTINCT p.huong_dan_vien_id
            FROM phan_cong_tour p
            WHERE p.tour_id = ? 
            AND p.huong_dan_vien_id = ?
        `, [tour_id, user_id]);
        console.log('Guide tour check result:', guideTour);
        console.log('Guide tour query:', `SELECT DISTINCT p.huong_dan_vien_id FROM phan_cong_tour p WHERE p.tour_id = ${tour_id} AND p.huong_dan_vien_id = ${user_id}`);

        // Chỉ cần là thành viên nhóm chat là được phép truy cập
        if (!member.length && !guideTour.length && req.user.vai_tro !== 'HuongDanVien') {
            return res.status(403).json({ error: 'Bạn chưa là thành viên của nhóm chat này.' });
        }

        const [group] = await db.query('SELECT * FROM chat_groups WHERE tour_id = ?', [tour_id]);
        console.log('Chat group result:', group);

        if (!group.length) {
            // Tự động tạo nhóm chat nếu chưa tồn tại
            const [tour] = await db.query('SELECT ten_tour FROM tourdulich WHERE tour_id = ?', [tour_id]);
            const groupName = `Chat - ${tour[0].ten_tour}`;
            
            const [newGroup] = await db.query(
                'INSERT INTO chat_groups (tour_id, group_name) VALUES (?, ?)',
                [tour_id, groupName]
            );
            
            group.push({
                group_id: newGroup.insertId,
                tour_id: tour_id,
                group_name: groupName
            });

            // Tự động thêm hướng dẫn viên vào nhóm chat
            if (guideTour.length) {
                await db.query(
                    'INSERT INTO chat_group_members (group_id, nguoi_dung_id) VALUES (?, ?)',
                    [newGroup.insertId, user_id]
                );
            }
        }

        // Đảm bảo HDV là thành viên nhóm chat nếu là HDV của tour
        if (guideTour.length && group.length) {
            // Kiểm tra nếu HDV chưa là thành viên thì thêm vào
            const [isMember] = await db.query(
                'SELECT * FROM chat_group_members WHERE group_id = ? AND nguoi_dung_id = ?',
                [group[0].group_id, user_id]
            );
            if (!isMember.length) {
                await db.query(
                    'INSERT INTO chat_group_members (group_id, nguoi_dung_id) VALUES (?, ?)',
                    [group[0].group_id, user_id]
                );
            }
        }

        // Lấy danh sách thành viên từ bảng chat_group_members
        const [members] = await db.query(`
            SELECT cm.nguoi_dung_id, n.ho_ten, n.vai_tro 
            FROM chat_group_members cm
            JOIN nguoidung n ON cm.nguoi_dung_id = n.nguoi_dung_id
            WHERE cm.group_id = ?
        `, [group[0].group_id]);
        console.log('Members result:', members);

        res.json({
            group_id: group[0].group_id,
            tour_id: group[0].tour_id,
            group_name: group[0].group_name,
            members: members
        });
    } catch (error) {
        console.error('Error in /groups/:tour_id:', error);
        res.status(500).json({ error: error.message });
    }
});

// Lấy lịch sử tin nhắn của nhóm
router.get('/groups/:group_id/messages', authenticateToken, async (req, res) => {
    try {
        const { group_id } = req.params;
        const { page = 1, limit = 20 } = req.query;
        const offset = (page - 1) * limit;

        const [messages] = await db.query(`
            SELECT m.*, n.ho_ten as sender_name, n.vai_tro as sender_role
            FROM messages m
            JOIN nguoidung n ON m.sender_id = n.nguoi_dung_id
            WHERE m.group_id = ?
            ORDER BY m.thoi_gian_gui DESC
            LIMIT ? OFFSET ?
        `, [group_id, parseInt(limit), offset]);

        const [total] = await db.query(
            'SELECT COUNT(*) as total FROM messages WHERE group_id = ?',
            [group_id]
        );

        res.json({
            messages: messages.reverse(),
            pagination: {
                total: total[0].total,
                page: parseInt(page),
                limit: parseInt(limit),
                total_pages: Math.ceil(total[0].total / limit)
            }
        });
    } catch (error) {
        console.error('Error in /groups/:group_id/messages:', error);
        res.status(500).json({ error: error.message });
    }
});

// Gửi tin nhắn
router.post('/groups/:group_id/messages', authenticateToken, async (req, res) => {
    try {
        const { group_id } = req.params;
        const { content, is_notification, fcm_tokens } = req.body;
        const sender_id = req.user.nguoi_dung_id;

        // Kiểm tra quyền gửi thông báo
        if (is_notification) {
            const [sender] = await db.query('SELECT vai_tro FROM nguoidung WHERE nguoi_dung_id = ?', [sender_id]);
            if (sender[0].vai_tro !== 'HuongDanVien') {
                return res.status(403).json({ error: 'Chỉ hướng dẫn viên được gửi thông báo' });
            }
        }

        const [result] = await db.query(
            'INSERT INTO messages (group_id, sender_id, content, is_notification) VALUES (?, ?, ?, ?)',
            [group_id, sender_id, content, is_notification]
        );

        // Gửi FCM notification cho tất cả thành viên (trừ HDV) khi HDV gửi tin nhắn mới
        const [senderInfo] = await db.query('SELECT ho_ten, vai_tro FROM nguoidung WHERE nguoi_dung_id = ?', [sender_id]);
        if (senderInfo[0].vai_tro === 'HuongDanVien') {
            if (fcm_tokens && fcm_tokens.length > 0) {
                for (const token of fcm_tokens) {
                    try {
                        await sendFCMNotificationWithToken(
                            token,
                            'Tin nhắn mới',
                            `Bạn có tin nhắn mới trong ${groupName}`,
                            { group_id: String(group_id), type: 'chat_message' }
                        );
                        console.log('Gửi FCM thành công tới token:', token);
                    } catch (err) {
                        console.error('Lỗi gửi FCM tới token:', token, err);
                    }
                }
            }
        } else {
            // Nếu là user gửi thì gửi FCM cho HDV
            // Lấy HDV của tour này (giả sử chỉ có 1 HDV chính)
            const [group] = await db.query('SELECT tour_id FROM chat_groups WHERE group_id = ?', [group_id]);
            if (group.length) {
                const tour_id = group[0].tour_id;
                const [phanCong] = await db.query('SELECT huong_dan_vien_id FROM phan_cong_tour WHERE tour_id = ?', [tour_id]);
                if (phanCong.length) {
                    const huongDanVienId = phanCong[0].huong_dan_vien_id;
                    if (huongDanVienId !== sender_id) { // Không gửi cho chính mình nếu là HDV
                        // Lấy tên nhóm chat
                        const [groupInfo] = await db.query('SELECT group_name FROM chat_groups WHERE group_id = ?', [group_id]);
                        const groupName = groupInfo.length ? groupInfo[0].group_name : 'nhóm chat';
                        await sendFCMNotification(
                            huongDanVienId,
                            'Tin nhắn mới',
                            `Bạn có tin nhắn mới trong ${groupName}`,
                            { group_id: String(group_id), type: 'chat_message' }
                        );
                    }
                }
            }
        }

        // Lấy thông tin tin nhắn vừa gửi
        const [newMessage] = await db.query(`
            SELECT m.*, n.ho_ten as sender_name, n.vai_tro as sender_role
            FROM messages m
            JOIN nguoidung n ON m.sender_id = n.nguoi_dung_id
            WHERE m.message_id = ?
        `, [result.insertId]);

        res.status(201).json(newMessage[0]);
    } catch (error) {
        console.error('Error in POST /groups/:group_id/messages:', error);
        res.status(500).json({ error: error.message });
    }
});

// Xóa tin nhắn
router.delete('/messages/:message_id', authenticateToken, async (req, res) => {
    try {
        const { message_id } = req.params;
        const user_id = req.user.nguoi_dung_id;

        // Kiểm tra quyền xóa
        const [message] = await db.query(
            'SELECT * FROM messages WHERE message_id = ?',
            [message_id]
        );

        if (!message.length) {
            return res.status(404).json({ error: 'Tin nhắn không tồn tại' });
        }

        // Chỉ cho phép người gửi hoặc hướng dẫn viên xóa
        const [sender] = await db.query(
            'SELECT vai_tro FROM nguoidung WHERE nguoi_dung_id = ?',
            [user_id]
        );

        if (message[0].sender_id !== user_id && sender[0].vai_tro !== 'HuongDanVien') {
            return res.status(403).json({ error: 'Không có quyền xóa tin nhắn này' });
        }

        await db.query('DELETE FROM messages WHERE message_id = ?', [message_id]);
        res.json({ message: 'Xóa tin nhắn thành công' });
    } catch (error) {
        console.error('Error in DELETE /messages/:message_id:', error);
        res.status(500).json({ error: error.message });
    }
});

// Tạo nhóm chat mới
router.post('/groups', authenticateToken, async (req, res) => {
    try {
        const { tour_id, group_name } = req.body;
        const user_id = req.user.nguoi_dung_id;

        // Kiểm tra quyền tạo nhóm (chỉ hướng dẫn viên)
        const [user] = await db.query(
            'SELECT vai_tro FROM nguoidung WHERE nguoi_dung_id = ?',
            [user_id]
        );

        if (user[0].vai_tro !== 'HuongDanVien') {
            return res.status(403).json({ error: 'Chỉ hướng dẫn viên được tạo nhóm chat' });
        }

        // Kiểm tra xem tour đã có nhóm chat chưa
        const [existingGroup] = await db.query(
            'SELECT * FROM chat_groups WHERE tour_id = ?',
            [tour_id]
        );

        if (existingGroup.length) {
            return res.status(400).json({ error: 'Tour này đã có nhóm chat' });
        }

        const [result] = await db.query(
            'INSERT INTO chat_groups (tour_id, group_name) VALUES (?, ?)',
            [tour_id, group_name]
        );

        res.status(201).json({
            group_id: result.insertId,
            tour_id,
            group_name
        });
    } catch (error) {
        console.error('Error in POST /groups:', error);
        res.status(500).json({ error: error.message });
    }
});

// Lấy danh sách thành viên nhóm chat
router.get('/groups/:group_id/members', authenticateToken, async (req, res) => {
    try {
        const { group_id } = req.params;
        const user_id = req.user.nguoi_dung_id;

        // Kiểm tra quyền truy cập
        const [group] = await db.query('SELECT * FROM chat_groups WHERE group_id = ?', [group_id]);
        if (!group.length) {
            return res.status(404).json({ error: 'Nhóm chat không tồn tại' });
        }

        // Lấy danh sách thành viên
        const [members] = await db.query(`
            SELECT cm.nguoi_dung_id, n.ho_ten, n.vai_tro, cm.thoi_gian_them
            FROM chat_group_members cm
            JOIN nguoidung n ON cm.nguoi_dung_id = n.nguoi_dung_id
            WHERE cm.group_id = ?
            ORDER BY cm.thoi_gian_them DESC
        `, [group_id]);

        res.json(members);
    } catch (error) {
        console.error('Error in GET /groups/:group_id/members:', error);
        res.status(500).json({ error: error.message });
    }
});

// Thêm thành viên vào nhóm chat
router.post('/groups/:group_id/members', authenticateToken, async (req, res) => {
    try {
        const { group_id } = req.params;
        const { nguoi_dung_id } = req.body;
        const user_id = req.user.nguoi_dung_id;

        // Kiểm tra quyền thêm thành viên (chỉ hướng dẫn viên)
        if (req.user.vai_tro !== 'HuongDanVien') {
            return res.status(403).json({ error: 'Chỉ hướng dẫn viên được thêm thành viên' });
        }

        // Kiểm tra nhóm chat tồn tại
        const [group] = await db.query('SELECT * FROM chat_groups WHERE group_id = ?', [group_id]);
        if (!group.length) {
            return res.status(404).json({ error: 'Nhóm chat không tồn tại' });
        }

        // Kiểm tra user tồn tại
        const [user] = await db.query('SELECT * FROM nguoidung WHERE nguoi_dung_id = ?', [nguoi_dung_id]);
        if (!user.length) {
            return res.status(404).json({ error: 'Người dùng không tồn tại' });
        }

        // Kiểm tra user đã là thành viên chưa
        const [existingMember] = await db.query(
            'SELECT * FROM chat_group_members WHERE group_id = ? AND nguoi_dung_id = ?',
            [group_id, nguoi_dung_id]
        );
        if (existingMember.length) {
            return res.status(400).json({ error: 'Người dùng đã là thành viên của nhóm' });
        }

        // Thêm thành viên
        await db.query(
            'INSERT INTO chat_group_members (group_id, nguoi_dung_id) VALUES (?, ?)',
            [group_id, nguoi_dung_id]
        );

        // Lấy thông tin thành viên vừa thêm
        const [newMember] = await db.query(`
            SELECT cm.nguoi_dung_id, n.ho_ten, n.vai_tro, cm.thoi_gian_them
            FROM chat_group_members cm
            JOIN nguoidung n ON cm.nguoi_dung_id = n.nguoi_dung_id
            WHERE cm.group_id = ? AND cm.nguoi_dung_id = ?
        `, [group_id, nguoi_dung_id]);

        res.status(201).json(newMember[0]);
    } catch (error) {
        console.error('Error in POST /groups/:group_id/members:', error);
        res.status(500).json({ error: error.message });
    }
});

// Xóa thành viên khỏi nhóm chat
router.delete('/groups/:group_id/members/:member_id', authenticateToken, async (req, res) => {
    try {
        const { group_id, member_id } = req.params;
        const user_id = req.user.nguoi_dung_id;

        // Kiểm tra quyền xóa thành viên (chỉ hướng dẫn viên hoặc tự xóa)
        if (req.user.vai_tro !== 'HuongDanVien' && parseInt(member_id) !== user_id) {
            return res.status(403).json({ error: 'Không có quyền xóa thành viên này' });
        }

        // Kiểm tra nhóm chat tồn tại
        const [group] = await db.query('SELECT * FROM chat_groups WHERE group_id = ?', [group_id]);
        if (!group.length) {
            return res.status(404).json({ error: 'Nhóm chat không tồn tại' });
        }

        // Kiểm tra thành viên tồn tại
        const [member] = await db.query(
            'SELECT * FROM chat_group_members WHERE group_id = ? AND nguoi_dung_id = ?',
            [group_id, member_id]
        );
        if (!member.length) {
            return res.status(404).json({ error: 'Thành viên không tồn tại trong nhóm' });
        }

        // Xóa thành viên
        await db.query(
            'DELETE FROM chat_group_members WHERE group_id = ? AND nguoi_dung_id = ?',
            [group_id, member_id]
        );

        res.json({ message: 'Xóa thành viên thành công' });
    } catch (error) {
        console.error('Error in DELETE /groups/:group_id/members/:member_id:', error);
        res.status(500).json({ error: error.message });
    }
});

// Tự động thêm thành viên khi đặt tour thành công
router.post('/groups/:group_id/auto-add-members', authenticateToken, async (req, res) => {
    try {
        const { group_id } = req.params;
        const user_id = req.user.nguoi_dung_id;

        // Kiểm tra quyền (chỉ hướng dẫn viên)
        if (req.user.vai_tro !== 'HuongDanVien') {
            return res.status(403).json({ error: 'Chỉ hướng dẫn viên được thực hiện thao tác này' });
        }

        // Lấy thông tin tour từ group_id
        const [group] = await db.query('SELECT tour_id FROM chat_groups WHERE group_id = ?', [group_id]);
        if (!group.length) {
            return res.status(404).json({ error: 'Nhóm chat không tồn tại' });
        }

        // Lấy danh sách khách hàng đã đặt tour và xác nhận
        const [customers] = await db.query(`
            SELECT DISTINCT d.nguoi_dung_id
            FROM dattour d
            WHERE d.tour_id = ? AND d.trang_thai_don = 'DaXacNhan'
        `, [group[0].tour_id]);

        // Thêm từng khách hàng vào nhóm chat
        for (const customer of customers) {
            try {
                await db.query(
                    'INSERT IGNORE INTO chat_group_members (group_id, nguoi_dung_id) VALUES (?, ?)',
                    [group_id, customer.nguoi_dung_id]
                );
            } catch (error) {
                console.error(`Error adding member ${customer.nguoi_dung_id}:`, error);
            }
        }

        // Lấy danh sách thành viên sau khi thêm
        const [members] = await db.query(`
            SELECT cm.nguoi_dung_id, n.ho_ten, n.vai_tro, cm.thoi_gian_them
            FROM chat_group_members cm
            JOIN nguoidung n ON cm.nguoi_dung_id = n.nguoi_dung_id
            WHERE cm.group_id = ?
            ORDER BY cm.thoi_gian_them DESC
        `, [group_id]);

        res.json({
            message: 'Thêm thành viên tự động thành công',
            members: members
        });
    } catch (error) {
        console.error('Error in POST /groups/:group_id/auto-add-members:', error);
        res.status(500).json({ error: error.message });
    }
});

module.exports = router; 