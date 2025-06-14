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
      ngay_khoi_hanh_list,
      ngay_ket_thuc,
      ghi_chu,
      so_luong_toi_thieu,
      so_luong_toi_da,
      mo_ta,
      nhom_tour,
      nguoi_cap_nhat,
      dia_diem_ids,
      hotel_ids,
      inclusion_ids,
      exclusion_ids,
      itinerary
    } = req.body;

    console.log('Received tour data:', req.body);

    // Validate required fields
    const requiredFields = ['ma_tour', 'ten_tour', 'diem_khoi_hanh', 'diem_den', 'gia', 'so_luong_toi_thieu', 'so_luong_toi_da', 'nhom_tour'];
    const missingFields = requiredFields.filter(field => !req.body[field]);
    
    if (missingFields.length > 0) {
      return res.status(400).json({
        message: 'Thiếu thông tin bắt buộc',
        missingFields: missingFields
      });
    }

    // Check if ma_tour already exists
    const existingTour = await Tour.findOne({ 
      where: { ma_tour },
      attributes: ['tour_id', 'ma_tour', 'ten_tour'] 
    });

    console.log('Existing tour check:', existingTour ? existingTour.toJSON() : 'No existing tour found');

    if (existingTour) {
      return res.status(400).json({
        message: 'Mã tour đã tồn tại',
        error: 'Validation error',
        details: [{
          field: 'ma_tour',
          message: `Mã tour '${ma_tour}' đã được sử dụng cho tour '${existingTour.ten_tour}'. Vui lòng chọn mã tour khác.`
        }]
      });
    }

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

    console.log('Creating tour with data:', tourData);

    const tour = await Tour.create(tourData);
    console.log('Tour created successfully:', tour.toJSON());

    // Create multiple ngay_khoi_hanh records
    if (ngay_khoi_hanh_list && Array.isArray(ngay_khoi_hanh_list)) {
      console.log('Creating departure dates:', ngay_khoi_hanh_list);
      for (const date of ngay_khoi_hanh_list) {
        await NgayKhoiHanh.create({
          tour_id: tour.tour_id,
          ngay_khoi_hanh: new Date(date),
          ghi_chu: ghi_chu || null
        });
      }
    }

    // Associate Diadiem with Tour
    if (dia_diem_ids && Array.isArray(dia_diem_ids)) {
      console.log('Associating destinations:', dia_diem_ids);
      await tour.setDiadiems(dia_diem_ids);
    }

    // Associate Hotels with Tour using raw query
    if (hotel_ids && Array.isArray(hotel_ids)) {
      console.log('Associating hotels:', hotel_ids);
      const hotelValues = hotel_ids.map(hotel_id => ({
        tour_id: tour.tour_id,
        hotel_id: hotel_id
      }));
      
      await sequelize.query(
        'INSERT INTO tour_hotel (tour_id, hotel_id) VALUES ?',
        {
          replacements: [hotelValues.map(v => [v.tour_id, v.hotel_id])],
          type: sequelize.QueryTypes.INSERT
        }
      );
    }

    // Associate Inclusions with Tour using raw query
    if (inclusion_ids && Array.isArray(inclusion_ids)) {
      console.log('Associating inclusions:', inclusion_ids);
      const inclusionValues = inclusion_ids.map(inclusion_id => ({
        tour_id: tour.tour_id,
        inclusion_id: inclusion_id
      }));
      
      await sequelize.query(
        'INSERT INTO tour_inclusion (tour_id, inclusion_id) VALUES ?',
        {
          replacements: [inclusionValues.map(v => [v.tour_id, v.inclusion_id])],
          type: sequelize.QueryTypes.INSERT
        }
      );
    }

    // Associate Exclusions with Tour
    if (exclusion_ids && Array.isArray(exclusion_ids)) {
      console.log('Creating exclusions for tour:', tour.tour_id);
      console.log('Exclusion IDs:', exclusion_ids);
      console.log('Exclusions data:', req.body.exclusions);
      
      // Lấy thông tin exclusions từ request body
      const exclusionsData = req.body.exclusions || [];
      const exclusionsMap = new Map(exclusionsData.map(e => [e.exclusion_id, e]));

      // Tạo các bản ghi exclusions với mo_ta
      for (const exclusion_id of exclusion_ids) {
        const exclusionData = exclusionsMap.get(exclusion_id);
        console.log('Creating exclusion with data:', {
          tour_id: tour.tour_id,
          noi_dung: exclusionData?.noi_dung || '',
          mo_ta: exclusionData?.mo_ta || ''
        });
        
        try {
          const createdExclusion = await Exclusions.create({
            tour_id: tour.tour_id,
            noi_dung: exclusionData?.noi_dung || '',
            mo_ta: exclusionData?.mo_ta || ''
          });
          console.log('Created exclusion:', createdExclusion.toJSON());
        } catch (error) {
          console.error('Error creating exclusion:', error);
          throw error;
        }
      }

      // Kiểm tra lại sau khi tạo
      const createdExclusions = await Exclusions.findAll({
        where: { tour_id: tour.tour_id }
      });
      console.log('All exclusions for tour after creation:', createdExclusions.map(e => e.toJSON()));
    }

    // Create Itinerary records
    if (itinerary && Array.isArray(itinerary)) {
      console.log('Creating itinerary:', JSON.stringify(itinerary, null, 2));
      for (const itin of itinerary) {
        const newItinerary = await Itinerary.create({
          tour_id: tour.tour_id,
          ngay: parseInt(itin.ngay),
          tieu_de: itin.tieu_de,
          gio: itin.gio || null
        });

        // Associate Diadiem with Itinerary
        if (itin.diadiem_ids && Array.isArray(itin.diadiem_ids) && itin.diadiem_ids.length > 0) {
          console.log('Associating destinations with itinerary:', JSON.stringify(itin.diadiem_ids, null, 2));
          
          // Kiểm tra xem các dia_diem_id có tồn tại không
          const existingDiadiems = await Diadiem.findAll({
            where: {
              dia_diem_id: {
                [Op.in]: itin.diadiem_ids
              }
            }
          });

          if (existingDiadiems.length !== itin.diadiem_ids.length) {
            throw new Error('Một hoặc nhiều địa điểm không tồn tại');
          }

          // Tạo các bản ghi itinerary_diadiems
          const itineraryDiadiemValues = itin.diadiem_ids.map(dia_diem_id => ({
            itinerary_id: newItinerary.itinerary_id,
            dia_diem_id: dia_diem_id
          }));
          
          await sequelize.query(
            'INSERT INTO itinerary_diadiems (itinerary_id, dia_diem_id) VALUES ?',
            {
              replacements: [itineraryDiadiemValues.map(v => [v.itinerary_id, v.dia_diem_id])],
              type: sequelize.QueryTypes.INSERT
            }
          );
        }
      }
    }

    res.status(201).json({
      message: 'Tạo tour thành công',
      tour: tour
    });
  } catch (error) {
    console.error('Error creating tour:', error);
    console.error('Error details:', {
      name: error.name,
      message: error.message,
      errors: error.errors,
      parent: error.parent
    });
    
    res.status(500).json({ 
      message: 'Lỗi khi tạo tour', 
      error: error.message,
      details: error.errors ? error.errors.map(e => ({
        field: e.path,
        message: e.message
      })) : null
    });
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
      return res.status(404).json({ message: 'Không tìm thấy tour' });
    }
    
    return res.json(tour);
  } catch (error) {
    console.error('Error getting tour:', error);
    return res.status(500).json({ message: 'Lỗi khi lấy thông tin tour' });
  }
};

const updateTour = async (req, res) => {
  try {
    const tour = await Tour.findByPk(req.params.id);
    if (!tour) {
      return res.status(404).json({ message: 'Không tìm thấy tour' });
    }

    const {
      ma_tour,
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia,
      so_luong_toi_thieu,
      so_luong_toi_da,
      mo_ta,
      nhom_tour,
      nguoi_cap_nhat,
      dia_diem_ids,
      hotel_ids,
      inclusion_ids,
      exclusion_ids,
      exclusions,
      itinerary
    } = req.body;

    // Cập nhật thông tin cơ bản của tour
    await tour.update({
      ma_tour,
      ten_tour,
      diem_khoi_hanh,
      diem_den,
      gia: parseFloat(gia),
      so_luong_toi_thieu: parseInt(so_luong_toi_thieu),
      so_luong_toi_da: parseInt(so_luong_toi_da),
      mo_ta,
      nhom_tour,
      nguoi_cap_nhat: nguoi_cap_nhat ? parseInt(nguoi_cap_nhat) : null
    });

    // Cập nhật exclusions
    if (exclusion_ids && Array.isArray(exclusion_ids)) {
      // Xóa các exclusions cũ
      await Exclusions.destroy({
        where: { tour_id: tour.tour_id }
      });

      // Lấy thông tin exclusions từ request body
      const exclusionsData = exclusions || [];
      const exclusionsMap = new Map(exclusionsData.map(e => [e.exclusion_id, e]));

      // Tạo các bản ghi exclusions mới với mo_ta
      for (const exclusion_id of exclusion_ids) {
        const exclusionData = exclusionsMap.get(exclusion_id);
        await Exclusions.create({
          tour_id: tour.tour_id,
          noi_dung: exclusionData?.noi_dung || '',
          mo_ta: exclusionData?.mo_ta || ''
        });
      }
    }

    // Cập nhật các liên kết khác
    if (dia_diem_ids) await tour.setDiadiems(dia_diem_ids);
    if (hotel_ids) await tour.setHotels(hotel_ids);
    if (inclusion_ids) await tour.setInclusions(inclusion_ids);

    // Cập nhật itinerary
    if (itinerary && Array.isArray(itinerary)) {
      // Xóa các itinerary cũ
      await Itinerary.destroy({
        where: { tour_id: tour.tour_id }
      });

      // Tạo các itinerary mới
      for (const itin of itinerary) {
        const newItinerary = await Itinerary.create({
          tour_id: tour.tour_id,
          ngay: parseInt(itin.ngay),
          tieu_de: itin.tieu_de,
          gio: itin.gio || null
        });

        // Associate Diadiem with Itinerary
        if (itin.diadiem_ids && Array.isArray(itin.diadiem_ids) && itin.diadiem_ids.length > 0) {
          console.log('Associating destinations with itinerary:', JSON.stringify(itin.diadiem_ids, null, 2));
          
          // Kiểm tra xem các dia_diem_id có tồn tại không
          const existingDiadiems = await Diadiem.findAll({
            where: {
              dia_diem_id: {
                [Op.in]: itin.diadiem_ids
              }
            }
          });

          if (existingDiadiems.length !== itin.diadiem_ids.length) {
            throw new Error('Một hoặc nhiều địa điểm không tồn tại');
          }

          // Tạo các bản ghi itinerary_diadiems
          const itineraryDiadiemValues = itin.diadiem_ids.map(dia_diem_id => ({
            itinerary_id: newItinerary.itinerary_id,
            dia_diem_id: dia_diem_id
          }));
          
          await sequelize.query(
            'INSERT INTO itinerary_diadiems (itinerary_id, dia_diem_id) VALUES ?',
            {
              replacements: [itineraryDiadiemValues.map(v => [v.itinerary_id, v.dia_diem_id])],
              type: sequelize.QueryTypes.INSERT
            }
          );
        }
      }
    }

    res.json({ message: 'Cập nhật tour thành công', tour });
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
    console.log('Getting exclusions for tour_id:', req.params.id);
    
    const exclusions = await Exclusions.findAll({
      where: { tour_id: req.params.id },
      attributes: ['exclusion_id', 'noi_dung', 'mo_ta']
    });
    
    console.log('Found exclusions:', exclusions);
    
    // Trả về mảng rỗng nếu không tìm thấy exclusions
    res.json(exclusions || []);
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
        attributes: ['itinerary_id', 'ngay', 'tieu_de', 'gio', 'thoi_gian_tao', 'thoi_gian_cap_nhat'],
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

const getAllExclusions = async (req, res) => {
  try {
    const exclusions = await Exclusions.findAll({
      attributes: ['exclusion_id', 'noi_dung', 'mo_ta'],
      order: [['exclusion_id', 'ASC']]
    });
    res.json(exclusions);
  } catch (error) {
    console.error('Error getting all exclusions:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách dịch vụ không bao gồm' });
  }
};

const getAllDestinations = async (req, res) => {
  try {
    const destinations = await Diadiem.findAll({
      order: [['dia_diem_id', 'ASC']]
    });
    res.json(destinations);
  } catch (error) {
    console.error('Error getting all destinations:', error);
    res.status(500).json({ message: 'Lỗi khi lấy danh sách địa điểm' });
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
  getItineraryByTourId,
  getAllExclusions,
  getAllDestinations
};