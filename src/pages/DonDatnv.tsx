import React, { useEffect, useState } from "react";
import axios from "axios";
import { useNavigate } from "react-router-dom";

const EmployeeDashboard: React.FC = () => {
  interface DatTourDTO {
    dat_tour_id?: number;
    ho_ten: string;
    ma_tour: string;
    ten_tour: string;
    ngay_dat?: string;
    ngay_khoi_hanh: string;
    so_luong_nguoi_lon: number;
    so_luong_tre_em: number;
    tong_tien: number;
    trang_thai_don: TrangThaiDon;
    thoi_gian_tao?: string;
    thoi_gian_cap_nhat?: string;
    nguoi_cap_nhat?: number;
    so_tien_thanh_toan?: number;
    ngay_thanh_toan?: string;
    phuong_thuc?: PhuongThuc;
    trang_thai_thanh_toan?: TrangThaiThanhToan;
    thong_bao_loi?: string;
    ly_do_tu_choi?: string;
  }

  enum TrangThaiDon {
    ChoXuLy = "ChoXuLy",
    DaXacNhan = "DaXacNhan",
    DaHuy = "DaHuy",
    DaHoanThanh = "DaHoanThanh",
    DangChuanBiTour = "DangChuanBiTour",
  }

  enum PhuongThuc {
    MoMo = "MoMo",
    ZaloPay = "ZaloPay",
    ChuyenKhoan = "ChuyenKhoan",
    VNPay = "VNPay",
  }

  enum TrangThaiThanhToan {
    ThanhCong = "ThanhCong",
    ThatBai = "ThatBai",
    ChoXuLy = "ChoXuLy",
    HoanTien = "HoanTien",
  }

  const DATTOUR_API_BASE_URL = "http://localhost:5000/api/booking";
  const authHeader = localStorage.getItem("authHeader") || "";
  const axiosInstance = axios.create({
    headers: { Authorization: authHeader },
    withCredentials: true,
  });

  const navigate = useNavigate();
  const [datTours, setDatTours] = useState<DatTourDTO[]>([]);
  const [error, setError] = useState<string>("");
  const [filter, setFilter] = useState({
    maTour: "",
    tenTour: "",
    tenKhachHang: "",
    trangThaiDon: "",
    trangThaiThanhToan: "",
  });
  const [rejectReason, setRejectReason] = useState<string>("");
  const [showRejectModal, setShowRejectModal] = useState<number | null>(null);
  const [showEditModal, setShowEditModal] = useState<number | null>(null);
  const [editForm, setEditForm] = useState<Partial<DatTourDTO>>({});
  const [chatMessages, setChatMessages] = useState<{ user: string; message: string }[]>([]);
  const [chatInput, setChatInput] = useState<string>("");

  const faq = [
    { question: "Chính sách hoàn tiền là gì?", answer: "Nếu hủy trước 7 ngày, hoàn 100%; trước 3 ngày, hoàn 50%; sau đó không hoàn tiền." },
    { question: "Làm thế nào để thay đổi số lượng người?", answer: "Liên hệ nhân viên qua chat để cập nhật đơn hàng." },
    { question: "Thanh toán qua MoMo có an toàn không?", answer: "Chúng tôi sử dụng cổng thanh toán MoMo được mã hóa, đảm bảo an toàn." },
  ];

  // Handle 401/403 errors
  axiosInstance.interceptors.response.use(
    (response) => response,
    (error) => {
      if (error.response && (error.response.status === 401 || error.response.status === 403)) {
        setError("Phiên đăng nhập hết hạn, vui lòng đăng nhập lại");
        localStorage.removeItem("authHeader");
        navigate("/login");
      }
      return Promise.reject(error);
    }
  );

  // Fetch bookings with polling
  const fetchDatTours = async () => {
    try {
      const response = await axiosInstance.get(DATTOUR_API_BASE_URL, { params: filter });
      setDatTours(response.data);
    } catch (err: any) {
      setError("Không thể tải danh sách đơn đặt tour: " + err.message);
    }
  };

  useEffect(() => {
    fetchDatTours();
    const intervalId = setInterval(fetchDatTours, 10000); // Poll every 10 seconds
    return () => clearInterval(intervalId);
  }, [filter]);

  const handleConfirmDatTour = async (datTourId: number) => {
    try {
      await axiosInstance.post(`${DATTOUR_API_BASE_URL}/${datTourId}/confirm`, { nguoi_cap_nhat: 6 });
      alert("Xác nhận đơn thành công!");
      fetchDatTours();
    } catch (err: any) {
      setError("Lỗi khi xác nhận đơn: " + err.message);
    }
  };

  const handleRejectDatTour = async (datTourId: number) => {
    if (!rejectReason) {
      setError("Vui lòng nhập lý do từ chối");
      return;
    }
    try {
      await axiosInstance.post(`${DATTOUR_API_BASE_URL}/${datTourId}/reject`, {
        ly_do_tu_choi: rejectReason,
        nguoi_cap_nhat: 6,
      });
      alert("Từ chối đơn thành công!");
      setShowRejectModal(null);
      setRejectReason("");
      fetchDatTours();
    } catch (err: any) {
      setError("Lỗi khi từ chối đơn: " + err.message);
    }
  };

  const handleDeleteDatTour = async (datTourId: number) => {
    if (!window.confirm("Bạn có chắc muốn xóa đơn đặt tour này?")) return;
    try {
      await axiosInstance.delete(`${DATTOUR_API_BASE_URL}/${datTourId}`);
      alert("Xóa đơn thành công!");
      fetchDatTours();
    } catch (err: any) {
      setError("Lỗi khi xóa đơn: " + err.message);
    }
  };

  const handleOpenEditModal = (datTour: DatTourDTO) => {
    setEditForm({
      dat_tour_id: datTour.dat_tour_id,
      so_luong_nguoi_lon: datTour.so_luong_nguoi_lon,
      so_luong_tre_em: datTour.so_luong_tre_em,
      ngay_khoi_hanh: datTour.ngay_khoi_hanh.split("T")[0],
      tong_tien: datTour.tong_tien,
      phuong_thuc: datTour.phuong_thuc,
    });
    setShowEditModal(datTour.dat_tour_id!);
  };

  const handleEditDatTour = async (datTourId: number) => {
    try {
      await axiosInstance.put(`${DATTOUR_API_BASE_URL}/${datTourId}/status`, {
        ...editForm,
        nguoi_cap_nhat: 6,
      });
      alert("Chỉnh sửa đơn thành công!");
      setShowEditModal(null);
      setEditForm({});
      fetchDatTours();
    } catch (err: any) {
      setError("Lỗi khi chỉnh sửa đơn: " + err.message);
    }
  };

  const handleUpdateDatTourStatus = async (datTourId: number, trangThai: TrangThaiDon) => {
    try {
      await axiosInstance.put(`${DATTOUR_API_BASE_URL}/${datTourId}/status`, {
        trang_thai_don: trangThai,
        nguoi_cap_nhat: 6,
      });
      alert("Cập nhật trạng thái đơn thành công!");
      fetchDatTours();
    } catch (err: any) {
      setError("Lỗi khi cập nhật trạng thái đơn: " + err.message);
    }
  };

  const handleUpdatePaymentStatus = async (datTourId: number, trangThai: TrangThaiThanhToan) => {
    try {
      await axiosInstance.put(`${DATTOUR_API_BASE_URL}/${datTourId}/payment`, {
        trang_thai_thanh_toan: trangThai,
        nguoi_cap_nhat: 6,
      });
      alert("Cập nhật trạng thái thanh toán thành công!");
      fetchDatTours();
    } catch (err: any) {
      setError("Lỗi khi cập nhật trạng thái thanh toán: " + err.message);
    }
  };

  const handleSendChat = () => {
    if (chatInput.trim()) {
      setChatMessages([...chatMessages, { user: "Nhân viên", message: chatInput }]);
      const faqAnswer = faq.find((item) => chatInput.toLowerCase().includes(item.question.toLowerCase()));
      if (faqAnswer) {
        setChatMessages((prev) => [...prev, { user: "Hệ thống", message: faqAnswer.answer }]);
      }
      setChatInput("");
    }
  };

  return (
    <div className="p-6">
      <h2 className="text-2xl font-bold mb-6">Quản Lý Đơn Đặt Tour</h2>

      {/* Bộ lọc */}
      <div className="bg-gray-100 p-4 rounded mb-6">
        <div className="grid grid-cols-3 gap-4">
          <input
            type="text"
            placeholder="Mã tour"
            value={filter.maTour}
            onChange={(e) => setFilter({ ...filter, maTour: e.target.value })}
            className="border rounded px-2 py-1"
          />
          <input
            type="text"
            placeholder="Tên tour"
            value={filter.tenTour}
            onChange={(e) => setFilter({ ...filter, tenTour: e.target.value })}
            className="border rounded px-2 py-1"
          />
          <input
            type="text"
            placeholder="Tên khách hàng"
            value={filter.tenKhachHang}
            onChange={(e) => setFilter({ ...filter, tenKhachHang: e.target.value })}
            className="border rounded px-2 py-1"
          />
          <select
            value={filter.trangThaiDon}
            onChange={(e) => setFilter({ ...filter, trangThaiDon: e.target.value })}
            className="border rounded px-2 py-1"
          >
            <option value="">Tất cả trạng thái đơn</option>
            {Object.values(TrangThaiDon).map((tt) => (
              <option key={tt} value={tt}>{tt}</option>
            ))}
          </select>
          <select
            value={filter.trangThaiThanhToan}
            onChange={(e) => setFilter({ ...filter, trangThaiThanhToan: e.target.value })}
            className="border rounded px-2 py-1"
          >
            <option value="">Tất cả trạng thái thanh toán</option>
            {Object.values(TrangThaiThanhToan).map((tt) => (
              <option key={tt} value={tt}>{tt}</option>
            ))}
          </select>
        </div>
      </div>

      {/* Bảng đơn đặt tour */}
      <div className="bg-white rounded-lg shadow-lg p-6 overflow-x-auto">
        {error && <p className="text-red-500 mb-4">{error}</p>}
        <table className="min-w-full divide-y divide-gray-200 table-auto">
          <thead className="bg-gray-100">
            <tr>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">ID</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Mã Tour</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Tên Tour</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Khách Hàng</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Ngày Đặt</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Ngày Khởi Hành</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Người Lớn</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Trẻ Em</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Tổng Tiền</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Trạng Thái Đơn</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Thanh Toán</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Số Tiền TT</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Ngày TT</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Phương Thức</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Lý Do Từ Chối</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Hành Động</th>
            </tr>
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {datTours.map((datTour) => (
              <tr key={datTour.dat_tour_id} className="hover">
                <td className="px-6 py-2 text-sm whitespace-nowrap whitespace-nowrap text-gray-600">{datTour.dat_tour_id}</td>
                <td className="text-sm whitespace-nowrap whitespace-nowrap text-gray-600">{datTour.ma_tour}</td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">{datTour.ten_tour}</td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-gray-sm600">{datTour.ho_ten}</td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-sm">{datTour.ngay_dat?.split("T")[0]}</td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-sm">{datTour.ngay_khoi_hanh.split("T")[0]}</td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-sm">{datTour.so_luong_nguoi_lon}</td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-sm">{datTour.so_luong_tre_em}</td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-sm">{datTour.tong_tien}</td>
                <td className="px-6 py-4 whitespace-nowrap text-sm">
                  <select
                    value={datTour.trang_thai_don}
                    onChange={(e) => handleUpdateDatTourStatus(datTour.dat_tour_id!, e.target.value as TrangThaiDon)}
                    className="border pxrounded-2 py-1 px-2"
                  >
                    {Object.entries(TrangThaiDon).map(([key, value]) => (
                      <option key={value} value={value}>{key}</option>
                    ))}
                  </select>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm">
                  <select
                    value={datTour.trang_thai_thanh_toan || ""}
                    onChange={(e) => handleUpdatePaymentStatus(datTour.dat_tour_id!, e.target.value as TrangThaiThanhToan)}
                    className="border pxrounded-2 py-1 px-1"
                  >
                    <option value="">Chọn trạng thái</option>
                    {Object.entries(TrangThaiThanhToan).map(([key, value]) => (
                      <option key={value} value={value}>{key}</option>
                    ))}
                  </select>
                </td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-sm">{datTour.so_tien_thanh_toan || 0}</td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-sm">{datTour.ngay_thanh_toan?.split("T")[0]}</td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-sm">{datTour.phuong_thuc || "-"}</td>
                <td className="px-6 py-4 whitespace-nowrap whitespace-nowrap text-sm">{datTour.ly_do_tu_choi || "-"}</td>
                <td className="px-6 py-4 whitespace-nowrap flex space-x-3">
                  {datTour.trang_thai_don === TrangThaiDon.ChoXuLy && (
                    <>
                      <button
                        onClick={() => handleConfirmDatTour(datTour.dat_tour_id!)}
                        className="text-green-600 hover:text-green-800"
                      >
                        Xác nhận
                      </button>
                      <button
                        onClick={() => setShowRejectModal(datTour.dat_tour_id!)}
                        className="text-red-600 hover:text-red-800"
                      >
                        Từ chối
                      </button>
                      <button
                        onClick={() => handleOpenEditModal(datTour)}
                        className="text-blue-600 hover:text-blue-800"
                      >
                        Sửa
                      </button>
                    </>
                  )}
                  {(datTour.trang_thai_don === TrangThaiDon.ChoXuLy || datTour.trang_thai_don === TrangThaiDon.DaHuy) && (
                    <button
                      onClick={() => handleDeleteDatTour(datTour.dat_tour_id!)}
                      className="text-gray-600 hover:text-gray-800"
                    >
                      Xóa
                    </button>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Modal từ chối đơn */}
      {showRejectModal && (
        <div className="fixed inset-0 bg-gray-600 bg-opacity-50 flex items-center justify-center">
          <div className="bg-white p-6 rounded-lg">
            <h3 className="text-lg font-bold mb-4">Từ chối đơn #{showRejectModal}</h3>
            <textarea
              value={rejectReason}
              onChange={(e) => setRejectReason(e.target.value)}
              placeholder="Nhập lý do từ chối"
              className="border rounded px-2 py-1 w-full mb-4"
            />
            <div className="flex space-x-4">
              <button
                onClick={() => handleRejectDatTour(showRejectModal)}
                className="bg-red-600 text-white px-4 py-2 rounded"
              >
                Xác nhận từ chối
              </button>
              <button
                onClick={() => setShowRejectModal(null)}
                className="bg-gray-600 text-white px-4 py-2 rounded"
              >
                Hủy
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Modal chỉnh sửa đơn */}
      {showEditModal && (
        <div className="fixed inset-0 bg-gray-600 bg-opacity-50 flex items-center justify-center">
          <div className="bg-white p-6 rounded-lg w-96">
            <h3 className="text-lg font-bold mb-4">Chỉnh sửa đơn #{showEditModal}</h3>
            <div className="mb-4">
              <label className="block text-sm font-medium">Số lượng người lớn</label>
              <input
                type="number"
                value={editForm.so_luong_nguoi_lon || ""}
                onChange={(e) => setEditForm({ ...editForm, so_luong_nguoi_lon: parseInt(e.target.value) })}
                className="border rounded px-2 py-1 w-full"
              />
            </div>
            <div className="mb-4">
              <label className="block text-sm font-medium">Số lượng trẻ em</label>
              <input
                type="number"
                value={editForm.so_luong_tre_em || ""}
                onChange={(e) => setEditForm({ ...editForm, so_luong_tre_em: parseInt(e.target.value) })}
                className="border rounded px-2 py-1 w-full"
              />
            </div>
            <div className="mb-4">
              <label className="block text-sm font-medium">Ngày khởi hành</label>
              <input
                type="date"
                value={editForm.ngay_khoi_hanh || ""}
                onChange={(e) => setEditForm({ ...editForm, ngay_khoi_hanh: e.target.value })}
                className="border rounded px-2 py-1 w-full"
              />
            </div>
            <div className="mb-4">
              <label className="block text-sm font-medium">Tổng tiền</label>
              <input
                type="number"
                value={editForm.tong_tien || ""}
                onChange={(e) => setEditForm({ ...editForm, tong_tien: parseFloat(e.target.value) })}
                className="border rounded px-2 py-1 w-full"
              />
            </div>
            <div className="mb-4">
              <label className="block text-sm font-medium">Phương thức thanh toán</label>
              <select
                value={editForm.phuong_thuc || ""}
                onChange={(e) => setEditForm({ ...editForm, phuong_thuc: e.target.value as PhuongThuc })}
                className="border rounded px-2 py-1 w-full"
              >
                <option value="">Chọn phương thức</option>
                {Object.values(PhuongThuc).map((tt) => (
                  <option key={tt} value={tt}>{tt}</option>
                ))}
              </select>
            </div>
            <div className="flex space-x-4">
              <button
                onClick={() => handleEditDatTour(showEditModal)}
                className="bg-blue-600 text-white px-4 py-2 rounded"
              >
                Lưu
              </button>
              <button
                onClick={() => setShowEditModal(null)}
                className="bg-gray-600 text-white px-4 py-2 rounded"
              >
                Hủy
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Chat section */}
      <div className="mt-6 bg-white rounded-lg shadow-lg p-6">
        <h3 className="text-lg font-bold mb-4">Chat Hỗ trợ</h3>
        <div className="h-40 overflow-y-auto border rounded p-2 mb-4">
          {chatMessages.map((msg, index) => (
            <p key={index} className="text-sm">
              <strong>{msg.user}:</strong> {msg.message}
            </p>
          ))}
        </div>
        <div className="flex space-x-2">
          <input
            type="text"
            value={chatInput}
            onChange={(e) => setChatInput(e.target.value)}
            placeholder="Nhập câu hỏi..."
            className="border rounded px-2 py-1 flex-grow"
          />
          <button onClick={handleSendChat} className="bg-blue-600 text-white px-4 py-2 rounded">
            Gửi
          </button>
        </div>
      </div>
    </div>
  );
};

export default EmployeeDashboard;