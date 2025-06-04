const db = require('../config/db');
const { Itinerary, Diadiem, ItineraryDiadiem } = require('../models/associations');

const ItineraryController = {
  getItineraryDestinations: async (req, res) => {
    const { itinerary_id } = req.params;

    try {
      const query = `
        SELECT 
          i.itinerary_id,
          i.tour_id,
          i.ngay,
          d.dia_diem_id,
          d.ma_dia_diem,
          d.ten AS ten_dia_diem,
          d.mo_ta,
          d.vi_tri
        FROM itinerary i
        LEFT JOIN itinerary_diadiem id ON i.itinerary_id = id.itinerary_id
        LEFT JOIN diadiem d ON id.dia_diem_id = d.dia_diem_id
        WHERE i.itinerary_id = ?;
      `;
      
      const [results] = await db.query(query, [itinerary_id]);

      if (results.length === 0) {
        return res.status(404).json({ message: 'Không tìm thấy lịch trình hoặc địa điểm' });
      }

      const itineraryData = {
        itinerary_id: results[0].itinerary_id,
        tour_id: results[0].tour_id,
        ngay: results[0].ngay,
        destinations: results.map(row => ({
          dia_diem_id: row.dia_diem_id,
          ma_dia_diem: row.ma_dia_diem,
          location: row.ten_dia_diem,
          description: row.mo_ta || 'Không có mô tả',
          vi_tri: row.vi_tri ? row.vi_tri.split(',').map(coord => coord.trim()) : ['0.0', '0.0']
        }))
      };

      res.status(200).json(itineraryData);
    } catch (error) {
      console.error('Error fetching itinerary destinations:', error);
      res.status(500).json({ message: 'Lỗi server', error });
    }
  },

  addDestinationToItinerary: async (req, res) => {
    const { itinerary_id } = req.params;
    const { dia_diem_id } = req.body;

    try {
      // Check if itinerary exists
      const itinerary = await Itinerary.findByPk(itinerary_id);
      if (!itinerary) {
        return res.status(404).json({ message: 'Không tìm thấy lịch trình' });
      }

      // Check if destination exists
      const destination = await Diadiem.findByPk(dia_diem_id);
      if (!destination) {
        return res.status(404).json({ message: 'Không tìm thấy địa điểm' });
      }

      // Check if the association already exists
      const existingAssociation = await ItineraryDiadiem.findOne({
        where: {
          itinerary_id,
          dia_diem_id
        }
      });

      if (existingAssociation) {
        return res.status(400).json({ message: 'Địa điểm đã tồn tại trong lịch trình' });
      }

      // Create the association
      await ItineraryDiadiem.create({
        itinerary_id,
        dia_diem_id
      });

      res.status(201).json({ message: 'Thêm địa điểm vào lịch trình thành công' });
    } catch (error) {
      console.error('Error adding destination to itinerary:', error);
      res.status(500).json({ message: 'Lỗi server', error });
    }
  },

  removeDestinationFromItinerary: async (req, res) => {
    const { itinerary_id, dia_diem_id } = req.params;

    try {
      // Check if the association exists
      const association = await ItineraryDiadiem.findOne({
        where: {
          itinerary_id,
          dia_diem_id
        }
      });

      if (!association) {
        return res.status(404).json({ message: 'Không tìm thấy địa điểm trong lịch trình' });
      }

      // Remove the association
      await association.destroy();

      res.status(200).json({ message: 'Xóa địa điểm khỏi lịch trình thành công' });
    } catch (error) {
      console.error('Error removing destination from itinerary:', error);
      res.status(500).json({ message: 'Lỗi server', error });
    }
  }
};

module.exports = ItineraryController;