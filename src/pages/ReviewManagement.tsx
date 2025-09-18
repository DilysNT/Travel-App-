import React, { useState, useEffect } from 'react';
import axios from 'axios';

interface Review {
  user_name: string;
  guide_name: string;
  id: string | number;
  dat_tour_id: string;
  tour_id: string;
  huong_dan_vien_id: string;
  nguoi_dung_id: string;
  thoi_gian: string;
  diem_ky_nang: number;
  nhan_xet_ky_nang: string;
  diem_thai_do: number;
  nhan_xet_thai_do: string;
  diem_to_chuc: number;
  nhan_xet_to_chuc: string;
  nguoiDanhGia?: {
    nguoi_dung_id: string;
    ho_ten: string;
    email: string;
  };
  huongDanVien?: {
    nguoi_dung_id: string;
    ho_ten: string;
    email: string;
  };
  tour?: {
    tour_id: string;
    ten_tour: string;
    ma_tour: string;
  };
  datTour?: {
    dat_tour_id: string;
    nguoi_dung_id: string;
    tour_id: string;
    ngay_dat: string;
    ngay_khoi_hanh: string;
    so_luong_nguoi_lon: number;
    so_luong_tre_em: number;
    tong_tien: string;
    trang_thai_don: string;
    trang_thai_thanh_toan: string;
    thoi_gian_tao: string;
    thoi_gian_cap_nhat: string;
    nguoi_cap_nhat: string | null;
  };
}

const ReviewManagement: React.FC = () => {
  const [reviews, setReviews] = useState<Review[]>([]);
  const [searchType, setSearchType] = useState<'tour' | 'guide' | 'booking' | 'id'>('tour');
  const [searchId, setSearchId] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchReviews = async () => {
    setLoading(true);
    setError(null);
    try {
      let url = '';
      switch (searchType) {
        case 'tour':
          url = `http://localhost:5000/api/danh-gia-huong-dan-vien/tour/${searchId}`;
          break;
        case 'guide':
          url = `http://localhost:5000/api/danh-gia-huong-dan-vien/guide/${searchId}`;
          break;
        case 'booking':
          url = `http://localhost:5000/api/danh-gia-huong-dan-vien/booking/${searchId}`;
          break;
        case 'id':
          url = `http://localhost:5000/api/danh-gia-huong-dan-vien/${searchId}`;
          break;
      }
      
      const response = await axios.get(url);
      const data = Array.isArray(response.data) ? response.data : [response.data];
      
      // Enrich reviews with nested data directly
      const enrichedReviews = data.map((review: Review) => ({
        ...review,
        guide_name: review.huongDanVien?.ho_ten || `Guide ID: ${review.huong_dan_vien_id}`,
        user_name: review.nguoiDanhGia?.ho_ten || `User ID: ${review.nguoi_dung_id}`,
      }));
      
      setReviews(enrichedReviews);
    } catch (err) {
      setError('Không thể tải dữ liệu đánh giá');
      console.error('Error fetching reviews:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    if (searchId) {
      fetchReviews();
    }
  }, [searchType, searchId]);

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    if (searchId) {
      fetchReviews();
    }
  };

  return (
    <div className="p-6">
      <h1 className="text-2xl font-bold mb-6">Quản lý Đánh giá</h1>
      
      <div className="mb-6">
        <div className="flex gap-4">
          <select
            className="border p-2 rounded bg-white text-gray-800"
            value={searchType}
            onChange={(e) => setSearchType(e.target.value as any)}
          >
            <option value="tour">Theo Tour</option>
            <option value="guide">Theo Hướng dẫn viên</option>
            <option value="booking">Theo Booking</option>
            <option value="id">Theo ID Đánh giá</option>
          </select>
          <input
            type="text"
            value={searchId}
            onChange={(e) => setSearchId(e.target.value)}
            placeholder="Nhập ID"
            className="border p-2 rounded flex-1 bg-white text-gray-800"
          />
          <button
            onClick={handleSearch}
            className="bg-indigo-700 text-white px-4 py-2 rounded hover:bg-indigo-600 transition"
          >
            Tìm kiếm
          </button>
        </div>
      </div>

      {loading && <p className="text-gray-600">Đang tải...</p>}
      {error && <p className="text-red-500">{error}</p>}

      <div className="grid gap-4">
        {reviews.map((review) => (
          <div key={String(review.id)} className="border p-4 rounded shadow bg-white">
            <p><strong>ID Đánh giá:</strong> {review.id}</p>
            <p><strong>Tour:</strong> {review.tour?.ten_tour || review.tour_id || 'N/A'}</p>
            <p><strong>Hướng dẫn viên:</strong> {review.guide_name || 'N/A'}</p>
            <p><strong>Booking ID:</strong> {review.dat_tour_id || 'N/A'} (Người đặt: {review.user_name || 'N/A'})</p>
            <p><strong>Thời gian:</strong> {new Date(review.thoi_gian).toLocaleString() || 'N/A'}</p>
            <p><strong>Điểm kỹ năng:</strong> {review.diem_ky_nang}/5 ({review.nhan_xet_ky_nang || 'N/A'})</p>
            <p><strong>Điểm thái độ:</strong> {review.diem_thai_do}/5 ({review.nhan_xet_thai_do || 'N/A'})</p>
            <p><strong>Điểm tổ chức:</strong> {review.diem_to_chuc}/5 ({review.nhan_xet_to_chuc || 'N/A'})</p>
          </div>
        ))}
      </div>
    </div>
  );
};

export default ReviewManagement;