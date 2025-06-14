const express = require('express');
const config = require('../config/vnpay.config');
const { createHmac } = require('crypto');
const Booking  = require('../models/Booking');

const router = express.Router();

function createHash(data, secret) {
    return createHmac('sha512', secret)
        .update(Buffer.from(data, 'utf-8'))
        .digest('hex');
}

function formatDate(date) {
    return date.toISOString()
        .replace(/T/, '')
        .replace(/[-:]/g, '')
        .replace(/\..+/, '');
}

function sortObject(obj) {
    return Object.keys(obj)
        .sort()
        .reduce((result, key) => {
            result[key] = obj[key];
            return result;
        }, {});
}

router.post('/create-payment', async (req, res) => {
    try {
        if (!config.tmnCode || !config.vnp_HashSecret) {
            return res.status(500).json({ error: 'Cấu hình VNPay bị thiếu' });
        }

        if (!req.body.orderInfo || !req.body.amount || !req.body.orderId) {
            return res.status(400).json({ error: 'Thiếu thông tin thanh toán' });
        }

        const { orderInfo, amount, orderId } = req.body;
        const orderInfoFormatted = orderInfo.replace(/\s+/g, '+');
        const createDate = formatDate(new Date());

        const vnp_Params = {
            vnp_Version: '2.1.0',
            vnp_Command: 'pay',
            vnp_TmnCode: config.tmnCode,
            vnp_Amount: parseInt(amount) * 100,
            vnp_CurrCode: 'VND',
            vnp_TxnRef: orderId.toString(),
            vnp_OrderInfo: orderInfoFormatted,
            vnp_OrderType: 'other',
            vnp_Locale: 'vn',
            vnp_ReturnUrl: 'http://10.0.2.2:5000/api/vnpay/payment-result',
            vnp_IpAddr: '127.0.0.1',
            vnp_CreateDate: createDate,
        };

        const sortedKeys = Object.keys(vnp_Params).sort();
        const signData = sortedKeys
            .map(key => `${key}=${encodeURIComponent(vnp_Params[key])}`)
            .join('&');

        const secureHash = createHash(signData, config.vnp_HashSecret);

        const urlQuery = sortedKeys
            .map(key => `${key}=${encodeURIComponent(vnp_Params[key])}`)
            .join('&')
            .replace(/%20/g, '+');

        const paymentUrl = `${config.vnpayHost}?${urlQuery}&vnp_SecureHash=${secureHash}`;

        res.json({ paymentUrl });
    } catch (error) {
        res.status(500).json({ error: 'Lỗi hệ thống: ' + error.message });
    }
});

router.get('/payment-result', async (req, res) => {
    try {
        console.log('Payment result received:', req.query);

        if (!req.query || Object.keys(req.query).length === 0) {
            console.log('No query parameters received');
            return res.status(400).send(`
                <html>
                    <head>
                        <meta charset="UTF-8">
                        <title>Kết quả thanh toán</title>
                        <style>
                            body { font-family: Arial, sans-serif; text-align: center; padding: 20px; }
                            .error { color: #d32f2f; }
                        </style>
                    </head>
                    <body>
                        <h1 class="error">Lỗi: Thiếu thông tin thanh toán</h1>
                    </body>
                </html>
            `);
        }

        const vnp_Params = { ...req.query };
        const secureHash = vnp_Params.vnp_SecureHash;

        delete vnp_Params.vnp_SecureHash;
        delete vnp_Params.vnp_SecureHashType;

        const sortedParams = sortObject(vnp_Params);
        let signData = '';
        for (const key in sortedParams) {
            if (sortedParams[key] !== null && sortedParams[key] !== '') {
                signData += `${key}=${encodeURIComponent(sortedParams[key])}&`;
            }
        }
        signData = signData.slice(0, -1);

        console.log('Sign data:', signData);
        console.log('Secure hash from VNPay:', secureHash);

        const checkHash = createHash(signData, config.vnp_HashSecret);
        console.log('Calculated hash:', checkHash);

        if (secureHash !== checkHash) {
            console.log('Hash mismatch');
            return res.status(400).send(`
                <html>
                    <head>
                        <meta charset="UTF-8">
                        <title>Kết quả thanh toán</title>
                        <style>
                            body { font-family: Arial, sans-serif; text-align: center; padding: 20px; }
                            .error { color: #d32f2f; }
                        </style>
                    </head>
                    <body>
                        <h1 class="error">Lỗi: Chữ ký không hợp lệ</h1>
                    </body>
                </html>
            `);
        }

        const responseCode = vnp_Params.vnp_ResponseCode;
        const orderId = vnp_Params.vnp_TxnRef;
        const amount = vnp_Params.vnp_Amount;
        const bankCode = vnp_Params.vnp_BankCode;
        const bankTranNo = vnp_Params.vnp_BankTranNo;
        const payDate = vnp_Params.vnp_PayDate;

        console.log('Payment details:', {
            responseCode,
            orderId,
            amount,
            bankCode,
            bankTranNo,
            payDate
        });

        const dat_tour = await Booking.findOne({
            where: { dat_tour_id: orderId },
        });

        if (!dat_tour) {
            return res.status(404).json({
                message: "Đơn đặt tour không tồn tại"
            });
        }

        // Tạo bản ghi thanh toán mới nếu chưa tồn tại
        const thanhToan = await ThanhToan.findOne({
            where: { txn_ref: orderId }
        }) || await ThanhToan.create({
            dat_tour_id: orderId,
            txn_ref: orderId,
            so_tien: parseInt(amount) / 100,
            trang_thai: 'ChoXuLy',
            thoi_gian_tao: new Date(),
            phuong_thuc: 'VNPay'
        });

        if (responseCode === '00') {
            // Cập nhật trạng thái thanh toán thành công
            await thanhToan.update({
                trang_thai: 'ThanhCong',
                ngay_thanh_toan: new Date(),
                bank_code: bankCode,
                bank_tran_no: bankTranNo,
                pay_date: payDate,
                thoi_gian_cap_nhat: new Date()
            });

            // Return success response
            res.send(`
                <html>
                    <head>
                        <meta charset="UTF-8">
                        <title>Kết quả thanh toán</title>
                        <style>
                            body { 
                                font-family: Arial, sans-serif; 
                                text-align: center; 
                                padding: 20px; 
                                background-color: #f5f5f5;
                            }
                            .container {
                                max-width: 400px;
                                margin: 0 auto;
                                background: white;
                                padding: 30px;
                                border-radius: 10px;
                                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                            }
                            .success { 
                                color: #2e7d32; 
                                font-size: 24px;
                                margin-bottom: 20px;
                            }
                            .info { 
                                margin: 10px 0; 
                                text-align: left;
                                padding: 10px;
                                background: #f9f9f9;
                                border-radius: 5px;
                            }
                            .info p {
                                margin: 8px 0;
                                font-size: 14px;
                            }
                            .btn {
                                background: #2196F3;
                                color: white;
                                padding: 12px 24px;
                                border: none;
                                border-radius: 5px;
                                font-size: 16px;
                                cursor: pointer;
                                margin-top: 20px;
                            }
                            .btn:hover {
                                background: #1976D2;
                            }
                        </style>
                    </head>
                    <body>
                        <div class="container">
                            <h1 class="success">Thanh toán thành công!</h1>
                            <div class="info">
                                <p><strong>Mã đơn hàng:</strong> ${orderId}</p>
                                <p><strong>Số tiền:</strong> ${(parseInt(amount)/100).toLocaleString('vi-VN')} VNĐ</p>
                                <p><strong>Mã ngân hàng:</strong> ${bankCode}</p>
                                <p><strong>Mã giao dịch:</strong> ${bankTranNo}</p>
                                <p><strong>Thời gian:</strong> ${payDate}</p>
                            </div>
                            <button class="btn" onclick="window.location.href='myapp://close-webview'">
                                Quay lại ứng dụng
                            </button>
                        </div>
                        <script>
                            // Auto close sau 5 giây nếu user không click
                            setTimeout(function() {
                                window.location.href = 'myapp://close-webview';
                            }, 5000);
                        </script>
                    </body>
                </html>
            `);
        } else {
            // Cập nhật trạng thái thanh toán thất bại
            await thanhToan.update({
                trang_thai: 'ThatBai',
                thong_bao_loi: `VNPay error code: ${responseCode}`,
                thoi_gian_cap_nhat: new Date()
            });

            res.send(`
                <html>
                    <head>
                        <meta charset="UTF-8">
                        <title>Kết quả thanh toán</title>
                        <style>
                            body { 
                                font-family: Arial, sans-serif; 
                                text-align: center; 
                                padding: 20px; 
                                background-color: #f5f5f5;
                            }
                            .container {
                                max-width: 400px;
                                margin: 0 auto;
                                background: white;
                                padding: 30px;
                                border-radius: 10px;
                                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                            }
                            .error { 
                                color: #d32f2f; 
                                font-size: 24px;
                                margin-bottom: 20px;
                            }
                            .info { 
                                margin: 10px 0; 
                                text-align: left;
                                padding: 10px;
                                background: #f9f9f9;
                                border-radius: 5px;
                            }
                            .info p {
                                margin: 8px 0;
                                font-size: 14px;
                            }
                            .btn {
                                background: #2196F3;
                                color: white;
                                padding: 12px 24px;
                                border: none;
                                border-radius: 5px;
                                font-size: 16px;
                                cursor: pointer;
                                margin-top: 20px;
                            }
                            .btn:hover {
                                background: #1976D2;
                            }
                        </style>
                    </head>
                    <body>
                        <div class="container">
                            <h1 class="error">Thanh toán thất bại!</h1>
                            <div class="info">
                                <p><strong>Mã lỗi:</strong> ${responseCode}</p>
                                <p><strong>Mã đơn hàng:</strong> ${orderId}</p>
                                <p><strong>Số tiền:</strong> ${(parseInt(amount)/100).toLocaleString('vi-VN')} VNĐ</p>
                            </div>
                            <button class="btn" onclick="window.location.href='myapp://close-webview'">
                                Quay lại ứng dụng
                            </button>
                        </div>
                        <script>
                            // Auto close sau 5 giây nếu user không click
                            setTimeout(function() {
                                window.location.href = 'myapp://close-webview';
                            }, 5000);
                        </script>
                    </body>
                </html>
            `);
        }
    } catch (error) {
        console.error('Payment result error:', error);
        res.status(500).json({
            message: "Có lỗi xảy ra khi xử lý kết quả thanh toán",
            error: error.message
        });
    }
});

module.exports = router;
