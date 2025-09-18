const express = require('express');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const bodyParser = require('body-parser');
const dotenv = require('dotenv');
const path = require('path');
const fs = require('fs');
const { connectDB } = require('./config/db');
// const admin = require('firebase-admin');
require('./models/associations'); // Import associations

// Routes
const vnpayRoutes = require('./routes/vnpay');
const authRouter = require('./routes/auth');
const tourRouter = require('./routes/tour');
const itineraryRouter = require('./routes/itinerary');
const TourController = require('./controllers/TourControllers');
const hotelRoutes = require('./routes/hotelRoutes');
const inclusionRoutes = require('./routes/inclusionRoutes');
const datTourRoutes = require('./routes/datTourRoutes');
const bookingRoutes = require('./routes/booking');
const phanCongTourRoutes = require('./routes/phanCongTourRoutes');
const chatRoutes = require('./routes/chat');
const diemDanhRoutes = require('./routes/diemDanhRoutes');
const thongBaoRoutes = require('./routes/thongBaoRoutes');
const fcmRoutes = require('./routes/fcmRoutes');
const danhGiaHuongDanVienRoutes = require('./routes/danhGiaHuongDanVienRoutes');

dotenv.config();

const app = express();

// CORS configuration
const corsOptions = {
    origin: [
        'http://localhost:5000',
        'http://10.0.2.2:5000',
        'http://localhost:5173',
        'http://10.0.2.2:8080',
        'http://localhost:8080',
        'http://172.20.14.92:5000',
        'http://192.168.2.15:5000'
    ],
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    credentials: true,
    optionsSuccessStatus: 204
};
app.use(cors(corsOptions));

// Khởi tạo Firebase Admin SDK
// try {
//   const serviceAccount = {
//     type: process.env.FIREBASE_TYPE,
//     project_id: process.env.FIREBASE_PROJECT_ID,
//     private_key_id: process.env.FIREBASE_PRIVATE_KEY_ID,
//     private_key: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
//     client_email: process.env.FIREBASE_CLIENT_EMAIL,
//     client_id: process.env.FIREBASE_CLIENT_ID,
//     auth_uri: process.env.FIREBASE_AUTH_URI,
//     token_uri: process.env.FIREBASE_TOKEN_URI,
//     auth_provider_x509_cert_url: process.env.FIREBASE_AUTH_PROVIDER_X509_CERT_URL,
//     client_x509_cert_url: process.env.FIREBASE_CLIENT_X509_CERT_URL
//   };

//   admin.initializeApp({
//     credential: admin.credential.cert(serviceAccount)
//   });

//   console.log('Firebase Admin SDK đã được khởi tạo thành công');
// } catch (error) {
//   console.warn('Không thể khởi tạo Firebase Admin SDK:', error.message);
// }

// Middleware
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(bodyParser.json()); 

// Serve static files
const uploadsDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadsDir)) {
    fs.mkdirSync(uploadsDir, { recursive: true });
}
app.use('/uploads', express.static(uploadsDir));
console.log('Uploads directory:', uploadsDir);

// JWT middleware
const authenticateToken = (req, res, next) => {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];
    if (!token) return res.status(401).json({ message: 'Không tìm thấy token' });
    jwt.verify(token, process.env.JWT_SECRET || 'your-secret-key', (err, user) => {
        if (err) return res.status(403).json({ message: 'Token không hợp lệ' });
        req.user = user;
        next();
    });
};

// Connect to database
connectDB();

// Register routes
app.use('/api/vnpay', vnpayRoutes);
app.use('/api/auth', authRouter); 
app.use('/api/tours', tourRouter);
app.use('/api/itineraries', itineraryRouter);
app.use('/api/hotels', hotelRoutes);
app.use('/api/inclusions', inclusionRoutes);
app.use('/api/booking', datTourRoutes);
app.use('/api/bookings', bookingRoutes);
app.use('/api/phan-cong-tour', phanCongTourRoutes);
app.use('/api/chat', chatRoutes);
app.use('/api/diem-danh', diemDanhRoutes);
app.use('/api/thong-bao', thongBaoRoutes);
app.use('/api/fcm', fcmRoutes);
app.use('/api/danh-gia-huong-dan-vien', danhGiaHuongDanVienRoutes);
app.get('/api/media/tour/:id', TourController.getMediaByTourId);

// Error handling middleware
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).send('Something broke!');
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server is running on port ${PORT}`);
    console.log(`Server is accessible at:`);
    console.log(`- http://localhost:${PORT}`);
    console.log(`- http://10.0.2.2:${PORT}`);
});

