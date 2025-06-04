const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');
const {
  Tour,
  User,
  Media,
  Booking,
  Itinerary,
  HotelList,
  Exclusions,
  Diadiem,
  ItineraryDiadiem,
  NgayKhoiHanh,
  TourHotel,
  Inclusion,
  TourInclusion
} = require('../models/associations');
const { Op } = require('sequelize');

const createTour = async (req, res) => {
  try {
    const {
      ma_tour,
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia,
      ngay_khoi_hanh,
      ngay_ket_thuc,
      ghi_chu,
      so_luong_toi_thieu,
      so_luong_toi_da,
      mo_ta,
      nhom_tour,
      nguoi_cap_nhat,
      dia_diem_ids,
    } = req.body;

    const tourData = {
      ma_tour,
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia: parseFloat(gia),
      so_luong_toi_thieu: parseInt(so_luong_toi_thieu),
      so_luong_toi_da: parseInt(so_luong_toi_da),
      mo_ta,
      nhom_tour,
      trang_thai: 'ChoDuyet',
      nguoi_cap_nhat: nguoi_cap_nhat ? parseInt(nguoi_cap_nhat) : null,
      ngay_ket_thuc: ngay_ket_thuc ? new Date(ngay_ket_thuc) : null
    };

    const tour = await Tour.create(tourData);

    // Create ngay_khoi_hanh record
    if (ngay_khoi_hanh) {
      const ngayKhoiHanh = await NgayKhoiHanh.create({
        tour_id: tour.tour_id,
        ngay_khoi_hanh: new Date(ngay_khoi_hanh),
        ghi_chu: ghi_chu || null
      });
      
      // Update tour with ngay_khoi_hanh_id
      await tour.update({
        ngay_khoi_hanh_id: ngayKhoiHanh.ngay_khoi_hanh_id
      });
    }

    // Associate Diadiem with Tour
    if (dia_diem_ids && Array.isArray(dia_diem_ids)) {
      await tour.setDiadiems(dia_diem_ids);
    }

    res.status(201).json(tour);
  } catch (error) {
    console.error('Error creating tour:', error);
    res.status(500).json({ message: 'Error creating tour', error: error.message });
  }
};

const getAllTours = async (req, res) => {
  try {
    const tours = await Tour.findAll({
      include: [
        {
          model: NgayKhoiHanh,
          as: 'ngay_khoi_hanh'
        }
      ]
    });
    res.json(tours);
  } catch (error) {
    console.error('Error getting tours:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách tour' });
  }
};

const getTourById = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id, {
      include: [
        {
          model: NgayKhoiHanh,
          as: 'ngay_khoi_hanh'
        }
      ]
    });
    if (!tour) {
      res.status(404).json({ message: 'Không tìm thấy tour' });
    }
    res.json(tour);
  } catch (error) {
    console.error('Error getting tour:', error);
    res.status(500).json({ message: 'Lỗi khi lấy thông tin tour' });
  }
};

const updateTour = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id);
    if (!tour) {
     res.status(404).json({ message: 'Không tìm thấy tour' });
    }
    await tour.update(req.body);
    res.json(tour);
  } catch (error) {
    console.error('Error updating tour:', error);
    res.status(500).json({ message: 'Lỗi khi cập nhật tour' });
  }
};

const getMediaByTourId = async (req, res) => {
  try {
    const media = await Media.findAll({
      where: { tour_id: req.params.id }
    });
    res.json(media);
  } catch (error) {
    console.error('Error getting media:', error);
    res.status(500).json({ message: 'Lỗi khi lấy media của tour' });
  }
};

const updateTourStatus = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id);
    if (!tour) {
    res.status(404).json({ message: 'Không tìm thấy tour' });
    }
    await tour.update({ trang_thai: req.body.trang_thai });
    res.json(tour);
  } catch (error) {
    console.error('Error updating tour status:', error);
    res.status(500).json({ message: 'Lỗi khi cập nhật trạng thái tour' });
  }
};

const deleteTour = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id);
    if (!tour) {
      res.status(404).json({ message: 'Không tìm thấy tour' });
    }
    await tour.destroy();
    res.json({ message: 'Xóa tour thành công' });
  } catch (error) {
    console.error('Error deleting tour:', error);
    res.status(500).json({ message: 'Lỗi khi xóa tour' });
  }
};

const getDeparturesByTourId = async (req, res) => {
  try {
    const departures = await NgayKhoiHanh.findAll({
      where: { tour_id: req.params.id }
    });
    res.json(departures);
  } catch (error) {
    console.error('Error getting departures:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách ngày khởi hành' });
  }
};

const getDestinationsByTourId = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id, {
      include: [{
        model: Diadiem,
        as: 'diadiems',
        attributes: ['dia_diem_id', 'ma_dia_diem', 'ten_dia_diem', 'mo_ta', 'vi_tri'],
        through: {
          attributes: ['tour_diadiem_id', 'thoi_gian_tao']
        }
      }]
    });

    if (!tour) {
      return res.status(404).json({ message: 'Tour not found' });
    }

    res.json(tour.diadiems);
  } catch (error) {
    console.error('Error getting destinations:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách địa điểm' });
  }
};

const getHotelsByTourId = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id, {
      include: [
        {
          model: HotelList,
          as: 'hotels',
          through: { attributes: [] }
        }
      ]
    });

    if (!tour) {
      return res.status(404).json({ message: 'Không tìm thấy tour' });
    }

    res.json(tour.hotels);
  } catch (error) {
    console.error('Error getting hotels:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách khách sạn' });
  }
};

const getInclusionsByTourId = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id, {
      include: [
        {
          model: Inclusion,
          as: 'inclusions',
          through: { attributes: [] }
        }
      ]
    });

    if (!tour) {
      return res.status(404).json({ message: 'Không tìm thấy tour' });
    }

    res.json(tour.inclusions);
  } catch (error) {
    console.error('Error getting inclusions:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách dịch vụ bao gồm' });
  }
};

const getExclusionsByTourId = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id, {
      include: [
        {
          model: Exclusions,
          as: 'exclusions'
        }
      ]
    });
    if (!tour) {
      res.status(404).json({ message: 'Không tìm thấy tour' });
    }
    res.json(tour.exclusions);
  } catch (error) {
    console.error('Error getting exclusions:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách dịch vụ không bao gồm' });
  }
};

const getItineraryByTourId = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id, {
      include: [{
        model: Itinerary,
        as: 'itineraries',
        attributes: ['itinerary_id', 'ngay', 'tieu_de', 'thoi_gian_tao', 'thoi_gian_cap_nhat'],
        include: [{
          model: Diadiem,
          as: 'itinerary_diadiems',
          attributes: ['dia_diem_id', 'ma_dia_diem', 'ten_dia_diem', 'mo_ta', 'vi_tri'],
          through: {
            attributes: []
          }
        }]
      }]
    });

    if (!tour) {
      return res.status(404).json({ message: 'Không tìm thấy tour' });
    }

    res.json(tour.itineraries);
  } catch (error) {
    console.error('Error getting itinerary:', error);
    res.status(500).json({ message: 'Lỗi khi lấy lịch trình tour' });
  }
};

module.exports = {
  createTour,
  getAllTours,
  getTourById,
  updateTour,
  getMediaByTourId,
  updateTourStatus,
  deleteTour,
  getDeparturesByTourId,
  getDestinationsByTourId,
  getHotelsByTourId,
  getInclusionsByTourId,
  getExclusionsByTourId,
  getItineraryByTourId
};