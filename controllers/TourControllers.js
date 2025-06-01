const { Tour, User, Media, Booking } = require('../models');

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
      so_luong_toi_thieu,
      so_luong_toi_da,
      mo_ta,
      nhom_tour,
      nguoi_cap_nhat,
    } = req.body;

    const tourData = {
      ma_tour,
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia: parseFloat(gia),
      ngay_khoi_hanh: new Date(ngay_khoi_hanh),
      ngay_ket_thuc: new Date(ngay_ket_thuc),
      so_luong_toi_thieu: parseInt(so_luong_toi_thieu),
      so_luong_toi_da: parseInt(so_luong_toi_da),
      mo_ta,
      nhom_tour,
      trang_thai: 'ChoDuyet',
      nguoi_cap_nhat: nguoi_cap_nhat ? parseInt(nguoi_cap_nhat) : null,
    };

    console.log('Tour data to create:', tourData);

    const tour = await Tour.create(tourData);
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
        { model: User, as: 'nguoi_cap_nhat_user', attributes: ['nguoi_dung_id', 'ho_ten'] },
      ],
    });

    const toursWithRemainingSlots = await Promise.all(
      tours.map(async (tour) => {
        const bookings = await Booking.findAll({
          where: { tour_id: tour.tour_id, trang_thai_don: 'DaDuyet' },
        });
        const bookedSlots = bookings.reduce(
          (sum, booking) => sum + booking.so_luong_nguoi_lon + booking.so_luong_tre_em,
          0,
        );
        const soLuongConTrong = tour.so_luong_toi_da - bookedSlots;
        return {
          ...tour.toJSON(),
          so_luong_con_trong: soLuongConTrong >= 0 ? soLuongConTrong : 0,
        };
      }),
    );

    res.status(200).json(toursWithRemainingSlots);
  } catch (error) {
    console.error('Error fetching tours:', error);
    res.status(500).json({ message: 'Error fetching tours', error: error.message });
  }
};

const getTourById = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id, {
      include: [{ model: User, attributes: ['nguoi_dung_id', 'ho_ten'], as: 'nguoi_cap_nhat_user' }],
    });
    if (!tour) return res.status(404).json({ message: 'Tour not found' });
    res.status(200).json(tour);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching tour', error: error.message });
  }
};

const updateTour = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id);
    if (!tour) return res.status(404).json({ message: 'Tour not found' });

    const {
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia,
      ngay_khoi_hanh,
      ngay_ket_thuc,
      so_luong_toi_thieu,
      so_luong_toi_da,
      mo_ta,
      nhom_tour,
      trang_thai,
      nguoi_cap_nhat,
    } = req.body;

    await tour.update({
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia: parseFloat(gia),
      ngay_khoi_hanh: new Date(ngay_khoi_hanh),
      ngay_ket_thuc: new Date(ngay_ket_thuc),
      so_luong_toi_thieu: parseInt(so_luong_toi_thieu),
      so_luong_toi_da: parseInt(so_luong_toi_da),
      mo_ta,
      nhom_tour,
      trang_thai,
      nguoi_cap_nhat: nguoi_cap_nhat ? parseInt(nguoi_cap_nhat) : null,
      thoi_gian_cap_nhat: new Date(),
    });

    res.status(200).json(tour);
  } catch (error) {
    res.status(500).json({ message: 'Error updating tour', error: error.message });
  }
};

const getMediaByTourId = async (req, res) => {
  try {
    const tourId = req.params.id;
    console.log('Fetching media for tour:', tourId);
    console.log('Media model:', Media);
    
    const media = await Media.findAll({
      where: { tour_id: tourId, loai_media: 'HinhAnh' },
      attributes: ['media_id', 'tour_id', 'loai_media', 'url_media', 'thoi_gian_tao'],
    });

    if (!media || media.length === 0) {
      return res.status(404).json({ message: 'No media found for this tour' });
    }

    const mediaWithFileName = media.map(item => ({
      ...item.toJSON(),
      url_media: item.url_media.split('/').pop(), // Extract filename, e.g., dalat.jpg
    }));

    res.status(200).json(mediaWithFileName);
  } catch (error) {
    console.error('Error fetching media:', error);
    res.status(500).json({ message: 'Error fetching media', error: error.message });
  }
};

module.exports = {
  createTour,
  getAllTours,
  getTourById,
  updateTour,
  getMediaByTourId,
};