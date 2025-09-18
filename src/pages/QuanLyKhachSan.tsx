import React, { useEffect, useState } from "react";
import axios from "axios";

interface Hotel {
  hotel_id: number;
  ten_khach_san: string;
  dia_chi?: string;
}

const API_URL = "http://localhost:5000/api/hotels";

const QuanLyKhachSan: React.FC = () => {
  const [hotels, setHotels] = useState<Hotel[]>([]);
  const [ten, setTen] = useState("");
  const [diaChi, setDiaChi] = useState("");

  const fetchHotels = async () => {
    const res = await axios.get(API_URL);
    setHotels(res.data);
  };

  useEffect(() => {
    fetchHotels();
  }, []);

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    await axios.post(API_URL, {
      ten_khach_san: ten,
      dia_chi: diaChi,
    });
    setTen(""); setDiaChi("");
    fetchHotels();
  };

  return (
    <div>
      <h2 className="text-xl font-bold mb-4">Quản lý Khách sạn</h2>
      <form onSubmit={handleAdd} className="mb-4 flex gap-2">
        <input value={ten} onChange={e => setTen(e.target.value)} placeholder="Tên khách sạn" className="border p-1" required />
        <input value={diaChi} onChange={e => setDiaChi(e.target.value)} placeholder="Địa chỉ" className="border p-1" />
        <button type="submit" className="bg-blue-500 text-white px-3 py-1 rounded">Thêm</button>
      </form>
      <table className="min-w-full border">
        <thead>
          <tr>
            <th className="border px-2">Tên khách sạn</th>
            <th className="border px-2">Địa chỉ</th>
          </tr>
        </thead>
        <tbody>
          {hotels.map(h => (
            <tr key={h.hotel_id}>
              <td className="border px-2">{h.ten_khach_san}</td>
              <td className="border px-2">{h.dia_chi}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};

export default QuanLyKhachSan;