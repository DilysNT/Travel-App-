import { BrowserRouter, Routes, Route, Navigate } from "react-router-dom";
import Login from "./pages/Login";
import AdminDashboard from "./pages/AdminDashboard";
import EmployeeDashboard from "./pages/EmployeeDashboard";
import Statistics from "./pages/ThongKe";
import Products from "./pages/DonHang";
import Orders from "./pages/ThongBao";
import { ToastContainer } from "react-toastify";
import Header from "./components/Header";
import Sidebar from "./components/Sidebar";
import HeaderNV from "./components/HeaderNV";
import SidebarNV from "./components/SidebarNV";
import Statisticsvn from "./pages/DonDatnv";
import Sale from "./pages/KhuyenMai";
import QuanlyTour from "./pages/QuanLyTour";
import QuanLyDiaDiem from "./pages/QuanLyDiaDiem";
import QuanLyKhachSan from "./pages/QuanLyKhachSan";
import QuanLyInclusion from "./pages/QuanLyInclusion";
import QuanLyExclusion from "./pages/QuanLyExclusion";
import QuanLyItinerary from "./pages/QuanLyItinerary";
import QuanLyPhanCong from "./pages/QuanLyPhanCong";
import QuanLyDonDat from "./pages/QuanLyDonDat";
import ReviewManagement from "./pages/ReviewManagement"; // Import the new component

const App: React.FC = () => {
  return (
    <BrowserRouter>
      <Routes>
        {/* Route mặc định chuyển về trang đăng nhập */}
        <Route path="/" element={<Navigate to="/login" replace />} />
        <Route path="/login" element={<Login />} />
        <Route
          path="/admin/*"
          element={
            <div className="flex flex-col h-screen">
              <Header />
              <div className="flex flex-1">
                <Sidebar />
                <main className="flex-1 p-6 bg-gray-100 overflow-auto">
                  <Routes>
                    <Route path="dashboard" element={<AdminDashboard />} />
                    <Route path="tour" element={<QuanlyTour />} />
                    <Route path="tour/diadiem" element={<QuanLyDiaDiem />} />
                    <Route path="tour/khachsan" element={<QuanLyKhachSan />} />
                    <Route path="tour/inclusion" element={<QuanLyInclusion />} />
                    <Route path="tour/exclusion" element={<QuanLyExclusion />} />
                    <Route path="tour/itinerary" element={<QuanLyItinerary />} />
                    <Route path="statistics" element={<Statistics />} />
                    <Route path="products" element={<Products />} />
                    <Route path="orders" element={<Orders />} />
                    <Route path="phancong" element={<QuanLyPhanCong />} />
                    <Route path="quan-ly-don-dat" element={<QuanLyDonDat />} />
                    <Route path="reviews" element={<ReviewManagement />} /> {/* Add this line */}
                  </Routes>
                </main>
              </div>
            </div>
          }
        />
        <Route
          path="/employee/*"
          element={
            <div className="flex flex-col h-screen">
              <HeaderNV />
              <div className="flex flex-1">
                <SidebarNV />
                <main className="flex-1 p-6 bg-gray-100 overflow-auto">
                  <Routes>
                    <Route path="dashboard" element={<EmployeeDashboard />} />
                    <Route path="statisticsnv" element={<Statisticsvn />} />
                    <Route path="sale" element={<Sale />} />
                  </Routes>
                </main>
              </div>
            </div>
          }
        />
        {/* Nếu không khớp route nào thì cũng về login */}
        <Route path="*" element={<Navigate to="/login" replace />} />
      </Routes>
      <ToastContainer />
    </BrowserRouter>
  );
};

export default App;