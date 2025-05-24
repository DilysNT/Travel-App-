const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const { connectDB } = require('./config/db'); // Sửa lại dòng này
const tourRoutes = require('./routes/tour');
const bookingRoutes = require('./routes/booking');
const dotenv = require('dotenv');

dotenv.config();


const app = express();

app.use(cors());
app.use(bodyParser.json());
connectDB(); 

app.use('/api/tours', tourRoutes);
app.use('/api/bookings', bookingRoutes);

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
    console.log(`Server is running on port ${PORT}`);
});
