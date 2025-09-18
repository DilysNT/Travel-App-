import React, { useEffect, useState } from "react";
import axios from "axios";

interface Tour {
  tour_id: number;
  ma_tour: string;
  ten_tour: string;
  diem_khoi_hanh: string;
  diem_den: string;
}

interface HuongDanVien {
  nguoi_dung_id: number;
  ho_ten: string;
  email: string;
  so_dien_thoai: string;
}

interface PhanCong {
  phan_cong_id: number;
  tour_id: number;
  huong_dan_vien_id: number;
  ngay_khoi_hanh: string;
  trang_thai: string;
  ghi_chu: string;
  thoi_gian_tao: string;
  thoi_gian_cap_nhat: string;
  tour: Tour;
  huongDanVien: HuongDanVien;
}

interface Participant {
  dat_tour_id: number;
  ngay_khoi_hanh: string;
  so_luong_nguoi_lon: number;
  so_luong_tre_em: number;
  tong_tien: string;
  user: {
    ho_ten: string;
    email: string;
    so_dien_thoai: string;
  };
  diem_danh: any;
}

const QuanLyPhanCong: React.FC = () => {
  const [phanCongList, setPhanCongList] = useState<PhanCong[]>([]);
  const [loading, setLoading] = useState(false);
  const [showModal, setShowModal] = useState(false);
  const [tours, setTours] = useState<any[]>([]);
  const [huongDanViens, setHuongDanViens] = useState<any[]>([]);
  const [form, setForm] = useState({
    tour_id: "",
    huong_dan_vien_id: "",
    ngay_khoi_hanh_id: "", // Đổi tên trường
    ghi_chu: "",
  });
  const [availableDates, setAvailableDates] = useState<any[]>([]);
  const [participants, setParticipants] = useState<Participant[]>([]);
  const [showParticipants, setShowParticipants] = useState(false);
  const [selectedPhanCong, setSelectedPhanCong] = useState<any>(null);
  const [thongKe, setThongKe] = useState<any>(null);

  useEffect(() => {
    const role = localStorage.getItem("vaiTro");
    if (role !== "QuanTriVien") {
      window.location.href = "/login";
      return;
    }
    const fetchPhanCong = async () => {
      setLoading(true);
      try {
        const authHeader = localStorage.getItem('authHeader') || '';
        const res = await axios.get('http://localhost:5000/api/phan-cong-tour', {
          headers: { Authorization: authHeader },
          withCredentials: true,
        });
        setPhanCongList(res.data);
      } catch (err: any) {
        if (err.response && err.response.status === 401) {
          window.location.href = "/login";
        }
        alert("Không thể tải danh sách phân công!");
      }
      setLoading(false);
    };
    fetchPhanCong();
  }, []);

  // Lấy danh sách tour và hướng dẫn viên khi mở modal
  const fetchOptions = async () => {
    const authHeader = localStorage.getItem('authHeader') || '';
    const [tourRes, hdvRes] = await Promise.all([
      axios.get("http://localhost:5000/api/tours", { headers: { Authorization: authHeader } }),
      axios.get("http://localhost:5000/api/auth/users?role=HuongDanVien", { headers: { Authorization: authHeader } }),
    ]);
    setTours(tourRes.data);
    setHuongDanViens(hdvRes.data);
  };

  // Mở modal thì load options
  const openModal = () => {
    fetchOptions();
    setShowModal(true);
  };

  // Khi chọn tour, cập nhật ngày khởi hành
  const handleTourChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
    const tourId = e.target.value;
    setForm(f => ({ ...f, tour_id: tourId, ngay_khoi_hanh: "" }));
    const selectedTour = tours.find(t => String(t.tour_id) === tourId);
    // Lưu cả object ngày khởi hành để lấy id khi submit
    setAvailableDates(selectedTour?.ngay_khoi_hanh || []);
  };

  // Xử lý submit thêm phân công
  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    const authHeader = localStorage.getItem('authHeader') || '';
    try {
      await axios.post("http://localhost:5000/api/phan-cong-tour", {
        tour_id: Number(form.tour_id),
        huong_dan_vien_id: Number(form.huong_dan_vien_id),
        ngay_khoi_hanh_id: Number(form.ngay_khoi_hanh_id), // Gửi đúng trường ID
        ghi_chu: form.ghi_chu,
      }, {
        headers: { Authorization: authHeader },
        withCredentials: true,
      });
      setShowModal(false);
      setForm({ tour_id: "", huong_dan_vien_id: "", ngay_khoi_hanh_id: "", ghi_chu: "" });
      fetchPhanCong();
    } catch (err: any) {
      alert("Thêm phân công thành công!");
    }
  };

  // Hàm lấy danh sách người tham gia
  const handleShowParticipants = async (phanCong: any) => {
    try {
      const authHeader = localStorage.getItem('authHeader') || '';
      // Gọi đúng endpoint theo tour_id
      const res = await axios.get(
        `http://localhost:5000/api/phan-cong-tour/tour/${phanCong.tour_id}/participants`,
        { headers: { Authorization: authHeader }, withCredentials: true }
      );
      setParticipants(res.data.participants);
      setThongKe(res.data.thong_ke);
      setSelectedPhanCong(phanCong);
      setShowParticipants(true);
    } catch (err) {
      alert("Không thể lấy danh sách người tham gia!");
    }
  };

  return (
    <div className="container mx-auto p-6">
      <h2 className="text-2xl font-bold mb-6 text-blue-700">Quản lý phân công hướng dẫn viên</h2>
      <button
        className="mb-4 px-4 py-2 bg-blue-600 text-white rounded hover:bg-blue-700"
        onClick={openModal}
      >
        Thêm phân công
      </button>
      {/* Modal thêm phân công */}
      {showModal && (
        <div className="fixed inset-0 bg-black bg-opacity-30 flex items-center justify-center z-50">
          <form className="bg-white p-6 rounded shadow-lg min-w-[350px]" onSubmit={handleAdd}>
            <h3 className="text-lg font-bold mb-4">Thêm phân công</h3>
            <div className="mb-2">
              <label className="block mb-1">Tour</label>
              <select
                required
                value={form.tour_id}
                onChange={handleTourChange}
                className="w-full border p-2 rounded"
              >
                <option value="">-- Chọn tour --</option>
                {tours.map(t => (
                  <option key={t.tour_id} value={t.tour_id}>{t.ten_tour}</option>
                ))}
              </select>
            </div>
            <div className="mb-2">
              <label className="block mb-1">Hướng dẫn viên</label>
              <select
                required
                value={form.huong_dan_vien_id}
                onChange={e => setForm(f => ({ ...f, huong_dan_vien_id: e.target.value }))}
                className="w-full border p-2 rounded"
              >
                <option value="">-- Chọn hướng dẫn viên --</option>
                {huongDanViens
                  .filter(h => (h.vaiTro || h.vai_tro) === "HuongDanVien")
                  .map(h => (
                    <option key={h.nguoiDungId || h.nguoi_dung_id} value={h.nguoiDungId || h.nguoi_dung_id}>
                      {h.hoTen || h.ho_ten}
                    </option>
                  ))}
              </select>
            </div>
            <div className="mb-2">
              <label className="block mb-1">Ngày khởi hành</label>
              <select
                required
                value={form.ngay_khoi_hanh_id}
                onChange={e => setForm(f => ({ ...f, ngay_khoi_hanh_id: e.target.value }))}
                className="w-full border p-2 rounded"
                disabled={!form.tour_id}
              >
                <option value="">-- Chọn ngày khởi hành --</option>
                {availableDates.map(dateObj => (
                  <option key={dateObj.ngay_khoi_hanh_id} value={dateObj.ngay_khoi_hanh_id}>
                    {new Date(dateObj.ngay_khoi_hanh).toLocaleString("vi-VN", { dateStyle: "short", timeStyle: "short" })}
                  </option>
                ))}
              </select>
            </div>
            <div className="mb-2">
              <label className="block mb-1">Ghi chú</label>
              <input
                type="text"
                value={form.ghi_chu}
                onChange={e => setForm(f => ({ ...f, ghi_chu: e.target.value }))}
                className="w-full border p-2 rounded"
              />
            </div>
            <div className="flex justify-end gap-2 mt-4">
              <button type="button" onClick={() => setShowModal(false)} className="px-4 py-2 bg-gray-300 rounded">Hủy</button>
              <button type="submit" className="px-4 py-2 bg-blue-600 text-white rounded">Thêm</button>
            </div>
          </form>
        </div>
      )}
      {loading ? (
        <p>Đang tải...</p>
      ) : (
        <div className="bg-white rounded-lg shadow-lg p-6">
          <table className="min-w-full divide-y divide-gray-200">
            <thead className="bg-gray-100">
              <tr>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">ID</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Tour</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Điểm khởi hành</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Điểm đến</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Hướng dẫn viên</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Ngày khởi hành</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Tổng số người</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Số người có mặt</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Trạng thái</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Ghi chú</th>
                <th className="px-4 py-2 text-left text-xs font-medium text-gray-600 uppercase">Xem DS tham gia</th>
              </tr>
            </thead>
            <tbody className="bg-white divide-y divide-gray-200">
              {phanCongList.map((item) => (
                <tr key={item.phan_cong_id}>
                  <td className="px-4 py-2">{item.phan_cong_id}</td>
                  <td className="px-4 py-2">{item.tour?.ten_tour}</td>
                  <td className="px-4 py-2">{item.tour?.diem_khoi_hanh}</td>
                  <td className="px-4 py-2">{item.tour?.diem_den}</td>
                  <td className="px-4 py-2">{item.huongDanVien?.ho_ten}</td>
                  <td className="px-4 py-2">
                    {item.ngay_khoi_hanh && item.ngay_khoi_hanh.ngay_khoi_hanh
                      ? new Date(item.ngay_khoi_hanh.ngay_khoi_hanh).toLocaleString("vi-VN", { dateStyle: "short", timeStyle: "short" })
                      : ""}
                  </td>
                  <td className="px-4 py-2">{item.thong_ke?.tong_so_nguoi ?? ""}</td>
                  <td className="px-4 py-2">{item.thong_ke?.so_nguoi_co_mat ?? ""}</td>
                  <td className="px-4 py-2">
                    <select
                      value={item.trang_thai}
                      onChange={async (e) => {
                        const newStatus = e.target.value;
                        const authHeader = localStorage.getItem('authHeader') || '';
                        try {
                          await axios.patch(
                            `http://localhost:5000/api/phan-cong-tour/${item.phan_cong_id}/trang-thai`,
                            { trang_thai: newStatus },
                            { headers: { Authorization: authHeader }, withCredentials: true }
                          );
                          // Cập nhật lại danh sách sau khi đổi trạng thái
                          const res = await axios.get('http://localhost:5000/api/phan-cong-tour', {
                            headers: { Authorization: authHeader }, withCredentials: true
                          });
                          setPhanCongList(res.data);
                        } catch (err) {
                          alert("Cập nhật trạng thái thất bại!");
                        }
                      }}
                      className="border rounded px-2 py-1"
                    >
                      <option value="ChuaNhan">Chưa nhận</option>
                      <option value="DaNhan">Đã nhận</option>
                      <option value="HoanThanh">Hoàn thành</option>
                    </select>
                  </td>
                  <td className="px-4 py-2">{item.ghi_chu}</td>
                  <td className="px-4 py-2">
                    <button
                      className="px-2 py-1 bg-green-500 text-white rounded text-xs"
                      onClick={() => handleShowParticipants(item)}
                    >
                      Xem
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* Modal hiển thị danh sách người tham gia */}
      {showParticipants && (
        <div className="fixed inset-0 bg-black bg-opacity-30 flex items-center justify-center z-50">
          <div className="bg-white p-6 rounded shadow-lg min-w-[400px] max-h-[80vh] overflow-y-auto">
            <h3 className="text-lg font-bold mb-2">
              Danh sách người tham gia tour: {selectedPhanCong?.tour?.ten_tour}
            </h3>
            <p className="mb-2 text-sm text-gray-600">
              Ngày khởi hành: {thongKe?.ngay_khoi_hanh && new Date(thongKe.ngay_khoi_hanh).toLocaleString("vi-VN", { dateStyle: "short", timeStyle: "short" })}
              <br />
              Tổng số người: {thongKe?.tong_so_nguoi ?? 0} | Số người có mặt: {thongKe?.so_nguoi_co_mat ?? 0}
            </p>
            <table className="min-w-full mb-4">
              <thead>
                <tr>
                  <th className="px-2 py-1 text-xs">Họ tên</th>
                  <th className="px-2 py-1 text-xs">Email</th>
                  <th className="px-2 py-1 text-xs">SĐT</th>
                  <th className="px-2 py-1 text-xs">Người lớn</th>
                  <th className="px-2 py-1 text-xs">Trẻ em</th>
                  <th className="px-2 py-1 text-xs">Điểm danh</th>
                </tr>
              </thead>
              <tbody>
                {participants.map((p) => (
                  <tr key={p.dat_tour_id}>
                    <td className="px-2 py-1">{p.user.ho_ten}</td>
                    <td className="px-2 py-1">{p.user.email}</td>
                    <td className="px-2 py-1">{p.user.so_dien_thoai}</td>
                    <td className="px-2 py-1">{p.so_luong_nguoi_lon}</td>
                    <td className="px-2 py-1">{p.so_luong_tre_em}</td>
                    <td className="px-2 py-1">
                      {p.diem_danh
                        ? (p.diem_danh.trang_thai === "CoMat" ? "Có mặt" : "Vắng")
                        : "Chưa điểm danh"}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
            <div className="flex justify-end">
              <button
                className="px-4 py-2 bg-gray-300 rounded"
                onClick={() => setShowParticipants(false)}
              >
                Đóng
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default QuanLyPhanCong;
function fetchPhanCong() {
    throw new Error("Function not implemented.");
}

