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
       

        if (!req.query || Object.keys(req.query).length === 0) {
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

        const checkHash = createHash(signData, config.vnp_HashSecret);

        if (secureHash !== checkHash) {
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

       

        const dat_tour = await Booking.findOne({
            where: { dat_tour_id: orderId },
        });
        console.log("asdasjdsdajdahsajdhaj");
        console.log('ThanhToan:', dat_tour);

        if (responseCode === '00') {
            // dat_tour.trang_thai_don = 'DaHoanThanh';
            dat_tour.trang_thai_thanh_toan = 'DaThanhToan';
            await dat_tour.save();
            res.send(`
                <html>
                    <head>
                        <meta charset="UTF-8">
                        <title>Kết quả thanh toán</title>
                        <style>
                            body { font-family: Arial, sans-serif; text-align: center; padding: 20px; }
                            .success { color: #2e7d32; }
                            .info { margin: 10px 0; }
                        </style>
                    </head>
                    <body>
                        <h1 class="success">Thanh toán thành công!</h1>
                        <div class="info">
                            <p>Mã đơn hàng: ${orderId}</p>
                            <p>Số tiền: ${(amount/100).toLocaleString('vi-VN')} VND</p>
                            <p>Ngân hàng: ${bankCode}</p>
                            <p>Mã giao dịch: ${bankTranNo}</p>
                            <p>Thời gian: ${payDate}</p>
                        </div>
                        <script>
                            try {
                                window.flutter_inappwebview.callHandler('onPaymentSuccess', {
                                    orderId: '${orderId}',
                                    amount: '${amount}',
                                    responseCode: '${responseCode}',
                                    bankCode: '${bankCode}',
                                    bankTranNo: '${bankTranNo}',
                                    payDate: '${payDate}'
                                });
                            } catch (e) {
                                console.error('Lỗi gọi Flutter handler:', e);
                            }
                        </script>
                    </body>
                </html>
            `);
        } else {
            res.send(`
                <html>
                    <head>
                        <meta charset="UTF-8">
                        <title>Kết quả thanh toán</title>
                        <style>
                            body { font-family: Arial, sans-serif; text-align: center; padding: 20px; }
                            .error { color: #d32f2f; }
                            .info { margin: 10px 0; }
                        </style>
                    </head>
                    <body>
                        <h1 class="error">Thanh toán thất bại!</h1>
                        <div class="info">
                            <p>Mã lỗi: ${responseCode}</p>
                            <p>Mã đơn hàng: ${orderId}</p>
                            <p>Số tiền: ${(amount/100).toLocaleString('vi-VN')} VND</p>
                        </div>
                        <script>
                            try {
                                window.flutter_inappwebview.callHandler('onPaymentError', {
                                    orderId: '${orderId}',
                                    amount: '${amount}',
                                    responseCode: '${responseCode}'
                                });
                            } catch (e) {
                                console.error('Lỗi gọi Flutter handler:', e);
                            }
                        </script>
                    </body>
                </html>
            `);
        }
    } catch (error) {
        console.error('Lỗi xử lý kết quả thanh toán:', error);
        res.status(500).send(`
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
                    <h1 class="error">Lỗi hệ thống</h1>
                    <p>${error.message}</p>
                </body>
            </html>
        `);
    }
});

module.exports = router;
