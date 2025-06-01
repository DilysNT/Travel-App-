const express = require('express');
const cors = require('cors');
const vnpayRoutes = require('./routes/vnpay');
const authRouter = require('./routes/auth');
const app = express();

// CORS configuration
app.use(cors({
    origin: ['http://localhost:5000', 'http://10.0.2.2:5000'],
    methods: ['GET', 'POST'],
    credentials: true
}));

app.use(express.json());
app.use('/api/vnpay', vnpayRoutes);
app.use('/auth', authRouter);
// ... existing code ...