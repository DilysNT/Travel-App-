import React, { useEffect, useState } from "react";
import axios from "axios";
import SockJS from "sockjs-client";
import { Client } from "@stomp/stompjs";

const EmployeeDashboard: React.FC = () => {
  interface TourDuLich {
    tourId?: number;
    maTour: string;
    tenTour: string;
    diemKhoiHanh: string;
    diemDen: string;
    gia: number;
    ngayKhoiHanh: string;
    ngayKetThuc: string;
    soLuongToiThieu: number;
    soLuongToiDa: number;
    moTa: string;
    nhomTour: NhomTour;
    trangThai: TrangThai;
    thoiGianTao?: string;
    thoiGianCapNhat?: string;
    nguoiCapNhat?: number | null;
  }

  enum NhomTour {
    GiaDinh = "GiaDinh",
    PhieuLuu = "PhieuLuu",
    NghiDuong = "NghiDuong",
    GiaoDuc = "GiaoDuc",
    TheoMua = "TheoMua",
  }

  enum TrangThai {
    Mo = "Mo",
    Day = "Day",
    Huy = "Huy",
    ChoDuyet = "ChoDuyet",
    HoanThanh = "HoanThanh",
  }

  const API_BASE_URL = "localhost:5000/api/tours";

  const authHeader = localStorage.getItem("authHeader") || "";
  const axiosInstance = axios.create({
    headers: {
      Authorization: authHeader,
    },
    withCredentials: true,
  });

  const [tours, setTours] = useState<TourDuLich[]>([]);
  const [error, setError] = useState<string>("");
  const [formData, setFormData] = useState<Partial<TourDuLich>>({
    nhomTour: NhomTour.GiaDinh,
    trangThai: TrangThai.Mo,
  });
  const [imageFiles, setImageFiles] = useState<File[]>([]);
  const [isFormVisible, setIsFormVisible] = useState(false);
  const [editingTour, setEditingTour] = useState<TourDuLich | null>(null);
  const [tempTourUpdates, setTempTourUpdates] = useState<{
    [tourId: number]: { nhomTour: NhomTour; trangThai: TrangThai };
  }>({});
  const [stompClient, setStompClient] = useState<Client | null>(null);

  // Lấy danh sách tour
  const fetchTours = async () => {
    try {
      const response = await axiosInstance.get(API_BASE_URL);
      setTours(response.data);
      setTempTourUpdates({});
    } catch (err: any) {
      setError("Failed to fetch tours: " + err.message);
    }
  };

  // Kết nối WebSocket
  useEffect(() => {
    const client = new Client({
      //brokerURL: WEBSOCKET_URL,
      reconnectDelay: 5000,
      heartbeatIncoming: 4000,
      heartbeatOutgoing: 4000,
      connectHeaders: {
        Authorization: authHeader,
      },
      onConnect: () => {
        console.log("WebSocket connected");
        tours.forEach((tour) => {
          if (tour.tourId) {
            client.subscribe(`/topic/tour/${tour.tourId}`, (message) => {
              const newStatus = message.body as TrangThai;
              setTours((prevTours) =>
                prevTours.map((t) =>
                  t.tourId === tour.tourId ? { ...t, trangThai: newStatus } : t
                )
              );
              setTempTourUpdates((prev) => ({
                ...prev,
                [tour.tourId!]: {
                  ...prev[tour.tourId!],
                  trangThai: newStatus,
                },
              }));
            });
          }
        });
      },
      onStompError: (frame) => {
        console.error("WebSocket error:", frame);
        setError("Không thể kết nối WebSocket");
      },
    });

    client.activate();
    setStompClient(client);

    // Cleanup khi component unmount
    return () => {
      client.deactivate();
      console.log("WebSocket disconnected");
    };
  }, [tours]); // Re-run khi danh sách tours thay đổi để subscribe lại

  // Lấy danh sách tour khi mount
  useEffect(() => {
    fetchTours();
  }, []);

  const handleChange = (
    e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement>
  ) => {
    const { name, value } = e.target;
    setFormData({ ...formData, [name]: value });
  };

  const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files) {
      const files = Array.from(e.target.files).filter((file) => {
        if (file.size > 5 * 1024 * 1024) {
          alert(`File ${file.name} vượt quá 5MB`);
          return false;
        }
        if (!file.type.startsWith("image/")) {
          alert(`File ${file.name} phải là hình ảnh`);
          return false;
        }
        return true;
      });
      setImageFiles(files);
    }
  };

  const formatDateToISO = (date: string) => {
    if (!date) return "";
    return `${date}T00:00:00`;
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");

    const requiredFields: (keyof TourDuLich)[] = [
      "maTour",
      "tenTour",
      "diemKhoiHanh",
      "diemDen",
      "gia",
      "ngayKhoiHanh",
      "ngayKetThuc",
      "soLuongToiThieu",
      "soLuongToiDa",
      "nhomTour",
      "trangThai",
    ];
    for (const field of requiredFields) {
      if (!formData[field]) {
        setError(`Vui lòng điền ${field}`);
        return;
      }
    }

    if (!editingTour && imageFiles.length === 0) {
      setError("Phải upload ít nhất một hình ảnh");
      return;
    }

    const data = new FormData();
    const tourData = {
      ...formData,
      maTour: formData.maTour || `TOUR-${Date.now()}`,
      ngayKhoiHanh: formatDateToISO(formData.ngayKhoiHanh || ""),
      ngayKetThuc: formatDateToISO(formData.ngayKetThuc || ""),
      thoiGianTao: undefined,
      thoiGianCapNhat: undefined,
      nguoiCapNhat: 6, // Thay bằng ID người dùng thực tế
    };
    data.append("tour", new Blob([JSON.stringify(tourData)], { type: "application/json" }));
    imageFiles.forEach((file) => {
      data.append("images", file);
    });

    try {
      if (editingTour) {
        await axiosInstance.put(`${API_BASE_URL}/${editingTour.tourId}`, data);
        alert("Tour cập nhật thành công!");
      } else {
        await axiosInstance.post(API_BASE_URL, data);
        alert("Tour thêm thành công!");
      }
      setIsFormVisible(false);
      setEditingTour(null);
      setFormData({ nhomTour: NhomTour.GiaDinh, trangThai: TrangThai.Mo });
      setImageFiles([]);
      await fetchTours();
    } catch (err: any) {
      const errorMessage =
        err.response?.data?.message || err.message || "Unknown error";
      setError(`Lỗi khi thêm/cập nhật tour: ${errorMessage}`);
      console.error("Error response:", err.response?.data);
    }
  };

  const handleDeleteTour = async (tourId: number) => {
    if (!window.confirm("Bạn có chắc muốn xóa tour này?")) return;
    try {
      await axiosInstance.delete(`${API_BASE_URL}/${tourId}`);
      alert("Tour đã xóa thành công!");
      await fetchTours();
    } catch (err: any) {
      const errorMessage =
        err.response?.data?.message || err.message || "Unknown error";
      setError(`Lỗi khi xóa tour: ${errorMessage}`);
    }
  };

  const handleTempUpdate = (
    tourId: number,
    field: "nhomTour" | "trangThai",
    value: NhomTour | TrangThai
  ) => {
    setTempTourUpdates((prev) => ({
      ...prev,
      [tourId]: {
        ...prev[tourId],
        [field]: value,
      },
    }));
  };

  const handleUpdateTour = async (tourId: number) => {
    const updates = tempTourUpdates[tourId];
    if (!updates) {
      alert("Không có thay đổi để cập nhật!");
      return;
    }

    try {
      // Cập nhật nhomTour nếu có thay đổi
      if (updates.nhomTour) {
        await axiosInstance.patch(`${API_BASE_URL}/${tourId}/nhom-tour`, null, {
          params: { nhomTour: updates.nhomTour, nguoiCapNhat: 6 }, // Thay bằng ID người dùng thực tế
        });
      }

      // Cập nhật trangThai nếu có thay đổi
      if (updates.trangThai) {
        await axiosInstance.patch(`${API_BASE_URL}/${tourId}/trang-thai`, null, {
          params: { trangThai: updates.trangThai, nguoiCapNhat: 6 }, // Thay bằng ID người dùng thực tế
        });
      }

      alert("Cập nhật tour thành công!");
      await fetchTours();
    } catch (err: any) {
      const errorMessage =
        err.response?.data?.message || err.message || "Unknown error";
      setError(`Lỗi khi cập nhật tour: ${errorMessage}`);
    }
  };

  const handleAddTour = () => {
    setFormData({ nhomTour: NhomTour.GiaDinh, trangThai: TrangThai.Mo });
    setImageFiles([]);
    setEditingTour(null);
    setIsFormVisible(true);
  };

  const handleEditTour = (tour: TourDuLich) => {
    setFormData({
      ...tour,
      ngayKhoiHanh: tour.ngayKhoiHanh?.split("T")[0],
      ngayKetThuc: tour.ngayKetThuc?.split("T")[0],
    });
    setImageFiles([]);
    setEditingTour(tour);
    setIsFormVisible(true);
  };

  const handleCancel = () => {
    setIsFormVisible(false);
    setEditingTour(null);
    setFormData({ nhomTour: NhomTour.GiaDinh, trangThai: TrangThai.Mo });
    setImageFiles([]);
  };

  return (
    <div>
      <h2 className="text-2xl font-bold mb-6">Quản Lý Tour</h2>

      <button
        onClick={handleAddTour}
        className="mb-4 bg-green-600 text-white px-4 py-2 rounded"
      >
        Thêm Tour
      </button>

      {isFormVisible && (
        <form
          onSubmit={handleSubmit}
          className="bg-gray-100 p-4 rounded mb-6"
          encType="multipart/form-data"
        >
          {error && <p className="text-red-500 mb-4">{error}</p>}
          <div className="grid grid-cols-2 gap-4">
            <input
              type="text"
              name="maTour"
              placeholder="Mã Tour"
              value={formData.maTour || ""}
              onChange={handleChange}
              required
            />
            <input
              type="text"
              name="tenTour"
              placeholder="Tên Tour"
              value={formData.tenTour || ""}
              onChange={handleChange}
              required
            />
            <input
              type="text"
              name="diemKhoiHanh"
              placeholder="Điểm khởi hành"
              value={formData.diemKhoiHanh || ""}
              onChange={handleChange}
              required
            />
            <input
              type="text"
              name="diemDen"
              placeholder="Điểm đến"
              value={formData.diemDen || ""}
              onChange={handleChange}
              required
            />
            <input
              type="number"
              name="gia"
              placeholder="Giá"
              value={formData.gia || ""}
              onChange={handleChange}
              step="0.01"
              required
            />
            <input
              type="date"
              name="ngayKhoiHanh"
              value={formData.ngayKhoiHanh || ""}
              onChange={handleChange}
              required
            />
            <input
              type="date"
              name="ngayKetThuc"
              value={formData.ngayKetThuc || ""}
              onChange={handleChange}
              required
            />
            <input
              type="number"
              name="soLuongToiThieu"
              placeholder="Số lượng tối thiểu"
              value={formData.soLuongToiThieu || ""}
              onChange={handleChange}
              required
            />
            <input
              type="number"
              name="soLuongToiDa"
              placeholder="Số lượng tối đa"
              value={formData.soLuongToiDa || ""}
              onChange={handleChange}
              required
            />
            <select
              name="nhomTour"
              value={formData.nhomTour || NhomTour.GiaDinh}
              onChange={handleChange}
              required
            >
              {Object.values(NhomTour).map((nt) => (
                <option key={nt} value={nt}>
                  {nt}
                </option>
              ))}
            </select>
            <select
              name="trangThai"
              value={formData.trangThai || TrangThai.Mo}
              onChange={handleChange}
              required
            >
              {Object.values(TrangThai).map((tt) => (
                <option key={tt} value={tt}>
                  {tt}
                </option>
              ))}
            </select>
            <textarea
              name="moTa"
              placeholder="Mô tả"
              value={formData.moTa || ""}
              onChange={handleChange}
            />
            <input
              type="file"
              name="images"
              onChange={handleImageChange}
              multiple
              accept="image/*"
              required={!editingTour}
            />
            {imageFiles.length > 0 && (
              <ul className="text-sm text-gray-600">
                {imageFiles.map((file) => (
                  <li key={file.name}>{file.name}</li>
                ))}
              </ul>
            )}
            <p className="text-sm text-gray-600">
              {editingTour
                ? "Hình ảnh là tùy chọn khi cập nhật"
                : "Phải upload ít nhất một hình ảnh"}
            </p>
          </div>
          <div className="mt-4 flex space-x-4">
            <button
              type="submit"
              className="bg-blue-600 text-white px-4 py-2 rounded"
            >
              {editingTour ? "Cập Nhật Tour" : "Thêm Tour"}
            </button>
            <button
              type="button"
              onClick={handleCancel}
              className="bg-gray-600 text-white px-4 py-2 rounded"
            >
              Hủy
            </button>
          </div>
        </form>
      )}

      <div className="bg-white rounded-lg shadow-lg p-6">
        {error && !isFormVisible && <p className="text-red-500 mb-4">{error}</p>}
        <table className="min-w-full divide-y divide-gray-200 table-auto">
          <thead className="bg-gray-100">
            <tr>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase tracking-wider">
                ID
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase tracking-wider">
                Tên Tour
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase tracking-wider">
                Điểm Khởi Hành
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase tracking-wider">
                Điểm Đến
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase tracking-wider">
                Số Lượng
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase tracking-wider">
                Nhóm Tour
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase tracking-wider">
                Trạng Thái
              </th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase tracking-wider">
                Hành Động
              </th>
            </tr>
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {tours.map((tour) => (
              <tr key={tour.tourId} className="hover:bg-gray-50 transition">
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                  {tour.tourId}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                  {tour.tenTour}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                  {tour.diemKhoiHanh}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                  {tour.diemDen}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                  {tour.soLuongToiThieu}  {tour.soLuongToiDa}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                  <select
                    value={
                      tempTourUpdates[tour.tourId!]?.nhomTour || tour.nhomTour
                    }
                    onChange={(e) =>
                      handleTempUpdate(
                        tour.tourId!,
                        "nhomTour",
                        e.target.value as NhomTour
                      )
                    }
                    className="border rounded px-2 py-1"
                  >
                    {Object.values(NhomTour).map((nt) => (
                      <option key={nt} value={nt}>
                        {nt}
                      </option>
                    ))}
                  </select>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                  <select
                    value={
                      tempTourUpdates[tour.tourId!]?.trangThai || tour.trangThai
                    }
                    onChange={(e) =>
                      handleTempUpdate(
                        tour.tourId!,
                        "trangThai",
                        e.target.value as TrangThai
                      )
                    }
                    className="border rounded px-2 py-1"
                  >
                    {Object.values(TrangThai).map((tt) => (
                      <option key={tt} value={tt}>
                        {tt}
                      </option>
                    ))}
                  </select>
                </td>
                <td className="px-6 py-4 whitespace-nowrap flex space-x-3">
                  <button
                    onClick={() => handleUpdateTour(tour.tourId!)}
                    className="text-green-600 hover:text-green-800"
                  >
                    Cập nhật
                  </button>
                  <button
                    onClick={() => handleEditTour(tour)}
                    className="text-blue-600 hover:text-blue-800"
                  >
                    Sửa
                  </button>
                  <button
                    onClick={() => handleDeleteTour(tour.tourId!)}
                    className="text-red-600 hover:text-red-800"
                  >
                    Xóa
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
};

export default EmployeeDashboard;