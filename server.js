const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const { connectDB } = require('./config/db');
const tourRoutes = require('./routes/tour');
const bookingRoutes = require('./routes/booking');
const authRoutes = require('./routes/auth'); // Add auth routes
const vnpayRoutes = require('./routes/vnpay');
const dotenv = require('dotenv');
const path = require('path');
const fs = require('fs');

dotenv.config('.env');

const app = express();

// Cấu hình CORS
const corsOptions = {
  origin: ['http://10.0.2.2:8080', 'http://localhost:8080','http://localhost:5173'],
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  credentials: true
};

app.use(cors(corsOptions));

// Tạo thư mục uploads nếu chưa tồn tại
const uploadsDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadsDir)) {
    fs.mkdirSync(uploadsDir, { recursive: true });
}

app.use(express.urlencoded({ extended: true }));
app.use(bodyParser.json());
connectDB();

// Cấu hình phục vụ file tĩnh
app.use('/uploads', express.static(uploadsDir));
console.log('Uploads directory:', uploadsDir);

app.use('/api/tours', tourRoutes);
app.use('/api/bookings', bookingRoutes);
app.use('/api/vnpay', vnpayRoutes);
app.use('/auth', authRoutes); //

const PORT = process.env.PORT || 5000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server is running on port ${PORT}`);
  console.log(`Server is accessible at:`);
  console.log(`- http://localhost:${PORT}`);
  console.log(`- http://10.0.2.2:${PORT}`);
});