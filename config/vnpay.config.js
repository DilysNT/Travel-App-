require('dotenv').config();

const config = {
    tmnCode: 'UC8YUKOK',
    secureSecret: 'SWC2RBQG4FJUBH9FQ0RKX1LU7BAP35FD',
    vnpayHost: 'https://sandbox.vnpayment.vn/paymentv2/vpcpay.html',
    testMode: true,
    vnp_HashSecret: 'SWC2RBQG4FJUBH9FQ0RKX1LU7BAP35FD',
    vnp_TmnCode: 'UC8YUKOK',
    vnp_Version: '2.1.0',
    vnp_Command: 'pay',
    vnp_CurrCode: 'VND',
    vnp_TxnRef: '1234567890',
    vnp_OrderInfo: 'Thanh toán đơn hàng',
    vnp_Amount: 100000,
    vnp_ReturnUrl: 'http://localhost:5000/api/vnpay/payment-result',
    vnp_OrderType: 'other',
    vnp_Locale: 'vn',
    vnp_BankCode: 'NCB',
    vnp_IpAddr: '127.0.0.1',
}

module.exports = config;
