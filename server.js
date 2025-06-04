const express = require('express');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const bodyParser = require('body-parser');
const dotenv = require('dotenv');
const path = require('path');
const fs = require('fs');
const { connectDB } = require('./config/db');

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
const tourRoutes = require('./routes/tour');

dotenv.config();

const app = express();

// CORS configuration
const corsOptions = {
    origin: ['http://localhost:5000', 'http://10.0.2.2:5000', 'http://localhost:5173', 'http://10.0.2.2:8080', 'http://localhost:8080'],
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    credentials: true,
    optionsSuccessStatus: 204
};
app.use(cors(corsOptions));



// Middleware
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(bodyParser.json()); 

// Serve static files
const uploadsDir = path.join(__dirname, 'Uploads');
if (!fs.existsSync(uploadsDir)) {
    fs.mkdirSync(UploadsDir, { recursive: true });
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
app.use('/api/tours', tourRoutes);
app.get('/api/media/tour/:id', TourController.getMediaByTourId);

// Error handling middleware


const PORT = process.env.PORT || 5000;
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server is running on port ${PORT}`);
    console.log(`Server is accessible at:`);
    console.log(`- http://localhost:${PORT}`);
    console.log(`- http://10.0.2.2:${PORT}`);
});

