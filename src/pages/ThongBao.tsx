import React from "react";

const notifications = [
  { id: 1, title: "Bảo trì hệ thống", content: "Hệ thống sẽ bảo trì vào 22:00 ngày 20/5.", type: "warning", date: "15/05/2025" },
  { id: 2, title: "Khuyến mãi mới", content: "Giảm giá 20% cho tất cả sản phẩm đến hết tháng 5.", type: "success", date: "14/05/2025" },
  { id: 3, title: "Cập nhật tính năng", content: "Đã thêm chức năng lọc đơn hàng.", type: "info", date: "13/05/2025" },
  { id: 4, title: "Thông báo nghỉ lễ", content: "Nghỉ lễ 30/4 và 1/5, công ty không làm việc.", type: "info", date: "10/05/2025" },
  { id: 5, title: "Đơn hàng bị hủy", content: "Một số đơn hàng đã bị hủy do thiếu hàng.", type: "danger", date: "09/05/2025" },
  { id: 6, title: "Chúc mừng sinh nhật", content: "Chúc mừng sinh nhật các nhân viên tháng 5!", type: "success", date: "08/05/2025" },
];

const typeStyle = {
  warning: "bg-yellow-100 text-yellow-800",
  success: "bg-green-100 text-green-800",
  info: "bg-blue-100 text-blue-800",
  danger: "bg-red-100 text-red-800",
};

const ThongBao: React.FC = () => {
  return (
    <div className="container mx-auto">
      <h2 className="text-3xl font-bold text-gray-800 mb-8 text-center">Quản Lý Thông Báo</h2>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {notifications.map((item) => (
          <div
            key={item.id}
            className={`rounded-xl shadow-md p-5 flex flex-col gap-2 ${typeStyle[item.type as keyof typeof typeStyle]} transition-transform hover:scale-105`}
          >
            <div className="flex justify-between items-center">
              <div className="font-bold text-lg">{item.title}</div>
              <span className="text-xs text-gray-500">{item.date}</span>
            </div>
            <div className="text-gray-700">{item.content}</div>
          </div>
        ))}
      </div>
    </div>
  );
};

export default ThongBao;