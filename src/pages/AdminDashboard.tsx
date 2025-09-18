import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { ToastContainer, toast } from 'react-toastify';
import { Dialog, Transition } from '@headlessui/react';
import { Fragment } from 'react';
import { TrashIcon, PencilIcon } from '@heroicons/react/24/outline';
import { useNavigate } from 'react-router-dom';

interface NguoiDung {
  nguoiDungId: number;
  tenDangNhap: string;
  hoTen: string;
  email: string;
  soDienThoai: string;
  matKhau: string;
  vaiTro: 'QuanTriVien' | 'HuongDanVien' | 'KhachHang';
  trangThai: 'BinhThuong' | 'BiKhoa';
  thoiGianTao?: string;
  thoiGianCapNhat?: string;
  nguoiCapNhat?: NguoiDung | null;
}

const AdminDashboard: React.FC = () => {
  const [nguoiDungList, setNguoiDungList] = useState<NguoiDung[]>([]);
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);
  const [isRoleModalOpen, setIsRoleModalOpen] = useState(false);
  const [isStatusModalOpen, setIsStatusModalOpen] = useState(false);
  const [selectedNguoiDung, setSelectedNguoiDung] = useState<NguoiDung | null>(null);
  const [formData, setFormData] = useState({
    tenDangNhap: '',
    hoTen: '',
    email: '',
    soDienThoai: '',
    matKhau: '',
    vaiTro: 'HuongDanVien' as NguoiDung['vaiTro'],
    trangThai: 'BinhThuong' as NguoiDung['trangThai'],
  });
  const [newRole, setNewRole] = useState<NguoiDung['vaiTro']>('HuongDanVien');
  const [newStatus, setNewStatus] = useState<NguoiDung['trangThai']>('BinhThuong');
  const [nguoiCapNhatId, setNguoiCapNhatId] = useState<number | null>(null);

  const API_BASE_URL = 'http://localhost:5000/api/auth/users';
  const authHeader = localStorage.getItem('authHeader') || '';
  const tenDangNhap = localStorage.getItem('tenDangNhap') || '';
  const axiosInstance = axios.create({
    headers: {  
      Authorization: authHeader,
      'Content-Type': 'application/json',
    },
    withCredentials: true,
  });

  const navigate = useNavigate();

  useEffect(() => {
    // Lấy vai trò từ localStorage (hoặc từ API nếu cần)
    const role = localStorage.getItem("vaiTro");
    // Nếu không phải admin thì chuyển hướng về login
    if (role !== "QuanTriVien") {
      navigate("/login");
    }
  }, [navigate]);

  const fetchNguoiCapNhatId = async () => {
    try {
      const response = await axiosInstance.get(`http://localhost:5000/api/auth/user/${tenDangNhap}`);
      setNguoiCapNhatId(response.data.nguoiDungId);
    } catch (error: any) {
      console.error('Lỗi khi lấy nguoiCapNhatId:', error.response?.data || error.message);
      toast.error('Lỗi khi lấy thông tin người dùng');
    }
  };

  const fetchNguoiDung = async () => {
    try {
      const response = await axiosInstance.get(API_BASE_URL);
      setNguoiDungList(response.data);
    } catch (error) {
      toast.error('Lỗi khi lấy danh sách người dùng');
    }
  };

  useEffect(() => {
    if (tenDangNhap && authHeader) {
      fetchNguoiCapNhatId();
      fetchNguoiDung();
    } else {
      toast.error('Vui lòng đăng nhập lại');
    }
  }, []);

  const handleAddNguoiDung = async () => {
    if (!nguoiCapNhatId) {
      toast.error('Không tìm thấy thông tin người cập nhật');
      return;
    }
    try {
      const body = {
        tenDangNhap: formData.tenDangNhap,
        hoTen: formData.hoTen,
        email: formData.email,
        soDienThoai: formData.soDienThoai,
        matKhau: formData.matKhau,
        vaiTro: formData.vaiTro,
        trangThai: formData.trangThai,
      };
      await axiosInstance.post(`${API_BASE_URL}?nguoiCapNhatId=${nguoiCapNhatId}`, body);
      toast.success('Thêm người dùng thành công');
      setIsAddModalOpen(false);
      fetchNguoiDung();
      resetForm();
    } catch (error: any) {
      console.error('Lỗi khi thêm người dùng:', error.response?.data || error.message);
      toast.error(error.response?.data || 'Lỗi khi thêm người dùng');
    }
  };

  const handleEditNguoiDung = async () => {
    if (!selectedNguoiDung || !nguoiCapNhatId) {
      toast.error('Không tìm thấy thông tin người dùng hoặc người cập nhật');
      return;
    }
    try {
      const body = {
        tenDangNhap: formData.tenDangNhap,
        hoTen: formData.hoTen,
        email: formData.email,
        soDienThoai: formData.soDienThoai,
        matKhau: formData.matKhau || 'default_password',
        vaiTro: formData.vaiTro,
        trangThai: formData.trangThai,
      };
      await axiosInstance.put(`${API_BASE_URL}/${selectedNguoiDung.nguoiDungId}?nguoiCapNhatId=${nguoiCapNhatId}`, body);
      toast.success('Sửa người dùng thành công');
      setIsEditModalOpen(false);
      fetchNguoiDung();
      resetForm();
    } catch (error: any) {
      console.error('Lỗi khi sửa người dùng:', error.response?.data || error.message);
      toast.error(error.response?.data || 'Lỗi khi sửa người dùng');
    }
  };

  const handleDeleteNguoiDung = async (id: number) => {
    if (window.confirm('Bạn có chắc muốn xóa người dùng này?')) {
      try {
        await axiosInstance.delete(`${API_BASE_URL}/${id}`);
        toast.success('Xóa người dùng thành công');
        fetchNguoiDung();
      } catch (error: any) {
        toast.error(error.response?.data || 'Lỗi khi xóa người dùng');
      }
    }
  };

  const handleCapQuyen = async () => {
    if (!selectedNguoiDung || !nguoiCapNhatId) {
      toast.error('Không tìm thấy thông tin người dùng hoặc người cập nhật');
      return;
    }
    try {
      await axiosInstance.put(
        `${API_BASE_URL}/${selectedNguoiDung.nguoiDungId}/capquyen?vaiTro=${newRole}&nguoiCapNhatId=${nguoiCapNhatId}`
      );
      toast.success('Cấp quyền thành công');
      setIsRoleModalOpen(false);
      fetchNguoiDung();
    } catch (error: any) {
      console.error('Lỗi khi cấp quyền:', error.response?.data || error.message);
      toast.error(error.response?.data || 'Lỗi khi cấp quyền');
    }
  };

  const handleCapTrangThai = async () => {
    if (!selectedNguoiDung || !nguoiCapNhatId) {
      toast.error('Không tìm thấy thông tin người dùng hoặc người cập nhật');
      return;
    }
    try {
      await axiosInstance.put(
        `${API_BASE_URL}/${selectedNguoiDung.nguoiDungId}/captrangthai?trangThai=${newStatus}&nguoiCapNhatId=${nguoiCapNhatId}`
      );
      toast.success('Cấp trạng thái thành công');
      setIsStatusModalOpen(false);
      fetchNguoiDung();
    } catch (error: any) {
      console.error('Lỗi khi cấp trạng thái:', error.response?.data || error.message);
      toast.error(error.response?.data || 'Lỗi khi cấp trạng thái');
    }
  };

  const resetForm = () => {
    setFormData({
      tenDangNhap: '',
      hoTen: '',
      email: '',
      soDienThoai: '',
      matKhau: '',
      vaiTro: 'HuongDanVien',
      trangThai: 'BinhThuong',
    });
  };

  const openEditModal = (nguoiDung: NguoiDung) => {
    setSelectedNguoiDung(nguoiDung);
    setFormData({
      tenDangNhap: nguoiDung.tenDangNhap,
      hoTen: nguoiDung.hoTen,
      email: nguoiDung.email,
      soDienThoai: nguoiDung.soDienThoai,
      matKhau: '',
      vaiTro: nguoiDung.vaiTro,
      trangThai: nguoiDung.trangThai,
    });
    setIsEditModalOpen(true);
  };

  const openRoleModal = (nguoiDung: NguoiDung) => {
    setSelectedNguoiDung(nguoiDung);
    setNewRole(nguoiDung.vaiTro);
    setIsRoleModalOpen(true);
  };

  const openStatusModal = (nguoiDung: NguoiDung) => {
    setSelectedNguoiDung(nguoiDung);
    setNewStatus(nguoiDung.trangThai);
    setIsStatusModalOpen(true);
  };

  return (
    <div>
      <div className="container mx-auto">
        <div className="flex justify-between items-center mb-6">
          <h2 className="text-2xl font-semibold text-gray-800">Quản Lý Người Dùng</h2>
          <button
            onClick={() => setIsAddModalOpen(true)}
            className="bg-green-500 text-white px-4 py-2 rounded-lg hover:bg-green-600 transition"
          >
            Thêm Người Dùng
          </button>
        </div>

        <div className="bg-white shadow-lg rounded-lg overflow-x-auto">
          <table className="min-w-full divide-y divide-gray-200">
            <thead className="bg-gray-50">
              <tr>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Tên Đăng Nhập</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Họ Tên</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Email</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Số Điện Thoại</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Vai Trò</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Trạng Thái</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Hành Động</th>
              </tr>
            </thead>
            <tbody className="bg-white divide-y divide-gray-200">
              {nguoiDungList.map((nguoiDung) => (
                <tr key={nguoiDung.nguoiDungId} className="hover:bg-gray-50">
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{nguoiDung.nguoiDungId}</td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{nguoiDung.tenDangNhap}</td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{nguoiDung.hoTen}</td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{nguoiDung.email}</td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{nguoiDung.soDienThoai}</td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{nguoiDung.vaiTro}</td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{nguoiDung.trangThai}</td>
                  <td className="px-6 py-4 whitespace-nowrap flex space-x-2">
                    <button onClick={() => openEditModal(nguoiDung)} className="text-blue-600 hover:text-blue-800">
                      <PencilIcon className="h-5 w-5" />
                    </button>
                    <button
                      onClick={() => handleDeleteNguoiDung(nguoiDung.nguoiDungId)}
                      className="text-red-600 hover:text-red-800"
                    >
                      <TrashIcon className="h-5 w-5" />
                    </button>
                    <button
                      onClick={() => openRoleModal(nguoiDung)}
                      className="text-green-600 hover:text-green-800 text-sm"
                    >
                      Cấp Quyền
                    </button>
                    <button
                      onClick={() => openStatusModal(nguoiDung)}
                      className="text-purple-600 hover:text-purple-800 text-sm"
                    >
                      Cấp Trạng Thái
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      <Transition appear show={isAddModalOpen} as={Fragment}>
        <Dialog as="div" className="relative z-10" onClose={() => setIsAddModalOpen(false)}>
          <Transition.Child
            as={Fragment}
            enter="ease-out duration-300"
            enterFrom="opacity-0"
            enterTo="opacity-100"
            leave="ease-in duration-200"
            leaveFrom="opacity-100"
            leaveTo="opacity-0"
          >
            <div className="fixed inset-0 bg-black bg-opacity-30" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4">
              <Transition.Child
                as={Fragment}
                enter="ease-out duration-300"
                enterFrom="opacity-0 scale-95"
                enterTo="opacity-100 scale-100"
                leave="ease-in duration-200"
                leaveFrom="opacity-100 scale-100"
                leaveTo="opacity-0 scale-95"
              >
                <Dialog.Panel className="bg-white rounded-lg p-6 shadow-xl max-w-lg w-full">
                  <Dialog.Title as="h3" className="text-lg font-semibold text-gray-900 mb-4 text-center">
                    Thêm Người Dùng
                  </Dialog.Title>
                  <div className="space-y-4">
                    <input
                      type="text"
                      placeholder="Tên Đăng Nhập"
                      value={formData.tenDangNhap}
                      onChange={(e) => setFormData({...formData, tenDangNhap: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    />
                    <input
                      type="text"
                      placeholder="Họ Tên"
                      value={formData.hoTen}
                      onChange={(e) => setFormData({...formData, hoTen: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    />
                    <input
                      type="email"
                      placeholder="Email"
                      value={formData.email}
                      onChange={(e) => setFormData({...formData, email: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    />
                    <input
                      type="text"
                      placeholder="Số Điện Thoại"
                      value={formData.soDienThoai}
                      onChange={(e) => setFormData({...formData, soDienThoai: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    />
                    <input
                      type="password"
                      placeholder="Mật Khẩu"
                      value={formData.matKhau}
                      onChange={(e) => setFormData({...formData, matKhau: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    />
                    <select
                      value={formData.vaiTro}
                      onChange={(e) => setFormData({...formData, vaiTro: e.target.value as NguoiDung['vaiTro'] })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    >
                      <option value="QuanTriVien">Quản Trị Viên</option>
                      <option value="HuongDanVien">Hướng Dẫn Viên</option>
                      <option value="KhachHang">Khách Hàng</option>
                    </select>
                    <select
                      value={formData.trangThai}
                      onChange={(e) => setFormData({...formData, trangThai: e.target.value as NguoiDung['trangThai'] })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    >
                      <option value="BinhThuong">Bình Thường</option>
                      <option value="BiKhoa">Bị Khóa</option>
                    </select>
                  </div>
                  <div className="mt-6 flex justify-end space-x-3">
                    <button
                      type="button"
                      className="bg-gray-300 text-gray-700 px-4 py-2 rounded hover:bg-gray-400 transition"
                      onClick={() => setIsAddModalOpen(false)}
                    >
                      Hủy
                    </button>
                    <button
                      type="button"
                      className="bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700 transition"
                      onClick={handleAddNguoiDung}
                    >
                      Thêm
                    </button>
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>

      <Transition appear show={isEditModalOpen} as={Fragment}>
        <Dialog as="div" className="relative z-10" onClose={() => setIsEditModalOpen(false)}>
          <Transition.Child
            as={Fragment}
            enter="ease-out duration-300"
            enterFrom="opacity-0"
            enterTo="opacity-100"
            leave="ease-in duration-200"
            leaveFrom="opacity-100"
            leaveTo="opacity-0"
          >
            <div className="fixed inset-0 bg-black bg-opacity-30" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4">
              <Transition.Child
                as={Fragment}
                enter="ease-out duration-300"
                enterFrom="opacity-0 scale-95"
                enterTo="opacity-100 scale-100"
                leave="ease-in duration-200"
                leaveFrom="opacity-100 scale-100"
                leaveTo="opacity-0 scale-95"
              >
                <Dialog.Panel className="bg-white rounded-lg p-6 shadow-xl max-w-lg w-full">
                  <Dialog.Title as="h3" className="text-lg font-semibold text-gray-900 mb-4 text-center">
                    Sửa Người Dùng
                  </Dialog.Title>
                  <div className="space-y-4">
                    <input
                      type="text"
                      placeholder="Tên Đăng Nhập"
                      value={formData.tenDangNhap}
                      onChange={(e) => setFormData({...formData, tenDangNhap: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    />
                    <input
                      type="text"
                      placeholder="Họ Tên"
                      value={formData.hoTen}
                      onChange={(e) => setFormData({...formData, hoTen: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    />
                    <input
                      type="email"
                      placeholder="Email"
                      value={formData.email}
                      onChange={(e) => setFormData({...formData, email: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    />
                    <input
                      type="text"
                      placeholder="Số Điện Thoại"
                      value={formData.soDienThoai}
                      onChange={(e) => setFormData({...formData, soDienThoai: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    />
                    <input
                      type="password"
                      placeholder="Nhập Mật Khẩu Mới (Nếu Muốn Đổi)"
                      value={formData.matKhau}
                      onChange={(e) => setFormData({...formData, matKhau: e.target.value })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                    />
                    <select
                      value={formData.vaiTro}
                      onChange={(e) => setFormData({...formData, vaiTro: e.target.value as NguoiDung['vaiTro'] })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    >
                      <option value="QuanTriVien">Quản Trị Viên</option>
                      <option value="HuongDanVien">Hướng Dẫn Viên</option>
                      <option value="KhachHang">Khách Hàng</option>
                    </select>
                    <select
                      value={formData.trangThai}
                      onChange={(e) => setFormData({...formData, trangThai: e.target.value as NguoiDung['trangThai'] })}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                      required
                    >
                      <option value="BinhThuong">Bình Thường</option>
                      <option value="BiKhoa">Bị Khóa</option>
                    </select>
                  </div>
                  <div className="mt-6 flex justify-end space-x-3">
                    <button
                      type="button"
                      className="bg-gray-300 text-gray-700 px-4 py-2 rounded hover:bg-gray-400 transition"
                      onClick={() => setIsEditModalOpen(false)}
                    >
                      Hủy
                    </button>
                    <button
                      type="button"
                      className="bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700 transition"
                      onClick={handleEditNguoiDung}
                    >
                      Lưu
                    </button>
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>

      <Transition appear show={isRoleModalOpen} as={Fragment}>
        <Dialog as="div" className="relative z-10" onClose={() => setIsRoleModalOpen(false)}>
          <Transition.Child
            as={Fragment}
            enter="ease-out duration-300"
            enterFrom="opacity-0"
            enterTo="opacity-100"
            leave="ease-in duration-200"
            leaveFrom="opacity-100"
            leaveTo="opacity-0"
          >
            <div className="fixed inset-0 bg-black bg-opacity-30" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4">
              <Transition.Child
                as={Fragment}
                enter="ease-out duration-300"
                enterFrom="opacity-0 scale-95"
                enterTo="opacity-100 scale-100"
                leave="ease-in duration-200"
                leaveFrom="opacity-100 scale-100"
                leaveTo="opacity-0 scale-95"
              >
                <Dialog.Panel className="bg-white rounded-lg p-6 shadow-xl max-w-md w-full">
                  <Dialog.Title as="h3" className="text-lg font-semibold text-gray-900 mb-4 text-center">
                    Cấp Quyền
                  </Dialog.Title>
                  <div className="mb-4">
                    <select
                      value={newRole}
                      onChange={(e) => setNewRole(e.target.value as NguoiDung['vaiTro'])}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                    >
                      <option value="QuanTri">Quản Trị</option>
                      <option value="NhanVien">Nhân Viên</option>
                      <option value="KhachHang">Khách Hàng</option>
                    </select>
                  </div>
                  <div className="flex justify-end space-x-3">
                    <button
                      type="button"
                      className="bg-gray-300 text-gray-700 px-4 py-2 rounded hover:bg-gray-400 transition"
                      onClick={() => setIsRoleModalOpen(false)}
                    >
                      Hủy
                    </button>
                    <button
                      type="button"
                      className="bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700 transition"
                      onClick={handleCapQuyen}
                    >
                      Cấp Quyền
                    </button>
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>

      <Transition appear show={isStatusModalOpen} as={Fragment}>
        <Dialog as="div" className="relative z-10" onClose={() => setIsStatusModalOpen(false)}>
          <Transition.Child
            as={Fragment}
            enter="ease-out duration-300"
            enterFrom="opacity-0"
            enterTo="opacity-100"
            leave="ease-in duration-200"
            leaveFrom="opacity-100"
            leaveTo="opacity-0"
          >
            <div className="fixed inset-0 bg-black bg-opacity-30" />
          </Transition.Child>

          <div className="fixed inset-0 overflow-y-auto">
            <div className="flex min-h-full items-center justify-center p-4">
              <Transition.Child
                as={Fragment}
                enter="ease-out duration-300"
                enterFrom="opacity-0 scale-95"
                enterTo="opacity-100 scale-100"
                leave="ease-in duration-200"
                leaveFrom="opacity-100 scale-100"
                leaveTo="opacity-0 scale-95"
              >
                <Dialog.Panel className="bg-white rounded-lg p-6 shadow-xl max-w-md w-full">
                  <Dialog.Title as="h3" className="text-lg font-semibold text-gray-900 mb-4 text-center">
                    Cấp Trạng Thái
                  </Dialog.Title>
                  <div className="mb-4">
                    <select
                      value={newStatus}
                      onChange={(e) => setNewStatus(e.target.value as NguoiDung['trangThai'])}
                      className="w-full p-2 border rounded focus:outline-none focus:ring-2 focus:ring-blue-500"
                    >
                      <option value="BinhThuong">Bình Thường</option>
                      <option value="BiKhoa">Bị Khóa</option>
                    </select>
                  </div>
                  <div className="flex justify-end space-x-3">
                    <button
                      type="button"
                      className="bg-gray-300 text-gray-700 px-4 py-2 rounded hover:bg-gray-400 transition"
                      onClick={() => setIsStatusModalOpen(false)}
                    >
                      Hủy
                    </button>
                    <button
                      type="button"
                      className="bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700 transition"
                      onClick={handleCapTrangThai}
                    >
                      Cấp Trạng Thái
                    </button>
                  </div>
                </Dialog.Panel>
              </Transition.Child>
            </div>
          </div>
        </Dialog>
      </Transition>
    </div>
  );
};

export default AdminDashboard;