const HotelList = require('../models/HotelList');
const Tour = require('../models/Tour');
const { sequelize } = require('../config/db');

// Lấy danh sách tất cả khách sạn
exports.getAllHotels = async (req, res) => {
  try {
    const hotels = await HotelList.findAll({
      order: [['hotel_id', 'ASC']]
    });
    res.json(hotels);
  } catch (error) {
    console.error('Error in getAllHotels:', error);
    res.status(500).json({ message: error.message });
  }
};

// Lấy thông tin chi tiết một khách sạn
exports.getHotelById = async (req, res) => {
  try {
    const hotel = await HotelList.findByPk(req.params.id);
    if (!hotel) {
      res.status(404).json({ message: 'Không tìm thấy khách sạn' });
    }
    res.json(hotel);
  } catch (error) {
    console.error('Error in getHotelById:', error);
    res.status(500).json({ message: error.message });
  }
};

// Lấy danh sách khách sạn theo tour
exports.getHotelsByTour = async (req, res) => {
  try {
    const tourId = req.params.tourId;
    
    const hotels = await sequelize.query(
      `SELECT h.* 
       FROM hotel_list h
       INNER JOIN tour_hotel th ON h.hotel_id = th.hotel_id
       WHERE th.tour_id = ?`,
      {
        replacements: [tourId],
        type: sequelize.QueryTypes.SELECT
      }
    );
    
    console.log('Hotels found for tour', tourId, ':', hotels.length);
    res.json(hotels);
  } catch (error) {
    console.error('Error in getHotelsByTour:', error);
    res.status(500).json({ message: error.message });
  }
};

// Tạo khách sạn mới
exports.createHotel = async (req, res) => {
  try {
    const hotel = await HotelList.create(req.body);
    res.status(201).json(hotel);
  } catch (error) {
    console.error('Error in createHotel:', error);
    res.status(400).json({ message: error.message });
  }
};

// Cập nhật thông tin khách sạn
exports.updateHotel = async (req, res) => {
  try {
    const hotel = await HotelList.findByPk(req.params.id);
    if (!hotel) {
      res.status(404).json({ message: 'Không tìm thấy khách sạn' });
    }
    await hotel.update(req.body);
    res.json(hotel);
  } catch (error) {
    console.error('Error in updateHotel:', error);
    res.status(400).json({ message: error.message });
  }
};

// Xóa khách sạn
exports.deleteHotel = async (req, res) => {
  try {
    const hotel = await HotelList.findByPk(req.params.id);
    if (!hotel) {
      res.status(404).json({ message: 'Không tìm thấy khách sạn' });
    }
    await hotel.destroy();
    res.json({ message: 'Đã xóa khách sạn thành công' });
  } catch (error) {
    console.error('Error in deleteHotel:', error);
    res.status(500).json({ message: error.message });
  }
}; 