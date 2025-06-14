const crypto = require('crypto');
const config = require('../config/vnpay.config');
const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');
const { Booking } = require('../models/Booking');

const ThanhToan = sequelize.define('ThanhToan', {
  thanh_toan_id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  dat_tour_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    comment: 'Liên kết với bảng dattour',
  },
  txn_ref: {
    type: DataTypes.STRING(50),
    allowNull: true,
    comment: 'Mã giao dịch VNPay',
  },
  so_tien: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
    comment: 'Số tiền thanh toán (VNĐ)',
  },
  ngay_thanh_toan: {
    type: DataTypes.DATE,
    allowNull: true,
    defaultValue: DataTypes.NOW,
    comment: 'Ngày thanh toán',
  },
  phuong_thuc: {
    type: DataTypes.ENUM('MoMo', 'ZaloPay', 'ChuyenKhoan', 'VNPay'),
    allowNull: false,
    comment: 'Phương thức thanh toán',
  },
  trang_thai: {
    type: DataTypes.ENUM('ThanhCong', 'ThatBai', 'ChoXuLy'),
    allowNull: false,
    defaultValue: 'ChoXuLy',
    comment: 'Trạng thái thanh toán',
  },
  thong_bao_loi: {
    type: DataTypes.STRING(255),
    allowNull: true,
    comment: 'Thông tin lỗi nếu thanh toán thất bại',
  },
  thoi_gian_tao: {
    type: DataTypes.DATE,
    allowNull: true,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian tạo',
  },
  thoi_gian_cap_nhat: {
    type: DataTypes.DATE,
    allowNull: true,
    defaultValue: DataTypes.NOW,
    comment: 'Thời gian cập nhật',
  },
  nguoi_cap_nhat: {
    type: DataTypes.INTEGER,
    allowNull: true,
    comment: 'Người cập nhật (liên kết với nguoi_dung_id)',
  },
}, {
  tableName: 'thanhtoan',
  timestamps: false,
});
function createHash(data, secret) {
  return crypto.createHmac('sha512', secret)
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

function hmacSHA512(key, data) {
  if (!key) throw new Error('Hash secret key is required for HMAC-SHA512');
  return crypto.createHmac('sha512', key).update(data).digest('hex');
}

async function createVNPayPaymentUrl(req, datTourId, amount, orderInfo) {
  const orderInfoFormatted = orderInfo.replace(/\s+/g, '+');
  const createDate = formatDate(new Date());

  const vnp_Params = {
    vnp_Version: '2.1.0',
    vnp_Command: 'pay',
    vnp_TmnCode: config.tmnCode,
    vnp_Amount: parseInt(amount) * 100,
    vnp_CurrCode: 'VND',
    vnp_TxnRef: datTourId.toString(),
    vnp_OrderInfo: orderInfoFormatted,
    vnp_OrderType: 'other',
    vnp_Locale: 'vn',
    vnp_ReturnUrl: 'http://10.0.2.2:5000/api/vnpay/payment-result',
    vnp_IpAddr: req.ip || '127.0.0.1',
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
  await ThanhToan.create({
    dat_tour_id: datTourId,
    txn_ref: datTourId.toString(),
    so_tien: amount,
    trang_thai: 'ChoXuLy',
    thoi_gian_tao: new Date(),
    phuong_thuc: 'VNPay',
  });

  return paymentUrl;
}
async function handleVNPayReturn(req) {
  try {
    const vnpParams = { ...req.query };
    const vnpSecureHash = vnpParams.vnp_SecureHash;
    delete vnpParams.vnp_SecureHash;

    const vnpTxnRef = vnpParams.vnp_TxnRef;
    const vnpResponseCode = vnpParams.vnp_ResponseCode;

    const sortedParams = Object.keys(vnpParams).sort();
    let hashData = '';
    for (const key of sortedParams) {
      const value = vnpParams[key];
      if (value !== null && value !== '') {
        hashData += `${key}=${encodeURIComponent(value)}&`;
      }
    }
    hashData = hashData.slice(0, -1);

    const computedHash = hmacSHA512(config.vnp_HashSecret, hashData);
    if (computedHash !== vnpSecureHash) {
      throw new Error('Invalid secure hash');
    }

    const thanhToan = await ThanhToan.findOne({
      where: { txn_ref: vnpTxnRef},
    });
    
    if (!thanhToan) {
      throw new Error('ThanhToan not found');
    }

    const booking = await Booking.findOne({
      where: { dat_tour_id: vnpTxnRef }
    });

    if (!booking) {
      throw new Error('Booking not found');
    }

    if (vnpResponseCode === '00') {
      thanhToan.trang_thai = 'ThanhCong';
      thanhToan.ngay_thanh_toan = new Date();
      thanhToan.bank_code = vnpParams.vnp_BankCode;
      thanhToan.bank_tran_no = vnpParams.vnp_BankTranNo;
      thanhToan.pay_date = vnpParams.vnp_PayDate;
      
      await booking.update({ trang_thai_thanh_toan: 'DaThanhToan' });
    } else {
      thanhToan.trang_thai = 'ThatBai';
      thanhToan.thong_bao_loi = `VNPay error code: ${vnpResponseCode}`;
    }
    thanhToan.thoi_gian_cap_nhat = new Date();
    await thanhToan.save();

    return {
      status: vnpResponseCode === '00' ? 'success' : 'fail',
      responseCode: vnpResponseCode,
      bankCode: vnpParams.vnp_BankCode,
      bankTranNo: vnpParams.vnp_BankTranNo,
      payDate: vnpParams.vnp_PayDate,
      thanhToan,
      booking
    };
  } catch (error) {
    throw error;
  }
}

module.exports = {
  createVNPayPaymentUrl,
  handleVNPayReturn,
};