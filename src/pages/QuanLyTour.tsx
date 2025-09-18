import React, { useState, useEffect } from 'react';
import { useForm, Controller, useFieldArray } from 'react-hook-form';
import { toast } from 'react-toastify';
import axios from 'axios';
import { useNavigate } from 'react-router-dom';
import { Client } from '@stomp/stompjs';
import SockJS from 'sockjs-client';
import { PencilSquareIcon, TrashIcon, LockClosedIcon, LockOpenIcon } from '@heroicons/react/24/outline';

interface TourFormData {
  ma_tour: string;
  ten_tour: string;
  diem_khoi_hanh: string;
  diem_den: string;
  gia: number;
  ngay_khoi_hanh: string;
  ngay_ket_thuc: string;
  ghi_chu: string;
  so_luong_toi_thieu: number;
  so_luong_toi_da: number;
  mo_ta: string;
  nhom_tour: string;
  nguoi_cap_nhat: number;
  dia_diem_ids: number[];
  trang_thai: string;
  itinerary: { ngay: number; tieu_de: string; diadiem_ids: number[]; gio?: string }[];
  inclusion_ids: number[];
  exclusion_ids: number[];
  hotel_ids: number[];
  ngay_khoi_hanh_list: { value: string }[];
}

interface Tour {
  tour_id: number;
  ma_tour: string;
  ten_tour: string;
  diem_khoi_hanh: string;
  diem_den: string;
  gia: number;
  ngay_khoi_hanh?: { ngay_khoi_hanh: string };
  ngay_ket_thuc: string;
  ghi_chu: string;
  so_luong_toi_thieu: number;
  so_luong_toi_da: number;
  mo_ta: string;
  nhom_tour: string;
  trang_thai: string;
  nguoi_cap_nhat: number;
  diadiems: { dia_diem_id: number; ten_dia_diem: string }[];
}

interface Diadiem {
  dia_diem_id: number;
  ma_dia_diem: string;
  ten_dia_diem: string;
  mo_ta: string;
  vi_tri: string;
  thoi_gian_tao: string;
  thoi_gian_cap_nhat: string;
}

const API_BASE_URL = 'http://localhost:5000/api/tours';
const WEBSOCKET_URL = 'http://localhost:5000/ws';
const DIADIEM_API_URL = 'localhost:5000/api/tours/destinations';

const QuanLyTour: React.FC = () => {
  const navigate = useNavigate();
  const { register, handleSubmit, reset, setValue, control, formState: { errors } } = useForm<TourFormData>({
    defaultValues: {
      nhom_tour: 'GiaDinh',
      trang_thai: 'ChoDuyet',
      nguoi_cap_nhat: 6,
      dia_diem_ids: [],
      itinerary: [],
      inclusion_ids: [],
      exclusion_ids: [],
      hotel_ids: [],
      ngay_khoi_hanh_list: [],
    },
  });
  const { fields, append, remove } = useFieldArray({
    control,
    name: 'itinerary',
  });
  const { fields: departureFields, append: appendDeparture, remove: removeDeparture } = useFieldArray({
    control,
    name: 'ngay_khoi_hanh_list',
  });
  const [tours, setTours] = useState<Tour[]>([]);
  const [diadiems, setDiadiems] = useState<Diadiem[]>([]);
  const [inclusions, setInclusions] = useState<{ inclusion_id: number; inclusion_description: string }[]>([]);
  const [exclusions, setExclusions] = useState<{ exclusion_id: number; mo_ta: string }[]>([]);
  const [hotels, setHotels] = useState<{ hotel_id: number; ten_khach_san: string }[]>([]);
  const [editingTourId, setEditingTourId] = useState<number | null>(null);
  const [isFormVisible, setIsFormVisible] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const [stompClient, setStompClient] = useState<Client | null>(null);
  const [webSocketEnabled, setWebSocketEnabled] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [pendingData, setPendingData] = useState<TourFormData | null>(null);
  const [imageFiles, setImageFiles] = useState<File[]>([]);

  const authHeader = localStorage.getItem('authHeader') || '';
  const axiosInstance = axios.create({
    headers: { Authorization: authHeader },
    withCredentials: true,
  });

  axiosInstance.interceptors.response.use(
    (response) => response,
    (error) => {
      if (error.response && (error.response.status === 401 || error.response.status === 403)) {
        toast.error('Phiên đăng nhập hết hạn, vui lòng đăng nhập lại');
        localStorage.removeItem('authHeader');
        navigate('/login');
      }
      return Promise.reject(error);
    }
  );

  const fetchDiadiems = async () => {
    try {
      const response = await axiosInstance.get(`${API_BASE_URL}/destinations`);
      // Đảm bảo response.data là mảng các địa điểm đúng kiểu
      setDiadiems(response.data);
    } catch (error: any) {
      toast.error(`Lỗi khi tải danh sách địa điểm: ${error.response?.data?.message || error.message}`);
      console.error('Error fetching destinations:', error);
    }
  };

  const fetchInclusions = async () => {
    try {
      const response = await axiosInstance.get('http://localhost:5000/api/inclusions');
      setInclusions(response.data);
    } catch (error: any) {
      toast.error(`Lỗi khi tải danh sách dịch vụ bao gồm: ${error.response?.data?.message || error.message}`);
      console.error('Error fetching inclusions:', error);
    }
  };

  const fetchExclusions = async () => {
    try {
      const response = await axiosInstance.get(`${API_BASE_URL}/exclusions`);
      // Nếu muốn lọc loại trừ trùng, bạn có thể xử lý thêm ở đây
      setExclusions(response.data);
    } catch (error: any) {
      toast.error(`Lỗi khi tải danh sách dịch vụ loại trừ: ${error.response?.data?.message || error.message}`);
      console.error('Error fetching exclusions:', error);
    }
  };

  const fetchHotels = async () => {
    try {
      const response = await axiosInstance.get('http://localhost:5000/api/hotels');
      setHotels(response.data);
    } catch (error: any) {
      toast.error(`Lỗi khi tải danh sách khách sạn: ${error.response?.data?.message || error.message}`);
      console.error('Error fetching hotels:', error);
    }
  };

  const fetchTours = async () => {
    try {
      const response = await axiosInstance.get(API_BASE_URL);
      setTours(response.data);
    } catch (error: any) {
      toast.error(`Lỗi khi tải danh sách tour: ${error.response?.data?.message || error.message}`);
      console.error('Error fetching tours:', error);
    }
  };

  useEffect(() => {
    fetchTours();
    fetchDiadiems();
    fetchInclusions();
    fetchExclusions();
    fetchHotels();
  }, []);

  useEffect(() => {
    if (!webSocketEnabled) return;

    let client: Client | null = null;
    try {
      client = new Client({
        webSocketFactory: () => new SockJS(WEBSOCKET_URL),
        connectHeaders: { Authorization: authHeader },
        reconnectDelay: 5000,
        heartbeatIncoming: 4000,
        heartbeatOutgoing: 4000,
        onConnect: () => {
          console.log('WebSocket connected');
          tours.forEach((tour) => {
            if (tour.tour_id) {
              client?.subscribe(`/topic/tour/${tour.tour_id}`, (message) => {
                const newStatus = message.body;
                setTours((prev) =>
                  prev.map((t) =>
                    t.tour_id === tour.tour_id ? { ...t, trang_thai: newStatus } : t
                  )
                );
              });
            }
          });
        },
        onStompError: (frame) => {
          console.error('WebSocket error:', frame);
          toast.warn('Không thể kết nối WebSocket, tính năng cập nhật trạng thái thời gian thực bị vô hiệu hóa');
          setWebSocketEnabled(false);
        },
        onWebSocketError: (error) => {
          console.error('WebSocket connection error:', error);
          toast.warn('Lỗi kết nối WebSocket');
          setWebSocketEnabled(false);
        },
      });

      client.activate();
      setStompClient(client);
    } catch (error) {
      console.error('Failed to initialize WebSocket:', error);
      toast.warn('Không thể khởi tạo WebSocket');
      setWebSocketEnabled(false);
    }

    return () => {
      if (client) {
        client.deactivate();
        console.log('WebSocket disconnected');
      }
    };
  }, [tours, authHeader, webSocketEnabled]);

  const fetchDestinationsByTourId = async (tourId: number) => {
    try {
      const response = await axiosInstance.get(`${API_BASE_URL}/${tourId}/destinations`);
      return response.data.map((d: any) => d.dia_diem_id) || [];
    } catch (error: any) {
      toast.error(`Lỗi khi tải địa điểm của tour: ${error.response?.data?.message || error.message}`);
      return [];
    }
  };

  const fetchHotelsByTourId = async (tourId: number) => {
    try {
      const response = await axiosInstance.get(`${API_BASE_URL}/${tourId}/hotels`);
      return response.data.map((h: any) => h.hotel_id) || [];
    } catch (error: any) {
      toast.error(`Lỗi khi tải khách sạn của tour: ${error.response?.data?.message || error.message}`);
      return [];
    }
  };

  const fetchInclusionsByTourId = async (tourId: number) => {
    try {
      const response = await axiosInstance.get(`${API_BASE_URL}/${tourId}/inclusions`);
      return response.data.map((i: any) => i.inclusion_id) || [];
    } catch (error: any) {
      toast.error(`Lỗi khi tải dịch vụ bao gồm của tour: ${error.response?.data?.message || error.message}`);
      return [];
    }
  };

  const fetchExclusionsByTourId = async (tourId: number) => {
    try {
      const response = await axiosInstance.get(`${API_BASE_URL}/${tourId}/exclusions`);
      return response.data.map((e: any) => e.exclusion_id) || [];
    } catch (error: any) {
      toast.error(`Lỗi khi tải dịch vụ loại trừ của tour: ${error.response?.data?.message || error.message}`);
      return [];
    }
  };

  const fetchItineraryByTourId = async (tourId: number) => {
    try {
      const response = await axiosInstance.get(`${API_BASE_URL}/${tourId}/itinerary`);
      return response.data.map((item: any) => ({
        ngay: item.ngay,
        tieu_de: item.tieu_de,
        diadiem_ids: item.itinerary_diadiems.map((d: any) => d.dia_diem_id),
      })) || [];
    } catch (error: any) {
      toast.warning(`Lỗi khi tải lịch trình của tour: ${error.response?.data?.message || error.message}`);
      return [];
    }
  };

  const fetchDeparturesByTourId = async (tourId: number) => {
    try {
      const response = await axiosInstance.get(`${API_BASE_URL}/${tourId}/departures`);
      return response.data.map((d: any) => ({ value: d.ngay_khoi_hanh })) || [];
    } catch (error: any) {
      toast.error(`Lỗi khi tải ngày khởi hành của tour: ${error.response?.data?.message || error.message}`);
      return [];
    }
  };

  const handleFormSubmit = (data: TourFormData) => {
    if (!data.mo_ta) data.mo_ta = "";
    setPendingData(data);
    setShowConfirm(true);
  };

  const handleConfirmSave = async () => {
    if (!pendingData) return;
    setIsLoading(true);
    
     const emptyItinerary = (pendingData.itinerary || []).find(
    (item, idx) =>
      !item.diadiem_ids ||
      !Array.isArray(item.diadiem_ids) ||
      item.diadiem_ids.length === 0
  );
  if (emptyItinerary) {
    toast.error('Mỗi ngày hành trình phải chọn ít nhất một địa điểm!');
    setIsLoading(false);
    return;
  }
    // Declare tourDataToSend in the outer scope
    let tourDataToSend: any = undefined;
    try {
      const url = editingTourId ? `${API_BASE_URL}/${editingTourId}` : API_BASE_URL;
      const method = editingTourId ? 'PUT' : 'POST';
      
      // Format dates consistently
      const formatDate = (date: string | null | undefined) => {
        if (!date) return null;
        // Remove any existing time component
        return date.split('T')[0];
      };

      // Get the first departure date as the main ngay_khoi_hanh
      const firstDepartureDate = pendingData.ngay_khoi_hanh_list?.[0]?.value;
      
      // Validate dates
      const startDate = formatDate(firstDepartureDate || pendingData.ngay_khoi_hanh);
      const endDate = formatDate(pendingData.ngay_ket_thuc);
      
      if (!startDate) {
        toast.error('Vui lòng chọn ngày khởi hành');
        setIsLoading(false);
        return;
      }

      if (!endDate) {
        toast.error('Vui lòng chọn ngày kết thúc');
        setIsLoading(false);
        return;
      }

      if (new Date(startDate) >= new Date(endDate)) {
        toast.error('Ngày kết thúc phải sau ngày khởi hành');
        setIsLoading(false);
        return;
      }

      // Validate quantities
      if (pendingData.so_luong_toi_thieu < 1) {
        toast.error('Số lượng tối thiểu phải lớn hơn 0');
        setIsLoading(false);
        return;
      }

      if (pendingData.so_luong_toi_da < pendingData.so_luong_toi_thieu) {
        toast.error('Số lượng tối đa phải lớn hơn hoặc bằng số lượng tối thiểu');
        setIsLoading(false);
        return;
      }

      // Validate price
      if (pendingData.gia <= 0) {
        toast.error('Giá tour phải lớn hơn 0');
        setIsLoading(false);
        return;
      }

      // Ensure all required fields are present
      const tourData = {
        ma_tour: pendingData.ma_tour,
        ten_tour: pendingData.ten_tour,
        diem_khoi_hanh: pendingData.diem_khoi_hanh,
        diem_den: pendingData.diem_den,
        gia: parseFloat(pendingData.gia.toString()),
        so_luong_toi_thieu: parseInt(pendingData.so_luong_toi_thieu.toString()),
        so_luong_toi_da: parseInt(pendingData.so_luong_toi_da.toString()),
        mo_ta: pendingData.mo_ta || '',
        nhom_tour: pendingData.nhom_tour || 'GiaDinh',
        ngay_khoi_hanh_list: pendingData.ngay_khoi_hanh_list.map(d => formatDate(d.value)),
        ngay_ket_thuc: formatDate(pendingData.ngay_ket_thuc),
        ghi_chu: pendingData.ghi_chu || '',
        nguoi_cap_nhat: pendingData.nguoi_cap_nhat || 1,
        dia_diem_ids: pendingData.dia_diem_ids || [],
        hotel_ids: pendingData.hotel_ids || [],
        inclusion_ids: pendingData.inclusion_ids || [],
        exclusion_ids: pendingData.exclusion_ids || [],
        itinerary: pendingData.itinerary || [],
        trang_thai: pendingData.trang_thai || 'ChoDuyet'
      };

      // Validate required fields
      const requiredFields = {
        ma_tour: 'Mã tour',
        ten_tour: 'Tên tour',
        diem_khoi_hanh: 'Điểm khởi hành',
        diem_den: 'Điểm đến',
        gia: 'Giá tour',
        so_luong_toi_thieu: 'Số lượng tối thiểu',
        so_luong_toi_da: 'Số lượng tối đa',
        ngay_khoi_hanh_list: 'Ngày khởi hành',
        ngay_ket_thuc: 'Ngày kết thúc',
        nhom_tour: 'Nhóm tour',
        trang_thai: 'Trạng thái'
      };

      // Required arrays check (using original _ids fields)
      const requiredArrays = {
        dia_diem_ids: 'Địa điểm tham quan',
        hotel_ids: 'Khách sạn',
        inclusion_ids: 'Dịch vụ bao gồm',
        exclusion_ids: 'Dịch vụ không bao gồm',
        itinerary: 'Lịch trình'
      };

      // Check for missing basic fields
      const missingFields = Object.entries(requiredFields)
        .filter(([key]) => {
          const value = tourData[key as keyof typeof tourData];
          return value === null || value === undefined || value === '';
        })
        .map(([_, label]) => label);

      // Check for empty required arrays
      const missingArrays = Object.entries(requiredArrays)
        .filter(([key]) => {
          const value = tourData[key as keyof typeof tourData];
          return !Array.isArray(value) || value.length === 0;
        })
        .map(([_, label]) => label);

      const allMissingFields = [...missingFields, ...missingArrays];

      if (allMissingFields.length > 0) {
        console.log('Các trường bị thiếu:', allMissingFields);
        console.log('Dữ liệu hiện tại:', JSON.stringify(tourData, null, 2));
        const errorMessage = `Vui lòng điền đầy đủ thông tin:\n${allMissingFields.map(field => `- ${field}`).join('\n')}`;
        toast.error(errorMessage);
        setIsLoading(false);
        return;
      }

      // Validate ma_tour format
      if (!/^T\d{3}$/.test(tourData.ma_tour)) {
        toast.error('Mã tour phải có định dạng TXXX (X là số)');
        setIsLoading(false);
        return;
      }

      // Validate quantities
      if (tourData.so_luong_toi_da < tourData.so_luong_toi_thieu) {
        toast.error('Số lượng tối đa phải lớn hơn hoặc bằng Số lượng tối thiểu');
        setIsLoading(false);
        return;
      }

      // Format itinerary data (keep diadiem_ids as per API structure)
      const formattedItinerary = tourData.itinerary.map(item => ({
        ngay: item.ngay,
        tieu_de: item.tieu_de,
        diadiem_ids: item.diadiem_ids // Keep diadiem_ids as per API structure
      }));

      // Map exclusion_ids sang exclusions object
      const selectedExclusions = exclusions.filter(e =>
        pendingData.exclusion_ids.includes(e.exclusion_id)
      ).map(e => ({
        exclusion_id: e.exclusion_id,
        noi_dung: e.noi_dung,
        mo_ta: e.mo_ta || ""
      }));

      tourDataToSend = {
        ...tourData,
        exclusions: selectedExclusions, // gửi mảng object thay vì exclusion_ids
        // Nếu backend vẫn cần exclusion_ids, giữ lại exclusion_ids
      };

      // Log dữ liệu gửi đi
      console.log("Tour data gửi lên:", JSON.stringify(tourDataToSend, null, 2));

      // Gửi dữ liệu
      const response = await axiosInstance({ 
        method, 
        url, 
        data: tourDataToSend,
        headers: {
          'Content-Type': 'application/json'
        }
      });
      console.log("Server response:", response.data);
      
      toast.success(editingTourId ? 'Cập nhật tour thành công' : 'Thêm tour thành công');
      fetchTours();
      resetForm();
      setShowConfirm(false);
      setPendingData(null);
    } catch (error: any) {
      console.error('Error saving tour:', error);
      console.error('Error response:', error.response?.data);
      console.error('Error status:', error.response?.status);
      console.error('Error headers:', error.response?.headers);
      console.error('Request data:', tourDataToSend);
      
      const errorMessage = error.response?.data?.message || error.message;
      toast.error(`Lỗi khi ${editingTourId ? 'cập nhật' : 'thêm'} tour: ${errorMessage}`);
    } finally {
      setIsLoading(false);
    }
  };

  const handleToggleStatus = async (tourId: number, currentStatus: string) => {
    const newStatus = currentStatus === 'Mo' ? 'Huy' : 'Mo';
    try {
      await axiosInstance.patch(`${API_BASE_URL}/${tourId}/status`, { trang_thai: newStatus });
      toast.success(`Tour đã ${newStatus === 'Mo' ? 'mở' : 'đóng'} thành công`);
      fetchTours();
    } catch (error: any) {
      toast.error(`Lỗi khi cập nhật trạng thái: ${error.response?.data?.message || error.message}`);
      console.error('Error toggling status:', error);
    }
  };

  const handleEdit = async (tour: Tour) => {
    setEditingTourId(tour.tour_id);

    const tourDestinations = await fetchDestinationsByTourId(tour.tour_id);
    const tourHotels = await fetchHotelsByTourId(tour.tour_id);
    const tourInclusions = await fetchInclusionsByTourId(tour.tour_id);
    const tourExclusions = await fetchExclusionsByTourId(tour.tour_id);
    const tourItinerary = await fetchItineraryByTourId(tour.tour_id);
    const tourDepartures = await fetchDeparturesByTourId(tour.tour_id);

    setValue('ma_tour', tour.ma_tour);
    setValue('ten_tour', tour.ten_tour);
    setValue('diem_khoi_hanh', tour.diem_khoi_hanh);
    setValue('diem_den', tour.diem_den);
    setValue('gia', tour.gia);
    setValue('ngay_ket_thuc', tour.ngay_ket_thuc ? tour.ngay_ket_thuc.split('T')[0] : '');
    setValue('ghi_chu', tour.ghi_chu || '');
    setValue('so_luong_toi_thieu', tour.so_luong_toi_thieu);
    setValue('so_luong_toi_da', tour.so_luong_toi_da);
    setValue('mo_ta', tour.mo_ta);
    setValue('nhom_tour', tour.nhom_tour);
    setValue('nguoi_cap_nhat', tour.nguoi_cap_nhat || 6);
    setValue('trang_thai', tour.trang_thai);
    setValue('dia_diem_ids', tourDestinations);
    setValue('hotel_ids', tourHotels);
    setValue('inclusion_ids', tourInclusions);
    setValue('exclusion_ids', tourExclusions);
    setValue('itinerary', tourItinerary);
    setValue('ngay_khoi_hanh_list', tourDepartures);

    setIsFormVisible(true);
  };

  const resetForm = () => {
    reset({
      nhom_tour: 'GiaDinh',
      trang_thai: 'ChoDuyet',
      nguoi_cap_nhat: 6,
      ma_tour: '',
      ten_tour: '',
      diem_khoi_hanh: '',
      diem_den: '',
      gia: 0,
      ngay_khoi_hanh: '',
      ngay_ket_thuc: '',
      ghi_chu: '',
      so_luong_toi_thieu: 0,
      so_luong_toi_da: 0,
      mo_ta: '',
      dia_diem_ids: [],
      itinerary: [],
      inclusion_ids: [],
      exclusion_ids: [],
      hotel_ids: [],
      ngay_khoi_hanh_list: [],
    });
    setEditingTourId(null);
    setIsFormVisible(false);
    setImageFiles([]);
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

  return (
    <div className="container mx-auto p-6">
      <h2 className="text-2xl font-bold mb-6 text-blue-700">{editingTourId ? 'Chỉnh Sửa Tour' : 'Quản Lý Tour'}</h2>

      <button
        onClick={() => { setIsFormVisible(true); setEditingTourId(null); }}
        className="mb-4 bg-gradient-to-r from-green-500 to-green-700 text-white px-6 py-2 rounded shadow hover:from-green-600 hover:to-green-800 transition"
      >
        Thêm Tour
      </button>

      {isFormVisible && (
        <form onSubmit={handleSubmit(handleFormSubmit)} className="bg-white p-8 rounded-lg shadow-lg mb-6 border border-blue-100">
          <div className="grid grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-medium text-gray-700">Mã Tour</label>
              <input
                {...register('ma_tour', { required: 'Mã tour là bắt buộc' })}
                className="mt-1 p-2 border rounded w-full"
                placeholder="TXXX"
              />
              {errors.ma_tour && <p className="text-red-500 text-sm">{errors.ma_tour.message}</p>}
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Tên Tour</label>
              <input
                {...register('ten_tour', { required: 'Tên tour là bắt buộc' })}
                className="mt-1 p-2 border rounded w-full"
              />
              {errors.ten_tour && <p className="text-red-500 text-sm">{errors.ten_tour.message}</p>}
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Điểm Khởi Hành</label>
              <input
                {...register('diem_khoi_hanh', { required: 'Điểm khởi hành là bắt buộc' })}
                className="mt-1 p-2 border rounded w-full"
              />
              {errors.diem_khoi_hanh && <p className="text-red-500 text-sm">{errors.diem_khoi_hanh.message}</p>}
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Điểm Đến</label>
              <input
                {...register('diem_den', { required: 'Điểm đến là bắt buộc' })}
                className="mt-1 p-2 border rounded w-full"
              />
              {errors.diem_den && <p className="text-red-500 text-sm">{errors.diem_den.message}</p>}
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Giá (VNĐ)</label>
              <input
                type="number"
                {...register('gia', { required: 'Giá là bắt buộc', min: 0 })}
                className="mt-1 p-2 border rounded w-full"
              />
              {errors.gia && <p className="text-red-500 text-sm">{errors.gia.message}</p>}
            </div>
            <div className="col-span-2">
              <label className="block text-sm font-medium text-gray-700">Ngày Khởi Hành</label>
              {departureFields.map((item, index) => (
                <div key={item.id} className="flex items-center mb-2">
                  <Controller
                    name={`ngay_khoi_hanh_list.${index}.value`}
                    control={control}
                    rules={{ required: 'Ngày khởi hành là bắt buộc' }}
                    render={({ field }) => (
                      <input
                        type="date"
                        {...field}
                        className="mt-1 p-2 border rounded w-full"
                      />
                    )}
                  />
                  <button
                    type="button"
                    onClick={() => removeDeparture(index)}
                    className="ml-2 px-2 py-1 bg-red-500 text-white rounded"
                  >
                    Xóa
                  </button>
                </div>
              ))}
              <button
                type="button"
                onClick={() => appendDeparture({ value: '' })}
                className="mt-2 px-4 py-2 bg-green-600 text-white rounded shadow hover:bg-green-700 transition"
              >
                Thêm ngày khởi hành
              </button>
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Ngày Kết Thúc</label>
              <input
                type="date"
                {...register('ngay_ket_thuc')}
                className="mt-1 p-2 border rounded w-full"
              />
              {errors.ngay_ket_thuc && <p className="text-red-500 text-sm">{errors.ngay_ket_thuc.message}</p>}
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Số Lượng Tối Thiểu</label>
              <input
                type="number"
                {...register('so_luong_toi_thieu', { required: 'Số lượng tối thiểu là bắt buộc', min: 0 })}
                className="mt-1 p-2 border rounded w-full"
              />
              {errors.so_luong_toi_thieu && <p className="text-red-500 text-sm">{errors.so_luong_toi_thieu.message}</p>}
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Số Lượng Tối Đa</label>
              <input
                type="number"
                {...register('so_luong_toi_da', { required: 'Số lượng tối đa là bắt buộc', min: 0 })}
                className="mt-1 p-2 border rounded w-full"
              />
              {errors.so_luong_toi_da && <p className="text-red-500 text-sm">{errors.so_luong_toi_da.message}</p>}
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Nhóm Tour</label>
              <select {...register('nhom_tour', { required: 'Nhóm tour là bắt buộc' })} className="mt-1 p-2 border rounded w-full">
                <option value="GiaDinh">Gia đình</option>
                <option value="PhieuLuu">Phiêu lưu</option>
                <option value="NghiDuong">Nghỉ dưỡng</option>
                <option value="GiaoDuc">Giáo dục</option>
                <option value="TheoMua">Theo mùa</option>
              </select>
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Trạng Thái</label>
              <select {...register('trang_thai')} className="mt-1 p-2 border rounded w-full">
                <option value="ChoDuyet">Chờ duyệt</option>
                <option value="Mo">Mở</option>
                <option value="Day">Đầy</option>
                <option value="Huy">Hủy</option>
                <option value="HoanThanh">Hoàn thành</option>
              </select>
            </div>
          </div>

          {/* Địa điểm */}
          <div className="mt-6">
            <h3 className="text-lg font-semibold mb-4 text-blue-700">Địa Điểm</h3>
            <Controller
              name="dia_diem_ids"
              control={control}
              render={({ field }) => (
                <div className="grid grid-cols-3 gap-4">
                  {diadiems.map((diadiem) => (
                    <label key={diadiem.dia_diem_id} className="flex items-center">
                      <input
                        type="checkbox"
                        value={diadiem.dia_diem_id}
                        checked={field.value.includes(diadiem.dia_diem_id)}
                        onChange={(e) => {
                          const value = Number(e.target.value);
                          const newValue = e.target.checked
                            ? [...field.value, value]
                            : field.value.filter((id) => id !== value);
                          field.onChange(newValue);
                        }}
                        className="mr-2"
                      />
                      {diadiem.ten_dia_diem}
                    </label>
                  ))}
                </div>
              )}
            />
            {errors.dia_diem_ids && <p className="text-red-500 text-sm">{errors.dia_diem_ids.message}</p>}
            {diadiems.length === 0 && <p className="text-yellow-500 text-sm">Không có địa điểm nào, vui lòng thêm địa điểm trước.</p>}
          </div>

          {/* Khách sạn */}
          <div className="mt-6">
            <h3 className="text-lg font-semibold mb-4 text-blue-700">Khách Sạn</h3>
            <Controller
              name="hotel_ids"
              control={control}
              render={({ field }) => (
                <div className="grid grid-cols-3 gap-4">
                  {hotels.map((hotel) => (
                    <label key={hotel.hotel_id} className="flex items-center">
                      <input
                        type="checkbox"
                        value={hotel.hotel_id}
                        checked={field.value.includes(hotel.hotel_id)}
                        onChange={(e) => {
                          const value = Number(e.target.value);
                          const newValue = e.target.checked
                            ? [...field.value, value]
                            : field.value.filter((id) => id !== value);
                          field.onChange(newValue);
                        }}
                        className="mr-2"
                      />
                      {hotel.ten_khach_san}
                    </label>
                  ))}
                </div>
              )}
            />
          </div>

          {/* Dịch vụ bao gồm */}
          <div className="mt-6">
            <h3 className="text-lg font-semibold mb-4 text-blue-700">Dịch Vụ Bao Gồm</h3>
            <Controller
              name="inclusion_ids"
              control={control}
              render={({ field }) => (
                <div className="grid grid-cols-3 gap-4">
                  {inclusions.map((inclusion) => (
                    <label key={inclusion.inclusion_id} className="flex items-center">
                      <input
                        type="checkbox"
                        value={inclusion.inclusion_id}
                        checked={field.value.includes(inclusion.inclusion_id)}
                        onChange={(e) => {
                          const value = Number(e.target.value);
                          const newValue = e.target.checked
                            ? [...field.value, value]
                            : field.value.filter((id) => id !== value);
                          field.onChange(newValue);
                        }}
                        className="mr-2"
                      />
                      {inclusion.inclusion_description}
                    </label>
                  ))}
                </div>
              )}
            />
          </div>

          {/* Dịch vụ loại trừ */}
          <div className="mt-6">
            <h3 className="text-lg font-semibold mb-4 text-blue-700">Dịch Vụ Loại Trừ</h3>
            <Controller
              name="exclusion_ids"
              control={control}
              render={({ field }) => (
                <div className="grid grid-cols-3 gap-4">
                  {exclusions.map((exclusion) => (
                    <label key={exclusion.exclusion_id} className="flex items-center">
                      <input
                        type="checkbox"
                        value={exclusion.exclusion_id}
                        checked={field.value.includes(exclusion.exclusion_id)}
                        onChange={(e) => {
                          const value = Number(e.target.value);
                          const newValue = e.target.checked
                            ? [...field.value, value]
                            : field.value.filter((id) => id !== value);
                          field.onChange(newValue);
                        }}
                        className="mr-2"
                      />
                      <div>
                        <div className="font-medium">{exclusion.noi_dung}</div>
                        {exclusion.mo_ta && (
                          <div className="text-xs text-gray-500">{exclusion.mo_ta}</div>
                        )}
                      </div>
                    </label>
                  ))}
                </div>
              )}
              
            />
          </div>

          {/* Hành trình */}
          <div className="mt-6">
            <h3 className="text-lg font-semibold mb-4 text-blue-700">Hành Trình</h3>
            {fields.map((item, index) => (
              <div key={item.id} className="grid grid-cols-3 gap-4 mb-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700">Ngày</label>
                  <input
                    {...register(`itinerary.${index}.ngay`, { valueAsNumber: true, required: 'Ngày là bắt buộc' })}
                    type="number"
                    placeholder="Ngày thứ mấy"
                    className="mt-1 p-2 border rounded w-full"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700">Tiêu Đề</label>
                  <input
                    {...register(`itinerary.${index}.tieu_de`, { required: 'Tiêu đề là bắt buộc' })}
                    placeholder="Tiêu đề"
                    className="mt-1 p-2 border rounded w-full"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700">Giờ</label>
                  <input
                    type="time"
                    {...register(`itinerary.${index}.gio`)}
                    className="mt-1 p-2 border rounded w-full"
                  />
                </div>
                <div className="flex items-end">
                  <button
                    type="button"
                    onClick={() => remove(index)}
                    className="ml-2 px-4 py-2 bg-red-600 text-white rounded shadow hover:bg-red-700 transition"
                  >
                    Xóa ngày
                  </button>
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700">Địa điểm</label>
                  <Controller
                    name={`itinerary.${index}.diadiem_ids`}
                    control={control}
                    rules={{
                      required: 'Phải chọn ít nhất một địa điểm',
                      validate: value => Array.isArray(value) && value.length > 0 || 'Phải chọn ít nhất một địa điểm'
                    }}
                    render={({ field }) => (
                      <div className="grid grid-cols-2 gap-2">
                        {diadiems.map((d) => (
                          <label key={d.dia_diem_id} className="flex items-center">
                            <input
                              type="checkbox"
                              value={d.dia_diem_id}
                              checked={field.value?.includes(d.dia_diem_id)}
                              onChange={e => {
                                const value = Number(e.target.value);
                                let newValue = Array.isArray(field.value) ? [...field.value] : [];
                                if (e.target.checked) {
                                  newValue = [...newValue, value];
                                } else {
                                  newValue = newValue.filter((id) => id !== value);
                                }
                                field.onChange(newValue);
                              }}
                              className="mr-2"
                            />
                            {d.ten_dia_diem}
                          </label>
                        ))}
                      </div>
                    )}
                  />
                  {errors.itinerary?.[index]?.diadiem_ids && (
                    <p className="text-red-500 text-sm">{errors.itinerary[index].diadiem_ids.message}</p>
                  )}
                </div>
              </div>
            ))}
            <button
              type="button"
              onClick={() => append({ ngay: fields.length + 1, tieu_de: '', diadiem_ids: [] })}
              className="mt-4 px-4 py-2 bg-green-600 text-white rounded shadow hover:bg-green-700 transition"
            >
              Thêm ngày hành trình
            </button>
          </div>

          {/* Ảnh Tour */}
          <div className="mt-6">
            <h3 className="text-lg font-semibold mb-4 text-blue-700">Ảnh Tour</h3>
            <input
              type="file"
              multiple
              accept="image/*"
              onChange={handleImageChange}
              className="mt-1 p-2 border rounded w-full"
            />
            {imageFiles.length > 0 && (
              <div className="mt-2 flex flex-wrap gap-2">
                {imageFiles.map((file, idx) => (
                  <div key={idx} className="w-24 h-24 border rounded overflow-hidden flex items-center justify-center">
                    <img
                      src={URL.createObjectURL(file)}
                      alt={file.name}
                      className="object-cover w-full h-full"
                    />
                  </div>
                ))}
              </div>
            )}
          </div>

          <div className="mt-6 flex space-x-4 justify-end">
            <button
              type="submit"
              disabled={isLoading || diadiems.length === 0}
              className="bg-blue-600 text-white px-6 py-2 rounded shadow hover:bg-blue-700 disabled:bg-blue-300 transition"
            >
              {isLoading ? 'Đang xử lý...' : editingTourId ? 'Cập Nhật Tour' : 'Thêm Tour'}
            </button>
            <button
              type="button"
              onClick={resetForm}
              className="bg-gray-500 text-white px-6 py-2 rounded shadow hover:bg-gray-700 transition"
            >
              Hủy
            </button>
          </div>
        </form>
      )}

      {showConfirm && (
        <div className="fixed inset-0 bg-black bg-opacity-40 flex items-center justify-center z-50">
          <div className="bg-white rounded-lg shadow-lg p-8 max-w-sm w-full">
            <h3 className="text-lg font-semibold mb-4 text-blue-700">Xác nhận lưu tour</h3>
            <p>Bạn có chắc chắn muốn {editingTourId ? 'cập nhật' : 'thêm'} tour này không?</p>
            <div className="mt-6 flex justify-end space-x-3">
              <button
                onClick={() => { setShowConfirm(false); setPendingData(null); }}
                className="px-4 py-2 rounded bg-gray-300 hover:bg-gray-400"
              >
                Hủy
              </button>
              <button
                onClick={handleConfirmSave}
                className="px-4 py-2 rounded bg-blue-600 text-white hover:bg-blue-700"
                disabled={isLoading}
              >
                {isLoading ? 'Đang lưu...' : 'Xác nhận'}
              </button>
            </div>
          </div>
        </div>
      )}

      <div className="bg-white rounded-lg shadow-lg p-6">
        <table className="min-w-full divide-y divide-gray-200">
          <thead className="bg-gray-100">
            <tr>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">ID</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Mã Tour</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Tên Tour</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Điểm Khởi Hành</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Điểm Đến</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Số Lượng</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Trạng Thái</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-gray-600 uppercase">Hành Động</th>
            </tr>
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {tours.map((tour) => (
              <tr key={tour.tour_id} className="hover:bg-gray-50">
                <td className="px-6 py-4 text-sm text-gray-600">{tour.tour_id}</td>
                <td className="px-6 py-4 text-sm text-gray-600">{tour.ma_tour}</td>
                <td className="px-6 py-4 text-sm text-gray-600">{tour.ten_tour}</td>
                <td className="px-6 py-4 text-sm text-gray-600">{tour.diem_khoi_hanh}</td>
                <td className="px-6 py-4 text-sm text-gray-600">{tour.diem_den}</td>
                <td className="px-6 py-4 text-sm text-gray-600">{`${tour.so_luong_toi_thieu} - ${tour.so_luong_toi_da}`}</td>
                <td className="px-6 py-4 text-sm text-gray-600">{tour.trang_thai}</td>
                <td className="px-6 py-4 text-sm flex space-x-3">
                  <button
                    onClick={() => handleEdit(tour)}
                    className="text-blue-600 hover:text-blue-800"
                    title="Sửa"
                  >
                    <PencilSquareIcon className="h-5 w-5" />
                  </button>
                  <button
                    onClick={() => handleToggleStatus(tour.tour_id, tour.trang_thai)}
                    className="text-yellow-600 hover:text-yellow-800"
                    title={tour.trang_thai === 'Mo' ? 'Đóng' : 'Mở'}
                  >
                    {tour.trang_thai === 'Mo' ? (
                      <LockClosedIcon className="h-5 w-5" />
                    ) : (
                      <LockOpenIcon className="h-5 w-5" />
                    )}
                  </button>
                  <button
                    onClick={async () => {
                      if (window.confirm('Bạn có chắc muốn xóa tour này?')) {
                        try {
                          await axiosInstance.delete(`${API_BASE_URL}/${tour.tour_id}`);
                          toast.success('Xóa tour thành công');
                          fetchTours();
                        } catch (error: any) {
                          toast.error(`Lỗi khi xóa tour: ${error.response?.data?.message || error.message}`);
                        }
                      }
                    }}
                    className="text-red-600 hover:text-red-800"
                    title="Xóa"
                  >
                    <TrashIcon className="h-5 w-5" />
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

export default QuanLyTour;