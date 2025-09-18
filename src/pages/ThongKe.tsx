import React from "react";

const stats = [
  { label: "Tổng khách hàng", value: 120, icon: "👥", color: "bg-blue-100 text-blue-700" },
  { label: "Tổng đơn hàng", value: 350, icon: "🛒", color: "bg-green-100 text-green-700" },
  { label: "Doanh thu tháng này", value: "50.000.000 VNĐ", icon: "💰", color: "bg-yellow-100 text-yellow-700" },
  { label: "Đơn hàng đã giao", value: 280, icon: "✅", color: "bg-purple-100 text-purple-700" },
  { label: "Đơn hàng đang xử lý", value: 50, icon: "⏳", color: "bg-orange-100 text-orange-700" },
  { label: "Đơn hàng bị hủy", value: 20, icon: "❌", color: "bg-red-100 text-red-700" },
];

const ThongKe: React.FC = () => {
  return (
    <div className="container mx-auto">
      <h2 className="text-3xl font-bold text-gray-800 mb-8 text-center">Thống Kê Hệ Thống</h2>
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
        {stats.map((stat, idx) => (
          <div
            key={idx}
            className={`flex items-center p-6 rounded-xl shadow-md ${stat.color} transition-transform hover:scale-105`}
          >
            <div className="text-4xl mr-4">{stat.icon}</div>
            <div>
              <div className="text-lg font-semibold">{stat.label}</div>
              <div className="text-2xl font-bold">{stat.value}</div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};

export default ThongKe;