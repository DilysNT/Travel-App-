import React, { useEffect, useState } from "react";
import axios from "axios";

interface DonDat {
  dat_tour_id: number;
  user: {
    ho_ten: string;
  };
  tour: {
    ten_tour: string;
  };
  ngay_khoi_hanh: string;
  so_luong_nguoi_lon: number;
  so_luong_tre_em: number;
  tong_tien: number | string;
  trang_thai_don: string;
}

const TRANG_THAI_OPTIONS = [
  { value: "ChoXuLy", label: "Chờ xử lý" },
  { value: "DaXacNhan", label: "Đã xác nhận" },
  { value: "DaHuy", label: "Đã hủy" },
];

const QuanLyDonDat: React.FC = () => {
  const [donDatList, setDonDatList] = useState<DonDat[]>([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    fetchDonDat();
  }, []);

  const fetchDonDat = async () => {
    setLoading(true);
    try {
      const authHeader = localStorage.getItem('authHeader') || '';
      const res = await axios.get("http://localhost:5000/api/booking/admin", {
        headers: { Authorization: authHeader },
        withCredentials: true,
      });
      setDonDatList(res.data.datTours || []);
    } catch (err) {
      alert("Không thể tải danh sách đơn đặt!");
    }
    setLoading(false);
  };

  const handleUpdateTrangThai = async (dat_tour_id: number, trang_thai_don: string) => {
    const authHeader = localStorage.getItem('authHeader') || '';
    try {
      await axios.put(
        `http://localhost:5000/api/booking/${dat_tour_id}/confirm`,
        { trang_thai: trang_thai_don },
        { headers: { Authorization: authHeader }, withCredentials: true }
      );
      fetchDonDat();
    } catch (err) {
      alert("Cập nhật trạng thái thất bại!");
    }
  };

  return (
    <div className="container mx-auto p-6">
      <h2 className="text-2xl font-bold mb-6 text-blue-700">Quản lý đơn đặt tour</h2>
      {loading ? (
        <p>Đang tải...</p>
      ) : (
        <div className="bg-white rounded-lg shadow-lg p-6">
          <table className="min-w-full divide-y divide-gray-200">
            <thead className="bg-gray-100">
              <tr>
                <th className="px-4 py-2 text-xs">ID</th>
                <th className="px-4 py-2 text-xs">Khách hàng</th>
                <th className="px-4 py-2 text-xs">Tour</th>
                <th className="px-4 py-2 text-xs">Ngày khởi hành</th>
                <th className="px-4 py-2 text-xs">Người lớn</th>
                <th className="px-4 py-2 text-xs">Trẻ em</th>
                <th className="px-4 py-2 text-xs">Tổng tiền</th>
                <th className="px-4 py-2 text-xs">Trạng thái</th>
              </tr>
            </thead>
            <tbody>
              {donDatList.map((item) => (
                <tr key={item.dat_tour_id}>
                  <td className="px-4 py-2">{item.dat_tour_id}</td>
                  <td className="px-4 py-2">{item.user?.ho_ten}</td>
                  <td className="px-4 py-2">{item.tour?.ten_tour}</td>
                  <td className="px-4 py-2">{new Date(item.ngay_khoi_hanh).toLocaleDateString("vi-VN")}</td>
                  <td className="px-4 py-2">{item.so_luong_nguoi_lon}</td>
                  <td className="px-4 py-2">{item.so_luong_tre_em}</td>
                  <td className="px-4 py-2">{item.tong_tien}</td>
                  <td className="px-4 py-2">
                    <select
                      value={item.trang_thai_don}
                      onChange={e => handleUpdateTrangThai(item.dat_tour_id, e.target.value)}
                      className="border rounded px-2 py-1"
                    >
                      {TRANG_THAI_OPTIONS.map(opt => (
                        <option key={opt.value} value={opt.value}>{opt.label}</option>
                      ))}
                    </select>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
};

export default QuanLyDonDat;