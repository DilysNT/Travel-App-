import React from "react";

const promotions = [
  { id: 1, name: "Giảm 15% tour Đà Lạt", code: "DALAT15", start: "10/05/2025", end: "20/05/2025", status: "Đang diễn ra" },
  { id: 2, name: "Mua 2 vé tặng 1 vé tour Nha Trang", code: "NHA2TANG1", start: "05/05/2025", end: "15/05/2025", status: "Đã kết thúc" },
  { id: 3, name: "Freeship vé máy bay nội địa", code: "FREESHIPVN", start: "01/05/2025", end: "31/05/2025", status: "Đang diễn ra" },
  { id: 4, name: "Giảm 10% cho khách hàng mới đặt tour", code: "NEWTOUR10", start: "01/04/2025", end: "30/06/2025", status: "Đang diễn ra" },
  { id: 5, name: "Voucher 1 triệu cho tour quốc tế", code: "INT1000K", start: "15/05/2025", end: "25/05/2025", status: "Sắp diễn ra" },
  { id: 6, name: "Tặng balo du lịch cho tour đầu tiên", code: "WELCOME", start: "01/05/2025", end: "31/05/2025", status: "Đang diễn ra" },
];

const statusColor = {
  "Đang diễn ra": "bg-green-100 text-green-700",
  "Đã kết thúc": "bg-gray-100 text-gray-700",
  "Sắp diễn ra": "bg-yellow-100 text-yellow-700",
};

const KhuyenMai: React.FC = () => {
  return (
    <div className="container mx-auto">
      <h2 className="text-3xl font-bold text-gray-800 mb-8 text-center">Quản Lý Khuyến Mãi Tour</h2>
      <div className="bg-white shadow-lg rounded-xl p-6 overflow-x-auto">
        <table className="min-w-full">
          <thead>
            <tr className="bg-gradient-to-r from-yellow-100 to-yellow-200">
              <th className="px-4 py-3 text-left rounded-tl-xl">Tên khuyến mãi</th>
              <th className="px-4 py-3 text-left">Mã</th>
              <th className="px-4 py-3 text-center">Bắt đầu</th>
              <th className="px-4 py-3 text-center">Kết thúc</th>
              <th className="px-4 py-3 text-center rounded-tr-xl">Trạng thái</th>
            </tr>
          </thead>
          <tbody>
            {promotions.map((promo, idx) => (
              <tr
                key={promo.id}
                className={`hover:bg-yellow-50 transition ${idx % 2 === 0 ? "bg-white" : "bg-gray-50"}`}
              >
                <td className="border px-4 py-3">{promo.name}</td>
                <td className="border px-4 py-3">{promo.code}</td>
                <td className="border px-4 py-3 text-center">{promo.start}</td>
                <td className="border px-4 py-3 text-center">{promo.end}</td>
                <td className="border px-4 py-3 text-center">
                  <span className={`px-3 py-1 rounded-full text-sm font-semibold shadow ${statusColor[promo.status as keyof typeof statusColor]}`}>
                    {promo.status}
                  </span>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
};

export default KhuyenMai;