import React, { useEffect, useState } from "react";
import axios from "axios";

interface Diadiem {
  dia_diem_id: number;
  ma_dia_diem: string;
  ten_dia_diem: string;
  mo_ta: string;
  vi_tri: string;
}

const API_URL = "http://localhost:5000/api/tours/destinations";

const QuanLyDiaDiem: React.FC = () => {
  const [diadiems, setDiadiems] = useState<Diadiem[]>([]);
  const [ten, setTen] = useState("");
  const [ma, setMa] = useState("");
  const [moTa, setMoTa] = useState("");
  const [viTri, setViTri] = useState("");

  const fetchDiadiems = async () => {
    const res = await axios.get(API_URL);
    setDiadiems(res.data);
  };

  useEffect(() => {
    fetchDiadiems();
  }, []);

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    await axios.post(API_URL, {
      ma_dia_diem: ma,
      ten_dia_diem: ten,
      mo_ta: moTa,
      vi_tri: viTri,
    });
    setMa(""); setTen(""); setMoTa(""); setViTri("");
    fetchDiadiems();
  };

  return (
    <div>
      <h2 className="text-xl font-bold mb-4">Quản lý Địa điểm</h2>
      <form onSubmit={handleAdd} className="mb-4 flex gap-2">
        <input value={ma} onChange={e => setMa(e.target.value)} placeholder="Mã" className="border p-1" required />
        <input value={ten} onChange={e => setTen(e.target.value)} placeholder="Tên" className="border p-1" required />
        <input value={moTa} onChange={e => setMoTa(e.target.value)} placeholder="Mô tả" className="border p-1" />
        <input value={viTri} onChange={e => setViTri(e.target.value)} placeholder="Vị trí" className="border p-1" />
        <button type="submit" className="bg-blue-500 text-white px-3 py-1 rounded">Thêm</button>
      </form>
      <table className="min-w-full border">
        <thead>
          <tr>
            <th className="border px-2">Mã</th>
            <th className="border px-2">Tên</th>
            <th className="border px-2">Mô tả</th>
            <th className="border px-2">Vị trí</th>
          </tr>
        </thead>
        <tbody>
          {diadiems.map(d => (
            <tr key={d.dia_diem_id}>
              <td className="border px-2">{d.ma_dia_diem}</td>
              <td className="border px-2">{d.ten_dia_diem}</td>
              <td className="border px-2">{d.mo_ta}</td>
              <td className="border px-2">{d.vi_tri}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};

export default QuanLyDiaDiem;