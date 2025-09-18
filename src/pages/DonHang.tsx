import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import axios from "axios";

interface DatTour {
  dat_tour_id: number;
  nguoi_dung_id: number;
  tour_id: number;
  ho_ten: string;
  ma_tour: string;
  ten_tour: string;
  ngay_dat: string;
  ngay_khoi_hanh: string;
  so_luong_nguoi_lon: number;
  so_luong_tre_em: number;
  tong_tien: number;
  trang_thai_don: string;
  thoi_gian_tao: string;
  thoi_gian_cap_nhat: string | null;
  nguoi_cap_nhat: number | null;
  so_tien_thanh_toan: number | null;
  ngay_thanh_toan: string | null;
  phuong_thuc: string | null;
  trang_thai_thanh_toan: string | null;
  thong_bao_loi: string | null;
  ly_do_tu_choi: string | null;
}

const statusColor: { [key: string]: string } = {
  ChoXuLy: "bg-yellow-100 text-yellow-700",
  DaXacNhan: "bg-green-100 text-green-700",
  DaHuy: "bg-red-100 text-red-700",
  DaHoanThanh: "bg-blue-100 text-blue-700",
  DangChuanBiTour: "bg-purple-100 text-purple-700",
};

const DonHang: React.FC = () => {
  const DATTOUR_API_BASE_URL = "http://localhost:5000/api/booking";
  const authHeader = localStorage.getItem("authHeader") || localStorage.getItem("auth") || "";
  const axiosInstance = axios.create({
    headers: { Authorization: authHeader },
    withCredentials: true,
  });

  const navigate = useNavigate();
  const [datTours, setDatTours] = useState<DatTour[]>([]);
  const [error, setError] = useState<string>("");

  // Handle 401/403 errors
  axiosInstance.interceptors.response.use(
    (response) => response,
    (error) => {
      if (error.response && (error.response.status === 401 || error.response.status === 403)) {
        setError("Phiên đăng nhập hết hạn, vui lòng đăng nhập lại");
        localStorage.removeItem("authHeader");
        localStorage.removeItem("auth");
        navigate("/login");
      }
      return Promise.reject(error);
    }
  );

  // Fetch bookings
  const fetchDatTours = async () => {
    try {
      const response = await axiosInstance.get(DATTOUR_API_BASE_URL);
      setDatTours(response.data);
    } catch (err: any) {
      // Luôn lấy message là string
      let msg = "Không thể tải danh sách đơn đặt tour";
      if (err?.response?.data?.message) {
        msg += ": " + err.response.data.message;
      } else if (typeof err.message === "string") {
        msg += ": " + err.message;
      }
      setError(msg);
    }
  };

  // Polling for real-time updates
  useEffect(() => {
    fetchDatTours();
    const intervalId = setInterval(fetchDatTours, 10000); // Poll every 10 seconds
    return () => clearInterval(intervalId);
  }, []);

  return (
    <div className="container mx-auto p-4">
      <h2 className="text-3xl font-bold text-gray-800 mb-8 text-center">Quản Lý Đơn Đặt Tour</h2>
      {error && <p className="text-red-500 mb-4">{error}</p>}
      <div className="bg-white shadow-lg rounded-lg p-6 overflow-x-auto">
        <table className="min-w-full table-auto">
          <thead>
            <tr className="bg-gradient-to-r from-blue-100 to-blue-200">
              <th className="px-4 py-2 text-left text-sm font-semibold">ID</th>
              <th className="px-4 py-2 text-left text-sm font-semibold">Mã Tour</th>
              <th className="px-4 py-2 text-left text-sm font-semibold">Tên Tour</th>
              <th className="px-4 py-2 text-left text-sm font-semibold">Khách Hàng</th>
              <th className="px-4 py-2 text-left text-sm font-semibold">Ngày Đặt</th>
              <th className="px-4 py-2 text-left text-sm font-semibold">Ngày Khởi Hành</th>
              <th className="px-4 py-2 text-center text-sm font-semibold">Người Lớn</th>
              <th className="px-4 py-2 text-center text-sm font-semibold">Trẻ Em</th>
              <th className="px-4 py-2 text-center text-sm font-semibold">Tổng Tiền</th>
              <th className="px-4 py-2 text-center text-sm font-semibold">Trạng Thái Đơn</th>
              <th className="px-4 py-2 text-center text-sm font-semibold">Trạng Thái TT</th>
              <th className="px-4 py-2 text-center text-sm font-semibold">Số Tiền TT</th>
              <th className="px-4 py-2 text-center text-sm font-semibold">Ngày TT</th>
              <th className="px-4 py-2 text-center text-sm font-semibold">Phương Thức</th>
              <th className="px-4 py-2 text-center text-sm font-semibold">Lý Do Từ Chối</th>
            </tr>
          </thead>
          <tbody>
            {datTours.map((datTour, idx) => (
              <tr
                key={datTour.dat_tour_id}
                className={`hover:bg-blue-50 transition ${idx % 2 === 0 ? "bg-white" : "bg-gray-50"}`}
              >
                <td className="border px-4 py-2 text-sm">{datTour.dat_tour_id}</td>
                <td className="border px-4 py-2 text-sm">{datTour.ma_tour}</td>
                <td className="border px-4 py-2 text-sm">{datTour.ten_tour}</td>
                <td className="border px-4 py-2 text-sm">{datTour.ho_ten}</td>
                <td className="border px-4 py-2 text-sm">{datTour.ngay_dat?.split("T")[0] || "-"}</td>
                <td className="border px-4 py-2 text-sm">{datTour.ngay_khoi_hanh.split("T")[0]}</td>
                <td className="border px-4 py-2 text-center text-sm">{datTour.so_luong_nguoi_lon}</td>
                <td className="border px-4 py-2 text-center text-sm">{datTour.so_luong_tre_em}</td>
                <td className="border px-4 py-2 text-center text-sm">{datTour.tong_tien}</td>
                <td className="border px-4 py-2 text-center">
                  <span
                    className={`px-3 py-1 rounded-full text-sm font-semibold ${
                      statusColor[datTour.trang_thai_don] || "bg-gray-100 text-gray-700"
                    }`}
                  >
                    {datTour.trang_thai_don}
                  </span>
                </td>
                <td className="border px-4 py-2 text-center text-sm">{datTour.trang_thai_thanh_toan || "-"}</td>
                <td className="border px-4 py-2 text-center text-sm">{datTour.so_tien_thanh_toan || 0}</td>
                <td className="border px-4 py-2 text-center text-sm">{datTour.ngay_thanh_toan?.split("T")[0] || "-"}</td>
                <td className="border px-4 py-2 text-center text-sm">{datTour.phuong_thuc || "-"}</td>
                <td className="border px-4 py-2 text-center text-sm">{datTour.ly_do_tu_choi || "-"}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
};

export default DonHang;