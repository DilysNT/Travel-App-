const vnpayService = require('../services/vnpayService');

const createPayment = async (req, res) => {
  try {
    const { datTourId, amount } = req.body;
    if (!datTourId || !amount) {
      return res.status(400).json({ error: 'datTourId and amount are required' });
    }
    console.log('Creating payment for tour:', datTourId); // Debug log
    const paymentUrl = await vnpayService.createVNPayPaymentUrl(
      datTourId,
      amount,
      `Thanh toan tour #${datTourId}`
    );
    console.log('Payment URL created:', paymentUrl); // Debug log
    res.json({ paymentUrl });
  } catch (error) {
    console.error('Payment creation error:', error); // Debug log
    res.status(400).json({ error: error.message });
  }
};

const handleReturn = async (req, res) => {
  try {
    const result = await vnpayService.handleVNPayReturn(req);
    const { status, responseCode, bankCode, bankTranNo, payDate } = result;
    const orderId = req.query.vnp_TxnRef;
    const amount = req.query.vnp_Amount;

    // Return an HTML response to display in the WebView
    if (status === 'success') {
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
                <p><strong>Số tiền:</strong> ${(amount/100).toLocaleString('vi-VN')} VND</p>
                <p><strong>Ngân hàng:</strong> ${bankCode}</p>
                <p><strong>Mã giao dịch:</strong> ${bankTranNo || transactionNo}</p>
                <p><strong>Thời gian:</strong> ${_formatPayDate(payDate)}</p>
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
            <button onclick="window.location.href='myapp://close-webview'">Quay lại ứng dụng</button>
          </body>
        </html>
      `);
    }
  } catch (error) {
    console.error('Payment result error:', error);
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
          <button onclick="window.location.href='myapp://close-webview'">Quay lại ứng dụng</button>
        </body>
      </html>
    `);
  }
};

module.exports = {
  createPayment,
  handleReturn,
};